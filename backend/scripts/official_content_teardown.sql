-- Removes everything official_content_seed.sql created.
BEGIN;
DELETE FROM posts WHERE author_id = 9100;
DELETE FROM community_members WHERE community_id = 'c_unmu_official';
DELETE FROM community_owners WHERE community_id = 'c_unmu_official';
DELETE FROM communities WHERE id = 'c_unmu_official';
UPDATE users SET expert_id = NULL WHERE id = 9100;
DELETE FROM experts WHERE id = 'e_unmu_official';
DELETE FROM users WHERE id = 9100;
COMMIT;
