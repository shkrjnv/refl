# Бэкапы refl (pgBackRest)

Модуль `services.refl` с `backup.enable = true` настраивает pgBackRest так:

- непрерывная архивация WAL (`archive_command`), `archive_timeout = 300` — RPO не больше 5 минут;
- полный бэкап — еженедельно, воскресенье 02:00 (`pgbackrest-full.timer`);
- ежедневный бэкап в 04:00 (`pgbackrest-diff.timer`), `--type=auto`: разностный, если уже есть полный, иначе первый полный;
- локальный репозиторий `repo1` (опция `backup.repoPath`, по умолчанию `/var/lib/pgbackrest`);
- необязательный второй репозиторий `repo2` в S3-совместимом хранилище (`backup.s3.*`).

Конфигурация — `/etc/pgbackrest.conf`, логи — `/var/log/pgbackrest`, блокировки — `/run/pgbackrest`.
Ключи S3 не попадают в Nix store: положите их в файл, указанный в `backup.environmentFile`:

```sh
# /run/secrets/pgbackrest.env, режим 0400 root:root
PGBACKREST_REPO2_S3_KEY=...
PGBACKREST_REPO2_S3_KEY_SECRET=...
# длинная случайная строка: openssl rand -base64 48 (комментарий — только на своей строке)
PGBACKREST_REPO2_CIPHER_PASS=...
```

`repo2` всегда шифруется (`aes-256-cbc`): копия уходит с сервера к стороннему хранилищу и содержит лог учеников. **Пароль храните отдельно от сервера** (например, в менеджере паролей): без него бэкап из S3 не восстановить.

`WAL` отправляется во все настроенные репозитории; полный и разностный бэкапы создаются в `repo1` и, если включён, `repo2`.

## Проверить состояние

```sh
sudo -u postgres pgbackrest --config=/etc/pgbackrest.conf --stanza=refl info
systemctl list-timers 'pgbackrest-*'
journalctl -u pgbackrest-full.service -u pgbackrest-diff.service --since today
```

Ручной бэкап:

```sh
systemctl start pgbackrest-full.service
# или напрямую:
sudo -u postgres pgbackrest --config=/etc/pgbackrest.conf --stanza=refl --repo=1 --type=full backup
```

## Восстановление на новой машине

1. Поставьте NixOS с тем же модулем и тем же major PostgreSQL, `backup.enable = true`,
   `backup.repoPath` (или `backup.s3.*` и `backup.environmentFile`). Запускать
   `refl-server` пока не нужно.
2. Остановите базу и сервер:
   ```sh
   systemctl stop refl-server.service postgresql.service
   ```
3. Перенесите локальный репозиторий на `backup.repoPath` (владелец `postgres`, режим 0700).
   Для S3 достаточно положить ключи в `backup.environmentFile`; репозиторий скачается сам.
4. Восстановите кластер:
   ```sh
   sudo -u postgres pgbackrest --config=/etc/pgbackrest.conf --stanza=refl \
     --repo=1 --delta --type=immediate --target-action=promote restore
   ```
   `--type=immediate` останавливает восстановление на точке согласованности бэкапа,
   `--target-action=promote` выводит кластер из recovery; без него PostgreSQL
   останется в режиме только для чтения. Без `--type` pgBackRest по умолчанию
   доиграет весь архивный WAL до последнего доступного места.
5. Запустите базу и сервер:
   ```sh
   systemctl start postgresql.service
   systemctl start refl-server.service
   ```
   `ExecStartPre` снова выполнит `import-bundle`; это идемпотентно и применит
   совместимые миграции, появившиеся после бэкапа.
6. Проверьте данные и контент:
   ```sh
   sudo -u postgres psql -d refl -c 'select count(*) from events'
   curl -fsS https://<домен>/v1/content/active | head -c 200
   ```

Если локальный репозиторий потерян, восстановите из S3: замените `--repo=1` на `--repo=2`.
Точка во времени: `--type=time --target="2026-06-01 12:00:00+00" --target-action=promote`.

## Проверка самого восстановления

```sh
nix build .#checks.x86_64-linux.nixos-refl-restore
```

Тест пишет пользователя и событие, делает полный бэкап, удаляет базу, восстанавливает
её и проверяет, что строки и активный контент на месте. Бэкап, который не
восстанавливается в этом тесте, не считается бэкапом.
