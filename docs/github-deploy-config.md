# GitHub configuration for the Deploy workflow

`deploy.yml` runs after the **CI** workflow succeeds on a push to `main`, builds
the image, pushes it to ECR, registers a new task definition revision and
rolls it out to the ECS service.

## Repository Secrets

Configure under **Settings → Secrets and variables → Actions → Secrets**.

| Name | Value | Why |
|---|---|---|
| `AWS_ROLE_ARN` | `arn:aws:iam::431223003541:role/flask-starter-github-deploy` | Role assumed via OIDC. No access keys are stored anywhere. |

Only one secret is needed: OIDC replaces `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY`.

## Repository Variables

Configure under **Settings → Secrets and variables → Actions → Variables**.

| Name | Value |
|---|---|
| `AWS_REGION` | `ap-south-1` |
| `ECR_REPOSITORY` | `flask-starter` |
| `ECS_CLUSTER` | `flask-starter-cluster` |
| `ECS_SERVICE` | `flask-starter-svc` |
| `ECS_TASK_DEFINITION` | `flask-starter` |
| `CONTAINER_NAME` | `web` |

These are not secrets (no credentials), so they live in Variables; the account
ID is never hardcoded in the workflow.

## Environment (optional but recommended)

Create an Environment named `production` (**Settings → Environments**) if you
want approval gates, environment-scoped secrets, or a deployment history. If
you create it, you can move `AWS_ROLE_ARN` there. If you restrict who can use
the environment, only `main` deployments should be allowed.

## OIDC preconditions

- OIDC provider `arn:aws:iam::431223003541:oidc-provider/token.actions.githubusercontent.com` exists (Phase 1).
- Deploy role trust allows only `repo:fccREPO/github-actions--practice:ref:refs/heads/main` with audience `sts.amazonaws.com`. The workflow runs on `main` only, so it matches.
- The deploy job requests `id-token: write` (required to mint the OIDC token) and `contents: read`.
