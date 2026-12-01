-- Rows live for 24 h since 0020, so a repeated six-digit code for one
-- address can collide: token_hash is SHA-256(email ":" code) and was the
-- primary key. The identity id becomes the row key; the hash stays for the
-- lookup. 0016's (email, created_at DESC) already serves the per-address
-- queries, and a btree is scanned in both directions, so 0020's ASC index
-- goes; its (created_at) index stays for the purge and the server-wide count.
ALTER TABLE login_tokens ADD COLUMN id bigint GENERATED ALWAYS AS IDENTITY;
ALTER TABLE login_tokens DROP CONSTRAINT login_tokens_pkey;
ALTER TABLE login_tokens ADD PRIMARY KEY (id);
DROP INDEX login_tokens_email_created_asc;
