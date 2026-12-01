<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/logo-dark.svg">
  <img src="brand/logo.svg" alt="HirePilot" width="300">
</picture>

**Screen resumes against a job, see who fits and why, and schedule interviews from one workspace.**

![Python 3.12](https://img.shields.io/badge/python-3.12-2563eb)
![Next.js 16](https://img.shields.io/badge/Next.js-16-2563eb)
![FastAPI](https://img.shields.io/badge/API-FastAPI-2563eb)
![Status: in development](https://img.shields.io/badge/status-in%20development-ca8a04)

<a href="#quick-start">Quick start</a> ·
<a href="#screens">Screens</a> ·
<a href="#how-it-works">How it works</a> ·
<a href="#configuration">Configuration</a> ·
<a href="#project-status">Status</a>

</div>

<img src="docs/images/dashboard.png" alt="The HirePilot dashboard: open roles, hiring funnel and charts of candidate status and score">

> The screenshots show made-up demo data, not real people or real AI output.

## Why HirePilot

Recruiters read many resumes against the same job description. HirePilot reads each resume, gives it a match score with matched and missing skills, sorts candidates into **shortlist**, **review** or **reject**, and lets the recruiter override any decision.

## Features

| | |
|---|---|
| **Resume intake** | PDF or DOCX, one at a time or as a ZIP processed in batches of 10 |
| **Three AI agents** | Resume analysis, hiring decision, then hiring insights |
| **Fixed score rules** | 80 and above: shortlist. 60 to 79: review. Below 60: reject |
| **Recruiter control** | Override a decision and mark whether the AI was right |
| **Dashboard** | Funnel, score ranges, missing skills and recent activity |
| **Scheduling** | A link where the candidate picks a slot, with Gmail and Google Calendar |
| **Sourcing** | Candidate import tested against a Naukri mock server, not the real service |

## Screens

### Candidates

Every candidate with score, status and source. Filter by job, status, source or minimum score.

<img src="docs/images/candidates.png" alt="Candidate table with match scores and shortlist, review and reject labels">

### Candidate detail

Skills, summary, green and red flags, the decision override and the invitation link.

<img src="docs/images/candidate.png" alt="A candidate page with a 91 percent match score, summary and flags">

### Job insights

Score distribution, the most common missing skills and recommendations for one job.

<img src="docs/images/insights.png" alt="Job insights page with score distribution, missing skills and skill gap recommendations">

### Upload and analyze

<img src="docs/images/upload.png" alt="Upload page for a single resume or a ZIP of resumes">

## How it works

```mermaid
flowchart LR
  R[Recruiter] --> FE[Next.js website]
  FE --> API[FastAPI]
  API --> TXT[PDF / DOCX text]
  TXT --> RA[Resume analyzer]
  RA --> DM[Decision maker]
  DM --> IA[Insight agent]
  API --> DB[(PostgreSQL)]
  DM <--> VDB[(ChromaDB)]
  IA <--> VDB
```

Resume analysis must succeed. The decision and insight steps are best effort. If ChromaDB is not reachable, the pipeline continues without history.

## Quick start

For local use only. You need Python 3.12, Node.js 20 and Docker. Run the commands from the project folder.

### 1. Database

```bash
docker run -d --name hirepilot-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_USER=hirepilot_user -e POSTGRES_PASSWORD=hirepilot_pass \
  -e POSTGRES_DB=hirepilot_db postgres:16-alpine
```

Wait a few seconds, then create the tables:

```bash
cat db/init/*.sql | docker exec -i hirepilot-db psql -U hirepilot_user -d hirepilot_db
```

### 2. Backend setup

```bash
cd backend
cp .env.example .env                      # then set OPENAI_API_KEY
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt alembic "psycopg[binary]"
alembic upgrade head
cd ..
```

### 3. Finish the database

The scripts above do not yet create everything the code needs. This adds the missing columns and the organization that signup uses:

```bash
docker exec -i hirepilot-db psql -U hirepilot_user -d hirepilot_db <<'SQL'
ALTER TABLE candidates
  ADD project_summary text, ADD work_summary text,
  ADD red_flags text[], ADD green_flags text[],
  ADD source_channel varchar(50) NOT NULL DEFAULT 'manual',
  ADD source_platform varchar(50);
ALTER TABLE uploaded_resumes
  ADD is_sourced boolean NOT NULL DEFAULT false, ADD source_type varchar(50);
INSERT INTO organization (id, name, slug)
VALUES ('2a72a509-16e0-44a8-a7fd-1e07b9e2e5dc', 'Demo Company', 'demo-company');
SQL
```

### 4. Run

```bash
cd backend && bash run_dev.sh             # first terminal, virtual environment active
```

```bash
cd frontend && npm ci && npm run dev      # second terminal
```

Open http://localhost:3000 and create an account. The API documentation is at http://localhost:4000/docs.

Optional, to keep decision history in ChromaDB:

```bash
docker compose up -d chromadb
```

## Configuration

Set these in `backend/.env`.

| Variable | Purpose | Default |
|---|---|---|
| `OPENAI_API_KEY` | Key for an OpenAI-compatible service. Needed for analysis | none |
| `OPENAI_BASE_URL` | Address of that service | `https://api.cerebras.ai/v1` |
| `OPENAI_CHAT_MODEL` | Model name | `llama3.1-8b` |
| `LLM_PROVIDER` | `openai`, `gemini` or `cerebras`. The decision step always uses the `OPENAI_` settings | `openai` |
| `EMBEDDING_PROVIDER` | `local`, `openai` or `gemini` | `local` |
| `DATABASE_URL` | PostgreSQL address | matches the database above |

**Google scheduling:** put the OAuth `credentials.json` from Google Cloud Console in `backend/`, then press **Connect Google** on the website. Never commit it.

**Naukri mock server:** run `python mock_naukri_server.py` (port 8002).

## Project status

HirePilot is in development. **Do not deploy it or use it with real candidate data.**

- The API has no authentication yet.
- Integration credentials are not encrypted.
- If resume analysis fails, for example because of a wrong API key, the uploaded candidate is deleted.
- The database setup needs the manual step above.
- Many backend tests fail: they were written for an earlier in-memory version.
- The chat bubble gives fixed replies and is not connected to a model.

## Repository structure

| Path | Contents |
|---|---|
| `frontend/` | Next.js website |
| `backend/app/api/routes/` | REST endpoints |
| `backend/app/agents/` | Agent pipeline and prompts |
| `backend/app/db/` | Database models and queries |
| `backend/app/services/` | Resume text, Google and integration services |
| `backend/alembic/` | Database migrations |
| `db/init/` | Initial database tables |

## License

No license has been chosen yet. Contact the repository owner before reusing the code.
