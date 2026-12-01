-- =============================================================================
-- demo_seed_content.sql — part 2 of the showcase seed. Run AFTER demo_seed.sql.
--
-- Fills the content, monetization and moderation surfaces: expert posts and
-- community posts, comments/likes/saves, community chat and polls, expert and
-- community subscriptions, expert applications, payout requests, promo codes,
-- ads, reports, and each account's watchlist + portfolio.
--
-- Same removal story as part 1: every row here hangs off users 9001-9016,
-- experts 'e_dm_%' or communities 'c_dm_%' by an ON DELETE CASCADE FK, except
-- promo codes ('DEMO%') and ads ('[demo] %'), which the teardown deletes by name.
-- =============================================================================

BEGIN;

-- ── 5. Posts ─────────────────────────────────────────────────────────
-- Expert posts are subscribers_only (they drive the paywall in the app);
-- community posts are public. Spread over ~5 months so the dashboard's
-- "articles published this week" and the app's feed both look lived-in.
INSERT INTO posts (target_type, expert_id, community_id, author_id, author_name,
                   title, body, tickers, stance, post_type, visibility,
                   likes, upvotes, comments_count, status, created_at, updated_at)
SELECT v.target, v.expert, v.community, v.author, u.name,
       v.title, v.body, v.tickers::jsonb, v.stance, v.ptype, v.vis,
       v.likes, v.likes, 0, 'published',
       NOW() - (v.age_days || ' days')::interval,
       NOW() - (v.age_days || ' days')::interval
  FROM (VALUES
    ('expert','e_dm_lana',NULL,9001,'Al Rajhi: still the cleanest bank on Tadawul',
     'Ran the full screen on 1180 again after the Q results. Interest-bearing debt sits at 18.4% of market cap, well inside the 33% line, and non-compliant income is 1.1% of revenue. Nothing here changes the HALAL grade. The margin story is the interesting part: funding costs came down faster than asset yields, which is why the net margin expanded despite flat lending growth. I am holding.',
     '["1180"]','HOLD','article','subscribers_only',34,141),
    ('expert','e_dm_lana',NULL,9001,'SABIC and the petrochem cycle',
     'Petrochemical margins have been compressing for six straight quarters and SABIC is not immune. The screening ratios are fine, this is purely a cycle call. I would rather wait for the inventory correction to finish than average down into it.',
     '["2010"]','SELL','article','subscribers_only',21,117),
    ('expert','e_dm_lana',NULL,9001,'Aramco at these levels',
     'The dividend is the whole thesis and the dividend is covered. Debt-to-market-cap is negligible, non-halal income rounds to nothing. For anyone building a long-term income sleeve this is still the anchor position in the GCC.',
     '["2222"]','BUY','article','subscribers_only',52,86),
    ('expert','e_dm_karwan',NULL,9002,'How I calculate purification, step by step',
     'Every quarter I take the non-compliant revenue percentage the company reports, multiply it by the dividend I actually received, and give that amount away without claiming it as charity. Worked example inside using my own Aramco and STC positions. If you copy nothing else from me, copy this.',
     '["2222","7010"]',NULL,'article','subscribers_only',77,64),
    ('expert','e_dm_karwan',NULL,9002,'STC: the dividend is safe, the growth is not',
     'Payout ratio is comfortable and the balance sheet is clean. But subscriber growth has flattened and the fibre capex cycle is not finished. I am holding for income, not for appreciation.',
     '["7010"]','HOLD','article','subscribers_only',29,41),
    ('expert','e_dm_karwan',NULL,9002,'Quarterly purification totals',
     'Short reel walking through this quarter''s purification numbers across the whole model portfolio.',
     '["2222","7010","1180"]',NULL,'reel','subscribers_only',63,19),
    ('expert','e_dm_nawzad',NULL,9003,'NVDA: the level that matters this week',
     'Held the prior breakout retest on volume. As long as it closes above that shelf the trend structure is intact. Screening-wise NVDA still passes comfortably on debt, so this is a chart call, not a compliance one.',
     '["NVDA"]','BUY','article','subscribers_only',94,52),
    ('expert','e_dm_nawzad',NULL,9003,'Why I stopped trading TSLA',
     'Not a compliance problem, a behaviour problem. The intraday range stopped respecting any level I could define, and a setup I cannot define is a setup I cannot risk-manage. Moved that capital to MSFT.',
     '["TSLA","MSFT"]','SELL','article','subscribers_only',48,37),
    ('expert','e_dm_nawzad',NULL,9003,'Sunday outlook: US megacaps',
     'Weekly video walking the levels on AAPL, MSFT, NVDA and GOOGL for the week ahead.',
     '["AAPL","MSFT","NVDA","GOOGL"]',NULL,'video','subscribers_only',71,23),
    ('expert','e_dm_dashne',NULL,9004,'Sukuk basics: what you are actually buying',
     'A sukuk is not a bond with a different name. You are buying an ownership share in an asset and receiving a share of what that asset earns. That distinction is the entire reason it clears, and it is also why the risk profile is not identical to conventional fixed income.',
     '[]',NULL,'article','subscribers_only',88,99),
    ('expert','e_dm_dashne',NULL,9004,'Where sukuk fits in a compliant portfolio',
     'Equities alone leave you fully exposed to one asset class. Sukuk is the only broadly available compliant way to dampen that, but yields right now are thin relative to the risk. I would size it small.',
     '[]',NULL,'article','subscribers_only',41,55),
    ('expert','e_seed_qa',NULL,24,'What changed in the screening thresholds',
     'The debt ratio threshold was reviewed this quarter. Nothing moved, but here is the reasoning behind each of the three tests and why the 33% line is where it is.',
     '[]',NULL,'article','subscribers_only',33,28),
    ('community',NULL,'c_dm_krd',9005,'Which broker are you using from Erbil?',
     'I have been going through a regional broker and the transfer fees are eating into every position I open. Curious what everyone else here actually uses and what it costs you end to end.',
     '[]',NULL,'article','public',18,160),
    ('community',NULL,'c_dm_krd',9010,'Transfer fees comparison, what I found',
     'Followed up on the broker thread. Called four of them and wrote down the real numbers including the FX spread, which is where most of the cost actually hides.',
     '[]',NULL,'article','public',26,131),
    ('community',NULL,'c_dm_isx',9013,'ISX liquidity is the real problem',
     'The screening side is fine for a handful of the banks. The issue is that I cannot get out of a position without moving the price against myself. Anyone solved this?',
     '[]',NULL,'article','public',14,88),
    ('community',NULL,'c_dm_gcc',9008,'Tadawul banks after the results season',
     'Three of the big banks reported within a week of each other. Putting the compliance ratios side by side in one table so we can compare like for like.',
     '["1180","1120","1010"]',NULL,'article','public',31,74),
    ('community',NULL,'c_dm_ustech',9007,'Which US names keep failing on debt?',
     'Keeping a running list of the US tech names that fail the debt screen so nobody has to re-check the same ticker twice. Adding to it as I go.',
     '["AAPL","MSFT","NVDA","META","AMZN"]',NULL,'article','public',39,61),
    ('community',NULL,'c_dm_global',9012,'Zakat on shares: how are you handling it?',
     'The calculator here gives me a number but I want to understand the method. Are you paying on market value of the whole holding or only on the liquid portion?',
     '[]',NULL,'article','public',44,45),
    ('community',NULL,'c_dm_global',9014,'REITs, has anyone found a compliant one?',
     'Most of what I find fails on either the tenant mix or the financing. Has anyone actually got one through a full screen?',
     '[]',NULL,'article','public',22,26),
    ('community',NULL,'c_dm_krd',9015,'New here, where do I start?',
     'Just joined after a friend recommended it. I have never bought a share before. What is the first thing I should read?',
     '[]',NULL,'article','public',17,9)
  ) AS v(target,expert,community,author,title,body,tickers,stance,ptype,vis,likes,age_days)
  JOIN users u ON u.id = v.author
 WHERE NOT EXISTS (SELECT 1 FROM posts p WHERE p.title = v.title AND p.author_id = v.author);

