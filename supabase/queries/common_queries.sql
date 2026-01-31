-- PartnerScout AI - Common SQL Queries
-- Reference queries for development and API implementation

-- =============================================================================
-- DISCOVERY JOBS
-- =============================================================================

-- Create a new discovery job
-- Used by: POST /api/agent/analyze-brand (initial step)
INSERT INTO discovery_jobs (brand_description, reference_profiles, status)
VALUES (
    $1,  -- brand_description
    $2,  -- reference_profiles (array of URLs)
    'pending'
)
RETURNING *;

-- Update job status
-- Used by: n8n workflow at each stage
UPDATE discovery_jobs
SET status = $2  -- new status
WHERE id = $1    -- job_id
RETURNING *;

-- Get job by ID with all related data
-- Used by: Dashboard to fetch complete job state
SELECT 
    dj.*,
    bd.hashtags,
    bd.keywords,
    (
        SELECT json_agg(
            json_build_object(
                'id', dp.id,
                'username', dp.username,
                'instagram_url', dp.instagram_url,
                'followers', dp.followers,
                'status', dp.status,
                'score', ps.score,
                'aesthetic_match', ps.aesthetic_match,
                'engagement_quality', ps.engagement_quality,
                'reasoning', ps.reasoning,
                'email', pc.email,
                'email_source', pc.source
            )
        )
        FROM discovered_profiles dp
        LEFT JOIN profile_scores ps ON dp.id = ps.profile_id
        LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id
        WHERE dp.job_id = dj.id
    ) AS profiles
FROM discovery_jobs dj
LEFT JOIN brand_dna bd ON dj.id = bd.job_id
WHERE dj.id = $1;  -- job_id

-- =============================================================================
-- BRAND DNA
-- =============================================================================

-- Insert brand DNA after analysis
-- Used by: Brand Analyzer Agent
INSERT INTO brand_dna (job_id, hashtags, keywords, embedding_vector)
VALUES (
    $1,  -- job_id
    $2,  -- hashtags array
    $3,  -- keywords array
    $4   -- embedding_vector (1536 dimensions)
)
RETURNING *;

-- Get brand DNA for a job
SELECT * FROM brand_dna WHERE job_id = $1;

-- =============================================================================
-- DISCOVERED PROFILES
-- =============================================================================

-- Insert new discovered profiles (batch)
-- Used by: Discovery Agent
INSERT INTO discovered_profiles (job_id, instagram_url, username, followers, status)
VALUES (
    $1,  -- job_id
    $2,  -- instagram_url
    $3,  -- username
    $4,  -- followers
    'new'
)
ON CONFLICT (job_id, instagram_url) DO NOTHING
RETURNING *;

-- Get profiles by status for a job
-- Used by: Dashboard tabs (NEW, PROCESSING, DONE)
SELECT 
    dp.*,
    ps.score,
    ps.aesthetic_match,
    ps.engagement_quality,
    ps.reasoning,
    pc.email,
    pc.source AS email_source
FROM discovered_profiles dp
LEFT JOIN profile_scores ps ON dp.id = ps.profile_id
LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id
WHERE dp.job_id = $1
  AND dp.status = $2  -- 'new', 'processing', 'done', 'skipped'
ORDER BY ps.score DESC NULLS LAST, dp.followers DESC;

-- Update profile status
-- Used by: Scorer Agent workflow
UPDATE discovered_profiles
SET status = $2  -- new status
WHERE id = $1    -- profile_id
RETURNING *;

-- Get next profiles to process
-- Used by: Scorer Agent to pick work
SELECT * FROM discovered_profiles
WHERE job_id = $1
  AND status = 'new'
ORDER BY followers DESC
LIMIT $2  -- batch_size
FOR UPDATE SKIP LOCKED;

-- =============================================================================
-- PROFILE SCORES
-- =============================================================================

-- Insert score for a profile
-- Used by: Scorer Agent after analysis
INSERT INTO profile_scores (profile_id, score, aesthetic_match, engagement_quality, reasoning)
VALUES (
    $1,  -- profile_id
    $2,  -- score (0-100)
    $3,  -- aesthetic_match (0-100)
    $4,  -- engagement_quality (0-100)
    $5   -- reasoning (JSONB)
)
ON CONFLICT (profile_id) 
DO UPDATE SET
    score = EXCLUDED.score,
    aesthetic_match = EXCLUDED.aesthetic_match,
    engagement_quality = EXCLUDED.engagement_quality,
    reasoning = EXCLUDED.reasoning
