-- PartnerScout AI Database Schema
-- Migration: 001_initial_schema
-- Description: Creates the initial database schema for PartnerScout AI
-- Based on PRD v1.0

-- =============================================================================
-- EXTENSIONS
-- =============================================================================

-- Enable pgvector for embedding storage (brand DNA similarity matching)
CREATE EXTENSION IF NOT EXISTS vector;

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- ENUM TYPES
-- =============================================================================

-- Status for discovery jobs
CREATE TYPE discovery_job_status AS ENUM (
    'pending',
    'analyzing',
    'discovering',
    'scoring',
    'completed',
    'failed'
);

-- Status for discovered profiles
CREATE TYPE profile_status AS ENUM (
    'new',
    'processing',
    'done',
    'skipped'
);

-- =============================================================================
-- TABLES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- discovery_jobs: Tracks each discovery session initiated by a user
-- -----------------------------------------------------------------------------
CREATE TABLE discovery_jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    brand_description TEXT NOT NULL,
    reference_profiles TEXT[] NOT NULL DEFAULT '{}',
    status discovery_job_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add comment for documentation
COMMENT ON TABLE discovery_jobs IS 'Tracks each discovery session initiated by a user';
COMMENT ON COLUMN discovery_jobs.brand_description IS 'User-provided brand description';
COMMENT ON COLUMN discovery_jobs.reference_profiles IS 'Array of reference Instagram URLs';
COMMENT ON COLUMN discovery_jobs.status IS 'Current status of the discovery job';

-- -----------------------------------------------------------------------------
-- brand_dna: Stores extracted brand identity from reference profiles
-- -----------------------------------------------------------------------------
CREATE TABLE brand_dna (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    job_id UUID NOT NULL REFERENCES discovery_jobs(id) ON DELETE CASCADE,
    hashtags TEXT[] NOT NULL DEFAULT '{}',
    keywords TEXT[] NOT NULL DEFAULT '{}',
    embedding_vector vector(1536), -- OpenAI embedding dimension
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- Ensure one-to-one relationship with discovery_jobs
    CONSTRAINT unique_job_brand_dna UNIQUE (job_id)
);

COMMENT ON TABLE brand_dna IS 'Stores extracted brand identity from reference profiles';
COMMENT ON COLUMN brand_dna.hashtags IS 'Extracted hashtags from reference profiles';
COMMENT ON COLUMN brand_dna.keywords IS 'Extracted keywords describing brand identity';
COMMENT ON COLUMN brand_dna.embedding_vector IS 'Brand embedding vector for similarity matching (1536 dims for OpenAI)';

-- -----------------------------------------------------------------------------
-- discovered_profiles: Stores candidate profiles found during discovery
-- -----------------------------------------------------------------------------
CREATE TABLE discovered_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    job_id UUID NOT NULL REFERENCES discovery_jobs(id) ON DELETE CASCADE,
    instagram_url TEXT NOT NULL,
    username TEXT NOT NULL,
    followers INTEGER NOT NULL DEFAULT 0,
    status profile_status NOT NULL DEFAULT 'new',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- Prevent duplicate profiles within the same job
    CONSTRAINT unique_profile_per_job UNIQUE (job_id, instagram_url)
);

COMMENT ON TABLE discovered_profiles IS 'Stores candidate profiles found during discovery';
COMMENT ON COLUMN discovered_profiles.instagram_url IS 'Full Instagram profile URL';
COMMENT ON COLUMN discovered_profiles.username IS 'Instagram handle/username';
COMMENT ON COLUMN discovered_profiles.followers IS 'Follower count at discovery time';
COMMENT ON COLUMN discovered_profiles.status IS 'Processing status: new, processing, done, skipped';

-- -----------------------------------------------------------------------------
-- profile_scores: Stores AI scoring results for each profile
-- -----------------------------------------------------------------------------
CREATE TABLE profile_scores (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    profile_id UUID NOT NULL REFERENCES discovered_profiles(id) ON DELETE CASCADE,
    score INTEGER NOT NULL CHECK (score >= 0 AND score <= 100),
    aesthetic_match INTEGER CHECK (aesthetic_match >= 0 AND aesthetic_match <= 100),
    engagement_quality INTEGER CHECK (engagement_quality >= 0 AND engagement_quality <= 100),
    reasoning JSONB NOT NULL DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- Ensure one-to-one relationship with discovered_profiles
    CONSTRAINT unique_profile_score UNIQUE (profile_id)
);

COMMENT ON TABLE profile_scores IS 'Stores AI scoring results for each discovered profile';
COMMENT ON COLUMN profile_scores.score IS 'Overall match score (0-100)';
COMMENT ON COLUMN profile_scores.aesthetic_match IS 'Aesthetic alignment sub-score (0-100)';
COMMENT ON COLUMN profile_scores.engagement_quality IS 'Engagement quality sub-score (0-100)';
COMMENT ON COLUMN profile_scores.reasoning IS 'Full reasoning breakdown as JSON';

