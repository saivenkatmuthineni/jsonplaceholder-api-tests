# jsonplaceholder-api-tests

Robot Framework test suite for the public API `https://jsonplaceholder.typicode.com/posts`,
built on `RequestsLibrary`. Environment configuration (base URL, timeout) is
externalized to a `.env` file, and all test data (ids, payload fields,
expected status codes) is externalized to a YAML file - nothing is hard-coded
in the test suite itself.

## Project structure

```
jsonplaceholder-api-tests/
├── .env                          # local environment config (gitignored)
├── .env.example                  # template for .env
├── requirements.txt
├── resources/
│   ├── variables.py              # loads .env, exposes BASE_URL/TIMEOUT to Robot
│   └── keywords/
│       ├── common.resource       # session setup/teardown + generic HTTP request keyword
│       └── keywords.robot        # /posts-specific keywords: requests, payload building, response validation
├── testdata/
│   └── posts.yaml                # all test data: ids, payload fields, expected status codes
└── tests/
    └── posts.robot                # GET / POST / PUT / negative test cases for /posts
```

Design notes:

- **`common.resource`** owns the HTTP session and `Execute API Request`, the
  single generic keyword every request flows through. It normalizes the HTTP
  method and centrally asserts the expected status code, so failures always
  include the response body in the error message.
- **`keywords.robot`** wraps the generic request keyword with readable,
  domain-specific keywords (`Get Post By Id`, `Create Post`, `Update Post`,
  `Create Post Payload`, `Validate Post Response`, `Validate Not Found Response`).
  Test cases only ever call these - they never build a payload dictionary or
  write an assertion inline.
- **`testdata/posts.yaml`** holds every value a test needs: which id to
  request, what payload to send, and what status code to expect for each
  scenario. Robot Framework loads YAML mappings as `DotDict`, so values are
  accessed as `${GET_POST.valid_id}`, `${CREATE_POST.expected_status}`, etc.
  Nothing about "what should happen" is hard-coded in `tests/posts.robot`.
- **`resources/variables.py`** loads `.env` via `python-dotenv` for the base
  URL/timeout. Real environment variables (e.g. set in CI) take precedence
  over `.env`, so the same suite runs locally and in a pipeline unchanged.
- Tags: every test carries `regression` and `posts` (set once via `Test Tags`
  in the suite); happy-path tests are additionally tagged `smoke`, and the
  404 test is tagged `negative`.

## What's tested

- **GET /posts/{id}** (valid id) — status code, full post schema (`id`,
  `userId`, `title`, `body` with correct types), and that the returned `id`
  matches what was requested.
- **POST /posts** — status code, response echoes submitted `title`/`body`/`userId`
  plus a generated id.
- **PUT /posts/{id}** — status code, response reflects the updated fields.
- **Negative test**: `GET /posts/{id}` with a non-existent id — asserts the
  configured "not found" status and confirms no post data was echoed back,
  guarding against the API silently fabricating a resource instead of
  reporting "not found".

Known gaps / natural next additions: a GET /posts (collection) test
asserting the full list shape, and a DELETE /posts/{id} test. Both fit the
same pattern (add a keyword to `keywords.robot`, add data to `posts.yaml` if
needed, add a test case to `tests/posts.robot`) and are straightforward to
add if broader coverage is wanted.

## Setup

Requires Python 3.8+.

```bash
cd jsonplaceholder-api-tests
python -m venv .venv
.venv\Scripts\activate        # macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
```

Environment config lives in `.env` (already set up to point at the public
API). To point tests at a different host, copy `.env.example` to `.env` and
edit `BASE_URL`:

```bash
cp .env.example .env
```

## Running the tests

Run everything:

```bash
robot --outputdir results tests/
```

Run only smoke tests, or only the negative test:

```bash
robot --outputdir results --include smoke tests/
robot --outputdir results --include negative tests/
```

Results (`log.html`, `report.html`, `output.xml`) are written to `results/`.
