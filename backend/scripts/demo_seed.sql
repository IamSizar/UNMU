-- =============================================================================
-- demo_seed.sql — showcase data for the UNMU app + admin dashboard.
--
-- NOT a migration. Run by hand against a database you want populated for a
-- demo. Idempotent: every statement is guarded, so re-running is a no-op that
-- refreshes values rather than duplicating rows.
--
-- Everything it creates is confined to three id spaces so it can be removed
-- exactly, with no guesswork, by scripts/demo_seed_teardown.sql:
--
--   * users        — ids 9001..9016 (plus the four pre-existing QA accounts,
--                    ids 21..24, which this script only RENAMES)
--   * experts      — ids prefixed 'e_dm_'
--   * communities  — ids prefixed 'c_dm_'
--   * promo_codes  — codes prefixed 'DEMO'
--   * ads          — company_name prefixed '[demo] '
--
-- Posts, comments, likes, chat messages, polls, subscriptions, payouts,
-- reports, applications and portfolios all hang off those rows by FKs that
-- are ON DELETE CASCADE, so deleting the three parents removes the rest.
--
-- Every demo account shares one password so a presenter can sign in as any
-- role without a cheat sheet. The bcrypt hash below is cost 10, matching
-- bcrypt.DefaultCost used by the Go auth handlers.
-- =============================================================================

BEGIN;

-- ── 0. Shared password hash ──────────────────────────────────────────
-- Plaintext is documented in HANDOFF.md's companion note, not here.
CREATE TEMP TABLE _pw(hash text) ON COMMIT DROP;
INSERT INTO _pw VALUES ('$2a$10$J7h4a0cO3wj1otVSDBreB.7rp2hwHXtZUh8h6ScXXGuxap7/qvae6');

-- ── 1. Give the four QA accounts real names ──────────────────────────
-- The logins stay the same; only the display names change, so the
-- dashboard's user list and the app's profile screen read like a real
-- product rather than a test fixture.
UPDATE users SET name = 'Karwan Ahmed', bio = 'Platform administrator.',            updated_at = NOW() WHERE email = 'qa.admin@unmu.app';
UPDATE users SET name = 'Hemin Rashid', bio = 'New to investing. Learning the halal screening rules.', updated_at = NOW() WHERE email = 'qa.user@unmu.app';
UPDATE users SET name = 'Shad Kareem',  bio = 'Long-term holder. GCC banks and US megacaps.',          updated_at = NOW() WHERE email = 'qa.premium@unmu.app';
UPDATE users SET name = 'Rebin Salih',  bio = 'Shariah screening for GCC and US equities. 9 years in the market.', updated_at = NOW() WHERE email = 'qa.expert@unmu.app';

UPDATE experts
   SET name = 'Rebin Salih',
       expertise = 'Shariah screening — GCC & US equities',
       bio = 'Nine years screening GCC and US listings. Weekly compliance notes and a monthly purification breakdown.',
       monthly_price_cents = 1200, yearly_price_cents = 11500,
       updated_at = NOW()
 WHERE id = 'e_seed_qa';

-- ── 2. Cast of users (9001..9016) ────────────────────────────────────
-- 9001-9004 become experts; 9005-9016 are regular members. Joined dates
-- are spread across the last eight months so the dashboard's growth
-- charts have a real shape instead of one vertical spike.
INSERT INTO users (id, email, password_hash, name, role, subscription_tier, subscription_status,
                   subscription_end_date, email_verified_at, bio, locale, created_at, updated_at)
