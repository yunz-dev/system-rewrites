#!/bin/bash
# Test script for regex implementation

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

PASSED=0
FAILED=0
STAGE_PASSED=0
STAGE_FAILED=0
CURRENT_STAGE=0
TOTAL_STAGES=5
VERBOSE=false

# Default executable path - can be overridden
EXECUTABLE="./your_program.sh"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
  -v | --verbose)
    VERBOSE=true
    shift
    ;;
  -h | --help)
    echo "Usage: $0 [OPTIONS] [STAGE_NUMBER] [EXECUTABLE_PATH]"
    echo "Options:"
    echo "  -v, --verbose    Show detailed test output"
    echo "  -h, --help       Show this help message"
    echo "Arguments:"
    echo "  STAGE_NUMBER     Run tests up to and including this stage (1-$TOTAL_STAGES)"
    echo "  EXECUTABLE_PATH  Path to the program to test (default: $EXECUTABLE)"
    echo ""
    echo "Examples:"
    echo "  $0                           Run all stages (quiet mode)"
    echo "  $0 3                         Run stages 1-3 (quiet mode)"
    echo "  $0 -v                        Run all stages (verbose mode)"
    echo "  $0 -v 2                      Run stages 1-2 (verbose mode)"
    echo "  $0 3 ./target/debug/my-grep  Run stages 1-3 with custom executable"
    exit 0
    ;;
  *)
    if [[ "$1" =~ ^[1-5]$ ]]; then
      MAX_STAGE="$1"
    elif [[ -n "$1" && ! "$1" =~ ^- ]]; then
      # Assume it's an executable path
      EXECUTABLE="$1"
    else
      echo -e "${RED}Error: Invalid argument '$1'${NC}"
      echo "Use -h or --help for usage information"
      exit 1
    fi
    shift
    ;;
  esac
done

# Set default max stage if not provided
MAX_STAGE=${MAX_STAGE:-$TOTAL_STAGES}

# Check if executable exists and is executable
if [ ! -x "$EXECUTABLE" ]; then
  echo -e "${RED}Error: Executable '$EXECUTABLE' not found or not executable${NC}"
  echo "Make sure to build your program first and provide the correct path"
  exit 1
fi

# Initialize stage counters
STAGES_PASSED=0
STAGES_FAILED=0

# Function to start a new stage
start_stage() {
  local stage_num="$1"
  local stage_title="$2"

  CURRENT_STAGE=$stage_num

  if [ $stage_num -gt $MAX_STAGE ]; then
    return 1 # Skip this stage
  fi

  # Reset stage counters
  STAGE_PASSED=0
  STAGE_FAILED=0

  if [ "$VERBOSE" = true ]; then
    echo -e "${BLUE}=== Stage $stage_num: $stage_title ===${NC}"
  else
    echo -n "Stage $stage_num ($stage_title)... "
  fi
  return 0
}

# Function to end a stage and show results
end_stage() {
  if [ $CURRENT_STAGE -gt $MAX_STAGE ]; then
    return
  fi

  local stage_total=$((STAGE_PASSED + STAGE_FAILED))

  if [ "$VERBOSE" = true ]; then
    echo -e "${YELLOW}Stage $CURRENT_STAGE Results: ${GREEN}$STAGE_PASSED passed${NC}, ${RED}$STAGE_FAILED failed${NC} (${stage_total} total)"
  fi

  if [ $STAGE_FAILED -eq 0 ]; then
    if [ "$VERBOSE" = true ]; then
      echo -e "${GREEN}✓ Stage $CURRENT_STAGE PASSED${NC}"
    else
      echo -e "${GREEN}PASSED${NC}"
    fi
    ((STAGES_PASSED++))
  else
    if [ "$VERBOSE" = true ]; then
      echo -e "${RED}✗ Stage $CURRENT_STAGE FAILED${NC}"
    else
      echo -e "${RED}FAILED${NC} ($STAGE_FAILED/$stage_total tests failed)"
    fi
    ((STAGES_FAILED++))
  fi

  if [ "$VERBOSE" = true ]; then
    echo
  fi
}

