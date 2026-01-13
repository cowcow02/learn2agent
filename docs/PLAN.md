# Learn2Agent - Implementation Plan

**Product:** learn2agent.ai
**Repo:** `learn2agent` (monorepo)

## Overview

Build a learning-first AI coding assistant that assesses user knowledge before executing tasks, teaches missing concepts, and tracks learning progress over time.

**Mission:** AI agents build code → but users should *learn* from them. Bridge the gap between "AI does it" and "I understand it".

**Stack:**
- Backend: Python + FastAPI
- Database: Supabase (PostgreSQL)
- MCP: Local STDIO server
- Skill: Claude Code skill
- Web: Next.js dashboard

---

## Architecture

**Key Insight**: The coding agent (Claude Code) handles concept extraction and assessment evaluation. No separate AI API calls needed. FastAPI backend serves both MCP and web dashboard.

```
┌─────────────────────────────────────────────────────────┐
│                    Supabase (Cloud DB)                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────┐  │
│  │ profiles │  │ concepts │  │ learning_progress    │  │
│  └──────────┘  └──────────┘  └──────────────────────┘  │
└─────────────────────────┬───────────────────────────────┘
                          │
                    Supabase Client
                          │
┌─────────────────────────┴───────────────────────────────┐
│              FastAPI Backend (localhost:8000)            │
│  - Central API for all data operations                   │
│  - GitHub OAuth integration                              │
│  - Serves both MCP server and web dashboard              │
└────────────┬────────────────────────────┬───────────────┘
             │                            │
        HTTP API                     HTTP API
             │                            │
┌────────────┴────────────┐  ┌────────────┴───────────────┐
│    MCP Server (STDIO)    │  │   Next.js Web Dashboard    │
│  - Thin client to API    │  │  - Progress visualization  │
│  - Called by Claude Code │  │  - Skill tree view         │
│  - Data layer only       │  │  - Competency scores       │
└────────────┬─────────────┘  └──────────────────────────-─┘
             │
        MCP Protocol
             │
┌────────────┴─────────────────────────────────────────────┐
│              Claude Code + Skill                          │
│  - Skill defines workflow & prompts                       │
│  - Agent does concept extraction (no AI API needed!)      │
│  - Agent evaluates user responses (no AI API needed!)     │
└──────────────────────────────────────────────────────────┘
```

**Why this architecture:**
- FastAPI = single source of truth for data operations
- MCP server = thin client, just forwards to API
- Web dashboard = read-only progress view (MVP)
- No separate AI API key required (agent does analysis)

---

## Project Structure (Monorepo)

