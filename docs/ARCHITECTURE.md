# Learn2Agent Architecture

## Overview

Learn2Agent is a learning-first AI coding assistant that intercepts AI coding workflows to assess user knowledge, teach missing concepts, and track learning progress.

## System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Supabase (Cloud DB)                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────────┐  │
│  │ profiles │  │ concepts │  │ learning_progress    │  │
│  └──────────┘  └──────────┘  └──────────────────────┘  │
│                    + GitHub OAuth                        │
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
└────────────┬─────────────┘  └───────────────────────────┘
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

## Key Design Decisions

### 1. No Separate AI API Calls

The coding agent (Claude Code, Codex, etc.) handles all AI-related tasks:
- Concept extraction from user requests
- Evaluating user explanations
- Generating teaching content

The MCP server and backend are pure data layers.

### 2. FastAPI as Central Hub

All data operations go through FastAPI:
- Single source of truth
- Consistent API for both CLI and web
- Easy to test and maintain

### 3. Skill-Driven Workflow

The Claude Code skill orchestrates the learning flow:
1. Intercepts coding requests
2. Checks user knowledge
3. Assesses via Socratic questioning
4. Teaches missing concepts
5. Proceeds with implementation

### 4. GitHub OAuth

Why GitHub:
- Developers already have accounts
- Supabase has built-in GitHub OAuth
- Could analyze GitHub profile for calibration

## Data Model

### profiles
- User learning profiles
- Linked to Supabase auth
- Stores self-reported level, calibration status

### concepts
- Knowledge graph of concepts
- Categories: authentication, api, database, concurrency, architecture
- Includes teaching content and assessment questions

### learning_progress
- User's status on each concept
- Status: unknown, learning, learned
- Tracks attempts and timestamps

### competencies
- The 5 core competencies we track
- Scale 0-5 for each

## Component Details

### Backend (`apps/backend/`)

FastAPI application with:
- `/auth/*` - GitHub OAuth flow
- `/profile` - User profile CRUD
- `/concepts` - Concept catalog
- `/progress` - Learning progress tracking

### MCP Server (`apps/mcp-server/`)

STDIO-based MCP server providing tools:
- `login` - Initiate OAuth
- `get_profile` - Get user profile
- `list_concepts` - Get all concepts
- `update_concept_status` - Update progress

### Web Dashboard (`apps/web/`)

Next.js application with:
- Landing page with GitHub login
- Dashboard showing progress
- Skill tree visualization
- Concept list with status

### Claude Skill (`packages/skill/`)

Markdown skill that defines:
- When to activate (all coding tasks)
- Assessment protocol
- Teaching format
- Slash commands

## Security

### Row Level Security (RLS)

Supabase RLS ensures:
- Users can only access their own data
- Concepts are publicly readable
- All writes require authentication

### Authentication Flow

1. User initiates login via MCP or web
2. Redirected to GitHub OAuth
3. Supabase creates session
4. JWT token returned for subsequent requests

## Scalability Considerations

### Current (MVP)

- Single backend instance
- Supabase handles scaling for DB
- Local MCP server per user

### Future

- Backend can be containerized
- Add Redis for caching
- Consider Edge Functions for global distribution
