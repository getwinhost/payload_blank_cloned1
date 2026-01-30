#!/usr/bin/env bash
set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}🚀 Starting build process...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Measure build time
BUILD_START_TIME=$(date +%s)

echo -e "${YELLOW}▶ Running Next.js production build...${NC}"
echo -e "${BLUE}Note: Commit will only happen if build succeeds${NC}"
echo ""

# Run build - script will exit here if build fails
pnpm build:pure

BUILD_END_TIME=$(date +%s)
BUILD_DURATION=$((BUILD_END_TIME - BUILD_START_TIME))

echo ""
echo -e "${GREEN}✅ Build completed successfully in ${BUILD_DURATION} seconds${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo -e "${BLUE}▶ Checking for changes...${NC}"

# Ensure git is available
if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ Git not found. Cannot commit changes.${NC}"
    exit 1
fi

# Add ALL changes (except those in .gitignore)
echo -e "${YELLOW}  Staging all changes (excluding .gitignore)...${NC}"
git add -A

# Check if there are any changes to commit
if git diff --cached --quiet; then
    echo -e "${GREEN}✅ No changes to commit — working tree is clean${NC}"
    echo -e "${BLUE}📊 Current status:${NC}"
    git status
    exit 0
fi

# Show what will be committed
CHANGED_COUNT=$(git diff --cached --name-only | wc -l)
CHANGED_FILES=$(git diff --cached --name-only | head -10 | tr '\n' ', ' | sed 's/, $//')

echo -e "${YELLOW}📦 Changes detected (${CHANGED_COUNT} files):${NC}"
git diff --cached --stat

if [ $CHANGED_COUNT -gt 10 ]; then
    echo -e "${YELLOW}  First 10 files: ${CHANGED_FILES}...${NC}"
else
    echo -e "${YELLOW}  Files: ${CHANGED_FILES}${NC}"
fi

# Get current branch and timestamp
BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📝 Committing changes...${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

git commit \
  -m "chore: auto-commit after successful build" \
  -m "Files changed: $CHANGED_COUNT" \
  -m "Branch: $BRANCH | Time: $TIMESTAMP" \
  -m "[skip ci]"

echo ""
echo -e "${GREEN}✅ All changes committed locally${NC}"
echo ""

# Show git status and recent commits (as requested)
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📊 Git status (git status):${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
git status --short

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📜 Recent commits (git log --oneline):${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
git log --oneline -5

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📈 Commit details:${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  Hash:    ${GREEN}$(git log -1 --format='%h')${NC}"
echo -e "  Branch:  ${GREEN}$BRANCH${NC}"
echo -e "  Files:   ${GREEN}$CHANGED_COUNT${NC}"
echo -e "  Message: ${GREEN}$(git log -1 --format='%s')${NC}"
echo -e "  Time:    ${GREEN}$TIMESTAMP${NC}"
echo ""
