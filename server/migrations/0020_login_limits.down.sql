-- Restores the token_hash primary key. The new schema allows two rows with
-- the same hash, so this fails if duplicates exist: run it on an empty table
-- (or deduplicate login_tokens first).
ALTER TABLE login_tokens DROP CONSTRAINT login_tokens_pkey;
ALTER TABLE login_tokens DROP COLUMN id;
ALTER TABLE login_tokens ADD PRIMARY KEY (token_hash);
DROP INDEX login_tokens_created;
