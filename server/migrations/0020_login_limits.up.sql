-- Sign-in limits (docs/13, «Ограничения входа по коду»): every request
-- counts the address's codes in the last hour and day and purges rows older
-- than 24 hours; a whole-table count bounds the mail sent per hour. The
-- (created_at) index serves the purge and the server-wide count; 0016's
-- (email, created_at DESC) already serves the per-address queries, and a
-- btree is scanned in both directions, so no second email index is needed.
--
-- Rows now live for 24 h, so a repeated six-digit code for one address can
-- collide: token_hash is SHA-256(email ":" code) and was the primary key.
-- The identity id becomes the row key; the hash stays for the lookup.
ALTER TABLE login_tokens ADD COLUMN id bigint GENERATED ALWAYS AS IDENTITY;
ALTER TABLE login_tokens DROP CONSTRAINT login_tokens_pkey;
ALTER TABLE login_tokens ADD PRIMARY KEY (id);

CREATE INDEX login_tokens_created ON login_tokens (created_at);
