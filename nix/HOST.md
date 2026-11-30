# Хост refl (NixOS, refl.uz)

Сервер описан в репозитории целиком: `nix/hosts/refl` задаёт ОС (стабильная
ветка `nixos-26.11`), разметку диска, сеть, SSH, firewall, сервисы refl и
лимиты на диск. Он ставится одной командой с машины пользователя и так же
ставится заново после аварии.

Что известно о железе:

- VPS Eskiz, KVM (QEMU, i440FX), 2 vCPU, 4 ГБ RAM, диск `/dev/vda` 40 ГБ;
- загрузка — legacy BIOS, не UEFI: GRUB на GPT с разделом 1 МиБ типа `EF02`;
- сеть статическая, DHCP нет: `170.168.6.221/24`, шлюз `170.168.6.1`;
- DNS — `1.1.1.1` и `8.8.8.8`. Если Eskiz даёт свои резолверы, замените их в
  `nix/hosts/refl/default.nix`.

## Первая установка

Ставим **с машины пользователя**, не на сервере. Нужны Nix с flakes и ключ
`~/.ssh/id_ed25519`, который прописан в конфигурации хоста.

Установка стирает диск сервера. Сейчас на нём Ubuntu — сохраните всё нужное.

```sh
cd ~/development/projcts/refl-deepseek-s1

# Если ключа ещё нет на Ubuntu:
ssh-copy-id root@170.168.6.221

# kexec → disko → NixOS → перезагрузка:
nix run github:nix-community/nixos-anywhere -- --flake .#refl root@170.168.6.221
```

`nixos-anywhere` разметит `/dev/vda` по `disko.nix`, поставит систему и
перезагрузит сервер. После перезагрузки:

```sh
ssh root@refl.uz
```

Если SSH жалуется на изменившийся ключ хоста:

```sh
ssh-keygen -R 170.168.6.221
ssh-keygen -R refl.uz
```

### Если после kexec сервер пропал из сети

kexec иногда не срабатывает на ядре провайдера. Порядок:

1. Откройте VNC-консоль в панели Eskiz.
2. Подключите свой ISO NixOS minimal (в панели — ISO/Media) и загрузитесь с
   него.
3. Настройте сеть вручную. В установщике работает NetworkManager; имя
   интерфейса смотрите в `nmcli device status` (обычно `enp1s0` или `ens3`):

   ```sh
   nmcli device status
   sudo nmcli connection add type ethernet ifname enp1s0 con-name refl-static \
     ipv4.method manual \
     ipv4.addresses 170.168.6.221/24 \
     ipv4.gateway 170.168.6.1 \
     ipv4.dns "1.1.1.1,8.8.8.8"
   sudo nmcli connection up refl-static
   ```

   Проверьте связь: `ip -4 addr show enp1s0` и `ping -c 1 1.1.1.1`.

4. Задайте пароль пользователя `nixos` — по нему `nixos-anywhere` зайдёт в
   установщик:

   ```sh
   passwd
   ```

5. С машины пользователя повторите установку, но к `nixos@`:

   ```sh
   nix run github:nix-community/nixos-anywhere -- --flake .#refl nixos@170.168.6.221
   ```

`nixos-anywhere` увидит установщик (`VARIANT_ID=installer`) и не будет делать
kexec. Диск всё равно будет разметён заново.

## Секреты после установки

Сервер загрузится, но `refl-server` будет падать: нет файла секретов. Создайте
его на сервере:

```sh
install -d -m 0700 /var/lib/refl-secrets
install -m 0600 /dev/null /var/lib/refl-secrets/refl.env
nano /var/lib/refl-secrets/refl.env
chmod 0400 /var/lib/refl-secrets/refl.env
systemctl restart refl-server
```

В файле — переменные, которые читает `refl-server`. Все необязательны: первый
вход без почты делает `refl-login-code` (ниже), а для обычного входа нужны
SMTP или Telegram:

```sh
# Telegram: вход, уведомления о заявках и команда /invite.
TELEGRAM_BOT_TOKEN=...
ADMIN_TELEGRAM_ID=...           # ваш numeric telegram id
ADMIN_TELEGRAM_CHAT_ID=...      # чат для заявок; по умолчанию ADMIN_TELEGRAM_ID

# Почта: коды входа. Появятся, когда настроите SMTP.
SMTP_URL=smtp://user:password@smtp.example.com:587
SMTP_FROM=refl@refl.uz

# Первый администратор по e-mail (нужен SMTP).
ADMIN_EMAIL=...
```