-- ── 6. Comments ──────────────────────────────────────────────────────
-- Threaded onto the posts most likely to be opened in a demo.
INSERT INTO post_comments (post_id, author_id, author_name, body, created_at)
SELECT p.id, u.id, u.name, v.body, p.created_at + (v.mins || ' minutes')::interval
  FROM (VALUES
    ('Which broker are you using from Erbil?', 9010,'I switched last year and the difference was about 1.4% per round trip. Happy to share the numbers.',  95),
    ('Which broker are you using from Erbil?', 9013,'Same problem here in Sulaymaniyah. The headline commission is never the real cost.',                 240),
    ('Which broker are you using from Erbil?', 9011,'Following this, I am about to open my first account.',                                              610),
    ('Zakat on shares: how are you handling it?', 9004,'Market value of the holding on your zakat date, for shares you hold as investment. The liquid-portion method applies to a different case.', 140),
    ('Zakat on shares: how are you handling it?', 9006,'This is the clearest explanation I have read of it, thank you.',                                  480),
    ('How I calculate purification, step by step', 9005,'Copied the method onto my own positions and it took ten minutes. Should be built into the app.', 200),
    ('How I calculate purification, step by step', 9008,'The worked example is what made it click for me.',                                               900),
    ('NVDA: the level that matters this week', 9007,'Held the level exactly as described. Good call.',                                                    1300),
    ('Which US names keep failing on debt?', 9012,'Worth pinning this one.',                                                                              330),
    ('Sukuk basics: what you are actually buying', 9014,'I had been treating them as bonds. This changed how I am sizing the position.',                  260),
    ('ISX liquidity is the real problem', 9005,'It is the reason I keep most of my capital in Gulf listings instead.',                                    420),
    ('New here, where do I start?', 9002,'Start with the screening explainer, then the zakat calculator. Welcome.',                                        60)
  ) AS v(post_title, author, body, mins)
  JOIN posts p ON p.title = v.post_title
  JOIN users u ON u.id = v.author
 WHERE NOT EXISTS (SELECT 1 FROM post_comments c WHERE c.post_id = p.id AND c.author_id = u.id);

