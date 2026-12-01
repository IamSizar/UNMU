-- =============================================================================
-- demo_seed_monetization.sql — part 3 of the showcase seed.
-- Run AFTER demo_seed.sql and demo_seed_content.sql.
--
-- Community chat + polls, expert/community subscriptions (including PENDING
-- ones so the dashboard has real work queued), expert applications, payout
-- requests, promo codes, ads, reports, watchlists and portfolios.
-- =============================================================================

BEGIN;

-- ── 8. Community chat ────────────────────────────────────────────────
INSERT INTO community_messages (community_id, author_id, body, created_at)
SELECT v.cid, v.author, v.body, NOW() - (v.mins || ' minutes')::interval
  FROM (VALUES
    ('c_dm_krd',   9002,'Morning all. Results season starts next week, expect the screening grades to move on a few names.', 4310),
    ('c_dm_krd',   9005,'Anyone else seeing settlement take three days instead of two this month?',                          3980),
    ('c_dm_krd',   9010,'Yes, mine too. I assumed it was the holiday.',                                                      3840),
    ('c_dm_krd',   9015,'Just joined, this room is exactly what I was looking for.',                                          760),
    ('c_dm_isx',   9013,'ISX volume was thin again today.',                                                                  2920),
    ('c_dm_isx',   9005,'It always is around the holidays. It picks back up.',                                               2800),
    ('c_dm_gcc',   9001,'Tadawul bank results are out, I am putting the ratios into one table tonight.',                      2210),
    ('c_dm_gcc',   9008,'That would be very useful, thank you.',                                                             2150),
    ('c_dm_gcc',   9006,'Does anyone have the non-compliant revenue figure for 1120 yet?',                                    1880),
    ('c_dm_gcc',   9001,'It is in the annual report, page 94. I will post the screenshot.',                                   1840),
    ('c_dm_ustech',9003,'NVDA held the level from the Sunday note.',                                                         1450),
    ('c_dm_ustech',9007,'It did. I took a partial off into it.',                                                             1390),
    ('c_dm_ustech',9012,'Still waiting for a pullback before I add.',                                                        1200),
    ('c_dm_global',9004,'Reminder that sukuk yields are not directly comparable to bond yields.',                             880),
    ('c_dm_global',9014,'That distinction is the thing most people miss.',                                                    820),
    ('c_dm_global',9016,'New here. Reading through the older threads.',                                                        90)
  ) AS v(cid,author,body,mins)
 WHERE NOT EXISTS (
   SELECT 1 FROM community_messages m
    WHERE m.community_id = v.cid AND m.author_id = v.author AND m.body = v.body);

-- ── 9. A poll ────────────────────────────────────────────────────────
-- A poll is a message plus a poll row plus options, in that order.
WITH msg AS (
  INSERT INTO community_messages (community_id, author_id, body, created_at)
  SELECT 'c_dm_global', 9004, 'Poll: what should we cover next?', NOW() - INTERVAL '5 days'
   WHERE NOT EXISTS (SELECT 1 FROM community_messages WHERE body = 'Poll: what should we cover next?')
  RETURNING id
), poll AS (
  INSERT INTO community_polls (message_id, community_id, author_id, question, expires_at, created_at)
  SELECT msg.id, 'c_dm_global', 9004, 'What should we cover next?',
         NOW() + INTERVAL '9 days', NOW() - INTERVAL '5 days'
    FROM msg
  RETURNING id
)
INSERT INTO community_poll_options (poll_id, label, sort_order)
SELECT poll.id, v.label, v.ord
  FROM poll, (VALUES ('Sukuk deep dive',0),('Zakat on shares',1),('ISX listings',2),('US tech screening',3)) AS v(label,ord);

-- Votes, spread so no option is empty.
INSERT INTO community_poll_votes (poll_id, option_id, user_id, voted_at)
SELECT o.poll_id, o.id, u.id, NOW() - INTERVAL '4 days'
  FROM community_poll_options o
  JOIN community_polls p ON p.id = o.poll_id AND p.community_id = 'c_dm_global'
  JOIN users u ON u.id BETWEEN 9005 AND 9016
 WHERE (u.id % 4) = o.sort_order
ON CONFLICT DO NOTHING;

-- ── 10. Expert subscriptions ─────────────────────────────────────────
-- Mostly active, with three pending so the dashboard's approval queue is
-- not empty during a demo, and one rejected for the unhappy path.
INSERT INTO expert_subscriptions (user_id, expert_id, plan, status, price_cents, currency,
                                  payment_method, payment_ref, user_note, accepted_by,
                                  created_at, accepted_at, rejected_at, rejection_reason, expires_at)