```
learn2agent/
├── apps/
│   ├── backend/                  # FastAPI backend
│   │   ├── app/
│   │   │   ├── __init__.py
│   │   │   ├── main.py          # FastAPI entry point
│   │   │   ├── config.py        # Settings + env loading
│   │   │   ├── database.py      # Supabase client
│   │   │   ├── auth.py          # GitHub OAuth logic
│   │   │   ├── models.py        # Pydantic models
│   │   │   └── routers/
│   │   │       ├── __init__.py
│   │   │       ├── auth.py      # Login/logout endpoints
│   │   │       ├── profile.py   # Profile CRUD
│   │   │       ├── concepts.py  # Concept endpoints
│   │   │       └── progress.py  # Progress tracking
│   │   ├── tests/                # TDD tests (write first!)
│   │   │   ├── __init__.py
│   │   │   ├── conftest.py      # Test fixtures
│   │   │   ├── test_auth.py
│   │   │   ├── test_profile.py
│   │   │   ├── test_concepts.py
│   │   │   └── test_progress.py
│   │   ├── AGENTS.md            # Backend dev rules (TDD!)
│   │   ├── requirements.txt
│   │   └── .env.example
│   ├── mcp-server/               # MCP server (thin client)
│   │   ├── src/
│   │   │   ├── __init__.py
│   │   │   ├── server.py        # MCP STDIO entry point
│   │   │   ├── config.py        # Backend URL config
│   │   │   ├── api_client.py    # HTTP client to backend
│   │   │   └── tools/
│   │   │       ├── __init__.py
│   │   │       ├── auth.py      # Login tool
│   │   │       ├── profile.py   # Profile tools
│   │   │       ├── concepts.py  # Concept tools
│   │   │       └── progress.py  # Progress tools
│   │   ├── AGENTS.md            # MCP server dev rules
│   │   ├── requirements.txt
│   │   └── .env.example
│   └── web/                      # Next.js dashboard
│       ├── src/
│       │   ├── app/
│       │   │   ├── layout.tsx
│       │   │   ├── page.tsx     # Landing/login
│       │   │   └── dashboard/
│       │   │       └── page.tsx # Main dashboard
│       │   ├── components/
│       │   │   ├── SkillTree.tsx
│       │   │   ├── ProgressCard.tsx
│       │   │   └── ConceptList.tsx
│       │   └── lib/
│       │       └── api.ts       # Backend API client
│       ├── AGENTS.md            # Frontend dev rules
│       ├── package.json
│       └── .env.example
├── packages/
│   └── skill/                    # Claude Code skill
│       └── SKILL.md
├── infra/
│   └── supabase/
│       └── migrations/
│           └── 001_initial_schema.sql
├── data/
│   └── seed_concepts.json        # Initial concept definitions
├── scripts/
│   ├── setup.sh                  # One-line setup
│   └── seed_concepts.py          # Seed concept database
├── docs/
│   ├── PLAN.md                   # This implementation plan
│   ├── ARCHITECTURE.md           # Architecture overview
│   └── CONTRIBUTING.md           # Contribution guide
├── .github/
│   ├── workflows/                # CI/CD pipelines
│   └── ISSUE_TEMPLATE/           # Issue templates
├── docker-compose.yml            # Local dev orchestration
├── .gitignore
└── README.md                     # Repo root readme (includes all practices)
```

---

## Implementation Steps

### Phase 1: Supabase Setup

**1.1 Create Supabase project**
- Create new project at supabase.com
- Get project URL and anon key
- Enable GitHub OAuth provider in Authentication settings

**1.2 Enable GitHub OAuth**
1. Go to Authentication > Providers > GitHub
2. Create GitHub OAuth App at github.com/settings/developers
3. Set callback URL: `https://<project>.supabase.co/auth/v1/callback`
4. Copy Client ID and Secret to Supabase

**1.3 Database schema**

```sql
-- profiles: User learning profiles (linked to Supabase auth)
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  github_username TEXT,
  display_name TEXT,
  self_reported_level TEXT DEFAULT 'junior',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  calibration_complete BOOLEAN DEFAULT FALSE,
  metadata JSONB DEFAULT '{}'
);

-- concepts: Knowledge graph of concepts
CREATE TABLE concepts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT UNIQUE NOT NULL,
  category TEXT NOT NULL,
  description TEXT,
  prerequisites TEXT[] DEFAULT '{}',
  difficulty INTEGER DEFAULT 1,
  teaching_content TEXT,
  assessment_questions JSONB DEFAULT '[]'
);

-- learning_progress: User's progress on each concept
CREATE TABLE learning_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  concept_id UUID REFERENCES concepts(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'unknown', -- unknown, learning, learned
  attempts INTEGER DEFAULT 0,
  last_assessed TIMESTAMPTZ,
  last_correct TIMESTAMPTZ,
  notes TEXT,
  UNIQUE(profile_id, concept_id)
);

-- competencies: User's 5 core competencies
CREATE TABLE competencies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE UNIQUE,
  clear_articulation INTEGER DEFAULT 0,
  plan_review INTEGER DEFAULT 0,
  implementation_comprehension INTEGER DEFAULT 0,
  verification INTEGER DEFAULT 0,
  tradeoff_reasoning INTEGER DEFAULT 0,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE learning_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE competencies ENABLE ROW LEVEL SECURITY;

-- Users can only access their own data
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can view own progress" ON learning_progress
  FOR ALL USING (profile_id = auth.uid());

CREATE POLICY "Users can view own competencies" ON competencies
  FOR ALL USING (profile_id = auth.uid());

-- Anyone can read concepts (public knowledge base)
ALTER TABLE concepts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Concepts are public" ON concepts FOR SELECT TO PUBLIC USING (true);

-- Create indexes
CREATE INDEX idx_progress_profile ON learning_progress(profile_id);
CREATE INDEX idx_progress_status ON learning_progress(status);
CREATE INDEX idx_concepts_category ON concepts(category);
CREATE INDEX idx_concepts_name ON concepts(name);
```

