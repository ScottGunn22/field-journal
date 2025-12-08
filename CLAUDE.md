# CLAUDE.md - AI Assistant Guidelines for Field Report Hub

## Project Overview

Field Report Hub is a personal field journal web application for logging outdoor activities (fishing, photography, hiking, camping, etc.) with location tracking, weather data, and progress visualization. It's designed as a privacy-first application where all data stays in the user's personal Cloudflare account.

**Repository:** https://github.com/ScottGunn22/field-journal

## Tech Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Next.js | 15.5.4 | Framework with App Router |
| React | 19.2.0 | UI Library |
| TypeScript | 5.9.3 | Type safety (strict mode) |
| Tailwind CSS | 4.1.14 | Styling |
| Cloudflare D1 | - | SQLite database |
| Cloudflare Pages | - | Deployment platform |
| Wrangler | 4.42.0 | Cloudflare CLI (dev dependency) |

**Node.js Requirement:** 18+

## Project Structure

```
field-journal/
├── app/                          # Next.js App Router
│   ├── api/                      # API routes (Edge Runtime)
│   │   └── reports/
│   │       ├── route.ts          # GET/POST /api/reports
│   │       └── [id]/route.ts     # GET/PUT/DELETE /api/reports/:id
│   ├── map/page.tsx              # Map view (placeholder)
│   ├── reports/
│   │   ├── page.tsx              # Timeline/list view
│   │   └── new/page.tsx          # New report form (client component)
│   ├── globals.css               # Tailwind + CSS variables
│   ├── layout.tsx                # Root layout with Navigation
│   └── page.tsx                  # Home dashboard
├── components/
│   └── Navigation.tsx            # Nav bar (client component)
├── lib/
│   ├── db.ts                     # D1 database types and getDb()
│   └── utils.ts                  # Utility functions (cn, formatDate)
├── schema/
│   └── schema.sql                # Database schema definitions
├── wrangler.toml                 # Cloudflare configuration
├── tailwind.config.ts            # Tailwind configuration
├── tsconfig.json                 # TypeScript config (strict)
├── next.config.js                # Next.js config
├── README.md                     # Setup documentation
└── spec.md                       # Full feature specification
```

## Development Commands

```bash
# Development
npm run dev                    # Start dev server at localhost:3000
npm run build                  # Production build
npm run start                  # Start production server
npm run lint                   # Run Next.js linting

# Database (Cloudflare D1)
npx wrangler d1 create field-reports-db                              # Create database
npx wrangler d1 execute field-reports-db --local --file=./schema/schema.sql  # Init schema (local)
npx wrangler d1 execute field-reports-db --file=./schema/schema.sql  # Init schema (production)

# Deployment
npx wrangler pages deploy      # Deploy to Cloudflare Pages
```

## Key Conventions

### 1. Edge Runtime for API Routes

All API routes MUST use Edge Runtime for Cloudflare Workers compatibility:

```typescript
// REQUIRED at top of every API route file
export const runtime = 'edge';
```

### 2. Client Components

Minimize client components. Only use `'use client'` directive when necessary:
- Components using React hooks (useState, useEffect, usePathname)
- Components with event handlers
- Interactive forms

Currently client components:
- `components/Navigation.tsx` (uses `usePathname`)
- `app/reports/new/page.tsx` (form state management)

### 3. Database Access Pattern

D1 database is accessed via Cloudflare bindings injected through globalThis:

```typescript
import { getDb } from '@/lib/db';

// In API route handler
export async function GET() {
  const db = getDb();
  const results = await db.prepare('SELECT * FROM reports').all();
  return Response.json({ reports: results.results });
}
```

### 4. TypeScript Interfaces

Use the interfaces defined in `lib/db.ts`:

```typescript
export interface Report {
  id: number;
  title: string;
  date: string;
  latitude?: number;
  longitude?: number;
  location_name?: string;
  temperature?: number;
  weather_conditions?: string;
  wind_speed?: number;
  notes?: string;
  tags?: string;  // JSON array stored as string
  created_at: string;
  updated_at: string;
}

export interface Catch { /* fishing catch data */ }
export interface Photo { /* photo with EXIF data */ }
```

### 5. Path Aliases

Use `@/` prefix for imports from project root:

```typescript
import { cn, formatDate } from '@/lib/utils';
import { Report, getDb } from '@/lib/db';
import Navigation from '@/components/Navigation';
```

### 6. Styling Conventions

- Use Tailwind CSS utility classes
- Use `cn()` utility for conditional classes (from `lib/utils.ts`)
- CSS variables for theming (defined in `globals.css`)
- Dark mode support via CSS variables

```typescript
import { cn } from '@/lib/utils';

<div className={cn(
  'px-4 py-2 rounded',
  isActive && 'bg-blue-500 text-white',
  !isActive && 'bg-gray-200'
)} />
```

### 7. API Response Format

Consistent JSON response structure:

