-- Sign-in limits (docs/13, «Ограничения входа по коду»): every request
-- counts the address's codes in the last hour and day and purges rows older
-- than 24 hours; a whole-table count bounds the mail sent per hour. 0016
-- already declared (email, created_at DESC), which serves the per-address
-- queries too; the ASC index repeats the spelling the limits are specified
-- with, and the (created_at) index serves the purge and the server-wide count.
CREATE INDEX login_tokens_email_created_asc ON login_tokens (email, created_at);
CREATE INDEX login_tokens_created ON login_tokens (created_at);
