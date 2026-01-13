# Web Dashboard Development Rules

## Purpose

The web dashboard is a **read-only progress view** for users to see their learning journey outside of the CLI.

## Tech Stack

- Next.js 14 (App Router)
- React 18
- Tailwind CSS
- Supabase Auth Helpers

## Pages

| Route | Component | Description |
|-------|-----------|-------------|
| `/` | `page.tsx` | Landing page with GitHub login |
| `/dashboard` | `dashboard/page.tsx` | Main progress view |

## Components

### ProgressCard

Shows summary statistics:
- Concepts learned count
- Concepts in progress count
- Overall progress percentage
- Competency scores

### SkillTree

Visual tree of concepts by category:
- Color-coded by status (green=learned, yellow=learning, gray=unknown)
- Interactive (click to see details)
- Organized by category

### ConceptList

Searchable list of all concepts:
- Filter by category
- Filter by status
- Show details on click

## Authentication

Use Supabase Auth Helpers for Next.js:

```typescript
// lib/supabase.ts
import { createClientComponentClient } from '@supabase/auth-helpers-nextjs'

export const supabase = createClientComponentClient()
```

Protect routes with middleware:

```typescript
// middleware.ts
export async function middleware(req: NextRequest) {
  const res = NextResponse.next()
  const supabase = createMiddlewareClient({ req, res })
  await supabase.auth.getSession()
  return res
}
```

## API Integration

All data comes from the FastAPI backend:

```typescript
// lib/api.ts
const API_URL = process.env.NEXT_PUBLIC_API_URL

export async function getProgress(token: string) {
  const res = await fetch(`${API_URL}/progress`, {
    headers: { Authorization: `Bearer ${token}` }
  })
  return res.json()
}
```

## Testing

### Browser Testing (Chrome Automation)

Use Chrome MCP tools to verify:
1. Login flow works
2. Dashboard renders correctly
3. Skill tree displays properly
4. Responsive design works

### Manual Testing Checklist

- [ ] Can login with GitHub
- [ ] Dashboard shows correct data
- [ ] Skill tree is interactive
- [ ] Concept list filters work
- [ ] Mobile responsive
- [ ] Error states handled

## Styling

Use Tailwind CSS:
- Consistent color scheme
- Responsive design
- Dark mode support (future)

## Don't

- Add complex business logic
- Implement features beyond read-only view
- Skip browser testing
- Ignore responsive design
- Store sensitive data client-side