```typescript
// Success
return Response.json({ success: true, report: data });
return Response.json({ success: true, reports: data });

// Error
return Response.json({ success: false, error: 'Error message' }, { status: 400 });
```

## Database Schema

Three main tables with relationships:

### reports (Main Entity)
- Primary field report data
- Tags stored as JSON string array

### catches (Child of reports)
- Fishing catch logs
- Foreign key: `report_id` references `reports(id)` ON DELETE CASCADE

### photos (Child of reports)
- Photo storage with EXIF metadata
- Foreign key: `report_id` references `reports(id)` ON DELETE CASCADE

See `schema/schema.sql` for full definitions.

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/reports` | List all reports (supports `?tag=` filter) |
| POST | `/api/reports` | Create new report |
| GET | `/api/reports/[id]` | Get report with catches and photos |
| PUT | `/api/reports/[id]` | Update report |
| DELETE | `/api/reports/[id]` | Delete report (cascades to children) |

## Current Implementation Status

### Completed (MVP Phase 1)
- [x] Project structure with Next.js + Cloudflare setup
- [x] D1 database schema
- [x] Basic CRUD API for reports
- [x] Home dashboard layout
- [x] Navigation component
- [x] New report form
- [x] Timeline/list view page structure

### In Progress / Planned
- [ ] Connect UI to API (fetch and display reports)
- [ ] Individual report view page (`/reports/[id]`)
- [ ] Fishing catch management (catches table CRUD)
- [ ] Photo upload with EXIF extraction
- [ ] Interactive map view (Leaflet + OpenStreetMap)
- [ ] Timeline filtering and search
- [ ] Dashboard statistics from real data
- [ ] Export functionality

## Important Files to Know

| File | Purpose |
|------|---------|
| `lib/db.ts` | Database types, `getDb()` function |
| `lib/utils.ts` | `cn()` classname utility, date formatters |
| `schema/schema.sql` | Database schema - modify here for schema changes |
| `wrangler.toml` | Cloudflare config, D1 binding |
| `spec.md` | Full feature specification and roadmap |

## Working with This Codebase

### Adding a New Page

1. Create file in `app/` directory following Next.js App Router conventions
2. Use server components by default
3. Add `'use client'` only if needed
4. Update Navigation component if needed

### Adding a New API Route

1. Create route file in `app/api/` directory
2. Add `export const runtime = 'edge';` at top
3. Import `getDb` from `@/lib/db`
4. Follow consistent response format
5. Handle errors appropriately

### Modifying Database Schema

1. Update `schema/schema.sql`
2. Update TypeScript interfaces in `lib/db.ts`
3. Re-run schema initialization locally:
   ```bash
   npx wrangler d1 execute field-reports-db --local --file=./schema/schema.sql
   ```

### Adding Components

1. Create in `components/` directory
2. Use TypeScript with proper prop types
3. Use Tailwind for styling
4. Keep components focused and reusable

## Common Patterns

### Form Handling (Client Component)

```typescript
'use client';

import { useState } from 'react';

export default function FormPage() {
  const [formData, setFormData] = useState({ title: '', date: '' });
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    const response = await fetch('/api/reports', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(formData),
    });

    if (response.ok) {
      // Handle success
    }
    setLoading(false);
  };

  return <form onSubmit={handleSubmit}>...</form>;
}
```

### API Route Handler

```typescript
import { getDb, Report } from '@/lib/db';

export const runtime = 'edge';

export async function GET(request: Request) {
  try {
    const db = getDb();
    const { results } = await db
      .prepare('SELECT * FROM reports ORDER BY date DESC')
      .all<Report>();

    return Response.json({ success: true, reports: results });
  } catch (error) {
    return Response.json(
      { success: false, error: 'Failed to fetch reports' },
      { status: 500 }
    );
  }
}
```

## Environment Notes

- **Local Development:** Uses Wrangler for D1 simulation, data stored in `.wrangler/state/`
- **Production:** Cloudflare Pages with D1 bindings
- **No `.env` files needed** for basic development - D1 bindings are configured in `wrangler.toml`

## Testing

No testing framework is currently configured. When adding tests, consider:
- Vitest (lightweight, Vite-compatible)
- Jest + React Testing Library (comprehensive)

## Things to Avoid

1. **Don't** use Node.js-specific APIs in API routes (must be Edge Runtime compatible)
2. **Don't** store sensitive data - this is a personal journal app
3. **Don't** add external analytics or tracking (privacy-first design)
4. **Don't** use `'use client'` unless absolutely necessary
5. **Don't** make database schema changes without updating TypeScript interfaces

## Reference Documentation

- [Next.js App Router](https://nextjs.org/docs/app)
- [Cloudflare D1](https://developers.cloudflare.com/d1/)
- [Cloudflare Pages](https://developers.cloudflare.com/pages/)
- [Tailwind CSS](https://tailwindcss.com/docs)
- [Wrangler CLI](https://developers.cloudflare.com/workers/wrangler/)
