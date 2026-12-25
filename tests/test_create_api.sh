
#!/bin/bash

BASE_URL="http://127.0.0.1:5000/api/jira/"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

TOTAL=0
PASSED=0
FAILED=0

test_api() {
    local name="$1"
    local expected="$2"
    local data="$3"

    TOTAL=$((TOTAL + 1))

    actual=$(curl -s -o /tmp/jira_test_response.txt \
        -w "%{http_code}" \
        -X POST "$BASE_URL" \
        -H "Content-Type: application/json" \
        -d "$data")

    if [ "$actual" = "$expected" ]; then
        echo -e "${GREEN}PASS${NC} | $name | HTTP $actual"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}FAIL${NC} | $name | Expected $expected, got $actual"
        cat /tmp/jira_test_response.txt
        echo
        FAILED=$((FAILED + 1))
    fi
}

echo "======================================"
echo "       JIRA CREATE API TESTS"
echo "======================================"

# 1. Successful creation
test_api "Successful creation" 201 '{
    "jira_id":"JIRA-TEST-008",
    "problem_statement":"Unable to generate quotation",
    "system":"CPQ 2.0",
    "status":"Open",
    "dev_assigned":"Panda",
    "jira_url":"https://example.com"
}'

# 2. Duplicate JIRA ID
test_api "Duplicate JIRA ID" 409 '{
    "jira_id":"JIRA-TEST-008",
    "problem_statement":"Duplicate test",
    "system":"CRM",
    "status":"Open"
}'

# 3. Missing required field
test_api "Missing required field" 400 '{
    "problem_statement":"Test",
    "system":"CRM",
    "status":"Open"
}'

# 4. Empty JIRA ID
test_api "Empty JIRA ID" 400 '{
    "jira_id":"",
    "problem_statement":"Test",
    "system":"CRM",
    "status":"Open"
}'

# 5. Whitespace-only required field
test_api "Whitespace-only problem statement" 400 '{
    "jira_id":"JIRA-TEST-002",
    "problem_statement":"   ",
    "system":"CRM",
    "status":"Open"
}'

# 6. Numeric JIRA ID
test_api "Numeric JIRA ID" 400 '{
    "jira_id":12345,
    "problem_statement":"Test",
    "system":"CRM",
    "status":"Open"
}'

# 7. Numeric problem statement
test_api "Numeric problem statement" 400 '{
    "jira_id":"JIRA-TEST-003",
    "problem_statement":12345,
    "system":"CRM",
    "status":"Open"
}'

# 8. Optional fields omitted
test_api "Optional fields omitted" 201 '{
    "jira_id":"JIRA-TEST-004",
    "problem_statement":"Optional fields omitted",
    "system":"CRM",
    "status":"Open"
}'

# 9. Optional fields null
test_api "Optional fields null" 201 '{
    "jira_id":"JIRA-TEST-005",
    "problem_statement":"Optional fields null",
    "system":"CRM",
    "status":"Open",
    "dev_assigned":null,
    "jira_url":null
}'

# 10. Optional fields whitespace
test_api "Optional fields whitespace" 201 '{
    "jira_id":"JIRA-TEST-006",
    "problem_statement":"Optional fields whitespace",
    "system":"CRM",
    "status":"Open",
    "dev_assigned":"   ",
    "jira_url":"   "
}'

# 11. Numeric optional field
test_api "Numeric optional field" 400 '{
    "jira_id":"JIRA-TEST-007",
    "problem_statement":"Numeric optional field",
    "system":"CRM",
    "status":"Open",
    "dev_assigned":123
}'

# 12. Invalid JSON
test_api "Invalid JSON" 400 '{"jira_id":"JIRA-TEST-008",'

# 13. Empty request body
test_api "Empty request body" 400 ''

# 14. JSON array instead of object
test_api "JSON array instead of object" 400 '[
    "JIRA-TEST-009",
    "Test"
]'

echo
echo "======================================"
echo "             TEST SUMMARY"
echo "======================================"
echo "Total:  $TOTAL"
echo -e "Passed: ${GREEN}$PASSED${NC}"
echo -e "Failed: ${RED}$FAILED${NC}"
echo "======================================"

if [ "$FAILED" -eq 0 ]; then
    echo -e "${GREEN}ALL TESTS PASSED!${NC}"
else
    echo -e "${RED}SOME TESTS FAILED!${NC}"
    exit 1
fi
