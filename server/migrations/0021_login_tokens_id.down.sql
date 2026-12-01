-- Restores the 0020 shape: token_hash as the primary key and the ASC email
-- index. The id key allows two rows with the same hash, so this fails if
-- duplicates exist: run it on an empty table (or deduplicate login_tokens
-- first).
CREATE INDEX login_tokens_email_created_asc ON login_tokens (email, created_at);
ALTER TABLE login_tokens DROP CONSTRAINT login_tokens_pkey;
ALTER TABLE login_tokens DROP COLUMN id;
ALTER TABLE login_tokens ADD PRIMARY KEY (token_hash);
