/**
 * PartnerScout AI - Supabase Database Types
 * Auto-generate fresh types with: npx supabase gen types typescript --project-id YOUR_PROJECT_ID
 */

// =============================================================================
// ENUM TYPES
// =============================================================================

export type DiscoveryJobStatus =
  | 'pending'
  | 'analyzing'
  | 'discovering'
  | 'scoring'
  | 'completed'
  | 'failed';

export type ProfileStatus = 'new' | 'processing' | 'done' | 'skipped';

// =============================================================================
// TABLE TYPES
// =============================================================================

export interface DiscoveryJob {
  id: string;
  brand_description: string;
  reference_profiles: string[];
  status: DiscoveryJobStatus;
  created_at: string;
  updated_at: string;
}

export interface BrandDna {
  id: string;
  job_id: string;
  hashtags: string[];
  keywords: string[];
  embedding_vector: number[] | null;
  created_at: string;
}

export interface DiscoveredProfile {
  id: string;
  job_id: string;
  instagram_url: string;
  username: string;
  followers: number;
  status: ProfileStatus;
  created_at: string;
}

export interface ProfileScore {
  id: string;
  profile_id: string;
  score: number;
  aesthetic_match: number | null;
  engagement_quality: number | null;
  reasoning: ScoreReasoning;
  created_at: string;
}

export interface ScoreReasoning {
  summary?: string;
  aesthetic_notes?: string;
  engagement_notes?: string;
  brand_alignment?: string;
  recommendation?: string;
  [key: string]: string | undefined;
}

export interface ProfileContact {
  id: string;
  profile_id: string;
  email: string | null;
  source: string | null;
  created_at: string;
}

// =============================================================================
// VIEW TYPES
// =============================================================================

export interface CompleteProfile {
  id: string;
  job_id: string;
  instagram_url: string;
  username: string;
  followers: number;
  status: ProfileStatus;
  created_at: string;
  score: number | null;
  aesthetic_match: number | null;
  engagement_quality: number | null;
  reasoning: ScoreReasoning | null;
  email: string | null;
  email_source: string | null;
}

export interface JobSummary {
  job_id: string;
  brand_description: string;
  status: DiscoveryJobStatus;
  created_at: string;
  updated_at: string;
  total_profiles: number;
  new_profiles: number;
  processing_profiles: number;
  done_profiles: number;
  skipped_profiles: number;
  avg_score: number | null;
  max_score: number | null;
  profiles_with_email: number;
}

// =============================================================================
// INSERT TYPES (for creating new records)
// =============================================================================

export interface DiscoveryJobInsert {
  brand_description: string;
  reference_profiles: string[];
  status?: DiscoveryJobStatus;
}

export interface BrandDnaInsert {
  job_id: string;
  hashtags: string[];
  keywords: string[];
  embedding_vector?: number[];
}

export interface DiscoveredProfileInsert {
  job_id: string;
  instagram_url: string;
  username: string;
  followers: number;
  status?: ProfileStatus;
}

export interface ProfileScoreInsert {
  profile_id: string;
  score: number;
  aesthetic_match?: number;
  engagement_quality?: number;
  reasoning: ScoreReasoning;
}

export interface ProfileContactInsert {
  profile_id: string;
  email?: string | null;
  source?: string | null;
}

// =============================================================================
// API REQUEST/RESPONSE TYPES
// =============================================================================

/** POST /api/agent/analyze-brand request */
export interface AnalyzeBrandRequest {
  brand_description: string;
  reference_profiles: string[];
}

/** POST /api/agent/analyze-brand response */
export interface AnalyzeBrandResponse {
  job_id: string;
  brand_dna: {
    hashtags: string[];
    keywords: string[];
    embedding_vector: number[];
  };
}

/** POST /api/agent/discover request */
export interface DiscoverRequest {
  job_id: string;
  hashtags: string[];
  keywords: string[];
  limit?: number;
}

/** POST /api/agent/discover response */
export interface DiscoverResponse {
  profiles: Array<{
    url: string;
    username: string;
    followers: number;
  }>;
}

/** POST /api/agent/score request */
export interface ScoreRequest {
  profile_id: string;
  instagram_url: string;
  brand_dna: {
    hashtags: string[];
    keywords: string[];
    embedding_vector: number[];
  };
}

/** POST /api/agent/score response */
export interface ScoreResponse {
  score: number;
  reasoning: ScoreReasoning;
  contact: {
    email: string | null;
    source: string | null;
  };
}

// =============================================================================
// SUPABASE DATABASE TYPE (for client initialization)
// =============================================================================

export interface Database {
  public: {
    Tables: {
      discovery_jobs: {
        Row: DiscoveryJob;
        Insert: DiscoveryJobInsert;
        Update: Partial<DiscoveryJobInsert>;
      };
      brand_dna: {
        Row: BrandDna;
        Insert: BrandDnaInsert;
        Update: Partial<BrandDnaInsert>;
      };
      discovered_profiles: {
        Row: DiscoveredProfile;
        Insert: DiscoveredProfileInsert;
        Update: Partial<DiscoveredProfileInsert>;
      };
      profile_scores: {
        Row: ProfileScore;
        Insert: ProfileScoreInsert;
        Update: Partial<ProfileScoreInsert>;
      };
      profile_contacts: {
        Row: ProfileContact;
        Insert: ProfileContactInsert;
        Update: Partial<ProfileContactInsert>;
      };
    };
    Views: {
      v_complete_profiles: {
        Row: CompleteProfile;
      };
      v_job_summary: {
        Row: JobSummary;
      };
    };
    Enums: {
      discovery_job_status: DiscoveryJobStatus;
      profile_status: ProfileStatus;
    };
  };
}