SELECT v.id, v.email, (SELECT hash FROM _pw), v.name, v.role, v.tier, 'ACTIVE',
       CASE WHEN v.tier = 'PREMIUM' THEN NOW() + INTERVAL '1 year' END,
       NOW() - (v.age_days || ' days')::interval,
       v.bio, v.locale,
       NOW() - (v.age_days || ' days')::interval,
       NOW()
  FROM (VALUES
    (9001,'lana.othman@unmu.app','Lana Othman','EXPERT','PREMIUM',232,'en','Equity analyst. Covers Tadawul banks and petrochemicals.'),
    (9002,'karwan.hama@unmu.app','Karwan Hama','EXPERT','PREMIUM',219,'en','Portfolio manager. Dividend and purification focused.'),
    (9003,'nawzad.ali@unmu.app','Nawzad Ali','EXPERT','PREMIUM',186,'ar','Technical analysis on US megacaps. Daily levels, weekly outlook.'),
    (9004,'dashne.aziz@unmu.app','Dashne Aziz','EXPERT','PREMIUM',151,'en','Sukuk and fixed income. Islamic finance background.'),
    (9005,'aram.tahir@unmu.app','Aram Tahir','USER','PREMIUM',205,'en','Erbil. Building a long-term halal portfolio.'),
    (9006,'darya.hassan@unmu.app','Darya Hassan','USER','PREMIUM',198,'ar','Doctor. Investing what I can each month.'),
    (9007,'sipan.qadir@unmu.app','Sipan Qadir','USER','FREE',177,'en','Software engineer. US tech mostly.'),
    (9008,'rojin.ahmed@unmu.app','Rojin Ahmed','USER','PREMIUM',164,'en','Following the GCC banks closely.'),
    (9009,'bahra.nuri@unmu.app','Bahra Nuri','USER','FREE',142,'ar','Learning about zakat on shares.'),
    (9010,'soran.mahmud@unmu.app','Soran Mahmud','USER','PREMIUM',128,'en','Duhok. Dividends and patience.'),
    (9011,'zhiar.faraj@unmu.app','Zhiar Faraj','USER','FREE',111,'en','Student. Small positions, long horizon.'),
    (9012,'avan.sabir@unmu.app','Avan Sabir','USER','PREMIUM',94,'en','Pharmacist. Slow and steady.'),
    (9013,'peshraw.omar@unmu.app','Peshraw Omar','USER','FREE',77,'ar','Sulaymaniyah. Watching ISX and Tadawul.'),
    (9014,'kani.jalal@unmu.app','Kani Jalal','USER','PREMIUM',58,'en','Interested in sukuk and REITs.'),
    (9015,'hawre.baban@unmu.app','Hawre Baban','USER','FREE',34,'en','Just started. Reading everything here.'),
    (9016,'trifa.nadir@unmu.app','Trifa Nadir','USER','FREE',12,'ar','New member.')
  ) AS v(id,email,name,role,tier,age_days,locale,bio)
ON CONFLICT (id) DO UPDATE
  SET email = EXCLUDED.email, name = EXCLUDED.name, role = EXCLUDED.role,
      password_hash = EXCLUDED.password_hash,
      subscription_tier = EXCLUDED.subscription_tier,
      subscription_end_date = EXCLUDED.subscription_end_date,
      email_verified_at = EXCLUDED.email_verified_at,
      bio = EXCLUDED.bio, locale = EXCLUDED.locale,
      created_at = EXCLUDED.created_at, deleted_at = NULL, updated_at = NOW();

-- Keep the sequence clear of the hardcoded block so real signups never
-- collide with 9001-9016.
SELECT setval(pg_get_serial_sequence('users','id'),
              GREATEST((SELECT MAX(id) FROM users), 10000));

-- ── 3. Expert profiles ───────────────────────────────────────────────
-- users.expert_id must point at a row here or posts/subscriptions FKs fail.
INSERT INTO experts (id, name, expertise, bio, tier, subscriber_count,
                     monthly_price_cents, yearly_price_cents, price_currency, created_at)
SELECT v.id, v.name, v.expertise, v.bio, 'expert', 0, v.m, v.y, 'usd',
       NOW() - (v.age_days || ' days')::interval
  FROM (VALUES
    ('e_dm_lana','Lana Othman','Tadawul banks & petrochemicals',
     'Sell-side background, now independent. Weekly Tadawul note covering the banks, SABIC and the petrochem complex, always with the Shariah ratios attached.', 1500, 14400, 232),
    ('e_dm_karwan','Karwan Hama','Dividend income & purification',
     'I run a dividend-first halal portfolio and publish every purification calculation I do, so subscribers can copy the method rather than trust the number.', 1000, 9600, 219),
    ('e_dm_nawzad','Nawzad Ali','US megacap technicals',
     'Daily levels on the US names that pass screening, plus a Sunday outlook. Charts in English and Arabic.', 2000, 19200, 186),
    ('e_dm_dashne','Dashne Aziz','Sukuk & Islamic fixed income',
     'Islamic finance background. Sukuk issuance, yields, and how fixed income fits a portfolio that has to stay compliant.', 1800, 17300, 151)
  ) AS v(id,name,expertise,bio,m,y,age_days)
