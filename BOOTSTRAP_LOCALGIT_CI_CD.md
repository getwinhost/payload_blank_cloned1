# Git Automation & CI/CD Workflow

## 🎯 Overview

**Fully automated Git/GitHub setup** for Payload + Next.js projects. Zero manual steps required.

**Core Principle**:

> No manual GitHub repo creation. Script creates everything automatically.

---

## 🚀 Key Components

### 1. **Smart Bootstrap** (`scripts/bootstrap-git.sh`)

- **Auto-detects** CI vs Local environment
- **Interactive prompts** (Local): Repo name, visibility, description
- **Silent mode** (CI): Uses `GITHUB_TOKEN` + `REPO_URL` env vars
- **Idempotent**: Safe to re-run (checks existing config)
- **Creates GitHub repo** if doesn't exist

### 2. **Cross-platform Wrapper** (`scripts/run-bootstrap.js`)

- **ES Module** (compatible with project's `"type": "module"`)
- **Auto-runs** on `pnpm install` via `postinstall` hook
- **Error handling** with retry logic
- **Skip option**: `SKIP_GIT_BOOTSTRAP=true`

### 3. **Build + Auto-Commit** (`scripts/build-and-commit.sh`)

- ✅ **Only commits after successful build** (`set -e` ensures exit on failure)
- 📦 **Stages all non-ignored changes** (`git add -A`)
- 📊 **Shows git status and recent commits** (as requested)
- 🕒 **Includes timestamp, branch, file count** in commit messages

### 4. **Fast Git Validation** (`.husky/pre-push`)

- 🔍 **Checks for uncommitted changes only**
- ⚠️ **Warns about missing upstream branch**
- ⚡ **Fast** (no slow build/lint operations)
- ✅ **Follows industry best practice**

### 5. **Package.json Integration**

```json
{
  "postinstall": "node scripts/run-bootstrap.js", // Auto-run
  "git:bootstrap": "./scripts/bootstrap-git.sh", // Manual trigger
  "prepare": "husky" // Husky setup
}
```

### 6. **Environment Configuration** (`.env.example`)

```bash
# GitHub Automation (optional - for CI/non-interactive)
GITHUB_TOKEN=your_personal_access_token_with_repo_scope
REPO_URL=https://github.com/your-username/your-repo.git
PRIVATE=true
SKIP_GIT_BOOTSTRAP=false
```

### 7. **Local Git Ignore**

- **Dual gitignore strategy** for clean separation:
  - `.gitignore` — shared, canonical rules (tracked in repo)
  - `.gitignore.local` — developer-specific patterns (never committed)
- **Auto-configured** during bootstrap via `git config --local core.excludesFile`
- **Use case**: IDE files (`.vscode/`, `.cursor/`), personal workspace artifacts, local env variants

---

## 🔧 Workflow

### **First-Time Setup** (Developer)

```bash
# 1. Clone/download project
# 2. Install dependencies (triggers auto-setup)
pnpm install

# ↓ Automatically:
#   • Git initialization (if needed)
#   • GitHub CLI authentication (if needed)
#   • Interactive prompts:
#     - Repository name [project-name]:
#     - Visibility: 1) Public 2) Private [1]:
#     - Description [optional]:
#     - Proceed? [Y/n]:
#   • GitHub repository creation
#   • Remote configuration
#   • push.autoSetupRemote enabled

# 3. Ready to develop!
```

### **Daily Development**

```bash
# 1. Make code changes
# 2. Build (auto-commits if build succeeds)
pnpm build

# ↓ If build succeeds:
#   • Stages all changes (except .gitignore)
#   • Creates commit with metadata
#   • Shows: git status --short
#   • Shows: git log --oneline -5

# 3. Push (fast validation)
git push

# ↓ Husky checks:
#   • No uncommitted changes? ✅
#   • Upstream configured? (warning only)
```

### **CI/Non-interactive Mode**

```bash
# Set environment variables
export GITHUB_TOKEN=your_token
export REPO_URL=https://github.com/org/repo.git
export PRIVATE=true

# Run bootstrap (silent mode)
pnpm git:bootstrap
```

---

## 📁 File Structure

```
scripts/
├── bootstrap-git.sh      # Smart GitHub setup
├── run-bootstrap.js      # Cross-platform wrapper
└── build-and-commit.sh   # Build + auto-commit

.husky/
└── pre-push             # Fast git validation

.github/workflows/
└── payload-sync.yml     # CI validation & sync

.env.example             # GitHub automation variables
```

---

## 🎯 Commit Logic

### **When commit happens:**

1. ✅ **Build succeeds** (`pnpm build:pure` exit code 0)
2. 📦 **Changes exist** (any files not in `.gitignore`)
3. ⏱️ **After build completion** (timing measured)

### **Commit includes:**

- **Message**: `chore: auto-commit after successful build`
- **Metadata**: Files changed count, branch, timestamp
- **Skip CI**: `[skip ci]` flag

### **Shows:**

```bash
git status --short
git log --oneline -5
```

---

## 🛠️ Quick Reference

| Command              | Purpose               | When               |
| -------------------- | --------------------- | ------------------ |
| `pnpm install`       | Auto Git/GitHub setup | First time only    |
| `pnpm build`         | Build + auto-commit   | After code changes |
| `pnpm git:bootstrap` | Manual bootstrap      | Anytime            |
| `git push`           | Push with validation  | After commit       |

### **Environment Variables**

| Variable             | Purpose                       | Required |
| -------------------- | ----------------------------- | -------- |
| `GITHUB_TOKEN`       | GitHub API token (repo scope) | CI mode  |
| `REPO_URL`           | GitHub repository URL         | CI mode  |
| `PRIVATE`            | Repository visibility         | Optional |
| `SKIP_GIT_BOOTSTRAP` | Skip auto-setup               | Optional |

---

## 🚨 Troubleshooting

| Issue                              | Solution                                                                           |
| ---------------------------------- | ---------------------------------------------------------------------------------- |
| **"gh CLI not found"**             | Install: `brew install gh` (macOS) or see [cli.github.com](https://cli.github.com) |
| **"Authentication failed"**        | Run `gh auth login` manually                                                       |
| **"Uncommitted changes detected"** | Commit or stash changes before push                                                |
| **CI mode fails**                  | Set `GITHUB_TOKEN` and `REPO_URL` env vars                                         |
| **Skip bootstrap**                 | `SKIP_GIT_BOOTSTRAP=true pnpm install`                                             |

---

## ✅ Success Criteria

- [x] **Zero manual GitHub repo creation**
- [x] **Fully automated first-time setup**
- [x] **Commit only after successful build**
- [x] **Fast git validation hooks**
- [x] **Cross-platform support**
- [x] **CI/Local auto-detection**
- [x] **Idempotent operations**

---

## 🔄 CI/CD Integration

### **GitHub Actions Workflow** (`.github/workflows/payload-sync.yml`)

- **Triggers**: Push to `main`, PR on schema changes
- **Validates**: TypeScript, generates Payload types/import map
- **Syncs**: Commits generated artifacts back to repo
- **Tags**: Creates version tags (`vYYYY.MM.DD-build-HHMMSS`)

### **Why no build/lint in pre-push:**

- ⏱️ **Fast**: Milliseconds vs minutes
- 🔧 **Consistent**: CI environment vs local variations
- ✅ **Reliable**: No random failures (Node version, cache, etc.)
- 🏭 **Industry standard**: Validation belongs in CI

---

**Last Updated**: 2026-01-30  
**Status**: ✅ Production Ready
