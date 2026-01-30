# CORE Payload + Next.js 16 Template

> **Production-grade foundation** for Payload CMS 3.73.0 + Next.js 16 (Turbopack)

This repository is a **CORE template**, not an application.
Its purpose is to provide a **clean, future-proof, zero-debt foundation** for SaaS, CMS-driven, or hybrid products.

---

## 🎯 Core Principles

1. **Payload CMS core must remain untouched**
   - No patching Payload internals
   - No custom Admin hacks
   - Only official adapters and APIs

2. **Next.js is the runtime, not the business layer**
   - Routing, rendering, and composition only
   - Business logic lives outside CORE

3. **Async-first, type-safe, warning-free**
   - Zero TypeScript errors
   - Zero runtime warnings
   - Zero deprecated APIs

4. **Foundation over opinions**
   - CORE provides scaffolding, not decisions
   - Projects extend CORE, never modify it

---

## 🧱 Architecture Overview

```
src/
├── app/
│   ├── (frontend)/           # Frontend scaffold (optional usage)
│   │   ├── layout.tsx        # Async-ready layout
│   │   ├── page.tsx          # Root page (safe default)
│   │   └── styles.css        # Frontend styles
│   ├── (payload)/            # Payload Admin (generated & isolated)
│   │   ├── admin/[[...segments]]/
│   │   ├── api/              # Payload API routes
│   │   └── layout.tsx        # Admin layout
│   └── importMap.js          # Generated for Turbopack
│
├── collections/              # Payload collections only
├── payload.config.ts         # CORE configuration
├── payload-types.ts          # Generated types
└── migrations/               # Optional, project-level only
```

---

## 🔐 Routing Rules

### Frontend Routes `(frontend)`

- Exist **only as a scaffold**
- No business logic
- No Payload queries
- No authentication decisions

Allowed:

- Async params / searchParams
- Placeholder rendering
- Safe defaults

Forbidden:

- Payload Admin access
- DB queries
- Tenant logic

### Payload Routes `(payload)`

- Fully isolated
- Auto-generated
- Never modified manually

---

## ⚙️ Next.js 16 Rules (MANDATORY)

### ✅ DO

- Use **async components** for pages and layouts
- Always `await`:
  - `params`
  - `searchParams`
  - `cookies()`
  - `headers()`

```ts
export default async function Page({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
}
```

### ❌ DON'T

- Do not treat params/searchParams as sync objects
- Do not suppress TypeScript errors
- Do not rely on legacy Next.js patterns

---

## 🐘 Database & Drizzle Rules

### CORE Defaults

- PostgreSQL only
- Drizzle via `@payloadcms/db-postgres`
- `blocksAsJSON: true`

```ts
db: postgresAdapter({
  pool: { connectionString: process.env.DATABASE_URL! },
  blocksAsJSON: true,
  push: !isProduction,
})
```

### Migration Rules

- CORE template: **no migrations required**
- Projects with existing data: migrations are mandatory
- Never auto-push schema in production projects

---

## 📦 Payload CMS Rules

### ✅ DO

- Use generated types (`payload-types.ts`)
- Keep collections minimal in CORE
- Extend collections at project level

### ❌ DON'T

- Do not modify Payload Admin UI
- Do not override internal services
- Do not couple Payload logic to frontend routing

---

## 🧠 blocksAsJSON — Non-Negotiable

- Enabled by default
- JSONB storage for blocks
- Better performance
- Stable schema over time

Never disable this for new projects.

---

## 🚦 Environment Rules

### Development

- Turbopack (default)
- Webpack only as fallback:

```bash
next dev --webpack
```

### Production

- Next.js default build
- No experimental flags

---

## ❗ What This CORE Is NOT

- ❌ Not a SaaS starter
- ❌ Not an auth system
- ❌ Not a CMS implementation
- ❌ Not a marketing site

It is a **foundation**.

---

## 🏁 Usage Model

1. Clone CORE template
2. Rename project
3. Add project-specific logic
4. Never modify CORE rules

---

## ✅ Success Criteria

A project built on this CORE must:

- Build with zero errors
- Type-check with zero warnings
- Avoid deprecated APIs
- Survive Next.js / Payload upgrades

---

## 🔧 Available Scripts

```bash
# Development
pnpm dev              # Start with Turbopack
pnpm build            # Production build
pnpm build:tag        # Build + create git tag

# Type generation
pnpm generate:types   # Generate Payload types
pnpm generate:importmap # Generate import map

# Database
pnpm payload migrate:create   # Create migration
pnpm payload migrate:apply    # Apply migrations
```

---

## 🚀 CI/CD Features

- **Auto-sync**: Types and import map sync on schema changes
- **Build tagging**: Automatic git tags on successful builds
- **Type safety**: Zero-error TypeScript requirement

---

**CORE status:** 🔒 LOCKED & PRODUCTION-READY
