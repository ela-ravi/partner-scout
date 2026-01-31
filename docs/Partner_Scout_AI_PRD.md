# PartnerScout AI – Product Requirements Document (PRD)

## Version

**v1.0 – Hackathon Build (24 Hours)**

## Author

Team PartnerScout AI

## Last Updated

January 2026

---

## 1. Product Overview

### 1.1 Product Name

**PartnerScout AI**

### 1.2 Problem Statement

Brands spend **10–15 hours per week manually searching Instagram** to identify suitable boutique partners or influencers. This process is:

* Manual and time-consuming
* Subjective and inconsistent
* Hard to scale
* Poorly documented

### 1.3 Solution

PartnerScout AI automates partner discovery by:

* Learning a brand’s “DNA” from reference profiles
* Discovering similar Instagram profiles
* Scoring and ranking them using AI
* Extracting contact details
* Presenting results in a real-time dashboard

### 1.4 Target Users

* D2C Brand Founders
* Marketing Managers
* Influencer / Partnership Teams
* Growth Consultants

---

## 2. Goals & Success Metrics

### 2.1 Primary Goals

* Reduce partner discovery time from hours → minutes
* Deliver ranked, explainable partner recommendations
* Provide a working end-to-end demo within 24 hours

### 2.2 Success Metrics

| Metric                      | Target                |
| --------------------------- | --------------------- |
| Time to discover partners   | < 15 minutes          |
| Qualified profiles found    | ≥ 40                  |
| Match accuracy (subjective) | ≥ 70%                 |
| End-to-end workflow success | 100% demo reliability |

---

## 3. Scope

### 3.1 In Scope (Hackathon MVP)

* Brand DNA extraction from reference profiles
* Instagram profile discovery
* AI-based profile scoring
* Contact extraction (email)
* Real-time dashboard
* Manual email trigger
* n8n-based orchestration
* User authentication (Supabase Auth)
* Multi-user session management

### 3.2 Out of Scope

* Automated email sending (mock only)
* Multi-platform discovery (TikTok, LinkedIn)
* Billing or payments
* Production-grade scraping reliability

---

## 4. User Journey

1. User signs up / logs in (Supabase Auth)
2. User sees their dashboard with past discovery sessions
3. User creates new discovery:

   * Brand description
   * 5–10 reference Instagram profiles
4. User clicks **Start Discovery**
5. System:

   * Analyzes brand DNA
   * Discovers similar profiles
   * Scores and ranks them
6. User sees:

   * Profiles appearing in real-time
   * Match scores and reasoning
   * Contact email (if available)
7. User optionally:

   * Reviews profiles
   * Clicks "Send Email" (mock)
8. User can return later to view past sessions and results

---

## 5. Functional Requirements

### 5.1 Brand Analyzer Agent

**Purpose:** Learn brand identity

**Inputs:**

* Reference profile URLs
* Brand description text

**Outputs:**

* Visual features
* Keywords & hashtags
* Embedding vector (“Brand DNA”)

---

### 5.2 Profile Discovery Agent

**Purpose:** Find candidate profiles

**Inputs:**

* Hashtags / keywords
* Result limit (default: 50)

**Outputs:**

* Instagram profile URLs
* Basic metadata (username, followers)

---

### 5.3 Scorer Agent

**Purpose:** Rank candidates

**Inputs:**

* Candidate profile
* Brand DNA

**Outputs:**

* Score (0–100)
* Reasoning (JSON)
* Contact email (if found)

---

### 5.4 Dashboard (Frontend)

#### Tabs

* **NEW** – Freshly discovered profiles
* **PROCESSING** – Profiles being scored
* **DONE** – Final ranked profiles

#### Features

* Real-time updates (polling/webhooks)
* Profile cards with score
* Score breakdown
* Email preview modal
* Basic analytics summary

---

### 5.5 Orchestration (n8n)

* Webhook-triggered workflow
* Sequential and parallel agent execution
* Retry and error handling
* Database updates
* UI notification hooks

---

## 6. Non-Functional Requirements

| Category        | Requirement                         |
| --------------- | ----------------------------------- |
| Performance     | Process 50 profiles in < 10 minutes |
| Reliability     | Demo-safe, deterministic flow       |
| Scalability     | Modular, agent-based                |
| Explainability  | Score reasoning required            |
| Maintainability | Clear API contracts                 |

---

## 7. Technical Architecture

### 7.1 High-Level Architecture

```
Frontend (React + TypeScript)
    ↓
Webhook Trigger
    ↓
n8n Orchestration
    ↓
Agent APIs (FastAPI)
    ↓
Database (Supabase / SQLite)
```

---

### 7.2 Orchestration Flow (n8n)

```
Webhook Trigger
  ↓
Brand Analyzer Agent
  ↓
Discovery Agent
  ↓
Split Profiles (Batch)
  ↓
Scorer Agent (Parallel)
  ↓
Filter (Score ≥ 50)
  ↓
Deduplicate
  ↓
Database Insert
  ↓
Frontend Update
```

---

## 8. API Contracts

### 8.1 Brand Analyzer

```json
POST /api/agent/analyze-brand
```

