#!/usr/bin/env bash

set -e

# Colors for output
RED='\039[0;31m'
GREEN='\039[0;32m'
BLUE='\039[0;34m'
NC='\039[0m' # No Color

echo -e "${BLUE}=== SDDS (Spec-Driven Development System) ===${NC}\n"

# Spinner function
spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\'
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

# 1. Validation

# Check git
if ! command -v git &> /dev/null; then
  echo -e "${RED}Error: git is not installed or not in PATH.${NC}"
  exit 1
fi

if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
  echo -e "${RED}Error: This command must be run inside a git repository.${NC}"
  exit 1
fi

# Check gemini cli
if ! command -v gemini &> /dev/null; then
  echo -e "${RED}Error: 'gemini' CLI is not installed or not in PATH.${NC}"
  echo "Please install gemini-cli before using sdds."
  exit 1
fi

# Check for Gemini API Key or OAuth Config
CONFIG_DIR="${HOME}/.config/sdds"
CONFIG_FILE="${CONFIG_DIR}/config"

if [ -f "$CONFIG_FILE" ]; then
  source "$CONFIG_FILE"
fi

if [ -z "$GEMINI_API_KEY" ] && [ "$GEMINI_AUTH_MODE" != "oauth" ]; then
  echo -e "${BLUE}First time setup: How would you like to authenticate with Gemini?${NC}"
  echo "1) API Key"
  echo "2) OAuth (Built-in Gemini CLI auth)"
  read -r -p "> " AUTH_CHOICE
  echo ""
  
  if [ "$AUTH_CHOICE" = "1" ]; then
    echo -e "${BLUE}Please enter your Gemini API Key:${NC}"
    read -r -s -p "> " USER_API_KEY
    echo ""
    
    if [ -z "$USER_API_KEY" ]; then
      echo -e "${RED}Error: API Key cannot be empty.${NC}"
      exit 1
    fi
    
    mkdir -p "$CONFIG_DIR"
    echo "export GEMINI_API_KEY=\"$USER_API_KEY\"" > "$CONFIG_FILE"
    export GEMINI_API_KEY="$USER_API_KEY"
    echo -e "${GREEN}API Key saved to $CONFIG_FILE${NC}\n"
  elif [ "$AUTH_CHOICE" = "2" ]; then
    mkdir -p "$CONFIG_DIR"
    echo "export GEMINI_AUTH_MODE=\"oauth\"" > "$CONFIG_FILE"
    export GEMINI_AUTH_MODE="oauth"
    echo -e "${GREEN}OAuth mode saved to $CONFIG_FILE${NC}"
    echo -e "${BLUE}Triggering Gemini CLI login flow. Please complete authentication in your browser if prompted...${NC}\n"
    # Execute a simple command to trigger the OAuth login process and exit successfully
    gemini "Reply with 'Setup complete.' if you receive this message." > /dev/null
    echo -e "\n${GREEN}Authentication successful!${NC}\n"
  else
    echo -e "${RED}Error: Invalid choice. Exiting.${NC}"
    exit 1
  fi
fi

# Check glow
if ! command -v glow &> /dev/null; then
  echo -e "${RED}Error: 'glow' is not installed or not in PATH.${NC}"
  echo "Please install glow (e.g., brew install glow) for markdown rendering."
  exit 1
fi

# Simple CLI parsing
COMMAND="$1"
GENERATE_TESTS=false

if [ "$COMMAND" = "run" ] && [ "$2" = "-t" ]; then
  GENERATE_TESTS=true
fi

if [ "$COMMAND" != "run" ] && [ "$COMMAND" != "test" ] && [ "$COMMAND" != "code-review" ]; then
  echo "Usage: sdds run [-t] | test | code-review"
  exit 1
fi

