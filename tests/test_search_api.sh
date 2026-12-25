
#!/bin/bash

BASE_URL="http://127.0.0.1:5000/api/jira/search"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

TOTAL=0
PASSED=0
FAILED=0

test_api() {
    local name="$1"
    local expected="$2"
    local query="$3"

    TOTAL=$((TOTAL + 1))

    actual=$(curl -s -o /tmp/jira_search_response.txt \
        -w "%{http_code}" \
        "$BASE_URL$query")

    if [ "$actual" = "$expected" ]; then
        echo -e "${GREEN}PASS${NC} | $name | HTTP $actual"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}FAIL${NC} | $name | Expected $expected, got $actual"
        cat /tmp/jira_search_response.txt
        echo
        FAILED=$((FAILED + 1))
    fi
}

echo "======================================"
echo "       JIRA SEARCH API TESTS"
echo "======================================"

# 1. Search by system
test_api "Search by system" 200 "?system=CRM"

# 2. Search by status
test_api "Search by status" 200 "?status=Open"

# 3. Search by partial problem statement
test_api "Partial problem statement" 200 "?problem_statement=quotation"

# 4. Search by date from
test_api "Date from filter" 200 "?date_from=2026-01-01"

# 5. Search by date to
test_api "Date to filter" 200 "?date_to=2026-12-31"

# 6. Combine system and status
test_api "System + status" 200 "?system=CRM&status=Open"

# 7. Combine problem statement and system
test_api "Problem statement + system" 200 "?problem_statement=quotation&system=CPQ%202.0"

# 8. Combine all filters
test_api "All filters combined" 200 "?problem_statement=quotation&system=CPQ%202.0&status=Open&date_from=2026-01-01&date_to=2026-12-31"

# 9. No filters
test_api "No filters" 200 ""

# 10. Search with no matching results
test_api "No matching records" 200 "?problem_statement=definitely_nonexistent_xyz"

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
