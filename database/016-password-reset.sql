BEGIN;
CREATE TABLE password_reset_tokens (
 token_hash TEXT PRIMARY KEY,
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 expires_at BIGINT NOT NULL,
 created_at BIGINT NOT NULL
);
CREATE INDEX idx_password_reset_user_time ON password_reset_tokens(user_id,created_at);
CREATE INDEX idx_password_reset_expiry ON password_reset_tokens(expires_at);
PRAGMA user_version=16;
COMMIT;
