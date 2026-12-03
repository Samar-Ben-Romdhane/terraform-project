# CI/CD pipeline

The pipeline is a single GitHub Actions workflow: `.github/workflows/terraform.yml`.
**Nothing is ever applied automatically.**

```
Pull request ──> Format check ──> Validate (dev, test, prod) ──> Plan (dev, test, prod) ──> plan posted on the PR
                                                                                              (nothing is applied)

Manual run, action = plan   ──> same checks for ONE environment ──> plan saved (tfplan artifact)
Manual run, action = apply  ──> applies the saved plan, after safety checks (main branch, same commit, confirmation)
```

## What runs, and when

| Trigger | Jobs | Purpose |
|---|---|---|
| Pull request to `main` | `fmt`, `validate` x3, `plan` x3 | Check the code and produce a readable plan per environment, as a PR comment and a run summary |
| Manual run, `action = plan` | same, for the chosen environment | Review a plan and save it so it can be applied |
| Manual run, `action = apply` | `apply` | Apply **the saved plan** to one environment |

Steps of a run (spec section 19.1): checkout, install Terraform, check the AWS credentials,
`terraform fmt -check -recursive`, `terraform init`, `terraform validate`, `terraform plan`,
keep the plan (`plan.txt` artifact, run summary, PR comment), then a manually triggered `apply`.
The targeted environment is shown in the run name, the job names and the plan title.

## Secrets (nothing in Git)

The repository holds three GitHub Actions secrets:

| Secret | Content |
|---|---|
| `AWS_ACCESS_KEY_ID` | Learner Lab access key |
| `AWS_SECRET_ACCESS_KEY` | Learner Lab secret key |
| `AWS_SESSION_TOKEN` | Learner Lab session token |

GitHub masks them in the logs, and they are only given to the `plan` and `apply` jobs (never to `fmt`
and `validate`), and never to pull requests coming from a fork.

**Why static secrets**: the preferred way is a federated identity (OIDC) with an IAM role, but the
Learner Lab forbids creating IAM roles, so the lab credentials are stored as secrets instead.
**They expire when the lab session ends**, so refresh them at the start of each work session:

```bash
# after copying the fresh credentials from the Learner Lab "AWS Details" panel
# (export them, or put them in ~/.aws/credentials with aws configure + aws configure set aws_session_token)
./scripts/update-github-secrets.sh
```

The script needs the GitHub CLI (`gh auth login` once). Without it, update the three secrets by hand
in *Settings > Secrets and variables > Actions*.

Optional repository variable `TF_VERSION`: pin the Terraform version used by the pipeline (same as
`terraform version` on your machine). Default: the latest version.

## Reviewing and applying a change

1. **Open a pull request.** Read the plan comments (one per environment). A green check means format and
   validation passed and the plans were produced. `dev` normally shows `No changes`; `test` and `prod`
   show everything to create, since they are not deployed.
2. **Merge** the pull request once the plan is what you expect.
3. **Plan from `main`**: *Actions > Terraform > Run workflow*, branch `main`, environment `dev`,
   action `plan`. Read the plan in the run summary and note the run ID (the number at the end of the
   run URL).
4. **Apply that plan**: *Run workflow* again, branch `main`, the same environment, action `apply`,
   `plan_run_id` = the run ID from step 3, `confirm` = the environment name.

The `apply` job refuses to run unless all of these are true:

- it was started from the `main` branch (so a feature branch can never deploy);
- `confirm` matches the environment name;
- the plan artifact exists and was made from **the same commit** as the apply run;
- the AWS credentials are valid.

Terraform then applies the saved plan itself, so what is applied is exactly what was reviewed (and it
refuses a plan that became stale because the state changed in between).

## Extra protection (when your GitHub plan allows it)

- **Branch protection** on `main` (Settings > Branches): require a pull request and the `Format check`,
  `Validate` and `Plan` checks. Available for private repositories on paid plans (and free for students
  with the GitHub Student Developer Pack).
- **Environment approval**: create the environments `test` and `prod` (Settings > Environments), add yourself
  or your teammate as *required reviewer*, and uncomment the `environment:` line in the `apply` job. Each
  apply then waits for an explicit approval click.

## Limits and known issues

- The binary plan (`tfplan` artifact) can contain sensitive values (for example a generated password):
  keep the repository private. It is kept for 3 days.
- Plans for `test` and `prod` run against empty state, so they are long; they are never applied by the
  pull request checks.
- The bucket module and the state bucket use the AWS CLI, which is installed on GitHub-hosted runners.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `AWS credentials are missing or expired` | Run `scripts/update-github-secrets.sh` with fresh Learner Lab credentials |
| `Format check` fails | Run `terraform fmt -recursive` and commit |
| `plan` fails with `ExpiredToken` during the run | The lab session ended during the run: refresh the secrets and re-run |
| `apply is only allowed from the main branch` | When starting the workflow, pick branch `main` |
| `the plan was made from commit X` | `main` moved after the plan: run a new plan, then apply it |
| `Saved plan is stale` | The infrastructure changed after the plan: run a new plan |
| No comment on the pull request | The PR comes from a fork, or the repository forbids workflow write access: check *Settings > Actions > General* |
