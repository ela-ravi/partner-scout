# PartnerScout AI - Cursor Project Rules

## Project Overview

**PartnerScout AI** automates Instagram partner/influencer discovery for brands using AI agents. This is a hackathon MVP (24-hour build).

### Core Flow
```
Login → User Dashboard → New Discovery → Brand DNA Analysis → Profile Discovery → AI Scoring → Results
```

---

## Tech Stack

| Layer         | Technology                          |
|---------------|-------------------------------------|
| Frontend      | React, TypeScript, Tailwind CSS     |
| Backend       | FastAPI, Python 3.10+               |
| AI            | LangChain (multi-provider: OpenAI, Gemini, Ollama) |
| Orchestration | n8n                                 |
| Auth          | Supabase Auth                       |
| Database      | Supabase (primary), SQLite (fallback)|
| Scraping      | Apify (Instagram)                   |

---

## Project Structure

```
├── frontend/           # React + TypeScript dashboard
├── backend/            # FastAPI agents & APIs
│   ├── agents/         # AI agent implementations
│   │   ├── brand_analyzer.py
│   │   ├── discovery.py
│   │   └── scorer.py
│   ├── api/            # API routes
│   └── models/         # Pydantic models
├── database/           # Schema & migrations
├── n8n/                # Workflow exports
├── docs/               # Documentation
└── tests/              # Test files
```

---

## API Endpoints

### Brand Analyzer
```
POST /api/agent/analyze-brand
Response: { brand_dna: { hashtags, keywords, embedding_vector } }
```

### Discovery Agent
```
POST /api/agent/discover
Response: { profiles: [{ url, username, followers }] }
```

### Scorer Agent
```
POST /api/agent/score
Response: { score: 0-100, reasoning: {}, contact: { email } }
```

---

## Coding Conventions

### Python
- Use Python 3.10+ features (type hints, match statements)
- Follow PEP 8 style guide
- Use Pydantic for data validation
- Async/await for API handlers
- Docstrings for all public functions

### Frontend (React + TypeScript)
- Use React hooks for state management
- Implement real-time updates via polling or WebSockets
- Three dashboard tabs: NEW, PROCESSING, DONE
- Profile cards with score visualization
- Tailwind CSS for styling
- Strict TypeScript with no `any` types
- Supabase Auth for login/signup (email, OAuth)
- Protected routes requiring authentication
- User session persistence

### Error Handling
- Return structured error responses
- Log errors with context
- Graceful fallbacks for external API failures

---

## Environment Variables

```bash
# AI Provider (switch for cost optimization)
AI_PROVIDER=openai      # Options: openai, gemini, ollama
OPENAI_API_KEY=         # OpenAI API key
GEMINI_API_KEY=         # Google Gemini API key
OLLAMA_BASE_URL=        # Ollama local server URL (default: http://localhost:11434)

# Infrastructure
SUPABASE_URL=           # Supabase project URL
SUPABASE_KEY=           # Supabase anon/service key
APIFY_API_KEY=          # Apify for Instagram scraping
N8N_WEBHOOK_URL=        # n8n webhook trigger URL
```

---

## Key Constraints

### In Scope (MVP)
- User authentication (Supabase Auth)
- Multi-user session management
- Brand DNA extraction from reference profiles
- Instagram profile discovery
- AI-based profile scoring (0-100)
- Contact extraction (email)
- Real-time dashboard updates
- n8n-based orchestration

### Out of Scope
- Automated email sending (mock only)
- Multi-platform (TikTok, LinkedIn)
- Billing/payments
- Production-grade scraping

---

## Performance Targets

| Metric                    | Target              |
|---------------------------|---------------------|
| Process 50 profiles       | < 10 minutes        |
| Qualified profiles found  | ≥ 40                |
| Match accuracy            | ≥ 70%               |
| Demo completion           | < 5 minutes         |

---

## Commands

```bash
# Backend
cd backend && uvicorn main:app --reload

# Frontend
cd frontend && npm run dev

# Install dependencies
pip install -r requirements.txt
```

---

## Agent Design Principles

1. **Single Responsibility**: Each agent does one thing well
2. **Explainability**: All scores include reasoning JSON
3. **Modularity**: Agents are independently deployable
4. **Fallback Ready**: Python fallback if n8n fails
5. **Provider Agnostic**: Use LangChain abstractions to switch AI providers

---

## AI Provider Strategy

| Provider | Use Case | Cost |
|----------|----------|------|
| **Ollama** | Local dev, testing, bulk processing | Free |
| **Gemini** | Production (cost-effective) | Low |
| **OpenAI** | High-quality scoring, demos | Higher |

Switch providers via `AI_PROVIDER` env variable. All agents use LangChain's unified interface.