**1.4 Auto-create profile on signup**

```sql
-- Function to create profile on user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, github_username, display_name)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'user_name',
    NEW.raw_user_meta_data->>'full_name'
  );

  INSERT INTO competencies (profile_id)
  VALUES (NEW.id);

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger on auth.users insert
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();
```

**1.5 Seed initial concepts**

Seed ~20 foundational concepts across categories:
- `authentication`: jwt, oauth, session_management, password_hashing
- `api`: rest_api, http_methods, status_codes, api_design
- `database`: sql_basics, orm, migrations, indexing
- `concurrency`: race_condition, async_await, deadlock
- `architecture`: mvc, dependency_injection, separation_of_concerns

---

### Phase 2: FastAPI Backend

**2.1 Core setup**

```python
# backend/app/main.py
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routers import auth, profile, concepts, progress

app = FastAPI(title="AI Learning Mode API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],  # Next.js dev
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, prefix="/auth", tags=["Auth"])
app.include_router(profile.router, prefix="/profile", tags=["Profile"])
app.include_router(concepts.router, prefix="/concepts", tags=["Concepts"])
app.include_router(progress.router, prefix="/progress", tags=["Progress"])
```

**2.2 API Endpoints**

| Endpoint | Method | Description | Auth |
|----------|--------|-------------|------|
| `/auth/login` | GET | Initiate GitHub OAuth | No |
| `/auth/callback` | GET | OAuth callback | No |
| `/auth/me` | GET | Get current user | Yes |
| `/auth/logout` | POST | Logout | Yes |
| `/profile` | GET | Get profile + competencies | Yes |
| `/profile` | PATCH | Update profile | Yes |
| `/concepts` | GET | List all concepts | No |
| `/concepts/{name}` | GET | Get concept details | No |
| `/progress` | GET | Get user's learning progress | Yes |
| `/progress/{concept}` | PATCH | Update concept status | Yes |
| `/progress/report` | GET | Get summary stats | Yes |

**2.3 Auth implementation**

```python
# backend/app/auth.py
# Uses Supabase Auth with GitHub OAuth
# Returns JWT token for session management
# MCP server and web dashboard both use same auth flow
```

**2.4 Database client**

```python
# backend/app/database.py
from supabase import create_client
from app.config import settings

supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_KEY)
```

---

### Phase 3: MCP Server

**3.1 Server entry point (thin client to backend)**

```python
# mcp-server/src/server.py
import asyncio
from mcp.server import Server
from mcp.server.stdio import stdio_server
from .tools import auth, profile, concepts, progress

server = Server("learning-mode")

# Register all tools
auth.register(server)
profile.register(server)
concepts.register(server)
progress.register(server)

async def main():
    async with stdio_server() as (read_stream, write_stream):
        await server.run(read_stream, write_stream)

if __name__ == "__main__":
    asyncio.run(main())
```

**3.2 MCP Tools (forwards to backend API)**

| Tool | Description | Backend Endpoint |
|------|-------------|------------------|
| `login` | Initiate GitHub OAuth | `GET /auth/login` |
| `get_profile` | Get profile + competencies | `GET /profile` |
| `update_profile` | Update profile fields | `PATCH /profile` |
| `list_concepts` | Get all concepts | `GET /concepts` |
| `get_concept` | Get concept details | `GET /concepts/{name}` |
| `get_user_progress` | Get learning progress | `GET /progress` |
| `update_concept_status` | Update concept status | `PATCH /progress/{concept}` |
| `get_progress_report` | Get summary stats | `GET /progress/report` |

