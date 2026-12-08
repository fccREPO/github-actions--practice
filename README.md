# Flask Starter

A minimal Flask app with a homepage and a health endpoint, wired with a
production-quality GitHub Actions CI/CD and security pipeline.

[![CI](https://github.com/fccREPO/github-actions--practice/actions/workflows/ci.yml/badge.svg)](https://github.com/fccREPO/github-actions--practice/actions/workflows/ci.yml)
[![Security](https://github.com/fccREPO/github-actions--practice/actions/workflows/security.yml/badge.svg)](https://github.com/fccREPO/github-actions--practice/actions/workflows/security.yml)

## Endpoints

| Route     | Response                          |
|-----------|-----------------------------------|
| `/`       | `Hello from Flask` (HTML)          |
| `/health` | `{"status": "ok"}` (JSON, 200)     |

## Local setup

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

Open http://localhost:5000.

## Docker

```bash
docker compose up --build
```

Or without Compose:

```bash
docker build -t flask-starter .
docker run -p 5000:5000 flask-starter
```

## CI/CD Pipeline

Two workflows live in `.github/workflows/`:

### `ci.yml` — runs on every push and pull request to `main`

| Stage | Job | What it does | Fails when |
|-------|-----|--------------|------------|
| A | `python-validation` | Installs Python 3.14 and `requirements.txt`, imports the app | App cannot import |
| B | `code-quality` | `black --check`, `ruff check` | Any formatting or lint issue |
| C | `security-testing` | `bandit -lll` | High severity finding |
| D | `dependency-security` | `pip-audit` on runtime + dev requirements | Known vulnerability |
| E | `application-test` | Starts Flask, polls `/health` | No HTTP 200 within 30 s |
| F | `docker-validation` | `docker build`, then Trivy image scan | Build fails, or CRITICAL/HIGH CVE |

Stages B–E run in parallel after A; F runs after the app test passes.
Trivy SARIF results are uploaded to GitHub code scanning on pushes to `main`.

### `security.yml` — CodeQL

Runs on push/PR to `main` and **weekly** (Mondays 06:00 UTC). Analyzes the
Python code with CodeQL and uploads SARIF to the Security tab.

### What causes a pipeline failure

- Black formatting drift, any Ruff error, or unused imports
- Bandit High-severity findings
- Any dependency with a published CVE/GHSA (pip-audit)
- `/health` not answering HTTP 200
- Docker build errors
- Trivy CRITICAL or HIGH vulnerabilities in the image

### Interpreting scan results

See [SECURITY.md](SECURITY.md) for how to read Bandit, pip-audit, Trivy and
CodeQL output and how to triage alerts.

### Running the checks locally

```bash
pip install -r requirements-dev.txt
black --check .
ruff check .
bandit -r . -lll
pip-audit -r requirements.txt
```
