-- NEXUS Database Schema v1.1
-- SQLite 3.35+
-- Run with foreign-key enforcement enabled.
PRAGMA foreign_keys = ON;

BEGIN;

-- =========================================================
-- 1. USERS AND ORGANIZATIONS
-- =========================================================

CREATE TABLE users (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name           TEXT NOT NULL,
    email               TEXT NOT NULL COLLATE NOCASE UNIQUE,
    password_hash       TEXT NOT NULL,
    platform_role       TEXT NOT NULL DEFAULT 'user'
                        CHECK (platform_role IN ('user', 'system_admin')),
    avatar_url          TEXT,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE organizations (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    name                TEXT NOT NULL,
    slug                TEXT NOT NULL COLLATE NOCASE UNIQUE,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE organization_memberships (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    user_id             INTEGER NOT NULL,
    organization_role   TEXT NOT NULL DEFAULT 'member'
                        CHECK (organization_role IN ('organization_admin', 'member')),
    joined_at           TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, user_id),
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, user_id, id),
    FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE RESTRICT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
);

-- =========================================================
-- 2. TEAMS
-- =========================================================

CREATE TABLE teams (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    name                TEXT NOT NULL,
    description         TEXT,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE RESTRICT
);

CREATE TABLE team_memberships (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    team_id             INTEGER NOT NULL,
    user_id             INTEGER NOT NULL,
    joined_at           TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (team_id, user_id),
    FOREIGN KEY (organization_id, team_id)
        REFERENCES teams(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, user_id)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT
);

-- =========================================================
-- 3. PROJECTS AND PROJECT MEMBERSHIPS
-- =========================================================

CREATE TABLE projects (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    name                TEXT NOT NULL,
    description         TEXT,
    status              TEXT NOT NULL DEFAULT 'not_started'
                        CHECK (status IN ('not_started', 'in_progress', 'on_hold', 'completed', 'cancelled')),
    priority            TEXT NOT NULL DEFAULT 'medium'
                        CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    start_date          TEXT,
    deadline            TEXT,
    created_by          INTEGER NOT NULL,
    archived_at         TEXT,
    deleted_at          TEXT,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, created_by)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT,
    CHECK (archived_at IS NULL OR deleted_at IS NULL)
);

CREATE TABLE project_memberships (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    project_id          INTEGER NOT NULL,
    user_id             INTEGER NOT NULL,
    project_role        TEXT NOT NULL
                        CHECK (project_role IN ('project_manager', 'team_leader', 'team_member')),
    joined_at           TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (project_id, user_id),
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, user_id)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT
);

CREATE TABLE project_teams (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    project_id          INTEGER NOT NULL,
    team_id             INTEGER NOT NULL,
    UNIQUE (project_id, team_id),
    UNIQUE (organization_id, project_id, team_id),
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, team_id)
        REFERENCES teams(organization_id, id) ON DELETE RESTRICT
);

-- =========================================================
-- 4. TASKS AND DEPENDENCIES
-- =========================================================

CREATE TABLE tasks (
    id                      INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id         INTEGER NOT NULL,
    project_id              INTEGER NOT NULL,
    team_id                 INTEGER,
    title                   TEXT NOT NULL,
    description             TEXT,
    assigned_to             INTEGER,
    created_by              INTEGER NOT NULL,
    status                  TEXT NOT NULL DEFAULT 'todo'
                            CHECK (status IN ('todo', 'in_progress', 'in_review', 'completed', 'blocked')),
    priority                TEXT NOT NULL DEFAULT 'medium'
                            CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    importance_score        INTEGER NOT NULL DEFAULT 3
                            CHECK (importance_score BETWEEN 1 AND 5),
    complexity_score        INTEGER NOT NULL DEFAULT 3
                            CHECK (complexity_score BETWEEN 1 AND 5),
    weight                  INTEGER NOT NULL DEFAULT 9
                            CHECK (weight = importance_score * complexity_score),
    completed_weight_snapshot INTEGER
                            CHECK (completed_weight_snapshot BETWEEN 1 AND 25),
    estimated_hours         REAL CHECK (estimated_hours IS NULL OR estimated_hours >= 0),
    actual_hours            REAL CHECK (actual_hours IS NULL OR actual_hours >= 0),
    start_date              TEXT,
    due_date                TEXT,
    completed_at            TEXT,
    archived_at             TEXT,
    deleted_at              TEXT,
    created_at              TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, project_id, id),
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, team_id)
        REFERENCES teams(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id, team_id)
        REFERENCES project_teams(organization_id, project_id, team_id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, assigned_to)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, created_by)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT,
    CHECK (archived_at IS NULL OR deleted_at IS NULL),
    CHECK (
        (status = 'completed' AND completed_weight_snapshot IS NOT NULL AND completed_at IS NOT NULL)
        OR
        (status <> 'completed' AND completed_at IS NULL)
    )
);

CREATE TABLE task_dependencies (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    project_id          INTEGER NOT NULL,
    task_id             INTEGER NOT NULL,
    depends_on_task_id  INTEGER NOT NULL,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (task_id <> depends_on_task_id),
    UNIQUE (task_id, depends_on_task_id),
    FOREIGN KEY (organization_id, project_id, task_id)
        REFERENCES tasks(organization_id, project_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id, depends_on_task_id)
        REFERENCES tasks(organization_id, project_id, id) ON DELETE RESTRICT
);

