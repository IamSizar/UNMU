-- =============================================================================
-- official_content_seed.sql — UNMU's own official account, community and
-- educational posts (no invented people). Idempotent; remove with
-- official_content_teardown.sql. Ids: user 9100, expert 'e_unmu_official',
-- community 'c_unmu_official'.
-- The account cannot sign in (OAuth-only sentinel password).
-- =============================================================================
BEGIN;

INSERT INTO users (id, email, password_hash, name, role, subscription_tier, subscription_status,
                   email_verified_at, bio, locale, created_at, updated_at)
VALUES (9100, 'official@unmuapp.com', 'OAUTH-ONLY-NO-PASSWORD', 'UNMU Official', 'EXPERT', 'FREE', 'ACTIVE',
        NOW(), 'The UNMU team. Guides on Shariah screening, purification and zakat.', 'en', NOW(), NOW())
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, bio = EXCLUDED.bio, updated_at = NOW();

INSERT INTO experts (id, name, expertise, bio, tier, subscriber_count,
                     monthly_price_cents, yearly_price_cents, price_currency, created_at)
VALUES ('e_unmu_official', 'UNMU Official', 'Shariah screening guides',
        'Official guides from the UNMU team: how stocks are screened, what the grades mean, and how to purify and pay zakat. Free for everyone.',
        'expert', 0, 0, 0, 'usd', NOW())
ON CONFLICT (id) DO UPDATE SET expertise = EXCLUDED.expertise, bio = EXCLUDED.bio;
UPDATE users SET expert_id = 'e_unmu_official' WHERE id = 9100;

INSERT INTO communities (id, name, region_code, tagline, description, rules, category,
                         is_public, owner_id, member_count, active_now,
                         join_price_monthly_cents, join_price_yearly_cents, price_currency, created_at)
VALUES ('c_unmu_official', 'UNMU Halal Investing', 'GLOBAL', 'Official community · free to join',
        'Ask questions about halal investing, screening grades, purification and zakat. Run by the UNMU team.',
        'Be respectful. No promotion of non-compliant instruments. No financial advice presented as certainty.',
        'Education', TRUE, 9100, 0, 0, 0, 0, 'usd', NOW())
ON CONFLICT (id) DO UPDATE SET tagline = EXCLUDED.tagline, description = EXCLUDED.description;
INSERT INTO community_owners (community_id, user_id, granted_by)
VALUES ('c_unmu_official', 9100, 9100) ON CONFLICT DO NOTHING;
INSERT INTO community_members (user_id, community_id, joined_at)
VALUES (9100, 'c_unmu_official', NOW()) ON CONFLICT DO NOTHING;

-- Posts: replaced on each run so edits here take effect.
DELETE FROM posts WHERE author_id = 9100;
INSERT INTO posts (target_type, expert_id, community_id, author_id, author_name,
                   title, body, tickers, stance, post_type, visibility,
                   likes, upvotes, comments_count, status, created_at, updated_at)
SELECT v.target, v.expert, v.community, 9100, 'UNMU Official', v.title, v.body, '[]'::jsonb, NULL, 'article', 'public',
       0, 0, 0, 'published', NOW() - (v.age_h || ' hours')::interval, NOW() - (v.age_h || ' hours')::interval
  FROM (VALUES
    ('expert','e_unmu_official',NULL,'How UNMU screens a stock',
     'Every stock goes through three checks. 1) Business activity: the core business must be permissible, so alcohol, gambling, conventional banking and similar are excluded. 2) Debt: interest-bearing debt must be at most 30% of total assets (30-33% is graded Mixed). 3) Non-halal income: income from non-permissible sources must be at most 5% of revenue (5-10% is Mixed). A stock that passes all three is Halal and gets a grade from A to C; the lower the ratios, the better the grade.', 1),
    ('expert','e_unmu_official',NULL,'What the grades A to F mean',
     'A: passes with very low debt and almost no non-halal income. B: passes comfortably. C: passes, but close to a limit, so watch it. D (Mixed): one ratio is in the warning band. F: fails a check. Grades are refreshed when new financial statements arrive, and you can follow a stock to be told when its grade changes.', 6),
    ('expert','e_unmu_official',NULL,'Purification in two steps',
     'If a halal stock earns a small share of income from non-permissible sources, that share of your dividends should be given to charity. Take the dividend you received and multiply it by the purification rate shown on the stock page. Example: a dividend of $200 with a 0.66% rate means $1.32 to give away. The stock page has a calculator for this.', 20),
    ('expert','e_unmu_official',NULL,'Zakat on shares: the basics',
     'Zakat is 2.5% of zakatable wealth held for a full lunar year above the nisab. For shares you trade, scholars generally take the full market value. For long-term holdings, many take your share of the company''s zakatable assets instead. Use the Zakat calculator under Profile > Tools, and ask a qualified scholar about your own situation.', 44),
    ('expert','e_unmu_official',NULL,'Why a grade can change',
     'Grades follow the company''s latest reported numbers. A large new loan can push debt over 30%, and a new line of business can add non-halal income. When that happens the grade moves, and anyone following the stock gets a notification. A change is information, not a recommendation to buy or sell.', 70),
    ('community',NULL,'c_unmu_official','Welcome to UNMU Halal Investing',
     'This is the official place to ask about halal screening, purification and zakat. Please keep it respectful. If you see anything that breaks the rules, use Report on the message or post, or Block the user.', 2),
    ('community',NULL,'c_unmu_official','Quick glossary',
     'Halal: passes all three Shariah checks. Mixed: a ratio is in the warning band. Purification: giving away the non-halal share of dividends. Nisab: the minimum wealth above which zakat is due. Debt ratio: interest-bearing debt divided by total assets.', 30)
  ) AS v(target, expert, community, title, body, age_h);

COMMIT;