**3.3 API client**

```python
# mcp-server/src/api_client.py
import httpx
from .config import BACKEND_URL

class APIClient:
    def __init__(self):
        self.token = None  # Loaded from ~/.learning-mode/token

    async def get(self, path: str):
        async with httpx.AsyncClient() as client:
            return await client.get(
                f"{BACKEND_URL}{path}",
                headers={"Authorization": f"Bearer {self.token}"}
            )
```

**Note**: MCP server has no AI logic. The skill instructs Claude Code to:
1. Call MCP tools to retrieve/store data
2. Use its own intelligence to formulate questions
3. Evaluate user responses directly
4. Call MCP tools to update progress

---

### Phase 4: Web Dashboard (Next.js)

**4.1 Pages**

| Page | Route | Description |
|------|-------|-------------|
| Landing | `/` | Login with GitHub button |
| Dashboard | `/dashboard` | Main progress view |

**4.2 Dashboard components**

```typescript
// web/src/components/ProgressCard.tsx
// Shows: concepts learned, in progress, competency scores

// web/src/components/SkillTree.tsx
// Visual tree of concepts by category
// Color-coded: green=learned, yellow=learning, gray=unknown

// web/src/components/ConceptList.tsx
// Searchable list of all concepts with status
```

**4.3 API integration**

```typescript
// web/src/lib/api.ts
const API_URL = process.env.NEXT_PUBLIC_API_URL;

export async function getProgress(token: string) {
  const res = await fetch(`${API_URL}/progress`, {
    headers: { Authorization: `Bearer ${token}` }
  });
  return res.json();
}
```

---

### Phase 5: Claude Code Skill

**5.1 Skill location**

```
~/.claude/skills/learn2agent/
  SKILL.md
```

**5.2 Skill content (SKILL.md)**

```markdown
---
name: learn2agent
description: Use when starting any coding task - assesses user knowledge of relevant concepts before implementation, teaches missing concepts, tracks learning progress
---

# Learn2Agent

## Overview

Before executing coding tasks, assess the user's understanding of relevant concepts. Teach what's missing. Track progress over time.

**Mission:** AI agents build code → but users should *learn* from them.

## Workflow

[Flowchart showing: task → check auth → load profile → extract concepts → assess unknowns → teach → proceed]

## When Active

This skill activates for ALL coding tasks. It runs before normal implementation.

## Core Flow

1. **Check Auth**: Call `get_profile`. If 401, call `login` to authenticate via GitHub
2. **Load Profile**: Get user's current learning state and competencies
3. **Extract Concepts**: YOU (the agent) analyze the task and identify relevant concepts
4. **Lookup Concepts**: Call `list_concepts` to get known concepts from database
5. **Check Progress**: Call `get_user_progress` to see which concepts user knows
6. **Assess Unknowns**: For each unknown concept relevant to task:
   - Ask: "Before we proceed, can you explain [concept] to me?"
   - Wait for user response
   - YOU evaluate the response (no API needed)
   - If incorrect/partial: show teaching content from `get_concept`
   - Call `update_concept_status` with result
7. **Proceed**: Continue with normal implementation

## Assessment Protocol

When assessing user explanations:
- Look for key understanding indicators, not perfect definitions
- "Partial" = understands basics but missing important aspects
- "Learned" = demonstrates practical understanding
- Always provide encouraging, constructive feedback

## New User Onboarding

If `get_profile` returns no profile or 401:
1. Call `login` to authenticate via GitHub
2. Welcome message explaining learning mode
3. Ask experience level (beginner/junior/mid/senior)
4. Call `update_profile` to save level

## Slash Commands

- `/learning-progress` - Call `get_progress_report`, display results
- `/learning-skip` - Skip assessment for current task only
- `/learning-quiz` - Quiz user on random learned concepts

## Teaching Format

When teaching (from `get_concept` teaching_content):
- Keep it contextual (relate to their current task)
- Keep it concise (1-2 paragraphs)
- Keep it practical (show how it applies here)
```

