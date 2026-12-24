queries={
    
    "insert_jira":  """
                    INSERT INTO jira_records (jira_id, problem_statement, system, status, dev_assigned, jira_url)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """,
    
    "select_jira":  """
                    SELECT * FROM jira_records WHERE jira_id = ?
                    """,

    "update_jira":  """
                    UPDATE jira_records SET problem_statement = ?, system = ?, status = ?, dev_assigned = ?, 
                    last_modified_at = CURRENT_TIMESTAMP WHERE jira_id = ?
                    """,

    "search_jira":  """
                    SELECT * FROM jira_records WHERE (? IS NULL OR problem_statement LIKE ?) 
                    AND (? IS NULL OR system = ?) AND (? IS NULL OR status = ?) 
                    AND (? IS NULL OR DATE(created_at) >= DATE(?)) AND (? IS NULL OR DATE(created_at) <= DATE(?)) 
                    ORDER BY created_at DESC
                    """
}