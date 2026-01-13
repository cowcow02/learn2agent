# Backend Development Rules

## Test-Driven Development (TDD) - MANDATORY

**Every feature in this backend MUST follow TDD. No exceptions.**

### The TDD Cycle

```
1. RED    → Write a failing test first
2. GREEN  → Write minimal code to pass the test
3. REFACTOR → Improve code while keeping tests green
4. REPEAT
```

### Rules

1. **Write tests FIRST** - Before any implementation code
2. **Watch tests fail** - Verify the test actually tests something
3. **Minimal code** - Only write enough code to pass the test
4. **No untested code** - Every line of production code must be covered
5. **Refactor safely** - Only refactor when all tests pass

### Red Flags - STOP and Start Over

If you find yourself:
- Writing implementation before tests
- "I'll add tests later"
- "This is too simple to test"
- "Tests after achieve the same purpose"

**DELETE THE CODE. START OVER WITH TDD.**

### Test File Structure

```
apps/backend/
├── app/
│   ├── main.py
│   ├── routers/
│   │   ├── auth.py
│   │   ├── profile.py
│   │   ├── concepts.py
│   │   └── progress.py
│   └── ...
└── tests/
    ├── conftest.py        # Shared fixtures
    ├── test_auth.py       # Auth endpoint tests
    ├── test_profile.py    # Profile endpoint tests
    ├── test_concepts.py   # Concepts endpoint tests
    └── test_progress.py   # Progress endpoint tests
```

### Running Tests

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=app

# Run specific test file
pytest tests/test_auth.py

# Run specific test
pytest tests/test_auth.py::test_login_redirects_to_github
```

### Example TDD Flow

```python
# Step 1: Write failing test (RED)
def test_get_concepts_returns_list():
    response = client.get("/concepts")
    assert response.status_code == 200
    assert isinstance(response.json(), list)

# Step 2: Run test, watch it fail
# pytest tests/test_concepts.py::test_get_concepts_returns_list

# Step 3: Write minimal code (GREEN)
@router.get("/concepts")
def get_concepts():
    return []

# Step 4: Run test, watch it pass
# Step 5: Refactor if needed
# Step 6: Write next test
```

## Code Style

- Use type hints everywhere
- Follow PEP 8
- Use Pydantic models for request/response
- Document public functions with docstrings

## Dependencies

- FastAPI for web framework
- Pytest for testing
- Supabase for database

## Don't

- Skip TDD steps
- Commit untested code
- Write tests after implementation
- Ignore failing tests