if [ "$COMMAND" = "test" ]; then
  echo -e "\n${BLUE}Ensuring Playwright is initialized...${NC}"
  if [ ! -f "package.json" ]; then
    npm init -y > /dev/null
  fi
  
  if [ ! -f "playwright.config.ts" ] && [ ! -f "playwright.config.js" ]; then
    echo -e "\n${BLUE}Initializing Playwright (first time setup)...${NC}"
    # Use npx playwright install and init
    npm init playwright@latest --yes -- --quiet --browser=chromium --browser=firefox --browser=webkit --gha
  fi

  echo -e "\n${BLUE}Generating feature tests from plan via gemini...${NC}"
  
  if [ -f "tests/example.spec.ts" ]; then
    rm tests/example.spec.ts
  fi
  
  if [ -f ".speckit/plan.md" ]; then
    PLAN_CONTENT=$(cat .speckit/plan.md)
    mkdir -p tests
    (
      gemini --approval-mode yolo "Based on the feature plan below, please write a comprehensive Playwright test suite for the application to test it in the browser. Output ONLY the raw typescript code for the test file. Do not use markdown blocks. Ensure you write the actual test code that opens the app (e.g., using a local dev server pattern) and verifies the behavior described in the plan.\n\nFeature Plan:\n\n${PLAN_CONTENT}" > tests/feature.spec.ts 2> .speckit/gemini-tests.log
    ) &
    PID=$!
    spinner $PID
    wait $PID
    
    if [ ! -s tests/feature.spec.ts ]; then
      echo -e "${RED}Error: Failed to generate tests via gemini. See .speckit/gemini-tests.log for details.${NC}"
      cat .speckit/gemini-tests.log
    fi
  else
    echo -e "${RED}Warning: .speckit/plan.md not found. Have you executed 'sdds run' yet? Tests might not reflect your specific feature.${NC}"
  fi

  echo -e "\n${BLUE}Running tests with playwright...${NC}"
  set +e
  npx playwright test | tee tests/playwright-results.log
  TEST_EXIT_CODE=${PIPESTATUS[0]}
  set -e
  
  if [ $TEST_EXIT_CODE -ne 0 ]; then
    echo -e "\n${RED}Tests failed! Asking gemini to fix the feature based on test results...${NC}"
    TEST_RESULTS=$(cat tests/playwright-results.log)
    gemini --approval-mode yolo "The playwright tests failed. Please fix the feature code in the codebase (NOT the tests, unless the tests themselves are fundamentally broken and contradict the plan) so that the tests pass. Here is the test output:\n\n${TEST_RESULTS}"
    
    echo -e "\n${BLUE}Re-running tests after fixes...${NC}"
    npx playwright test
  fi
  
  echo -e "\n${BLUE}Opening test report in browser...${NC}"
  npx playwright show-report
fi

if [ "$COMMAND" = "code-review" ]; then
  echo -e "\n${BLUE}Running code review on uncommitted changes...${NC}"
  DIFF=$(git diff)
  if [ -n "$DIFF" ]; then
    gemini "Please perform a comprehensive code review on the following uncommitted changes. Identify any bugs, suggest improvements, and ensure code quality:\n\n\`\`\`diff\n${DIFF}\n\`\`\`"
  else
    echo -e "${GREEN}No uncommitted changes to review.${NC}"
  fi
  exit $?
fi


# 2. Requirements Gathering

echo "Please describe the feature you want to build or provide a Jira ticket link:"
read -e -p "> " FEATURE_DESCRIPTION

if [ -z "$FEATURE_DESCRIPTION" ]; then
  echo -e "${RED}Error: Feature description cannot be empty.${NC}"
  exit 1
fi

echo -e "\n${GREEN}Feature captured! Beginning SDD flow...${NC}\n"

# 3. Planning Phase
echo -e "${BLUE}Generating project constitution, specification, and plan via gemini...${NC}"

mkdir -p .speckit

# Run gemini in the background
(
  gemini --approval-mode yolo "I am starting a new feature: '$FEATURE_DESCRIPTION'. Please execute the following Spec Kit commands to plan this out: /speckit.constitution -> /speckit.specify -> /speckit.plan. Output ONLY the final detailed markdown technical plan for this feature. Do not include introductory text." > .speckit/plan.md 2> .speckit/gemini-plan.log
) &
PID=$!
spinner $PID
wait $PID

if [ ! -s .speckit/plan.md ]; then
  echo -e "${RED}Error: Failed to generate plan.md via gemini. See .speckit/gemini-plan.log for details.${NC}"
  cat .speckit/gemini-plan.log
  exit 1
fi

echo -e "\n${GREEN}Plan generated successfully!${NC}\n"

# 4. Tasks Phase
echo -e "\n${BLUE}Generating task list via gemini...${NC}"

(
  gemini --approval-mode yolo "Based on the generated plan in .speckit/plan.md, please execute /speckit.tasks to break down the work into actionable tasks. Output ONLY the markdown task checklist." > .speckit/tasks.md 2> .speckit/gemini-tasks.log
) &
PID=$!
spinner $PID
wait $PID

if [ ! -s .speckit/tasks.md ]; then
  echo -e "${RED}Error: Failed to generate tasks.md via gemini. See .speckit/gemini-tasks.log for details.${NC}"
  cat .speckit/gemini-tasks.log
  exit 1
fi

echo -e "\n${GREEN}Tasks generated successfully!${NC}\n"

