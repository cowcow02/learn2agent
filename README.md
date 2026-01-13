# Learn2Agent

**AI agents build code. Users should learn from them.**

A learning-first AI coding assistant that assesses user knowledge before executing tasks, teaches missing concepts, and tracks learning progress over time.

## The Problem

Junior engineers use AI coding agents (Claude Code, Codex, etc.) without understanding what's being built. They can't:
- Verify the AI's output
- Learn from the experience
- Make informed sign-offs

This creates dangerous dependency and stunts growth.

## The Solution

Learn2Agent intercepts AI coding workflows to:

1. **Assess** user knowledge before executing tasks
2. **Teach** missing concepts in context
3. **Track** learning progress over time
4. **Grow** users from dependent to capable

## Architecture

```
Supabase (Cloud DB + GitHub Auth)
            |
    FastAPI Backend <-----------------+
            |                         |
     +------+------+                  |
     |             |                  |
MCP Server    Next.js Web         Same API
(CLI users)   (Dashboard)
     |
Claude Code + Skill
```

## The 5 Competencies We Track

| # | Competency | What It Measures |
|---|------------|------------------|
| 0 | Clear articulation | Can describe needs in business terms |
| 1 | Plan review | Can evaluate implementation plans |
| 2 | Implementation comprehension | Can understand what was built |
| 3 | Verification | Can test that it works |
| 4 | Trade-off reasoning | Can evaluate different approaches |

## Project Structure

```
learn2agent/
├── apps/
│   ├── backend/       # FastAPI API server
│   ├── mcp-server/    # MCP tools for Claude Code
│   └── web/           # Next.js progress dashboard
├── packages/
│   └── skill/         # Claude Code skill
├── infra/
│   └── supabase/      # Database migrations
├── data/              # Seed data (concepts)
├── scripts/           # Setup & utility scripts
└── docs/              # Documentation
```

## Development Practices

### Git Workflow

- **Feature branches** for each implementation step
- **Pull Requests** for each logical chunk of work
- **Meaningful commits** documenting progress
- **GitHub Issues** for task tracking

### Test-Driven Development (Backend)

For `apps/backend/`, TDD is **mandatory**:

1. Write tests FIRST for each endpoint
2. Watch tests fail (RED)
3. Implement minimal code to pass (GREEN)
4. Refactor while keeping tests green
5. Never skip TDD

### AGENTS.md Files

Each app has an `AGENTS.md` specifying development rules:
- `apps/backend/AGENTS.md` - TDD required
- `apps/mcp-server/AGENTS.md` - MCP conventions
- `apps/web/AGENTS.md` - Frontend rules

### Frontend Testing

- Use Chrome browser automation to verify UI
- Test login flow via browser
- Verify dashboard renders correctly
- Test responsive behavior

## Tech Stack

| Component | Technology |
|-----------|------------|
| Backend | Python + FastAPI |
| Database | Supabase (PostgreSQL) |
| Auth | GitHub OAuth via Supabase |
| MCP Server | Python + MCP SDK |
| Web Dashboard | Next.js + React |
| Skill | Claude Code skill (markdown) |

## Quick Start

```bash
# Clone the repo
git clone https://github.com/cowcow02/learn2agent.git
cd learn2agent

# Run setup script
./scripts/setup.sh

# Start backend
cd apps/backend && uvicorn app.main:app --reload

# Start web dashboard (separate terminal)
cd apps/web && npm run dev

# Configure Claude Code MCP (see docs/PLAN.md)
```

## Prerequisites

- Supabase account (free tier works)
- GitHub OAuth App
- Python 3.11+
- Node.js 18+
- Claude Code installed

## Documentation

- [Implementation Plan](docs/PLAN.md) - Detailed implementation steps
- [Architecture](docs/ARCHITECTURE.md) - System design
- [Contributing](docs/CONTRIBUTING.md) - How to contribute

## License

MIT

---

**Mission:** Bridge the gap between "AI does it" and "I understand it."
