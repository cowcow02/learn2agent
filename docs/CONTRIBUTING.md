# Contributing to Learn2Agent

Thank you for your interest in contributing to Learn2Agent!

## Development Setup

### Prerequisites

- Python 3.11+
- Node.js 18+
- Supabase account
- GitHub account

### Local Setup

```bash
# Clone the repo
git clone https://github.com/cowcow02/learn2agent.git
cd learn2agent

# Run setup script
./scripts/setup.sh
```

## Development Workflow

### 1. Create an Issue

Before starting work, create or find an issue describing the work.

### 2. Create a Branch

```bash
git checkout -b feature/your-feature-name
# or
git checkout -b fix/your-bug-fix
```

### 3. Make Changes

Follow the `AGENTS.md` rules in each app directory:
- `apps/backend/` - TDD is mandatory
- `apps/mcp-server/` - Keep it thin
- `apps/web/` - Test with browser

### 4. Commit Changes

Use conventional commits:

```
feat: add new feature
fix: fix a bug
docs: update documentation
test: add tests
chore: maintenance tasks
```

### 5. Create Pull Request

Push your branch and create a PR:

```bash
git push -u origin feature/your-feature-name
gh pr create
```

## Code Style

### Python (Backend, MCP Server)

- Follow PEP 8
- Use type hints
- Run `black` for formatting
- Run `ruff` for linting

### TypeScript (Web)

- Use TypeScript strictly
- Follow ESLint rules
- Use Prettier for formatting

## Testing

### Backend

```bash
cd apps/backend
pytest --cov=app
```

### Web

Test using Chrome browser automation or manual testing.

## Pull Request Guidelines

- Link to related issue
- Include description of changes
- Ensure all tests pass
- Request review from maintainers

## Questions?

Open an issue or start a discussion!