---

### Phase 6: Integration & Testing

**6.1 Local setup script**

```bash
#!/bin/bash
# scripts/setup.sh

# 1. Backend setup
cd apps/backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
echo "Edit apps/backend/.env with your Supabase credentials"

# 2. MCP server setup
cd ../mcp-server
pip install -r requirements.txt
cp .env.example .env

# 3. Web dashboard setup
cd ../web
npm install
cp .env.example .env.local

# 4. Run migrations
echo "Run infra/supabase/migrations/001_initial_schema.sql in Supabase SQL editor"

# 5. Seed concepts
cd ../../..
python scripts/seed_concepts.py

# 6. Install skill
mkdir -p ~/.claude/skills/learn2agent
cp packages/skill/SKILL.md ~/.claude/skills/learn2agent/
```

**6.2 Running locally**

```bash
# Terminal 1: Backend API
cd apps/backend && uvicorn app.main:app --reload --port 8000

# Terminal 2: Web dashboard
cd apps/web && npm run dev  # runs on :3000

# Terminal 3: MCP server started automatically by Claude Code
```

**6.3 Claude Code configuration**

Add to `~/.claude.json`:
```json
{
  "mcpServers": {
    "learn2agent": {
      "command": "python",
      "args": ["/absolute/path/to/learn2agent/apps/mcp-server/src/server.py"],
      "env": {
        "BACKEND_URL": "http://localhost:8000"
      }
    }
  }
}
```

---

## Verification Plan

### Test 1: Backend API
1. Start backend: `uvicorn app.main:app --reload`
2. Visit `http://localhost:8000/docs` - Swagger UI should load
3. Test `/concepts` endpoint - should return seeded concepts
4. Test `/auth/login` - should redirect to GitHub OAuth

### Test 2: GitHub OAuth Flow
1. Visit `http://localhost:8000/auth/login`
2. Complete GitHub login
3. Verify: Redirected back with token
4. Check Supabase: User created in auth.users, profile in profiles

### Test 3: MCP Server
1. Start Claude Code with MCP configured
2. Ask: "What learning tools do I have?"
3. Verify: Agent lists learning-mode MCP tools
4. Call `get_profile` via agent
5. Verify: Returns profile data or prompts login

### Test 4: Skill Assessment Flow
1. Ask Claude Code: "Help me add JWT authentication"
2. Verify: Skill activates, checks profile
3. Verify: Agent identifies "jwt" as relevant concept
4. Verify: Asked to explain JWT
5. Provide partial explanation
6. Verify: Teaching content displayed
7. Check Supabase: learning_progress updated

### Test 5: Progress Tracking
1. Run `/learning-progress` in Claude Code
2. Verify: Progress report displayed
3. Check: Shows concepts learned, in-progress, competencies

### Test 6: Web Dashboard
1. Start web: `npm run dev`
2. Visit `http://localhost:3000`
3. Click "Login with GitHub"
4. Verify: Dashboard shows progress from CLI session
5. Verify: Skill tree visualization works

### Test 7: Returning User
1. Exit and restart Claude Code
2. Ask question involving previously-learned concept
3. Verify: No re-assessment for learned concepts
4. Verify: New concepts still trigger assessment

---

## Files to Create

### Backend (apps/backend/)
| File | Purpose | Priority |
|------|---------|----------|
| `apps/backend/app/__init__.py` | Package init | P0 |
| `apps/backend/app/main.py` | FastAPI entry point | P0 |
| `apps/backend/app/config.py` | Settings + env | P0 |
| `apps/backend/app/database.py` | Supabase client | P0 |
| `apps/backend/app/auth.py` | GitHub OAuth logic | P0 |
| `apps/backend/app/models.py` | Pydantic models | P0 |
| `apps/backend/app/routers/__init__.py` | Router init | P0 |
| `apps/backend/app/routers/auth.py` | Auth endpoints | P0 |
| `apps/backend/app/routers/profile.py` | Profile endpoints | P0 |
| `apps/backend/app/routers/concepts.py` | Concept endpoints | P0 |
| `apps/backend/app/routers/progress.py` | Progress endpoints | P0 |
| `apps/backend/requirements.txt` | Python deps | P0 |
| `apps/backend/.env.example` | Env template | P0 |