# Function to run a test case
run_test() {
  if [ $CURRENT_STAGE -gt $MAX_STAGE ]; then
    return
  fi

  local input="$1"
  local pattern="$2"
  local expected_exit="$3"
  local test_name="$4"

  if [ "$VERBOSE" = true ]; then
    echo -e "${BLUE}Running: echo -n \"$input\" | $EXECUTABLE -E \"$pattern\"${NC}"
  fi

  result=$(echo -n "$input" | "$EXECUTABLE" -E "$pattern" 2>/dev/null)
  actual_exit=$?

  if [ $actual_exit -eq $expected_exit ]; then
    if [ "$VERBOSE" = true ]; then
      echo -e "${GREEN}✓ PASS${NC} - Expected exit $expected_exit, got $actual_exit"
    fi
    ((PASSED++))
    ((STAGE_PASSED++))
  else
    if [ "$VERBOSE" = true ]; then
      echo -e "${RED}✗ FAIL${NC} - Expected exit $expected_exit, got $actual_exit"
      echo -e "  Input: \"$input\""
      echo -e "  Pattern: \"$pattern\""
      if [ -n "$result" ]; then
        echo -e "  Output: \"$result\""
      fi
    fi
    ((FAILED++))
    ((STAGE_FAILED++))
  fi

  if [ "$VERBOSE" = true ]; then
    echo
  fi
}

echo "=== Regex Implementation Test Suite ==="
echo "Testing executable: $EXECUTABLE"
if [ "$VERBOSE" = true ]; then
  echo -e "${YELLOW}Running stages 1 through $MAX_STAGE (verbose mode)${NC}"
else
  echo -e "${YELLOW}Running stages 1 through $MAX_STAGE${NC}"
fi
echo

# Stage 1: Match a literal character
if start_stage 1 "Match a literal character"; then
  run_test "dog" "d" 0 "literal match"
  run_test "dog" "f" 1 "literal no match"
  end_stage
fi

# Stage 2: Match digits
if start_stage 2 "Match digits"; then
  run_test "123" "\\d" 0 "digits match"
  run_test "apple" "\\d" 1 "digits no match"
  end_stage
fi

# Stage 3: Match word characters
if start_stage 3 "Match word characters"; then
  run_test "pineapple" "\\w" 0 "word chars - letters"
  run_test "ORANGE" "\\w" 0 "word chars - uppercase (from logs)"
  run_test "BANANA" "\\w" 0 "word chars - uppercase"
  run_test "MANGO" "\\w" 0 "word chars - uppercase 2"
  run_test "312" "\\w" 0 "word chars - numbers (from logs)"
  run_test "785" "\\w" 0 "word chars - numbers"
  run_test "598" "\\w" 0 "word chars - numbers 2"
  run_test "×#÷_-=%" "\\w" 0 "word chars - with underscore (from logs)"
  run_test "#+%_÷%+" "\\w" 0 "word chars - with underscore"
  run_test "-%+_×+=" "\\w" 0 "word chars - with underscore 2"
  run_test "#+×-%÷" "\\w" 1 "word chars - no match symbols (from logs)"
  run_test "×-+=#÷" "\\w" 1 "word chars - no match symbols"
  run_test "-%×÷+=" "\\w" 1 "word chars - no match symbols 2"
  end_stage
fi

# Stage 4: Positive Character Groups
if start_stage 4 "Positive Character Groups"; then
  run_test "a" "[raspberry]" 0 "char group - single match (from logs)"
  run_test "acd" "[raspberry]" 0 "char group - match in string (from logs)"
  run_test "blueberry" "[acdfghijk]" 1 "char group - no match (from logs)"
  run_test "[]" "[apple]" 1 "char group - brackets no match (from logs)"
  run_test "g" "[mango]" 0 "char group - single match"
  run_test "gbc" "[mango]" 0 "char group - match in string"
  run_test "pear" "[bcdf]" 1 "char group - no match"
  run_test "[]" "[orange]" 1 "char group - brackets no match"
  end_stage
fi

# Stage 5: Negative Character Groups
if start_stage 5 "Negative Character Groups"; then
  run_test "banana" "[^anb]" 1 "negative char group - all chars excluded"
  run_test "orange" "[^opq]" 0 "negative char group - some chars allowed"
  end_stage
fi

echo
echo "=== Final Summary ==="
if [ "$VERBOSE" = true ]; then
  echo -e "Individual Tests - Passed: ${GREEN}$PASSED${NC}, Failed: ${RED}$FAILED${NC}, Total: $((PASSED + FAILED))"
fi
echo -e "Stages - Passed: ${GREEN}$STAGES_PASSED${NC}/$MAX_STAGE, Failed: ${RED}$STAGES_FAILED${NC}/$MAX_STAGE"

if [ $FAILED -eq 0 ]; then
  echo -e "${GREEN}🎉 All tests passed! All $STAGES_PASSED stages completed successfully.${NC}"
  exit 0
else
  echo -e "${RED}❌ Some tests failed. $STAGES_PASSED out of $MAX_STAGE stages passed.${NC}"
  exit 1
fi