ON CONFLICT (id) DO UPDATE
  SET name = EXCLUDED.name, expertise = EXCLUDED.expertise, bio = EXCLUDED.bio,
      monthly_price_cents = EXCLUDED.monthly_price_cents,
      yearly_price_cents = EXCLUDED.yearly_price_cents,
      created_at = EXCLUDED.created_at, updated_at = NOW();

UPDATE users SET expert_id = 'e_dm_lana'    WHERE id = 9001;
UPDATE users SET expert_id = 'e_dm_karwan'  WHERE id = 9002;
UPDATE users SET expert_id = 'e_dm_nawzad'  WHERE id = 9003;
UPDATE users SET expert_id = 'e_dm_dashne'  WHERE id = 9004;

-- ── 4. Communities ───────────────────────────────────────────────────
-- Two free/public, three paid — so the dashboard's Community Subs page
-- and the app's join-paywall both have something real to render.
INSERT INTO communities (id, name, region_code, tagline, description, rules, category,
                         is_public, owner_id, member_count, active_now,
                         join_price_monthly_cents, join_price_yearly_cents, price_currency, created_at)
SELECT v.id, v.name, v.region, v.tagline, v.description,
       'Be respectful. No promotion of non-compliant instruments. No financial advice presented as certainty.',
       v.category, v.is_public, v.owner, 0, v.active, v.m, v.y, 'usd',
       NOW() - (v.age_days || ' days')::interval
  FROM (VALUES
    ('c_dm_krd','Kurdistan Investors','IQ','Erbil · Sulaymaniyah · Duhok',
     'Local investors comparing brokers, transfers and access to regional markets from Kurdistan.','regional', true, 9002, 41, 0, 0, 240),
    ('c_dm_isx','Iraq Stock Exchange','IQ','ISX listings, banks and telecom',
     'Everything ISX: listings, liquidity, and which names actually clear Shariah screening.','regional', true, 9005, 27, 0, 0, 205),
    ('c_dm_gcc','Gulf Markets','GCC','Tadawul · DFM · ADX · QSE',
     'Deep dives on Gulf listings with the compliance ratios attached to every thesis.','regional', false, 9001, 19, 2500, 24000, 232),
    ('c_dm_ustech','US Halal Tech','US','Screened US growth names',
     'The US technology names that pass screening, and the ones that keep failing on debt.','sector', false, 9003, 33, 3000, 28800, 186),
    ('c_dm_global','Global Halal','GL','Cross-border ideas, all regions',
     'One room for everything that does not fit a single market.','general', true, 9004, 22, 0, 0, 151)
  ) AS v(id,name,region,tagline,description,category,is_public,owner,active,m,y,age_days)
ON CONFLICT (id) DO UPDATE
  SET name = EXCLUDED.name, region_code = EXCLUDED.region_code, tagline = EXCLUDED.tagline,
      description = EXCLUDED.description, category = EXCLUDED.category,
      is_public = EXCLUDED.is_public, owner_id = EXCLUDED.owner_id,
      active_now = EXCLUDED.active_now,
      join_price_monthly_cents = EXCLUDED.join_price_monthly_cents,
      join_price_yearly_cents = EXCLUDED.join_price_yearly_cents,
      created_at = EXCLUDED.created_at, updated_at = NOW();

INSERT INTO community_owners (community_id, user_id, granted_by)
SELECT c.id, c.owner_id, 21 FROM communities c WHERE c.id LIKE 'c_dm_%'
ON CONFLICT DO NOTHING;

-- Memberships: every cast member joins the global room plus a couple more.
INSERT INTO community_members (user_id, community_id, joined_at)
SELECT u.id, c.id, GREATEST(u.created_at, c.created_at) + INTERVAL '2 days'
  FROM users u
  CROSS JOIN communities c
 WHERE u.id BETWEEN 9001 AND 9016
   AND c.id LIKE 'c_dm_%'
   AND (c.id = 'c_dm_global' OR (u.id + length(c.id)) % 2 = 0)
ON CONFLICT DO NOTHING;

INSERT INTO community_members (user_id, community_id, joined_at)
SELECT v.uid, v.cid, NOW() - INTERVAL '30 days'
  FROM (VALUES (21,'c_dm_global'),(22,'c_dm_krd'),(22,'c_dm_global'),
               (23,'c_dm_gcc'),(23,'c_dm_ustech'),(23,'c_dm_global'),
               (24,'c_dm_gcc'),(24,'c_dm_global')) AS v(uid,cid)
ON CONFLICT DO NOTHING;

COMMIT;
