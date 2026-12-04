# InnovaSci Open Academy

Professional career programmes in computational sciences. A production-grade, cohort-based learning platform built with modern tooling.

## Overview

InnovaSci Open Academy is an academy of professional career programmes run in cohorts, powered by InnovaSci. The platform includes:

- **33 Programme Families** across 3 Domains (CLS, CMS, DAS)
- **99 Levels** (33 × 3 levels: Beginner, Intermediate, Advanced)
- **Cohort-based learning** with live sessions, recorded lessons, and hands-on projects
- **Role-based access control** with 16 staff roles and scoped permissions
- **Professional certificates** with PKI signatures and public verification

## Tech Stack

- **Database**: Supabase (PostgreSQL, Auth, Storage, Edge Functions, Realtime)
- **Frontend**: Next.js 14 on Vercel (5 apps: www, apply, learn, staff, verify)
- **Video**: Cloudflare Stream
- **Email**: Postmark
- **SMS**: Termii
- **Payments**: Paystack
- **Monitoring**: Sentry, Supabase Advisors
- **CI/CD**: GitHub Actions

## Repository Structure

```
innovasci-open-academy/
├── apps/
│   ├── www/           # Public website
│   ├── apply/         # Application portal
│   ├── learn/         # Student portal
│   ├── staff/         # Staff portal
│   └── verify/        # Certificate verification
├── packages/
│   ├── ui/            # Shared UI components & design tokens
│   ├── auth/          # Auth client/server/hooks
│   ├── schema-types/  # Database & API types
│   ├── config/        # Centralized configuration
│   ├── adapters/      # External service adapters
│   └── testing/       # Shared test utilities
├── services/
│   └── vercel-jobs/   # Heavy server functions (render, sign, export)
├── supabase/
│   ├── migrations/    # Database migrations
│   ├── seed/          # Seed data
│   ├── functions/     # Edge Functions
│   └── tests/         # pgTAP tests
├── scripts/
│   ├── bootstrap-first-admin/  # Bootstrap CLI
│   ├── seed-catalogue/         # Catalogue seeding
│   └── drift-check/            # Schema drift detection
├── infra/
│   ├── cloudflare/    # Cloudflare config
│   └── vercel/        # Vercel config
└── .github/workflows/ # CI/CD pipelines
```

## Getting Started

### Prerequisites

- Node.js 20+
- pnpm 9.1+
- Supabase CLI
- Docker (optional)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd innovasci-open-academy

# Install dependencies
pnpm install

# Copy environment variables
cp .env.example .env.local
# Edit .env.local with your values

# Start development servers
pnpm dev
```

This starts all 5 apps:

- www: http://localhost:3000
- apply: http://localhost:3001
- learn: http://localhost:3002
- staff: http://localhost:3003
- verify: http://localhost:3004

### Database Setup

```bash
# Start local Supabase
supabase start

# Run migrations
supabase db push

# Seed data
supabase db seed
```

### Bootstrap First Admin

```bash
# Run once on a trusted machine
pnpm bootstrap:first-admin --email admin@example.com --name "Admin Name"
```

## Development

### Commands

```bash
# Run all dev servers
pnpm dev

# Run specific app
pnpm dev:www
pnpm dev:apply
pnpm dev:learn
pnpm dev:staff
pnpm dev:verify

# Build all
pnpm build

# Lint
pnpm lint

# Typecheck
pnpm typecheck

# Format
pnpm format

# Test
pnpm test

# Database tests
pnpm test:db
```

### Adding a New Migration

```bash
# Create new migration
supabase migration new migration_name

# Edit the migration file in supabase/migrations/
# Then push to local
supabase db push
```

### Adding a New Edge Function

```bash
# Create function directory
mkdir -p supabase/functions/function-name

# Add index.ts and update import_map.json if needed
# Deploy locally
supabase functions serve
```

## Deployment

### Staging

Staging deployments happen automatically on push to `main` after all CI checks pass.

### Production

Production deployments require manual approval after staging is verified.

## Documentation

- [Master Prompt v1.9](./00-Master-Prompt-v1_9.docx)
- [Architecture Pack](./SM-00-Architecture-Pack.docx)
- [Sub-Master Prompts](./docs/sub-masters/)
- [Runbooks](./docs/runbooks/)
- [ADRs](./docs/adr/)

## Compliance

- WCAG 2.1 Level AA
- GDPR/NDPR ready
- SOC 2 Type 2 (Supabase)
- ISO 27001 (Supabase)

## License

Proprietary - InnovaSci Open Academy
