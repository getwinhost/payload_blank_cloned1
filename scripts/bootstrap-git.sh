#!/bin/bash
set -e

# ============================================
# 🚀 Git Bootstrap - Fully Automated Setup
# ============================================
# Purpose: Initialize Git, create GitHub repo, configure remotes
# Modes: Interactive (local) | Silent (CI with ENV vars)
# Idempotent: Safe to run multiple times
# ============================================

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================
# 1. Check Required CLI Tools
# ============================================

echo -e "${BLUE}🔍 Checking required CLI tools...${NC}"

# Run CLI tools check
if ! ./scripts/check-cli-tools.sh; then
    echo ""
    echo -e "${RED}❌ Please install the required CLI tools and try again.${NC}"
    exit 1
fi

# ============================================
# 2. Environment Detection
# ============================================

echo -e "${BLUE}🔍 Detecting environment...${NC}"

# Detect CI environment
IS_CI=false
if [ -n "$CI" ] || [ -n "$GITHUB_ACTIONS" ] || [ -n "$GITLAB_CI" ] || [ -n "$CIRCLECI" ]; then
    IS_CI=true
    echo -e "${GREEN}✓ CI environment detected${NC}"
fi

# Detect if already configured
IS_GIT_INITIALIZED=false
IS_REMOTE_CONFIGURED=false
CURRENT_REMOTE=""

if [ -d ".git" ]; then
    IS_GIT_INITIALIZED=true
    echo -e "${GREEN}✓ Git repository exists${NC}"
    
    CURRENT_REMOTE=$(git remote get-url origin 2>/dev/null || echo "")
    if [ -n "$CURRENT_REMOTE" ]; then
        IS_REMOTE_CONFIGURED=true
        echo -e "${GREEN}✓ Remote 'origin' exists: ${CURRENT_REMOTE}${NC}"
    fi
fi

# ============================================
# 2. Early Exit if Already Configured
# ============================================

if [ "$IS_GIT_INITIALIZED" = true ] && [ "$IS_REMOTE_CONFIGURED" = true ]; then
    echo -e "${GREEN}✅ Git is already fully configured. Nothing to do.${NC}"
    exit 0
fi

# ============================================
# 3. Initialize Git Repository
# ============================================

if [ "$IS_GIT_INITIALIZED" = false ]; then
    echo -e "${YELLOW}📦 Initializing Git repository...${NC}"
    git init
    echo -e "${GREEN}✓ Git initialized${NC}"
fi

# ============================================
# 4. Configure Git Remote
# ============================================

