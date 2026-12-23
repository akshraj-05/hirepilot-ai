<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/logo-dark.svg">
  <img src="brand/logo.svg" alt="HirePilot" width="300">
</picture>

**Screen resumes against a job, see who fits and why, and schedule interviews from one workspace.**

Built at the AI Agent Olympics hackathon, Milan AI Week 2026.

![Python 3.12](https://img.shields.io/badge/python-3.12-2563eb)
![Next.js 16](https://img.shields.io/badge/Next.js-16-2563eb)
![FastAPI](https://img.shields.io/badge/API-FastAPI-2563eb)

<a href="#quick-start">Quick start</a> ·
<a href="#screens">Screens</a> ·
<a href="#configuration">Configuration</a>

</div>

<img src="docs/images/dashboard.png" alt="The HirePilot dashboard: open roles, hiring funnel and charts of candidate status and score">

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

## Quick start

You need Python 3.12, Node.js 20 and Docker. Start in the project folder.

**1. Database**

```bash
docker run -d --name hirepilot-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_USER=hirepilot_user -e POSTGRES_PASSWORD=hirepilot_pass \
  -e POSTGRES_DB=hirepilot_db \
  -v "$PWD/db/init:/docker-entrypoint-initdb.d:ro" postgres:16-alpine
```

**2. Backend**

```bash
cd backend
cp .env.example .env                  # add your OPENAI_API_KEY
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt alembic "psycopg[binary]"
alembic upgrade head
bash run_dev.sh
```

**3. Frontend** (in a second terminal)

```bash
cd frontend
npm ci && npm run dev
```

Open http://localhost:3000 and create an account.

## Configuration

Set these in `backend/.env`.

| Variable | Purpose | Default |
|---|---|---|
| `LLM_PROVIDER` | `openai`, `gemini` or `cerebras`. The decision step always uses the `OPENAI_` settings | `openai` |
| `EMBEDDING_PROVIDER` | `local`, `openai` or `gemini` | `local` |
| `DATABASE_URL` | PostgreSQL address | matches the database above |