SELECT v.uid, v.eid, v.plan, v.status, v.cents, 'USD', v.method,
       CASE WHEN v.status <> 'pending' THEN 'FIB-' || lpad((v.uid % 100000)::text, 6, '0') END,
       v.note,
       CASE WHEN v.status = 'active' THEN 21 END,
       NOW() - (v.age_days || ' days')::interval,
       CASE WHEN v.status = 'active'   THEN NOW() - ((v.age_days - 1) || ' days')::interval END,
       CASE WHEN v.status = 'rejected' THEN NOW() - ((v.age_days - 1) || ' days')::interval END,
       CASE WHEN v.status = 'rejected' THEN 'Payment reference could not be matched to a received transfer.' END,
       CASE WHEN v.status = 'active' AND v.plan = 'yearly'  THEN NOW() + INTERVAL '1 year'
            WHEN v.status = 'active' AND v.plan = 'monthly' THEN NOW() + INTERVAL '1 month' END
  FROM (VALUES
    (9005,'e_dm_lana',   'yearly', 'active',  14400,'fib', NULL, 196),
    (9006,'e_dm_lana',   'monthly','active',   1500,'fib', NULL, 151),
    (9008,'e_dm_lana',   'monthly','active',   1500,'cash',NULL, 118),
    (23,  'e_dm_lana',   'yearly', 'active',  14400,'fib', NULL,  74),
    (9005,'e_dm_karwan', 'yearly', 'active',   9600,'fib', NULL, 182),
    (9010,'e_dm_karwan', 'monthly','active',   1000,'cash',NULL, 106),
    (9012,'e_dm_karwan', 'monthly','active',   1000,'fib', NULL,  64),
    (9014,'e_dm_karwan', 'yearly', 'active',   9600,'fib', NULL,  47),
    (9007,'e_dm_nawzad', 'monthly','active',   2000,'fib', NULL, 141),
    (9012,'e_dm_nawzad', 'yearly', 'active',  19200,'fib', NULL,  88),
    (23,  'e_dm_nawzad', 'monthly','active',   2000,'fib', NULL,  39),
    (9006,'e_dm_dashne', 'monthly','active',   1800,'cash',NULL, 112),
    (9014,'e_dm_dashne', 'yearly', 'active',  17300,'fib', NULL,  55),
    (9009,'e_dm_lana',   'monthly','pending',  1500,'fib', 'Transferred this morning, reference attached.', 2),
    (9011,'e_dm_nawzad', 'monthly','pending',  2000,'cash','Paying cash at the office tomorrow.',            1),
    (9013,'e_dm_karwan', 'yearly', 'pending',  9600,'fib', 'Sent the yearly amount, please confirm.',        1),
    (9015,'e_dm_dashne', 'monthly','rejected', 1800,'fib', NULL,  21)
  ) AS v(uid,eid,plan,status,cents,method,note,age_days)
 WHERE NOT EXISTS (
   SELECT 1 FROM expert_subscriptions s
    WHERE s.user_id = v.uid AND s.expert_id = v.eid AND s.plan = v.plan);

-- The legacy follow table the feed reads; mirror every active subscription.
INSERT INTO subscriptions (user_id, expert_id, created_at)
SELECT user_id, expert_id, created_at FROM expert_subscriptions
 WHERE status = 'active' AND expert_id LIKE 'e_dm_%'
ON CONFLICT DO NOTHING;

-- ── 11. Community subscriptions (paid rooms) ─────────────────────────
INSERT INTO community_subscriptions (user_id, community_id, plan, status, price_cents, currency,
                                     payment_method, payment_ref, user_note, accepted_by,
                                     created_at, accepted_at, expires_at)
SELECT v.uid, v.cid, v.plan, v.status, v.cents, 'usd', v.method,
       CASE WHEN v.status = 'active' THEN 'FIB-C' || lpad((v.uid % 100000)::text, 5, '0') END,
       v.note,
       CASE WHEN v.status = 'active' THEN 21 END,
       NOW() - (v.age_days || ' days')::interval,
       CASE WHEN v.status = 'active' THEN NOW() - ((v.age_days - 1) || ' days')::interval END,
       CASE WHEN v.status = 'active' AND v.plan = 'yearly'  THEN NOW() + INTERVAL '1 year'
            WHEN v.status = 'active' AND v.plan = 'monthly' THEN NOW() + INTERVAL '1 month' END
  FROM (VALUES
    (9005,'c_dm_gcc',   'yearly', 'active', 24000,'fib', NULL, 164),
    (9008,'c_dm_gcc',   'monthly','active',  2500,'fib', NULL,  97),
    (23,  'c_dm_gcc',   'monthly','active',  2500,'fib', NULL,  62),
    (9007,'c_dm_ustech','yearly', 'active', 28800,'fib', NULL, 133),
    (9012,'c_dm_ustech','monthly','active',  3000,'cash',NULL,  81),
    (23,  'c_dm_ustech','monthly','active',  3000,'fib', NULL,  44),
    (9016,'c_dm_gcc',   'monthly','pending', 2500,'fib', 'First time joining a paid room.', 1),
    (9011,'c_dm_ustech','monthly','pending', 3000,'cash','Can I pay at the office?',        2)
  ) AS v(uid,cid,plan,status,cents,method,note,age_days)
 WHERE NOT EXISTS (
   SELECT 1 FROM community_subscriptions s
    WHERE s.user_id = v.uid AND s.community_id = v.cid AND s.plan = v.plan);