### MCP Server (apps/mcp-server/)
| File | Purpose | Priority |
|------|---------|----------|
| `apps/mcp-server/src/__init__.py` | Package init | P0 |
| `apps/mcp-server/src/server.py` | MCP entry point | P0 |
| `apps/mcp-server/src/config.py` | Backend URL config | P0 |
| `apps/mcp-server/src/api_client.py` | HTTP client | P0 |
| `apps/mcp-server/src/tools/__init__.py` | Tools init | P0 |
| `apps/mcp-server/src/tools/auth.py` | Login tool | P0 |
| `apps/mcp-server/src/tools/profile.py` | Profile tools | P0 |
| `apps/mcp-server/src/tools/concepts.py` | Concept tools | P0 |
| `apps/mcp-server/src/tools/progress.py` | Progress tools | P0 |
| `apps/mcp-server/requirements.txt` | Python deps | P0 |
| `apps/mcp-server/.env.example` | Env template | P0 |

### Web Dashboard (apps/web/)
| File | Purpose | Priority |
|------|---------|----------|
| `apps/web/src/app/layout.tsx` | Root layout | P1 |
| `apps/web/src/app/page.tsx` | Landing page | P1 |
| `apps/web/src/app/dashboard/page.tsx` | Dashboard | P1 |
| `apps/web/src/components/SkillTree.tsx` | Skill visualization | P1 |
| `apps/web/src/components/ProgressCard.tsx` | Progress summary | P1 |
| `apps/web/src/components/ConceptList.tsx` | Concept browser | P1 |
| `apps/web/src/lib/api.ts` | API client | P1 |
| `apps/web/package.json` | Node deps | P1 |
| `apps/web/.env.example` | Env template | P1 |

### Packages, Infra & Docs
| File | Purpose | Priority |
|------|---------|----------|
| `packages/skill/SKILL.md` | Claude Code skill | P0 |
| `infra/supabase/migrations/001_initial_schema.sql` | DB schema | P0 |
| `data/seed_concepts.json` | Initial concepts | P0 |
| `scripts/seed_concepts.py` | Seed script | P1 |
| `scripts/setup.sh` | Setup script | P2 |
| `docs/README.md` | Documentation | P2 |
| `docs/ARCHITECTURE.md` | Architecture doc | P2 |
| `README.md` | Repo root readme | P0 |
| `.gitignore` | Git ignore | P0 |

---

## Dependencies

**Backend (backend/requirements.txt):**
```
fastapi>=0.109.0
uvicorn>=0.27.0
supabase>=2.0.0
pydantic>=2.0.0
pydantic-settings>=2.0.0
python-dotenv>=1.0.0
```

**MCP Server (mcp-server/requirements.txt):**
```
mcp>=1.0.0
httpx>=0.27.0
python-dotenv>=1.0.0
```

**Web Dashboard (web/package.json):**
```json
{
  "dependencies": {
    "next": "^14.0.0",
    "react": "^18.0.0",
    "react-dom": "^18.0.0",
    "@supabase/supabase-js": "^2.0.0",
    "@supabase/auth-helpers-nextjs": "^0.8.0",
    "tailwindcss": "^3.4.0"
  }
}
```

---

## Implementation Order

1. **Supabase Setup**: Create project, enable GitHub OAuth, run migrations
2. **Seed Concepts**: Create seed_concepts.json and run seeding script
3. **Backend Core**: FastAPI app, config, database client, models
4. **Backend Auth**: GitHub OAuth flow endpoints
5. **Backend Routers**: Profile, concepts, progress endpoints
6. **MCP Server**: Entry point, API client, all tools
7. **Skill**: Write SKILL.md and install
8. **Test CLI Flow**: Verify MCP + Skill works in Claude Code
9. **Web Dashboard**: Next.js app with login and dashboard
10. **End-to-End Test**: Full verification plan

