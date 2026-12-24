CREATE TABLE IF NOT EXISTS jira_records (
    jira_id TEXT PRIMARY KEY,
    problem_statement TEXT NOT NULL,
    system TEXT NOT NULL,
    status TEXT NOT NULL,
    dev_assigned TEXT,
    jira_url TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_modified_at DATETIME DEFAULT CURRENT_TIMESTAMP
);