-- ── 12. Expert applications ──────────────────────────────────────────
INSERT INTO expert_applications (user_id, full_name, expertise, bio, credentials, country,
                                 sample_links, status, submitted_at, reviewed_at, reviewed_by, rejection_reason)
SELECT v.uid, u.name, v.expertise, v.bio, v.creds::jsonb, v.country, v.links::jsonb, v.status,
       NOW() - (v.age_days || ' days')::interval,
       CASE WHEN v.status <> 'pending' THEN NOW() - ((v.age_days - 2) || ' days')::interval END,
       CASE WHEN v.status <> 'pending' THEN 21 END,
       CASE WHEN v.status = 'rejected' THEN 'Samples did not show independent analysis. Reapply with original written work.' END
  FROM (VALUES
    (9005,'ISX & regional equities','Seven years investing from Erbil. I want to publish the broker and fee research I already do for myself.',
     '["CFA Level II candidate"]','IQ','["https://example.com/aram-notes"]','pending',3),
    (9008,'GCC banking sector','I have been posting bank comparisons in the community for months and would like to make it a proper channel.',
     '["BSc Finance"]','IQ','["https://example.com/rojin-banks"]','pending',6),
    (9012,'Pharma & healthcare equities','Pharmacist. I screen healthcare listings and want to share the process.',
     '["PharmD"]','IQ','["https://example.com/avan"]','rejected',48)
  ) AS v(uid,expertise,bio,creds,country,links,status,age_days)
  JOIN users u ON u.id = v.uid
 WHERE NOT EXISTS (SELECT 1 FROM expert_applications a WHERE a.user_id = v.uid);

-- ── 13. Payout requests ──────────────────────────────────────────────
INSERT INTO payout_requests (user_id, expert_id, amount_cents, currency, method,
                             payment_details, status, admin_note, requested_at, processed_at, processed_by)
SELECT v.uid, v.eid, v.cents, 'usd', v.method, v.details::jsonb, v.status, v.note,
       NOW() - (v.age_days || ' days')::interval,
       CASE WHEN v.status <> 'pending' THEN NOW() - ((v.age_days - 3) || ' days')::interval END,
       CASE WHEN v.status <> 'pending' THEN 21 END
  FROM (VALUES
    (9001,'e_dm_lana',  18400,'fib', '{"account":"FIB ****4192","holder":"Lana Othman"}','paid',   'Transferred, reference on file.', 63),
    (9002,'e_dm_karwan',12100,'fib', '{"account":"FIB ****7730","holder":"Karwan Hama"}','paid',   'Transferred.',                    41),
    (9003,'e_dm_nawzad',23600,'fib', '{"account":"FIB ****2065","holder":"Nawzad Ali"}', 'pending', NULL,                              4),
    (9004,'e_dm_dashne', 9800,'cash','{"pickup":"Erbil office","holder":"Dashne Aziz"}', 'pending', NULL,                              2)
  ) AS v(uid,eid,cents,method,details,status,note,age_days)
 WHERE NOT EXISTS (SELECT 1 FROM payout_requests r WHERE r.user_id = v.uid AND r.amount_cents = v.cents);

-- ── 14. Promo codes and ads ──────────────────────────────────────────
INSERT INTO promo_codes (code, discount_type, discount_value, max_uses, used_count,
                         is_active, valid_from, valid_until, scope)
SELECT v.code, v.dtype, v.dval, v.maxu, v.used, v.active,
       CURRENT_DATE - 60, CURRENT_DATE + v.days, 'all'
  FROM (VALUES
    ('DEMOWELCOME','percent',  25, 500, 138, true,  120),
    ('DEMORAMADAN','percent',  40, 250,  96, true,   45),
    ('DEMOLAUNCH', 'fixed',     5, 100, 100, false,  -7)
  ) AS v(code,dtype,dval,maxu,used,active,days)
 WHERE NOT EXISTS (SELECT 1 FROM promo_codes p WHERE p.code = v.code);