-- ── 7. Likes and saves ───────────────────────────────────────────────
-- Deterministic spread so counts look organic but the seed stays repeatable.
INSERT INTO post_likes (post_id, user_id, created_at)
SELECT p.id, u.id, p.created_at + INTERVAL '3 hours'
  FROM posts p CROSS JOIN users u
 WHERE (p.expert_id LIKE 'e_dm_%' OR p.community_id LIKE 'c_dm_%')
   AND u.id BETWEEN 9005 AND 9016
   AND (p.id + u.id) % 3 <> 0
ON CONFLICT DO NOTHING;

INSERT INTO post_saves (post_id, user_id, created_at)
SELECT p.id, u.id, p.created_at + INTERVAL '5 hours'
  FROM posts p CROSS JOIN users u
 WHERE (p.expert_id LIKE 'e_dm_%' OR p.community_id LIKE 'c_dm_%')
   AND u.id IN (23, 9005, 9008, 9012, 9014)
   AND (p.id + u.id) % 4 = 0
ON CONFLICT DO NOTHING;

-- Reconcile the denormalised counters the app reads.
UPDATE posts p SET likes = s.n, upvotes = s.n
  FROM (SELECT post_id, COUNT(*) n FROM post_likes GROUP BY post_id) s
 WHERE s.post_id = p.id;
UPDATE posts p SET comments_count = s.n
  FROM (SELECT post_id, COUNT(*) n FROM post_comments GROUP BY post_id) s
 WHERE s.post_id = p.id;

COMMIT;

