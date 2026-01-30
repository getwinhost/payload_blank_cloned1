#!/usr/bin/env node

/**
 * 🚀 Git Bootstrap Runner
 *
 * Purpose: Cross-platform wrapper for bootstrap-git.sh
 * Ensures script runs on Windows/macOS/Linux
 * Handles postinstall lifecycle gracefully
 */

import { execSync } from 'child_process'
import path from 'path'
import fs from 'fs'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

// ============================================
// Configuration
// ============================================

const SCRIPT_PATH = path.join(__dirname, 'bootstrap-git.sh')
const MAX_RETRIES = 1
const SKIP_ON_CI = false // Set to true if you want to skip bootstrap in CI

// ============================================
// Environment Detection
// ============================================

const isCI = Boolean(
  process.env.CI || process.env.GITHUB_ACTIONS || process.env.GITLAB_CI || process.env.CIRCLECI,
)

const isWindows = process.platform === 'win32'

// ============================================
// Skip Conditions
// ============================================

// Skip if explicitly disabled
if (process.env.SKIP_GIT_BOOTSTRAP === 'true') {
  console.log('⏭️  Git bootstrap skipped (SKIP_GIT_BOOTSTRAP=true)')
  process.exit(0)
}

// Skip in CI if configured
if (isCI && SKIP_ON_CI) {
  console.log('⏭️  Git bootstrap skipped in CI environment')
  process.exit(0)
}

// ============================================
// Script Validation
// ============================================

if (!fs.existsSync(SCRIPT_PATH)) {
  console.error(`❌ Error: Bootstrap script not found at ${SCRIPT_PATH}`)
  process.exit(1)
}

// Make script executable (Unix-like systems)
if (!isWindows) {
  try {
    fs.chmodSync(SCRIPT_PATH, '755')
  } catch (error) {
    console.warn(`⚠️  Warning: Could not make script executable: ${error.message}`)
  }
}

// ============================================
// Execute Bootstrap Script
// ============================================

function runBootstrap(attempt = 1) {
  try {
    console.log(`\n${'='.repeat(50)}`)
    console.log('🚀 Starting Git Bootstrap...')
    console.log(`${'='.repeat(50)}\n`)

    // Determine shell command
    let command
    if (isWindows) {
      // Windows: Use Git Bash or WSL
      if (fs.existsSync('C:\\Program Files\\Git\\bin\\bash.exe')) {
        command = `"C:\\Program Files\\Git\\bin\\bash.exe" "${SCRIPT_PATH}"`
      } else {
        console.error('❌ Git Bash not found. Please install Git for Windows.')
        process.exit(1)
      }
    } else {
      // Unix-like: Direct bash execution
      command = `bash "${SCRIPT_PATH}"`
    }

    // Execute with proper options
    execSync(command, {
      stdio: 'inherit', // Show script output in real-time
      cwd: process.cwd(),
      env: {
        ...process.env,
        FORCE_COLOR: '1', // Enable colors in CI
      },
    })

    console.log('\n✅ Git bootstrap completed successfully!\n')
    process.exit(0)
  } catch (error) {
    // Handle script errors
    if (error.status === 0) {
      // Success (should not reach here, but just in case)
      process.exit(0)
    }

    // Check if it's a user cancellation
    if (error.status === 1 && error.message.includes('Aborted by user')) {
      console.log('\n⏭️  Bootstrap cancelled by user')
      process.exit(0)
    }

    // Retry logic
    if (attempt < MAX_RETRIES) {
      console.error(`\n⚠️  Bootstrap failed (attempt ${attempt}/${MAX_RETRIES}). Retrying...\n`)
      return runBootstrap(attempt + 1)
    }

    // Final failure
    console.error('\n❌ Git bootstrap failed after maximum retries')
    console.error('Error details:', error.message)

    // In CI, fail the build
    if (isCI) {
      process.exit(1)
    }

    // In local development, show helpful message
    console.log('\n💡 You can manually run bootstrap later with:')
    console.log('   npm run git:bootstrap')
    console.log('   or')
    console.log('   pnpm git:bootstrap\n')

    // Don't fail postinstall in local development
    process.exit(0)
  }
}

// ============================================
// Main Execution
// ============================================

runBootstrap()