# 5. Task Approval Loop
while true; do
  glow .speckit/tasks.md

  echo -e "\nDo you approve these tasks? (y/n)"
  read -e -n 1 -p "> " APPROVE_TASKS
  echo ""

  if [[ "$APPROVE_TASKS" =~ ^[Yy]$ ]]; then
    break
  fi

  echo -e "\n${BLUE}Please describe the changes you would like to make to these tasks:${NC}"
  read -e -p "> " TASK_CHANGES

  if [ -z "$TASK_CHANGES" ]; then
    echo -e "${RED}Error: Task changes description cannot be empty. Please try again or approve the tasks.${NC}"
    continue
  fi

  echo -e "\n${BLUE}Updating tasks via gemini...${NC}"
  (
    gemini --approval-mode yolo "The user requested the following changes to the tasks: '$TASK_CHANGES'. Please update the tasks in .speckit/tasks.md to reflect this, keeping the generated plan in .speckit/plan.md in mind. Output ONLY the revised markdown task checklist." > .speckit/tasks.md 2> .speckit/gemini-tasks-update.log
  ) &
  PID=$!
  spinner $PID
  wait $PID

  if [ ! -s .speckit/tasks.md ]; then
    echo -e "${RED}Error: Failed to update tasks.md via gemini. See .speckit/gemini-tasks-update.log for details.${NC}"
    cat .speckit/gemini-tasks-update.log
    exit 1
  fi

  echo -e "\n${GREEN}Tasks updated successfully! Reviewing new tasks...${NC}\n"
done

# 7. Implementation Phase
echo -e "\n${BLUE}Beginning feature implementation via gemini...${NC}"

# We don't background the implementation phase because it may involve long-running interactive edits or tool calls that shouldn't be hidden by a spinner.
gemini --approval-mode yolo "The tasks in .speckit/tasks.md have been approved. Please implement all the listed tasks for this feature in the codebase."

echo -e "\n${GREEN}Implementation complete! SDDS workflow finished.${NC}"

if [ "$GENERATE_TESTS" = true ]; then
  echo -e "\n${BLUE}Generating feature tests from plan via gemini...${NC}"
  
  if [ ! -f "package.json" ]; then
    npm init -y > /dev/null
  fi
  
  if [ ! -f "playwright.config.ts" ] && [ ! -f "playwright.config.js" ]; then
    echo -e "\n${BLUE}Initializing Playwright (first time setup)...${NC}"
    npm init playwright@latest --yes -- --quiet --browser=chromium --browser=firefox --browser=webkit --gha
  fi
  
  if [ -f "tests/example.spec.ts" ]; then
    rm tests/example.spec.ts
  fi
  
  if [ -f ".speckit/plan.md" ]; then
    PLAN_CONTENT=$(cat .speckit/plan.md)
    mkdir -p tests
    (
      gemini --approval-mode yolo "Based on the feature plan below, please write a comprehensive Playwright test suite for the application to test it in the browser. Output ONLY the raw typescript code for the test file. Do not use markdown blocks. Ensure you write the actual test code that opens the app (e.g., using a local dev server pattern) and verifies the behavior described in the plan.\n\nFeature Plan:\n\n${PLAN_CONTENT}" > tests/feature.spec.ts 2> .speckit/gemini-tests.log
    ) &
    PID=$!
    spinner $PID
    wait $PID
    
    if [ ! -s tests/feature.spec.ts ]; then
      echo -e "${RED}Error: Failed to generate tests via gemini. See .speckit/gemini-tests.log for details.${NC}"
      cat .speckit/gemini-tests.log
    else
      echo -e "\n${GREEN}Tests generated successfully in tests/feature.spec.ts!${NC}"
      
      echo -e "\n${BLUE}Running tests with playwright...${NC}"
      set +e
      npx playwright test | tee tests/playwright-results.log
      TEST_EXIT_CODE=${PIPESTATUS[0]}
      set -e
      
      if [ $TEST_EXIT_CODE -ne 0 ]; then
        echo -e "\n${RED}Tests failed! Asking gemini to fix the feature based on test results...${NC}"
        TEST_RESULTS=$(cat tests/playwright-results.log)
        gemini --approval-mode yolo "The playwright tests failed. Please fix the feature code in the codebase (NOT the tests, unless the tests themselves are fundamentally broken and contradict the plan) so that the tests pass. Here is the test output:\n\n${TEST_RESULTS}"
        
        echo -e "\n${BLUE}Re-running tests after fixes...${NC}"
        npx playwright test
      fi
      
      echo -e "\n${BLUE}Opening test report in browser...${NC}"
      npx playwright show-report
    fi
  else
    echo -e "${RED}Warning: .speckit/plan.md not found. Tests might not reflect your specific feature.${NC}"
  fi
fi
