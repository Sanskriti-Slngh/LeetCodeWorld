# LeetCode Worlds

LeetCode Worlds turns algorithm practice into an interactive 3D experience. A learner writes Python, runs it against public and hidden tests, and, when the solution is correct, watches the canonical algorithm unfold as a visual scene.

Built for the Ramp Hackathon with FastAPI, Next.js, React Three Fiber, and OpenAI-powered visual plan generation.

## See it in action

<table>
    <tr>
        <td><img src="docs/screenshots/world-roster.png" alt="3D world roster with algorithm portals" /></td>
        <td><img src="docs/screenshots/problem-world.png" alt="Rotting Oranges problem world with Python editor" /></td>
    </tr>
    <tr>
        <td align="center"><b>Choose an algorithm world</b></td>
        <td align="center"><b>Explore the problem in 3D</b></td>
    </tr>
    <tr>
        <td><img src="docs/screenshots/animation-running.png" alt="Algorithm animation running beside the Python solution" /></td>
        <td><img src="docs/screenshots/animation-success.png" alt="Successful algorithm animation with confetti" /></td>
    </tr>
    <tr>
        <td align="center"><b>Watch the algorithm execute</b></td>
        <td align="center"><b>See the result come to life</b></td>
    </tr>
</table>

## Quick start

Install [Python 3](https://www.python.org/downloads/) and [Node.js](https://nodejs.org/), download this repository, then run one command from its folder:

```bash
bash start.sh
```

The launcher creates the Python environment, installs backend and frontend dependencies, starts both servers, and opens the game at [http://127.0.0.1:3000](http://127.0.0.1:3000). Press `Ctrl-C` in the terminal to stop everything. No OpenAI key is needed to play the published games.

## What it does

- Provides a catalog of algorithm problems with starter code and examples.
- Executes and judges user-submitted Python in an isolated subprocess.
- Reveals the animation only after the submission passes.
- Converts traced canonical solutions into reusable visual plans for arrays, grids, graphs, trees, and linked lists.
- Renders algorithm state, camera cues, entities, and effects in a browser-based 3D world.
- Supports adding new problems by directory, without editing a central registry.

## Architecture

```text
Browser (Next.js + React Three Fiber)
              |
              v
FastAPI API  -->  Judge user code  -->  Return pass/fail
              |
              +--> Trace canonical solution
              +--> Generate and validate visual plan (OpenAI, build-time)
              +--> Publish problem package
```

The runtime path is deterministic after a problem has been published. OpenAI is used for the build/generation workflow, not for every animation frame.

## Repository layout

| Directory | Purpose |
| --- | --- |
| `backend/` | FastAPI routes, judging, tracing, validation, and publication services |
| `src/problems/` | Problem packages: statement, configuration, solution, traces, and published assets |
| `src/runner.py` | Python subprocess runner used by the backend |
| `knowledge/` | Contracts and references used to build visual plans |
| `web/` | Next.js application and React Three Fiber renderer |
| `visual-capabilities.json` | Effects and visual primitives allowed in generated plans |

## Requirements

- Python 3.11 or newer
- Node.js 20 or newer and npm
- An OpenAI API key only if you want to build or regenerate visual plans

## Setup

The quick start command handles setup automatically. For manual setup or development:

From the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt

cp .env.example .env
# Set OPENAI_API_KEY in .env

cd web
npm install
cd ..
```

The backend reads `.env` from the repository root. Never commit `.env`; it is ignored by Git. The frontend uses `NEXT_PUBLIC_API_URL` when set and otherwise targets `http://localhost:8000`. An OpenAI key is not required for gameplay; it is checked only when generating a new visual plan.

## Run locally

Start the API in one terminal:

```bash
source .venv/bin/activate
uvicorn backend.app:app --reload --port 8000
```

Start the web app in a second terminal:

```bash
cd web
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). The backend is available at [http://localhost:8000/docs](http://localhost:8000/docs).

## Verify before pushing

Run these checks from the repository root:

```bash
python3 -m compileall -q backend src
OPENAI_API_KEY=dummy .venv/bin/python -c 'from fastapi.testclient import TestClient; from backend.app import app; client = TestClient(app); assert client.get("/health").json() == {"status": "ok"}; assert client.get("/api/problems").status_code == 200; print("Backend smoke: PASS")'

cd web
npm run lint
npm run build
```

The backend smoke check uses a dummy key and does not call OpenAI. Building or publishing a problem does require a real key.

## API overview

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/health` | Service health check |
| `GET` | `/api/problems` | List published problems |
| `GET` | `/api/problems/{id}` | Get public problem details |
| `GET` | `/api/problems/{id}/package` | Get the client animation package |
| `POST` | `/api/problems/{id}/run` | Judge submitted Python |
| `POST` | `/api/problems/{id}/trace` | Trace the canonical solution |
| `POST` | `/api/problems/{id}/build` | Build, validate, and publish a problem |
| `POST` | `/api/problems/{id}/generate-animation` | Regenerate a visual plan |

## Add a problem

Create `src/problems/<problem-id>/` with:

```text
problem.md       # statement, examples, and starter prompt
config.json      # entrypoint, starterCode, tests, and runtime settings
solution.py      # canonical solution used for the animation trace
```

Then build and publish it:

```bash
python -m backend.build_once <problem-id>
```

The builder analyzes the canonical trace, asks OpenAI for semantic and visual plans, validates them against the capabilities contract, and writes the published assets. The problem will then appear in `/select`.

## Current problems

The repository includes nine problem worlds, including Binary Search, Course Schedule, Invert Binary Tree, Number of Islands, Pacific Atlantic Water Flow, Reverse Linked List, Rotting Oranges, Shortest Path in Binary Matrix, and Two Sum II.

## Notes

- User code is judged in a subprocess with configured resource limits; this is intended for a local hackathon application, not an internet-facing sandbox.
- Published `animation.json`, `semantic.json`, and `publication.json` files are checked into the repository so the visual runtime can work without regenerating plans.
- The separate `web/README.md` contains only frontend-specific notes; this file is the canonical project guide.