INSERT INTO ads (company_name, title, description, target_url, region_code, is_active, start_date, end_date)
SELECT v.company, v.title, v.descr, v.url, v.region, v.active, CURRENT_DATE - 30, CURRENT_DATE + v.days
  FROM (VALUES
    ('[demo] Baghdad Islamic Bank','Open a compliant investment account','No interest, no hidden fees. Open in minutes.','https://example.com/bib','IQ',  true, 60),
    ('[demo] Gulf Sukuk Fund','Diversify without leaving compliance','A sukuk fund screened quarterly by an independent board.','https://example.com/gsf','GCC', true, 90),
    ('[demo] Erbil Brokerage','Trade Tadawul from Kurdistan','Regional access with transparent FX.','https://example.com/eb','IQ', false, -5)
  ) AS v(company,title,descr,url,region,active,days)
 WHERE NOT EXISTS (SELECT 1 FROM ads a WHERE a.company_name = v.company);

-- ── 15. Reports (moderation queue) ───────────────────────────────────
INSERT INTO reports (reporter_id, target_type, target_id, reason, details, status,
                     resolved_by, resolved_at, resolution_note, created_at)
SELECT v.reporter, v.ttype, p.id::text, v.reason, v.details, v.status,
       CASE WHEN v.status <> 'open' THEN 21 END,
       CASE WHEN v.status <> 'open' THEN NOW() - INTERVAL '6 days' END,
       CASE WHEN v.status <> 'open' THEN 'Reviewed. Content is within the community rules.' END,
       NOW() - (v.age_days || ' days')::interval
  FROM (VALUES
    ('Why I stopped trading TSLA',       9011,'post','misleading','Reads like a recommendation without any risk warning.','open', 3),
    ('REITs, has anyone found a compliant one?', 9009,'post','spam','Looks like it is steering people to a specific product.','open', 5),
    ('ISX liquidity is the real problem',  9016,'post','other','Not sure this is accurate about settlement times.','resolved_no_action', 9)
  ) AS v(post_title,reporter,ttype,reason,details,status,age_days)
  JOIN posts p ON p.title = v.post_title
 WHERE NOT EXISTS (SELECT 1 FROM reports r WHERE r.reporter_id = v.reporter AND r.target_id = p.id::text);

-- ── 16. Watchlists and portfolios ────────────────────────────────────
-- user_portfolios doubles as both: shares = 0 is a watchlist entry,
-- shares > 0 is a real holding (see repositories/portfolio.go).
INSERT INTO user_portfolios (user_id, stock_id, shares, avg_buy_price, added_at)
SELECT v.uid, v.sid, v.shares, v.price, NOW() - (v.age_days || ' days')::interval
  FROM (VALUES
    -- Shad Kareem (premium demo account, id 23) — a real portfolio
    (23,11, 320, 28.40,150),(23,12, 180, 74.10,140),(23, 1,  45,178.20,120),
    (23, 2,  30,392.55,100),(23, 3,  22,118.90, 80),(23,13, 260, 41.75, 60),
    (23, 4,   0,  NULL, 55),(23,19,   0,  NULL, 40),(23,22,   0,  NULL, 30),
    -- Hemin Rashid (free demo account, id 22) — watchlist only, no holdings yet
    (22, 1,   0,  NULL, 45),(22, 3,   0,  NULL, 44),(22,11,   0,  NULL, 40),
    (22,12,   0,  NULL, 35),(22, 2,   0,  NULL, 20),
    -- Cast members
    (9005,11,1200, 26.90,190),(9005,12, 640, 69.30,180),(9005,13, 410, 39.20,160),
    (9006, 1,  60,165.40,150),(9006, 2,  25,371.10,140),(9006,11, 150, 29.10,120),
    (9007, 3,  40,102.30,170),(9007, 2,  55,355.80,160),(9007, 4,  35,141.60,140),
    (9008,12, 900, 71.80,150),(9008,16, 500, 16.40,130),(9008,15, 700, 12.90,110),
    (9010,11, 480, 27.60,120),(9010,13, 320, 40.10,100),(9010, 1,   0,  NULL, 90),
    (9012, 3,  18,121.40, 80),(9012, 7,  25,486.20, 70),(9012,20,   0,  NULL, 60),
    (9014,16, 300, 17.10, 50),(9014,14, 450,  1.92, 40),(9014, 5,   0,  NULL, 30)
  ) AS v(uid,sid,shares,price,age_days)
ON CONFLICT DO NOTHING;

-- ── 17. Reconcile denormalised counters ──────────────────────────────
UPDATE experts e SET subscriber_count = s.n, updated_at = NOW()
  FROM (SELECT expert_id, COUNT(*) n FROM expert_subscriptions WHERE status = 'active' GROUP BY expert_id) s
 WHERE s.expert_id = e.id;

UPDATE communities c SET member_count = s.n, updated_at = NOW()
  FROM (SELECT community_id, COUNT(*) n FROM community_members GROUP BY community_id) s
 WHERE s.community_id = c.id;

COMMIT;