-- -----------------------------------------------------------------------------
-- profile_contacts: Stores extracted contact information
-- -----------------------------------------------------------------------------
CREATE TABLE profile_contacts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    profile_id UUID NOT NULL REFERENCES discovered_profiles(id) ON DELETE CASCADE,
    email TEXT,
    source TEXT, -- Where email was found: bio, website, linktree, etc.
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- Ensure one-to-one relationship with discovered_profiles
    CONSTRAINT unique_profile_contact UNIQUE (profile_id)
);

COMMENT ON TABLE profile_contacts IS 'Stores extracted contact information for profiles';
COMMENT ON COLUMN profile_contacts.email IS 'Extracted email address (nullable)';
COMMENT ON COLUMN profile_contacts.source IS 'Where the email was found: bio, website, linktree, etc.';

-- =============================================================================
-- INDEXES
-- =============================================================================

-- Discovery jobs indexes
CREATE INDEX idx_discovery_jobs_status ON discovery_jobs(status);
CREATE INDEX idx_discovery_jobs_created_at ON discovery_jobs(created_at DESC);

-- Brand DNA indexes
CREATE INDEX idx_brand_dna_job_id ON brand_dna(job_id);

-- Discovered profiles indexes
CREATE INDEX idx_discovered_profiles_job_id ON discovered_profiles(job_id);
CREATE INDEX idx_discovered_profiles_status ON discovered_profiles(status);
CREATE INDEX idx_discovered_profiles_username ON discovered_profiles(username);

-- Profile scores indexes
CREATE INDEX idx_profile_scores_profile_id ON profile_scores(profile_id);
CREATE INDEX idx_profile_scores_score ON profile_scores(score DESC);

-- Profile contacts indexes
CREATE INDEX idx_profile_contacts_profile_id ON profile_contacts(profile_id);
CREATE INDEX idx_profile_contacts_email ON profile_contacts(email) WHERE email IS NOT NULL;

-- =============================================================================
-- FUNCTIONS
-- =============================================================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- TRIGGERS
-- =============================================================================

-- Auto-update updated_at for discovery_jobs
CREATE TRIGGER trigger_discovery_jobs_updated_at
    BEFORE UPDATE ON discovery_jobs
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================================================
-- Note: For hackathon MVP, RLS is disabled. Enable for production with auth.

-- Enable RLS on all tables (policies will be added when auth is implemented)
ALTER TABLE discovery_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE brand_dna ENABLE ROW LEVEL SECURITY;
ALTER TABLE discovered_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE profile_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE profile_contacts ENABLE ROW LEVEL SECURITY;

-- Temporary policies for development (allow all operations)
-- IMPORTANT: Replace these with proper auth-based policies for production

CREATE POLICY "Allow all operations on discovery_jobs" ON discovery_jobs
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Allow all operations on brand_dna" ON brand_dna
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Allow all operations on discovered_profiles" ON discovered_profiles
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Allow all operations on profile_scores" ON profile_scores
    FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Allow all operations on profile_contacts" ON profile_contacts
    FOR ALL USING (true) WITH CHECK (true);

-- =============================================================================
-- VIEWS (Optional convenience views)
-- =============================================================================

-- View: Complete profile information with scores and contacts
CREATE VIEW v_complete_profiles AS
SELECT 
    dp.id,
    dp.job_id,
    dp.instagram_url,
    dp.username,
    dp.followers,
    dp.status,
    dp.created_at,
    ps.score,
    ps.aesthetic_match,
    ps.engagement_quality,
    ps.reasoning,
    pc.email,
    pc.source AS email_source
FROM discovered_profiles dp
LEFT JOIN profile_scores ps ON dp.id = ps.profile_id
LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id;

COMMENT ON VIEW v_complete_profiles IS 'Complete profile view with scores and contact info';

-- View: Job summary with statistics
CREATE VIEW v_job_summary AS
SELECT 
    dj.id AS job_id,
    dj.brand_description,
    dj.status,
    dj.created_at,
    dj.updated_at,
    COUNT(dp.id) AS total_profiles,
    COUNT(CASE WHEN dp.status = 'new' THEN 1 END) AS new_profiles,
    COUNT(CASE WHEN dp.status = 'processing' THEN 1 END) AS processing_profiles,
    COUNT(CASE WHEN dp.status = 'done' THEN 1 END) AS done_profiles,
    COUNT(CASE WHEN dp.status = 'skipped' THEN 1 END) AS skipped_profiles,
    AVG(ps.score)::INTEGER AS avg_score,
    MAX(ps.score) AS max_score,
    COUNT(pc.email) AS profiles_with_email
FROM discovery_jobs dj
LEFT JOIN discovered_profiles dp ON dj.id = dp.job_id
LEFT JOIN profile_scores ps ON dp.id = ps.profile_id
LEFT JOIN profile_contacts pc ON dp.id = pc.profile_id AND pc.email IS NOT NULL
GROUP BY dj.id, dj.brand_description, dj.status, dj.created_at, dj.updated_at;

COMMENT ON VIEW v_job_summary IS 'Discovery job summary with profile statistics';

