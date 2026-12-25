
#!/bin/bash

BASE_URL="http://127.0.0.1:5000/api/jira"
JIRA_ID="JIRA-TEST-008"

PASS=0
FAIL=0

test_api() {
    local name="$1"
    local expected="$2"
    shift 2

    response=$(curl -s -w "\n%{http_code}" "$@")
    status=$(echo "$response" | tail -n 1)
    body=$(echo "$response" | sed '$d')

    if [ "$status" = "$expected" ]; then
        echo "PASS: $name"
        ((PASS++))
    else
        echo "FAIL: $name (Expected $expected, got $status)"
        echo "$body"
        ((FAIL++))
    fi
}

echo "Starting Update API tests..."
echo

# 1. Successful update
sleep 1
test_api "Successful update" 200 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Updated quotation issue",
        "system": "CPQ 2.0",
        "status": "In Progress",
        "dev_assigned": "Panda"
    }'

# 2. Verify updated record
response=$(curl -s "$BASE_URL/$JIRA_ID")
python -c "
import json, sys
r = json.loads(sys.argv[1])
assert r['problem_statement'] == 'Updated quotation issue'
assert r['status'] == 'In Progress'
assert r['dev_assigned'] == 'Panda'
" "$response" && {
    echo "PASS: Updated values verified"
    ((PASS++))
} || {
    echo "FAIL: Updated values verification"
    ((FAIL++))
}

# 3. Developer assignment omitted - should clear
test_api "Omitted dev_assigned clears assignment" 200 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Updated quotation issue",
        "system": "CPQ 2.0",
        "status": "In Progress"
    }'

# 4. Explicit null clears assignment
test_api "Null dev_assigned clears assignment" 200 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Updated quotation issue",
        "system": "CPQ 2.0",
        "status": "Open",
        "dev_assigned": null
    }'

# 5. Whitespace dev_assigned clears assignment
test_api "Whitespace dev_assigned clears assignment" 200 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Updated quotation issue",
        "system": "CPQ 2.0",
        "status": "Open",
        "dev_assigned": "   "
    }'

# 6. Missing JIRA ID
test_api "Nonexistent JIRA ID" 404 \
    -X PUT "$BASE_URL/JIRA-NOT-FOUND" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Test",
        "system": "CRM",
        "status": "Open"
    }'

# 7. Missing JSON body
test_api "Missing JSON body" 400 \
    -X PUT "$BASE_URL/$JIRA_ID"

# 8. Malformed JSON
test_api "Malformed JSON" 400 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{"problem_statement":'

# 9. Missing required field
test_api "Missing required field" 400 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Test",
        "system": "CRM"
    }'

# 10. Empty required field
test_api "Empty required field" 400 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "   ",
        "system": "CRM",
        "status": "Open"
    }'

# 11. Wrong required field type
test_api "Invalid required field type" 400 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": 123,
        "system": "CRM",
        "status": "Open"
    }'

# 12. Wrong optional field type
test_api "Invalid dev_assigned type" 400 \
    -X PUT "$BASE_URL/$JIRA_ID" \
    -H "Content-Type: application/json" \
    -d '{
        "problem_statement": "Test",
        "system": "CRM",
        "status": "Open",
        "dev_assigned": 123
    }'

# 13. Verify immutable fields
response=$(curl -s "$BASE_URL/$JIRA_ID")
python -c "
import json, sys
r = json.loads(sys.argv[1])
assert r['jira_id'] == 'JIRA-TEST-008'
assert r['jira_url'] == 'https://example.com'
assert r['created_at'] == '2026-12-25 04:08:31'
" "$response" && {
    echo "PASS: Immutable fields preserved"
    ((PASS++))
} || {
    echo "FAIL: Immutable fields verification"
    ((FAIL++))
}

echo
echo "=============================="
echo "Tests passed: $PASS"
echo "Tests failed: $FAIL"
echo "=============================="

[ "$FAIL" -eq 0 ]