**Response**

```json
{
  "brand_dna": {
    "hashtags": [],
    "keywords": [],
    "embedding_vector": []
  }
}
```

---

### 8.2 Discovery Agent

```json
POST /api/agent/discover
```

**Response**

```json
{
  "profiles": [
    { "url": "", "username": "", "followers": 0 }
  ]
}
```

---

### 8.3 Scorer Agent

```json
POST /api/agent/score
```

**Response**

```json
{
  "score": 78,
  "reasoning": {
    "aesthetic_match": 85,
    "engagement_quality": 72
  },
  "contact": {
    "email": "hello@example.com"
  }
}
```

---

## 9. Tech Stack

### Frontend

* React
* TypeScript
* Tailwind CSS

### Backend

* Python 3.10+
* FastAPI

### AI

* LangChain (multi-provider abstraction)
* OpenAI GPT-4o (high-quality, demos)
* Google Gemini (cost-effective production)
* Ollama (local dev, free testing)

### Orchestration

* n8n

### Database

* Supabase (primary)
* SQLite (fallback)

### Scraping

* Apify (Instagram)

---

## 10. Database Schema (Supabase)

### 10.1 Tables Overview

```
users (Supabase Auth)
    └── discovery_jobs (1:many)
            ├── brand_dna (1:1)
            └── discovered_profiles (1:many)
                    ├── profile_scores (1:1)
                    └── profile_contacts (1:1)
```

---

### 10.2 `users` (Supabase Auth)

Managed by Supabase Auth. Extended with profile data.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Supabase Auth user ID |
| `email` | text | User email |
| `full_name` | text | Display name |
| `avatar_url` | text | Profile picture URL |
| `created_at` | timestamptz | Registration time |

---

### 10.3 `discovery_jobs`

Tracks each discovery session initiated by a user.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Unique job ID |
| `user_id` | uuid (FK) | Reference to users (Supabase Auth) |
| `brand_description` | text | User-provided brand description |
| `reference_profiles` | text[] | Array of reference Instagram URLs |
| `status` | enum | `pending`, `analyzing`, `discovering`, `scoring`, `completed`, `failed` |
| `created_at` | timestamptz | Job creation time |
| `updated_at` | timestamptz | Last update time |

---

### 10.4 `brand_dna`

Stores extracted brand identity from reference profiles.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Unique ID |
| `job_id` | uuid (FK) | Reference to discovery_jobs |
| `hashtags` | text[] | Extracted hashtags |
| `keywords` | text[] | Extracted keywords |
| `embedding_vector` | vector(1536) | Brand embedding for similarity |
| `created_at` | timestamptz | Creation time |

---

### 10.5 `discovered_profiles`

Stores candidate profiles found during discovery.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Unique ID |
| `job_id` | uuid (FK) | Reference to discovery_jobs |
| `instagram_url` | text | Profile URL |
| `username` | text | Instagram handle |
| `followers` | integer | Follower count |
| `status` | enum | `new`, `processing`, `done`, `skipped` |
| `created_at` | timestamptz | Discovery time |

---

### 10.6 `profile_scores`

Stores AI scoring results for each profile.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Unique ID |
| `profile_id` | uuid (FK) | Reference to discovered_profiles |
| `score` | integer | Match score (0-100) |
| `aesthetic_match` | integer | Aesthetic sub-score |
| `engagement_quality` | integer | Engagement sub-score |
| `reasoning` | jsonb | Full reasoning breakdown |
| `created_at` | timestamptz | Scoring time |

---

### 10.7 `profile_contacts`

Stores extracted contact information.

| Column | Type | Description |
|--------|------|-------------|
| `id` | uuid (PK) | Unique ID |
| `profile_id` | uuid (FK) | Reference to discovered_profiles |
| `email` | text | Extracted email (nullable) |
| `source` | text | Where email was found (bio, website, etc.) |
| `created_at` | timestamptz | Extraction time |

---

## 11. Team Responsibilities

### Member 1 – Frontend & Database

* UI dashboard
* Database schema
* API integration

### Member 2 – AI Agents

* Brand Analyzer
* Discovery Agent
* Scorer Agent

### Member 3 – Orchestration

* n8n workflow
* Error handling
* Demo pipeline

---

## 12. Risks & Mitigation

| Risk                     | Mitigation            |
| ------------------------ | --------------------- |
| Instagram scraping fails | Pre-scraped demo data |
| Agent latency            | Use GPT-4o-mini       |
| Workflow failure         | Python fallback       |
| Time overrun             | Mock APIs early       |

---

## 13. Demo Acceptance Criteria

* End-to-end flow runs live
* Profiles appear incrementally
* Scores & reasoning visible
* No manual backend steps
* Demo completes under 5 minutes

---

## 14. Future Enhancements

* TikTok & LinkedIn discovery
* Auto email campaigns
* CRM integrations
* Team collaboration
* Paid plans
* Mobile app

---

## 15. Final Recommendation

**Use n8n-based orchestration for the hackathon MVP** due to:

* Faster development
* Visual debugging
* Deterministic execution
* Strong demo storytelling

---