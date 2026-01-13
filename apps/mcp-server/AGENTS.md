# MCP Server Development Rules

## Purpose

The MCP server is a **thin client** that forwards requests to the FastAPI backend. It contains **no business logic** - only data transport.

## Architecture

```
Claude Code → MCP Server → FastAPI Backend → Supabase
                 ↑
            Pure data layer
            No AI logic here
```

## Key Principles

### 1. Thin Client Only

- Forward requests to backend
- Return responses unchanged
- No data transformation
- No business logic

### 2. Authentication

- Store auth token locally in `~/.learn2agent/token`
- Include token in all backend requests
- Handle 401 by prompting re-login

### 3. Error Handling

- Pass backend errors through to Claude Code
- Log errors for debugging
- Never crash on backend failures

## MCP Tools

| Tool | Backend Endpoint | Description |
|------|------------------|-------------|
| `login` | GET /auth/login | Initiate GitHub OAuth |
| `get_profile` | GET /profile | Get user profile |
| `update_profile` | PATCH /profile | Update profile |
| `list_concepts` | GET /concepts | Get all concepts |
| `get_concept` | GET /concepts/{name} | Get concept details |
| `get_user_progress` | GET /progress | Get learning progress |
| `update_concept_status` | PATCH /progress/{concept} | Update status |
| `get_progress_report` | GET /progress/report | Get summary stats |

## File Structure

```
apps/mcp-server/
├── src/
│   ├── __init__.py
│   ├── server.py        # MCP STDIO entry point
│   ├── config.py        # Backend URL, settings
│   ├── api_client.py    # HTTP client to backend
│   └── tools/
│       ├── __init__.py
│       ├── auth.py      # Login tool
│       ├── profile.py   # Profile tools
│       ├── concepts.py  # Concept tools
│       └── progress.py  # Progress tools
├── requirements.txt
└── .env.example
```

## Implementation Pattern

```python
# Each tool follows this pattern:
@server.tool()
async def get_profile() -> list[TextContent]:
    """Get current user's profile and competencies"""
    try:
        response = await api_client.get("/profile")
        return [TextContent(type="text", text=json.dumps(response))]
    except AuthError:
        return [TextContent(type="text", text="Not logged in. Please run login first.")]
    except APIError as e:
        return [TextContent(type="text", text=f"Error: {e.message}")]
```

## Configuration

```bash
# .env
BACKEND_URL=http://localhost:8000
```

## Testing

Test MCP tools by:
1. Starting the backend
2. Running Claude Code with MCP configured
3. Calling tools via conversation
4. Verifying backend receives correct requests

## Don't

- Add business logic to MCP server
- Transform data (pass through as-is)
- Handle authentication beyond token storage
- Make decisions about what to do with data
