# HirePilot AI

**An AI-assisted hiring workspace for managing jobs, reviewing candidates and analyzing resume-to-role fit.**

HirePilot combines a Next.js dashboard with a FastAPI backend. Recruiters can manage job postings, upload PDF/DOCX resumes, run an analysis workflow and review candidate decisions and hiring insights.

> **Project status:** This repository contains an actively developed application. AI behaviour depends on configured provider credentials; some flows can return mock/demo output when credentials are absent. Do not treat demo scores as real candidate assessments.

## At a glance

| Area | Implementation |
|---|---|
| Web application | Next.js 16, React 19, TypeScript |
| API | FastAPI, Python |
| Data access | SQLAlchemy async, PostgreSQL |
| AI orchestration | LangChain-based services and agent workflow |
| Resume ingestion | PDF and DOCX text extraction |
| Vector retrieval | ChromaDB service |
| Local environment | Docker Compose |

## Core capabilities

- **Job management** — create, list, view and update job status.
- **Resume intake** — upload individual resumes or ZIP files containing PDF/DOCX documents.
- **Candidate analysis** — extract resume text and run the candidate/job analysis workflow.
- **Hiring workflow** — orchestrate ResumeAnalyzer, DecisionMaker and InsightAgent stages.
- **Recruiter review** — inspect candidate results and provide status overrides or feedback.
- **Dashboard analytics** — view shortlist/reject/review totals, score bands, missing skills and recent activity.
- **Integrations** — integration configuration and synchronization routes, including Naukri-related candidate sourcing and Google services.

## How the system fits together

```mermaid
flowchart TD
  R[Recruiter] --> FE[Next.js dashboard]
  FE --> API[FastAPI REST API]
  API --> DB[(PostgreSQL)]
  API --> UP[Resume upload]
  UP --> TXT[PDF / DOCX text extraction]
  TXT --> ORCH[Agent orchestrator]
  ORCH --> RA[Resume analysis]
  ORCH --> DM[Hiring decision]
  ORCH --> IA[Hiring insights]
  ORCH --> VDB[(ChromaDB)]
  API --> DASH[Dashboard aggregates]
  DASH --> FE
```

## Repository structure

| Directory / file | Responsibility |
|---|---|
| `frontend/` | Next.js application, pages, components and API client |
| `backend/app/api/routes/` | FastAPI routes for jobs, candidates, dashboard, feedback, meetings, integrations and orchestration |
| `backend/app/agents/` | Agent workflow and orchestration |
| `backend/app/services/` | Resume extraction, LLM and external-service integrations |
| `backend/app/db/` | SQLAlchemy models, engine and data access |
| `backend/alembic/` | Database migrations |
| `docker-compose.yml` | Backend, frontend and ChromaDB services |
| `mock_naukri_server.py` | Local Naukri integration mock server |

## Run locally with Docker Compose

### Prerequisites

- Docker Engine and Docker Compose
- A copy of this repository

### 1. Configure environment

Review the root and backend environment examples:

```bash
cp .env.example .env
cp backend/.env.example backend/.env
```

Fill in the database and provider settings required by your environment. Keep real credentials out of Git.

### 2. Start the application

```bash
docker compose up -d --build
```

### 3. Open the services

| Service | Local address |
|---|---|
| Frontend | http://localhost:3000 |
| Backend API | http://localhost:4000 |
| Swagger API docs | http://localhost:4000/docs |
| ChromaDB | http://localhost:8001 |

Check backend health:

```bash
curl http://localhost:4000/api/v1/health
```

Stop the services:

```bash
docker compose down
```

To remove containers and persisted Compose volumes, use `docker compose down -v`. Review the data implications before doing so.

## Run frontend and backend separately

### Backend

```bash
cd backend
pip install -e ".[dev]"
bash run_dev.sh
```

The backend listens on port `4000` by default. Use the environment examples to configure database and AI provider settings.

### Frontend

```bash
cd frontend
npm install
npm run dev
```

The frontend development server uses port `3000`.

## AI provider behaviour

The repository supports configurable LLM and embedding providers. The exact provider and model are controlled through environment settings.

- When an AI key is not configured, some service functions deliberately return mock values so development flows can be exercised.
- For real model-backed analysis, configure the provider credentials and model settings in the backend environment.
- Clearly distinguish demo data from live model output when evaluating the application.

## Tests and quality checks

The backend includes endpoint-focused tests for health, jobs, candidates, analysis, decisions, feedback and dashboard behaviour. The existing test instructions use:

```bash
cd backend
python3.10 -m pytest tests/ -v
```

The frontend provides these scripts:

```bash
cd frontend
npm run lint
npm run build
```

Run checks in the same environment and dependency versions used for deployment. This README does not claim a passing test count or build result.

## Important implementation notes

- Candidate ZIP uploads currently process PDF and DOCX files in batches of **10**.
- Dashboard endpoints calculate counts and score distributions from stored decision records; these are runtime application metrics, not benchmark results.
- A local mock Naukri server is included for integration development.
- Configure production secrets, CORS origins, database access and external integrations before deploying beyond a local environment.

## License

No license file or explicit reuse terms were confirmed during this README update. Contact the repository owner before reusing the project.