---

## Prerequisites

Before starting implementation:
1. **Supabase account** - Create at supabase.com (free tier works)
2. **GitHub OAuth App** - Create at github.com/settings/developers
3. **Python 3.11+** - For backend and MCP server
4. **Node.js 18+** - For web dashboard
5. **Claude Code** - Installed and working

---

## Development Practices

### Git Workflow
- Create GitHub repo first with README
- Use feature branches for each implementation step
- Create Pull Requests for each logical chunk of work
- Meaningful commit messages documenting progress
- Use GitHub Issues or GitHub Projects for task tracking

### AGENTS.md Files
Create `AGENTS.md` in each app directory to specify development rules:
- `apps/backend/AGENTS.md` - Backend development rules (TDD required)
- `apps/mcp-server/AGENTS.md` - MCP server conventions
- `apps/web/AGENTS.md` - Frontend development rules

### Test-Driven Development (Backend)
For `apps/backend/`:
1. Write tests FIRST for each endpoint
2. Watch tests fail (RED)
3. Implement minimal code to pass (GREEN)
4. Refactor while keeping tests green
5. Never skip TDD - it's mandatory

### Frontend Testing
For `apps/web/`:
- Use Chrome browser automation (MCP tools) to verify UI
- Test login flow manually via browser
- Verify dashboard renders correctly
- Test responsive behavior

### Documentation
- `README.md` - Project overview + all development practices
- `docs/PLAN.md` - This implementation plan
- `docs/ARCHITECTURE.md` - System architecture
- `AGENTS.md` files in each app - Development rules

---

## Implementation Steps (Updated)

### Step 0: Repository Setup
1. Create `learn2agent` folder
2. Initialize git repo
3. Create GitHub repository
4. Create initial README.md with project overview
5. Create `.gitignore`
6. Create folder structure
7. Commit and push initial structure
8. Create GitHub Issues for each implementation phase

### Step 1: Documentation & AGENTS.md
1. Create `docs/PLAN.md` (copy this plan)
2. Create `docs/ARCHITECTURE.md`
3. Create `apps/backend/AGENTS.md` with TDD rules
4. Create `apps/mcp-server/AGENTS.md`
5. Create `apps/web/AGENTS.md`
6. PR: "docs: add project documentation and AGENTS.md files"

### Step 2: Supabase Setup
1. Create Supabase project
2. Enable GitHub OAuth
3. Create `infra/supabase/migrations/001_initial_schema.sql`
4. Run migrations
5. PR: "infra: add supabase schema and migrations"

### Step 3: Seed Data
1. Create `data/seed_concepts.json`
2. Create `scripts/seed_concepts.py`
3. Seed database
4. PR: "data: add initial concept seed data"

### Step 4: Backend (TDD)
1. Create `apps/backend/` structure
2. Write tests for auth endpoints
3. Implement auth endpoints (RED → GREEN)
4. Write tests for profile endpoints
5. Implement profile endpoints
6. Write tests for concepts endpoints
7. Implement concepts endpoints
8. Write tests for progress endpoints
9. Implement progress endpoints
10. PR: "feat(backend): add FastAPI backend with full test coverage"

### Step 5: MCP Server
1. Create `apps/mcp-server/` structure
2. Implement server.py entry point
3. Implement API client
4. Implement all tools
5. Test with Claude Code
6. PR: "feat(mcp): add MCP server with all tools"

### Step 6: Claude Skill
1. Create `packages/skill/SKILL.md`
2. Install to `~/.claude/skills/learn2agent/`
3. Test full flow in Claude Code
4. PR: "feat(skill): add Claude Code skill"

### Step 7: Web Dashboard
1. Create Next.js app in `apps/web/`
2. Implement login page
3. Implement dashboard
4. Test with Chrome automation
5. PR: "feat(web): add Next.js dashboard"

### Step 8: End-to-End Testing
1. Run full verification plan
2. Fix any issues
3. PR: "test: complete end-to-end verification"

---

## Open Questions

None - ready for implementation after user approval.