-- =========================================================
-- 5. CONFIGURABLE APPROVAL WORKFLOWS
-- =========================================================

CREATE TABLE approval_workflows (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    project_id          INTEGER NOT NULL,
    name                TEXT NOT NULL,
    is_active           INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (organization_id, id),
    UNIQUE (organization_id, project_id, id),
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT
);

CREATE TABLE approval_workflow_steps (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    workflow_id         INTEGER NOT NULL,
    step_order          INTEGER NOT NULL CHECK (step_order >= 1),
    required_role       TEXT NOT NULL
                        CHECK (required_role IN ('team_leader', 'project_manager')),
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (workflow_id, step_order),
    FOREIGN KEY (workflow_id) REFERENCES approval_workflows(id) ON DELETE RESTRICT
);

CREATE TABLE task_approval_requests (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    task_id             INTEGER NOT NULL,
    project_id          INTEGER NOT NULL,
    workflow_id         INTEGER NOT NULL,
    submitted_by        INTEGER NOT NULL,
    status              TEXT NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled')),
    submitted_at        TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at        TEXT,
    UNIQUE (organization_id, id),
    FOREIGN KEY (organization_id, project_id, task_id)
        REFERENCES tasks(organization_id, project_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id, workflow_id)
        REFERENCES approval_workflows(organization_id, project_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, submitted_by)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT
);

CREATE TABLE task_approval_steps (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    request_id          INTEGER NOT NULL,
    step_order          INTEGER NOT NULL CHECK (step_order >= 1),
    required_role       TEXT NOT NULL
                        CHECK (required_role IN ('team_leader', 'project_manager')),
    approver_user_id    INTEGER,
    status              TEXT NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'approved', 'rejected', 'skipped')),
    decision_comment   TEXT,
    decided_at          TEXT,
    UNIQUE (request_id, step_order),
    FOREIGN KEY (organization_id, request_id)
        REFERENCES task_approval_requests(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, approver_user_id)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT
);

-- =========================================================
-- 6. ACTIVITY, COMMENTS, NOTIFICATIONS, ATTACHMENTS
-- =========================================================

CREATE TABLE activity_logs (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    user_id             INTEGER NOT NULL,
    project_id          INTEGER,
    task_id             INTEGER,
    action              TEXT NOT NULL,
    entity_type         TEXT NOT NULL,
    entity_id           INTEGER NOT NULL,
    old_value           TEXT,
    new_value           TEXT,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (organization_id, user_id)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, task_id)
        REFERENCES tasks(organization_id, id) ON DELETE RESTRICT
);

CREATE TABLE comments (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    task_id             INTEGER NOT NULL,
    user_id             INTEGER NOT NULL,
    content             TEXT NOT NULL,
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (organization_id, task_id)
        REFERENCES tasks(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, user_id)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT
);

CREATE TABLE notifications (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id             INTEGER NOT NULL,
    title               TEXT NOT NULL,
    message             TEXT NOT NULL,
    type                TEXT NOT NULL,
    is_read             INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0, 1)),
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
);

CREATE TABLE attachments (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_id     INTEGER NOT NULL,
    uploaded_by         INTEGER NOT NULL,
    project_id          INTEGER,
    task_id             INTEGER,
    file_name           TEXT NOT NULL,
    storage_path        TEXT NOT NULL,
    mime_type           TEXT,
    file_size           INTEGER CHECK (file_size IS NULL OR file_size >= 0),
    created_at          TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (organization_id, uploaded_by)
        REFERENCES organization_memberships(organization_id, user_id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id)
        REFERENCES projects(organization_id, id) ON DELETE RESTRICT,
    FOREIGN KEY (organization_id, project_id, task_id)
        REFERENCES tasks(organization_id, project_id, id) ON DELETE RESTRICT,
    CHECK (project_id IS NOT NULL OR task_id IS NOT NULL),
    CHECK (task_id IS NULL OR project_id IS NOT NULL)
);

-- =========================================================
-- 7. INDEXES
-- =========================================================

CREATE INDEX idx_org_memberships_user
    ON organization_memberships(user_id);

CREATE INDEX idx_team_memberships_user
    ON team_memberships(user_id);

CREATE INDEX idx_project_memberships_user
    ON project_memberships(user_id);

CREATE INDEX idx_projects_org_status
    ON projects(organization_id, status);

CREATE INDEX idx_tasks_project_status
    ON tasks(organization_id, project_id, status);

CREATE INDEX idx_tasks_assigned_to
    ON tasks(organization_id, assigned_to);

CREATE INDEX idx_tasks_due_date
    ON tasks(organization_id, due_date);

CREATE INDEX idx_approval_requests_task
    ON task_approval_requests(organization_id, task_id, submitted_at);

CREATE INDEX idx_approval_steps_request
    ON task_approval_steps(request_id, step_order);

CREATE INDEX idx_task_dependencies_depends_on
    ON task_dependencies(organization_id, project_id, depends_on_task_id);

CREATE INDEX idx_attachments_task
    ON attachments(organization_id, task_id);

CREATE INDEX idx_activity_logs_project
    ON activity_logs(organization_id, project_id, created_at);

CREATE INDEX idx_notifications_user_read
    ON notifications(user_id, is_read);

-- Only one active workflow per project.
CREATE UNIQUE INDEX idx_one_active_workflow_per_project
    ON approval_workflows(project_id)
    WHERE is_active = 1;

COMMIT;
