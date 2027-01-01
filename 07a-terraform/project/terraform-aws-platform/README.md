# terraform-aws-platform (Phase 7A project, Day 80 of 120)

Reusable Terraform modules composed into an ECS Fargate service behind an
ALB, with remote state, a reviewed CI/CD pipeline, and policy guardrails.

Author: Asim Raza | github.com/Muhammad-Asim-raza

## Architecture
Internet -> ALB (public subnets) -> ECS Fargate (private subnets) -> S3 via
gateway endpoint. Security groups chain ALB -> app. Logs in CloudWatch with
retention. State in S3 + DynamoDB lock, one key per environment.

## Modules
| Module | Purpose |
|--------|---------|
| network | VPC, 2 AZs, public/private subnets, optional NAT, S3 endpoint |
| secure-bucket | Private, versioned, encrypted, TLS-only S3 bucket |
| app-service | ALB, SG chain, ECS service, IAM roles, logs, circuit breaker |

## Environments
live/staging and live/production use the same modules. Each has its own
state key. Production uses longer retention and no force_destroy.
(Real production: separate AWS account, HTTPS, one NAT per AZ.)

## Pipeline
- PR: fmt, validate, tflint, checkov, plan (read-only OIDC role),
  Conftest policy, plan posted as a comment
- Merge: plan saved as artifact, apply job in a protected environment
  applies that exact plan (separate role)
- Weekly: drift plan; exit code 2 opens a GitHub issue

## Guardrails
Required tags, no admin ports open to the world, protected types never
deleted, account-ID precondition, prevent_destroy on stateful resources.

## Run it
    cd live/staging
    terraform init -backend-config="bucket=tfstate-<ACCOUNT>-us-east-1"
    terraform plan -var "expected_account_id=<ACCOUNT>"

## Cost
ALB + Fargate + NAT bill hourly (a few USD per day). Destroy after use.

## Roadmap
HTTPS with ACM and Route 53, WAF, ECS autoscaling, RDS module,
OIDC apply role scoped by permissions boundary, Terratest, Atlantis.

## Errors I hit while building this
(see docs/errors-log.md)
