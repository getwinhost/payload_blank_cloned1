#!/usr/bin/env bash
set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}🔍 Git Configuration Check${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# ============================================
# 1. Check Git installation
# ============================================

echo -e "${YELLOW}1. Checking Git installation...${NC}"
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version | awk '{print $3}')
    echo -e "  ${GREEN}✓ Git found: ${GIT_VERSION}${NC}"
else
    echo -e "  ${RED}❌ Git not found${NC}"
    echo "    Please install Git first"
    exit 1
fi

# ============================================
# 2. Check Git repository initialization
# ============================================

echo -e "${YELLOW}2. Checking Git repository...${NC}"
if [ -d ".git" ]; then
    echo -e "  ${GREEN}✓ Git repository initialized${NC}"
    
    # Get current branch
    CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
    echo -e "  ${GREEN}  Current branch: ${CURRENT_BRANCH}${NC}"
    
    # Check if there are any commits
    if git rev-parse --verify HEAD >/dev/null 2>&1; then
        COMMIT_COUNT=$(git rev-list --count HEAD 2>/dev/null || echo "unknown")
        echo -e "  ${GREEN}  Commits in history: ${COMMIT_COUNT}${NC}"
    else
        echo -e "  ${YELLOW}⚠  No commits yet${NC}"
    fi
else
    echo -e "  ${RED}❌ Not a Git repository${NC}"
    echo "    Run: git init"
    exit 1
fi

# ============================================
# 3. Check remote configuration
# ============================================

echo -e "${YELLOW}3. Checking remote configuration...${NC}"
REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")

if [ -n "$REMOTE_URL" ]; then
    echo -e "  ${GREEN}✓ Remote 'origin' configured${NC}"
    echo -e "  ${GREEN}  URL: ${REMOTE_URL}${NC}"
    
    # Test remote connection
    echo -e "  ${YELLOW}  Testing remote connection...${NC}"
    if git ls-remote origin HEAD >/dev/null 2>&1; then
        echo -e "  ${GREEN}  ✓ Remote accessible${NC}"
    else
        echo -e "  ${RED}  ✗ Cannot connect to remote${NC}"
        echo "    Check your network connection and permissions"
    fi
else
    echo -e "  ${RED}❌ No remote 'origin' configured${NC}"
    echo "    Run: git remote add origin <url>"
    exit 1
fi

# ============================================
# 4. Check upstream branch configuration
# ============================================

echo -e "${YELLOW}4. Checking upstream branch...${NC}"
UPSTREAM=$(git rev-parse --abbrev-ref "@{u}" 2>/dev/null || echo "")

if [ -n "$UPSTREAM" ]; then
    echo -e "  ${GREEN}✓ Upstream branch configured${NC}"
    echo -e "  ${GREEN}  Upstream: ${UPSTREAM}${NC}"
    
    # Check if local is ahead/behind
    LOCAL=$(git rev-parse @)
    REMOTE=$(git rev-parse "@{u}" 2>/dev/null || echo "")
    BASE=$(git merge-base @ "@{u}" 2>/dev/null || echo "")
    
    if [ "$LOCAL" = "$REMOTE" ]; then
        echo -e "  ${GREEN}  ✓ Branch is up to date${NC}"
    elif [ "$LOCAL" = "$BASE" ]; then
        echo -e "  ${YELLOW}  ⚠ Local is behind remote${NC}"
    elif [ "$REMOTE" = "$BASE" ]; then
        echo -e "  ${YELLOW}  ⚠ Local is ahead of remote${NC}"
    else
        echo -e "  ${YELLOW}  ⚠ Branch has diverged${NC}"
    fi
else
    echo -e "  ${YELLOW}⚠ No upstream branch configured${NC}"
    echo "    Run: git push --set-upstream origin ${CURRENT_BRANCH}"
    echo "    Or enable auto-setup: git config push.autoSetupRemote true"
fi

