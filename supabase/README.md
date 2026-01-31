# PartnerScout AI - Supabase Database Setup

## Overview

This directory contains the database schema, migrations, and queries for PartnerScout AI.

## Schema Structure

```
discovery_jobs (1)
    ├── brand_dna (1:1)
    └── discovered_profiles (1:many)
            ├── profile_scores (1:1)
            └── profile_contacts (1:1)
```

## Quick Setup

### Option 1: Supabase Dashboard (Recommended for Hackathon)

1. Go to [Supabase Dashboard](https://supabase.com/dashboard)
2. Create a new project or open existing one
3. Navigate to **SQL Editor**
4. Copy contents of `migrations/001_initial_schema.sql`
5. Run the query
6. (Optional) Run `seed.sql` for sample data

### Option 2: Supabase CLI

```bash
# Install Supabase CLI
brew install supabase/tap/supabase

# Login
supabase login

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Run migrations
supabase db push
```

## Files

| File | Description |
|------|-------------|
| `migrations/001_initial_schema.sql` | Complete database schema |
| `seed.sql` | Sample data for testing |
| `queries/common_queries.sql` | Reference queries for API implementation |

## Tables

### `discovery_jobs`
Tracks each discovery session initiated by a user.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `brand_description` | TEXT | User-provided brand description |
| `reference_profiles` | TEXT[] | Array of reference Instagram URLs |
| `status` | ENUM | pending, analyzing, discovering, scoring, completed, failed |
| `created_at` | TIMESTAMPTZ | Creation timestamp |
| `updated_at` | TIMESTAMPTZ | Last update timestamp |

### `brand_dna`
Stores extracted brand identity from reference profiles.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `job_id` | UUID | FK to discovery_jobs |
| `hashtags` | TEXT[] | Extracted hashtags |
| `keywords` | TEXT[] | Extracted keywords |
| `embedding_vector` | VECTOR(1536) | Brand embedding for similarity |

### `discovered_profiles`
Stores candidate profiles found during discovery.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `job_id` | UUID | FK to discovery_jobs |
| `instagram_url` | TEXT | Profile URL |
| `username` | TEXT | Instagram handle |
| `followers` | INTEGER | Follower count |
| `status` | ENUM | new, processing, done, skipped |

### `profile_scores`
Stores AI scoring results.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `profile_id` | UUID | FK to discovered_profiles |
| `score` | INTEGER | Match score (0-100) |
| `aesthetic_match` | INTEGER | Aesthetic sub-score |
| `engagement_quality` | INTEGER | Engagement sub-score |
| `reasoning` | JSONB | Full reasoning breakdown |

### `profile_contacts`
Stores extracted contact information.

| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `profile_id` | UUID | FK to discovered_profiles |
| `email` | TEXT | Extracted email (nullable) |
| `source` | TEXT | Where email was found |

## Views

- **`v_complete_profiles`** - Profiles with scores and contacts joined
- **`v_job_summary`** - Job statistics and aggregations

## Environment Variables

Add these to your `.env` file:

```env
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

## Realtime Subscriptions

The schema supports Supabase Realtime for live dashboard updates:

```typescript
// Subscribe to profile changes for a job
supabase
  .channel('profiles')
  .on(
    'postgres_changes',
    {
      event: '*',
      schema: 'public',
      table: 'discovered_profiles',
      filter: `job_id=eq.${jobId}`
    },
    (payload) => {
      console.log('Profile updated:', payload)
    }
  )
  .subscribe()
```

## Security Notes

- RLS is enabled but with permissive policies for hackathon
- For production: implement proper auth-based policies
- Service role key should only be used server-side

## Troubleshooting

### pgvector Extension Not Found
If you get an error about the vector extension:
1. Go to Supabase Dashboard > Database > Extensions
2. Search for "vector" and enable it

### UUID Extension Not Found
Run in SQL Editor:
```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
```

