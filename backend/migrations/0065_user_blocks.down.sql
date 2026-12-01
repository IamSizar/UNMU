-- Reverts 0065_user_blocks.sql.
BEGIN;
DROP TABLE IF EXISTS user_blocks;
COMMIT;