# ============================================
# 5. Check build scripts
# ============================================

echo -e "${YELLOW}5. Checking build automation...${NC}"
if [ -f "scripts/build-and-commit.sh" ]; then
    echo -e "  ${GREEN}✓ Build script found${NC}"
    
    # Check if script is executable
    if [ -x "scripts/build-and-commit.sh" ]; then
        echo -e "  ${GREEN}  ✓ Script is executable${NC}"
    else
        echo -e "  ${YELLOW}  ⚠ Script not executable${NC}"
        echo "    Run: chmod +x scripts/build-and-commit.sh"
    fi
else
    echo -e "  ${YELLOW}⚠ Build script not found${NC}"
    echo "    Expected: scripts/build-and-commit.sh"
fi

# Check package.json scripts
if [ -f "package.json" ]; then
    if grep -q '"build"' package.json; then
        echo -e "  ${GREEN}✓ 'build' script in package.json${NC}"
    else
        echo -e "  ${YELLOW}⚠ No 'build' script in package.json${NC}"
    fi
fi

# ============================================
# 6. Check git configuration
# ============================================

echo -e "${YELLOW}6. Checking Git configuration...${NC}"
AUTO_SETUP=$(git config --local push.autoSetupRemote 2>/dev/null || echo "not set")
if [ "$AUTO_SETUP" = "true" ]; then
    echo -e "  ${GREEN}✓ push.autoSetupRemote: true${NC}"
else
    echo -e "  ${YELLOW}⚠ push.autoSetupRemote: ${AUTO_SETUP}${NC}"
    echo "    Recommended: git config --local push.autoSetupRemote true"
fi

# Check local gitignore
LOCAL_GITIGNORE=$(git config --local core.excludesFile 2>/dev/null || echo "not set")
if [ "$LOCAL_GITIGNORE" = ".gitignore.local" ]; then
    echo -e "  ${GREEN}✓ Local gitignore configured${NC}"
else
    echo -e "  ${YELLOW}⚠ Local gitignore not configured${NC}"
    echo "    Run: git config --local core.excludesFile .gitignore.local"
fi

# ============================================
# 7. Summary
# ============================================

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📋 Configuration Summary${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Status indicators
echo -e "Git Installation:     ${GREEN}✓${NC}"
echo -e "Repository:           ${GREEN}✓${NC}"
echo -e "Remote:               ${GREEN}✓${NC}"

if [ -n "$UPSTREAM" ]; then
    echo -e "Upstream:             ${GREEN}✓${NC}"
else
    echo -e "Upstream:             ${YELLOW}⚠${NC}"
fi

if [ -f "scripts/build-and-commit.sh" ]; then
    echo -e "Build Script:         ${GREEN}✓${NC}"
else
    echo -e "Build Script:         ${YELLOW}⚠${NC}"
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📝 Recommended Actions:${NC}"

if [ -z "$UPSTREAM" ]; then
    echo -e "  ${BLUE}•${NC} Set upstream: ${GREEN}git push --set-upstream origin ${CURRENT_BRANCH}${NC}"
fi

if [ "$AUTO_SETUP" != "true" ]; then
    echo -e "  ${BLUE}•${NC} Enable auto-setup: ${GREEN}git config --local push.autoSetupRemote true${NC}"
fi

echo -e "  ${BLUE}•${NC} Test build: ${GREEN}pnpm build${NC}"
echo -e "  ${BLUE}•${NC} Test push: ${GREEN}git push${NC}"
echo ""

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Check completed${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "To manually test the workflow:"
echo -e "  1. ${GREEN}pnpm build${NC}      # Builds and auto-commits"
echo -e "  2. ${GREEN}git push${NC}        # Pushes to remote"
echo ""
echo -e "${YELLOW}Note:${NC} 'git push' may fail if upstream is not set."
echo -e "      Use 'git push --set-upstream origin ${CURRENT_BRANCH}' first time."
echo ""