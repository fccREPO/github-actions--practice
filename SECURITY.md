# Security Policy

## Supported Versions

This is a demo Flask application. Only the latest commit on `main` receives
security fixes.

| Version | Supported |
| ------- | --------- |
| latest `main` | :white_check_mark: |
| older commits | :x: |

## Reporting a Vulnerability

Please **do not** open a public issue for security problems.

1. Email the maintainer with a description, reproduction steps, and impact.
2. You will get an acknowledgement within 72 hours.
3. A fix will be prepared privately and released with a note in the changelog.

## Automated Security Tooling

Every push and pull request to `main`, plus a weekly scheduled run, executes:

| Tool | Scope | Fails the build on |
| ---- | ----- | ------------------ |
| [CodeQL](https://codeql.github.com/) | Python source | Code-scanning alerts (see Security tab) |
| [Bandit](https://bandit.readthedocs.io/) | Python source | High severity findings |
| [pip-audit](https://pypi.org/project/pip-audit/) | Dependencies | Any known vulnerability |
| [Trivy](https://trivy.dev/) | Docker image | CRITICAL or HIGH vulnerabilities |

Results from CodeQL and Trivy are uploaded as SARIF to
**Security → Code scanning alerts** on GitHub.

### Interpreting scan results

- **Bandit** – severity/confidence pairs. The pipeline blocks only on *High
  severity*; Medium/Low appear in logs and should be triaged manually.
- **pip-audit** – lists CVE/GHSA IDs per package. Upgrade or pin the affected
  package in `requirements.txt`, or document an accepted risk here.
- **Trivy** – scans OS packages and Python libraries inside the image. Base
  image CVEs are fixed by bumping `python:3.14-slim` in the `Dockerfile`.
- **CodeQL** – data-flow findings in the source. Review each alert in the
  GitHub Security tab; dismiss with a justification only when it is a false
  positive.

## Hardening already in place

- Minimal, multi-stage Docker image running as a non-root user
- Pinned CI tooling (`requirements-dev.txt`) separated from runtime deps
- Least-privilege `GITHUB_TOKEN` permissions in every workflow