if [ "$IS_REMOTE_CONFIGURED" = false ]; then
    echo -e "${YELLOW}🔗 Configuring GitHub remote...${NC}"
    
    # ============================================
    # MODE 1: CI Environment (ENV Variables)
    # ============================================
    
    if [ "$IS_CI" = true ]; then
        echo -e "${BLUE}🤖 Running in CI mode (non-interactive)${NC}"
        
        # Validate required ENV vars
        if [ -z "$GITHUB_TOKEN" ] || [ -z "$REPO_URL" ]; then
            echo -e "${RED}❌ ERROR: CI mode requires GITHUB_TOKEN and REPO_URL environment variables${NC}"
            exit 1
        fi
        
        # Add remote
        git remote add origin "$REPO_URL"
        echo -e "${GREEN}✓ Remote configured: ${REPO_URL}${NC}"
        
        # Configure Git identity for CI
        git config user.name "github-actions[bot]"
        git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
        echo -e "${GREEN}✓ Git identity configured for CI${NC}"
        
    # ============================================
    # MODE 2: Local Development (Interactive)
    # ============================================
    
    else
        echo -e "${BLUE}👤 Running in interactive mode (local development)${NC}"
        
        # Check if gh CLI is available
        if ! command -v gh &> /dev/null; then
            echo -e "${RED}❌ GitHub CLI (gh) not found${NC}"
            echo -e "${YELLOW}Please install it:${NC}"
            echo -e "  macOS:   ${GREEN}brew install gh${NC}"
            echo -e "  Linux:   ${GREEN}See https://cli.github.com/manual/installation${NC}"
            echo -e "  Windows: ${GREEN}winget install GitHub.cli${NC}"
            exit 1
        fi
        
        # Check gh authentication
        if ! gh auth status &> /dev/null; then
            echo -e "${YELLOW}⚠️  GitHub CLI is not authenticated${NC}"
            echo -e "${BLUE}Starting authentication process...${NC}"
            gh auth login
        fi
        
        echo -e "${GREEN}✓ GitHub CLI authenticated${NC}"
        
        # Get project info
        PROJECT_DIR=$(basename "$(pwd)")
        
        echo ""
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BLUE}   GitHub Repository Configuration${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo ""
        
        # Ask for repository name
        read -p "$(echo -e ${YELLOW}Repository name${NC} [${GREEN}${PROJECT_DIR}${NC}]: )" REPO_NAME
        REPO_NAME=${REPO_NAME:-$PROJECT_DIR}
        
        # Ask for visibility
        echo ""
        echo -e "${YELLOW}Repository visibility:${NC}"
        echo -e "  1) ${GREEN}Public${NC}  - Anyone can see this repository"
        echo -e "  2) ${BLUE}Private${NC} - Only you and collaborators can access"
        echo ""
        read -p "$(echo -e ${YELLOW}Choose option${NC} [${GREEN}1${NC}]: )" VISIBILITY_CHOICE
        VISIBILITY_CHOICE=${VISIBILITY_CHOICE:-1}
        
        if [ "$VISIBILITY_CHOICE" = "2" ]; then
            VISIBILITY_FLAG="--private"
            VISIBILITY_TEXT="private"
        else
            VISIBILITY_FLAG="--public"
            VISIBILITY_TEXT="public"
        fi
        
        # Ask for description
        echo ""
        read -p "$(echo -e ${YELLOW}Repository description${NC} [optional]: )" REPO_DESCRIPTION
        
        # Confirmation
        echo ""
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${YELLOW}Configuration Summary:${NC}"
        echo -e "  Name:        ${GREEN}${REPO_NAME}${NC}"
        echo -e "  Visibility:  ${GREEN}${VISIBILITY_TEXT}${NC}"
        [ -n "$REPO_DESCRIPTION" ] && echo -e "  Description: ${GREEN}${REPO_DESCRIPTION}${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo ""
        
        read -p "$(echo -e ${YELLOW}Proceed with GitHub repository creation?${NC} [${GREEN}Y/n${NC}]: )" CONFIRM
        CONFIRM=${CONFIRM:-Y}
        
        if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
            echo -e "${RED}❌ Aborted by user${NC}"
            exit 1
        fi
        
        # Get GitHub organization/user
        ORG=$(gh api user --jq '.login')
        
        # Create repository on GitHub
        echo ""
        echo -e "${YELLOW}🚀 Creating GitHub repository...${NC}"
        
        CREATE_CMD="gh repo create ${REPO_NAME} --source=. --remote=origin ${VISIBILITY_FLAG}"
        [ -n "$REPO_DESCRIPTION" ] && CREATE_CMD="${CREATE_CMD} --description \"${REPO_DESCRIPTION}\""
        
        # Check if repo already exists
        if gh repo view "$ORG/$REPO_NAME" &>/dev/null; then
            echo -e "${YELLOW}⚠️  Repository '${ORG}/${REPO_NAME}' already exists on GitHub${NC}"
            echo -e "${BLUE}Linking existing repository...${NC}"
            
            REPO_URL="https://github.com/$ORG/$REPO_NAME.git"
            git remote add origin "${REPO_URL}" 2>/dev/null || git remote set-url origin "${REPO_URL}"
        else
            # Create new repo
            eval "$CREATE_CMD"
        fi
        
        echo -e "${GREEN}✓ GitHub repository configured${NC}"
    fi
fi

# ============================================
# 5. Final Git Configuration
# ============================================

echo ""
echo -e "${YELLOW}⚙️  Configuring Git...${NC}"

# Enable autoSetupRemote
git config push.autoSetupRemote true
echo -e "${GREEN}✓ push.autoSetupRemote enabled${NC}"

# Configure local gitignore support
if [ ! -f .gitignore.local ]; then
    touch .gitignore.local
fi
git config --local core.excludesFile .gitignore.local
echo -e "${GREEN}✓ Local gitignore (.gitignore.local) enabled${NC}"

# ============================================
# 6. Final Verification
# ============================================

echo ""
echo -e "${BLUE}🔍 Verifying configuration...${NC}"

# Verify Git
if [ ! -d ".git" ]; then
    echo -e "${RED}❌ Git initialization failed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Git repository${NC}"

# Verify Remote
FINAL_REMOTE=$(git remote get-url origin 2>/dev/null || echo "")
if [ -z "$FINAL_REMOTE" ]; then
    echo -e "${RED}❌ Remote configuration failed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Remote: ${FINAL_REMOTE}${NC}"

# ============================================
# 7. Success
# ============================================

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Git Bootstrap completed successfully!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}📋 Current configuration:${NC}"
echo -e "  Remote: ${GREEN}$(git remote get-url origin 2>/dev/null || 'not set')${NC}"
echo -e "  Branch: ${GREEN}$(git branch --show-current 2>/dev/null || 'n/a')${NC}"
echo ""
echo -e "${YELLOW}📝 Next steps:${NC}"
echo -e "  ${GREEN}git add . && git commit -m 'Initial commit'${NC}"
echo -e "  ${GREEN}git push${NC}"
echo ""
echo -e "${BLUE}🚀 Ready to start development!${NC}"
echo ""
