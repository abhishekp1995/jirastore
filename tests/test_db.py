
from operations import search_jira


# Test 1: Search by status
print("\n--- Test 1: Status ---")
records = search_jira(status="In Progress")
for record in records:
    print(dict(record))


# Test 2: Search by system + status
print("\n--- Test 2: System + Status ---")
records = search_jira(
    system="CPQ 1.0",
    status="In Progress"
)
for record in records:
    print(dict(record))


# Test 3: Search by problem statement
print("\n--- Test 3: Problem Statement ---")
records = search_jira(problem_statement="Updated problem")
for record in records:
    print(dict(record))


# Test 4: Search by date range (should find record)
print("\n--- Test 4: Date Range - Matching ---")
records = search_jira(
    date_from="2026-12-23",
    date_to="2026-12-23"
)
for record in records:
    print(dict(record))


# Test 5: Search by date range (should find nothing)
print("\n--- Test 5: Date Range - No Match ---")
records = search_jira(
    date_from="2026-12-24",
    date_to="2026-12-24"
)
print([dict(record) for record in records])

# Test 6: Search with no filters
print("\n--- Test 6: Search with no filters ---")
records = search_jira()

print(f"Total records: {len(records)}")