-- ── 18. Recent activity (last 6 days) ────────────────────────────────
-- The dashboard's "Articles published" / "Short videos" tiles only count
-- the trailing 7 days (admin_metrics.go), so without fresh posts they read
-- zero however much history exists. These keep those tiles and their
-- sparklines alive during a demo.
INSERT INTO posts (target_type, expert_id, community_id, author_id, author_name,
                   title, body, tickers, stance, post_type, visibility,
                   likes, upvotes, comments_count, status, created_at, updated_at)
SELECT v.target, v.expert, v.community, v.author, u.name,
       v.title, v.body, v.tickers::jsonb, v.stance, v.ptype, v.vis,
       0, 0, 0, 'published',
       NOW() - (v.hours || ' hours')::interval,
       NOW() - (v.hours || ' hours')::interval
  FROM (VALUES
    ('expert','e_dm_lana',NULL,9001,'Tadawul weekly: the banks after results',
     'All four majors are through. Debt ratios barely moved, non-compliant income is flat, so every grade holds. The spread between them is now about funding cost, not compliance.',
     '["1180","1120","1010"]','HOLD','article','subscribers_only',6),
    ('expert','e_dm_nawzad',NULL,9003,'Levels for the week ahead',
     'Sunday note. AAPL and MSFT both sitting on the weekly shelf, NVDA extended. Sizes small until one of them resolves.',
     '["AAPL","MSFT","NVDA"]',NULL,'video','subscribers_only',30),
    ('expert','e_dm_karwan',NULL,9002,'This month''s purification figure',
     'Worked through the dividends received this month and the non-compliant share of each. Full table inside, method unchanged from the explainer.',
     '["2222","7010"]',NULL,'article','subscribers_only',54),
    ('expert','e_dm_dashne',NULL,9004,'Two new sukuk issues worth reading',
     'Both came to market this week. One is structured cleanly, the other has a feature I would want explained before buying.',
     '[]',NULL,'article','subscribers_only',78),
    ('expert','e_dm_lana',NULL,9001,'Quick note on petrochem',
     'Short reel on where the petrochemical cycle sits and why I am still not adding.',
     '["2010"]',NULL,'reel','subscribers_only',102),
    ('community',NULL,'c_dm_gcc',9008,'Bank ratios side by side, finally done',
     'Promised table is attached. Columns are debt to market cap, non-compliant revenue, and the resulting grade.',
     '["1180","1120","1010"]',NULL,'article','public',26),
    ('community',NULL,'c_dm_krd',9010,'Settlement is back to two days',
     'For anyone who hit the three-day delay last month, mine settled on T+2 again this week.',
     '[]',NULL,'article','public',50),
    ('community',NULL,'c_dm_ustech',9007,'Adding two more names to the fail list',
     'Both failed on the debt test this quarter after refinancing. Updated the running list.',
     '["INTC","ORCL"]',NULL,'article','public',126),
    ('community',NULL,'c_dm_global',9016,'First position opened',
     'Bought my first share this week after reading through the screening guide. Small, but a start.',
     '[]',NULL,'article','public',14)
  ) AS v(target,expert,community,author,title,body,tickers,stance,ptype,vis,hours)
  JOIN users u ON u.id = v.author
 WHERE NOT EXISTS (SELECT 1 FROM posts p WHERE p.title = v.title AND p.author_id = v.author);

-- Give the fresh posts some engagement too.
INSERT INTO post_likes (post_id, user_id, created_at)
SELECT p.id, u.id, p.created_at + INTERVAL '40 minutes'
  FROM posts p CROSS JOIN users u
 WHERE p.created_at > NOW() - INTERVAL '6 days'
   AND (p.expert_id LIKE 'e_dm_%' OR p.community_id LIKE 'c_dm_%')
   AND u.id BETWEEN 9005 AND 9016
   AND (p.id + u.id) % 2 = 0
ON CONFLICT DO NOTHING;

UPDATE posts p SET likes = s.n, upvotes = s.n
  FROM (SELECT post_id, COUNT(*) n FROM post_likes GROUP BY post_id) s
 WHERE s.post_id = p.id;
