-- Columns the application needs that 01_schema.sql and the Alembic migrations do not create.

ALTER TABLE candidates
    ADD COLUMN IF NOT EXISTS project_summary TEXT,
    ADD COLUMN IF NOT EXISTS work_summary    TEXT,
    ADD COLUMN IF NOT EXISTS red_flags       TEXT[],
    ADD COLUMN IF NOT EXISTS green_flags     TEXT[],
    ADD COLUMN IF NOT EXISTS source_channel  VARCHAR(50) NOT NULL DEFAULT 'manual',
    ADD COLUMN IF NOT EXISTS source_platform VARCHAR(50);

ALTER TABLE uploaded_resumes
    ADD COLUMN IF NOT EXISTS is_sourced  BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN IF NOT EXISTS source_type VARCHAR(50);

-- Organization that new accounts join (see backend/app/api/routes/auth.py).
INSERT INTO organization (id, name, slug)
VALUES ('2a72a509-16e0-44a8-a7fd-1e07b9e2e5dc', 'Demo Company', 'demo-company')
ON CONFLICT DO NOTHING;