RETURNING *;

-- Get top scored profiles for a job
-- Used by: Dashboard ranking display
SELECT 
    dp.id,
    dp.username,
    dp.instagram_url,
    dp.followers,
    ps.score,
    ps.aesthetic_match,
    ps.engagement_quality,
    ps.reasoning,
    pc.email
FROM discovered_profiles dp
JOIN profile_scores ps ON dp.id = ps.profile_id
LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id
WHERE dp.job_id = $1
  AND dp.status = 'done'
  AND ps.score >= $2  -- minimum_score (e.g., 50)
ORDER BY ps.score DESC
LIMIT $3;  -- limit

-- =============================================================================
-- PROFILE CONTACTS
-- =============================================================================

-- Insert or update contact info
-- Used by: Scorer Agent (extracts email during scoring)
INSERT INTO profile_contacts (profile_id, email, source)
VALUES ($1, $2, $3)
ON CONFLICT (profile_id) 
DO UPDATE SET
    email = COALESCE(EXCLUDED.email, profile_contacts.email),
    source = COALESCE(EXCLUDED.source, profile_contacts.source)
RETURNING *;

-- Get profiles with emails for a job
-- Used by: Email outreach feature
SELECT 
    dp.username,
    dp.instagram_url,
    dp.followers,
    ps.score,
    pc.email,
    pc.source
FROM discovered_profiles dp
JOIN profile_scores ps ON dp.id = ps.profile_id
JOIN profile_contacts pc ON dp.id = pc.profile_id
WHERE dp.job_id = $1
  AND pc.email IS NOT NULL
  AND ps.score >= $2  -- minimum_score
ORDER BY ps.score DESC;

-- =============================================================================
-- ANALYTICS QUERIES
-- =============================================================================

-- Job statistics
SELECT 
    COUNT(*) AS total_profiles,
    COUNT(*) FILTER (WHERE status = 'new') AS new_count,
    COUNT(*) FILTER (WHERE status = 'processing') AS processing_count,
    COUNT(*) FILTER (WHERE status = 'done') AS done_count,
    COUNT(*) FILTER (WHERE status = 'skipped') AS skipped_count
FROM discovered_profiles
WHERE job_id = $1;

-- Score distribution for a job
SELECT 
    CASE 
        WHEN ps.score >= 80 THEN 'Excellent (80-100)'
        WHEN ps.score >= 60 THEN 'Good (60-79)'
        WHEN ps.score >= 40 THEN 'Moderate (40-59)'
        ELSE 'Low (<40)'
    END AS score_range,
    COUNT(*) AS count
FROM discovered_profiles dp
JOIN profile_scores ps ON dp.id = ps.profile_id
WHERE dp.job_id = $1
GROUP BY score_range
ORDER BY MIN(ps.score) DESC;

-- Email extraction success rate
SELECT 
    COUNT(*) AS total_scored,
    COUNT(pc.email) AS with_email,
    ROUND(100.0 * COUNT(pc.email) / NULLIF(COUNT(*), 0), 1) AS email_rate_pct
FROM discovered_profiles dp
JOIN profile_scores ps ON dp.id = ps.profile_id
LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id
WHERE dp.job_id = $1;

-- =============================================================================
-- REAL-TIME SUBSCRIPTION QUERIES (Supabase Realtime)
-- =============================================================================

-- Subscribe to profile status changes for a job
-- Frontend subscription: supabase.channel('profiles').on('postgres_changes', ...)
-- Filter: job_id = $1

-- Subscribe to job status changes
-- Frontend subscription: supabase.channel('jobs').on('postgres_changes', ...)
-- Filter: id = $1

-- =============================================================================
-- CLEANUP QUERIES
-- =============================================================================

-- Delete old jobs (older than 30 days)
DELETE FROM discovery_jobs
WHERE created_at < NOW() - INTERVAL '30 days';

-- Reset a job for re-processing
UPDATE discovered_profiles
SET status = 'new'
WHERE job_id = $1
  AND status IN ('processing', 'skipped');

DELETE FROM profile_scores
WHERE profile_id IN (
    SELECT id FROM discovered_profiles WHERE job_id = $1
);

DELETE FROM profile_contacts
WHERE profile_id IN (
    SELECT id FROM discovered_profiles WHERE job_id = $1
);

UPDATE discovery_jobs
SET status = 'pending'
WHERE id = $1;

