-- =============================================================================
-- demo_seed_teardown.sql — removes everything the demo seed created.
--
-- Removes the three parent id spaces; posts, comments, likes, saves, chat,
-- polls, votes, subscriptions, applications, payouts, reports, portfolios and
-- memberships all disappear with them via ON DELETE CASCADE. Promo codes and
-- ads carry no FK to those parents, so they go by their name prefix.
--
-- Does NOT touch any real account. Users 21-24 are left in place because they
-- predate the demo seed (it only renamed them); drop the last block if you
-- want their seeded rows kept.
--
-- Usage:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f scripts/demo_seed_teardown.sql
-- =============================================================================

BEGIN;

DELETE FROM users        WHERE id BETWEEN 9001 AND 9016;
DELETE FROM experts      WHERE id LIKE 'e_dm_%';
DELETE FROM communities  WHERE id LIKE 'c_dm_%';
DELETE FROM promo_codes  WHERE code LIKE 'DEMO%';
DELETE FROM ads          WHERE company_name LIKE '[demo] %';

-- Rows belonging to the four retained QA accounts that the seed added.
DELETE FROM expert_subscriptions    WHERE user_id IN (21,22,23,24);
DELETE FROM community_subscriptions WHERE user_id IN (21,22,23,24);
DELETE FROM user_portfolios         WHERE user_id IN (21,22,23,24);
DELETE FROM posts                   WHERE expert_id = 'e_seed_qa';

COMMIT;