`PGBACKREST_REPO2_*` сюда не нужны: S3-бэкап пока выключен, локальный `repo1`
работает без ключей. Ключ Grafana (`secret_key`) тоже не хранится в этом
файле: он генерируется на сервере при первом запуске в
`/var/lib/grafana/secret_key`.

Файл не коммитится и не попадает в Nix store: systemd читает его до sandbox,
а сервер получает значения только через окружение.

Кнопка Telegram в браузере включается только при заполненных публичных
`telegramBotId` и `telegramBotUsername` в `nix/hosts/refl/default.nix` (токен
остаётся в `refl.env`). Один шаг в @BotFather: команда `/setdomain` → `refl.uz`.

## Обновление

С машины пользователя. Сборка идёт локально, на сервер уходит готовый store:

```sh
nixos-rebuild switch --flake .#refl --target-host root@refl.uz
```

## Откат

```sh
nixos-rebuild switch --rollback --target-host root@refl.uz
```

В загрузчике остаются пять предыдущих поколений
(`boot.loader.grub.configurationLimit = 5`).

## Grafana и метрики

Grafana, Prometheus и `/metrics` слушают только `127.0.0.1`, наружу открыты
только 22, 80 и 443. Доступ — через SSH-туннель:

```sh
ssh -L 3001:127.0.0.1:3001 root@refl.uz
```

Откройте <http://localhost:3001>. Дашборд refl подключён к Prometheus
автоматически. Логин Grafana по умолчанию — `admin`/`admin`; смените пароль
после первого входа.

## Восстановление с нуля

Два пути:

1. **Снимок Eskiz.** В панели Eskiz выберите снимок диска (провайдер делает их
   три раза в неделю) и восстановите на сервер. Снимок возвращает и диск, и
   локальный репозиторий pgBackRest; после загрузки проверьте
   `systemctl status refl-server`.
2. **Новая установка.** Повторите «Первую установку», создайте секреты и
   восстановите базу по [BACKUP.md](BACKUP.md). Учтите: локальный `repo1`
   (`/var/lib/pgbackrest`) лежит на том же диске. Если диск потерян, нужна
   копия `repo1` вне сервера или `repo2` в S3 (когда включим).

## Первый ученик

Регистрация закрыта: без приглашения новый пользователь попадает в ожидающие.
Приглашение сразу делает аккаунт активным.

1. Пропишите в `/var/lib/refl-secrets/refl.env` администратора:

   ```sh
   ADMIN_EMAIL=you@example.com
   ```

   Для обычного входа нужны ещё `SMTP_URL`/`SMTP_FROM` или Telegram
   (`TELEGRAM_BOT_TOKEN` и `ADMIN_TELEGRAM_ID`), но для первого входа
   достаточно `ADMIN_EMAIL`. Перезапустите сервер:

   ```sh
   systemctl restart refl-server
   ```

2. Выдайте код входа на сервере — команда печатает его в терминал и не
   отправляет по HTTP:

   ```sh
   ssh root@refl.uz
   refl-login-code you@example.com
   ```

   Скопируйте `code:` (действует 10 минут) и введите его на
   <https://refl.uz>. Вход под адресом из `ADMIN_EMAIL` выдаёт роль admin.
   Команда не создаёт аккаунт сама: вход идёт по обычным правилам, как с
   кодом из письма.

3. Создайте приглашение (по умолчанию на одного ученика):
   - в интерфейсе: Настройки → Админ → «Создать приглашение»;
   - или в Telegram: отправьте боту `/invite` (можно с заметкой).

4. Отправьте ученику ссылку `https://refl.uz/?invite=<код>`.

**Не включайте `DEV_AUTH=1` на этом сервере.** С ним сервер возвращает код
входа в ответе на запрос, для любого адреса, в том числе для `ADMIN_EMAIL`.
Пока переменная стоит, любой, кто откроет refl.uz, может войти как
администратор. Безопасный вход без почты — `refl-login-code` выше.
