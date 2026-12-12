# DevOps AWS Platform (Phase 6 Project, Day 70 of 120)

A production-style, multi-layer AWS stack defined entirely in CloudFormation:
3-tier VPC, ECS Fargate behind an ALB with WAF, encrypted RDS, secrets in
Secrets Manager, alarms and dashboards, cost guardrails, and CI validation.

**Author:** Asim Raza | github.com/Muhammad-Asim-raza

## Architecture
Internet -> WAF -> ALB (public) -> ECS Fargate (private) -> RDS (database subnets)
Security groups chain ALB -> app -> DB. S3 gateway endpoint avoids NAT costs.

## Stacks (deploy order)
| Stack | Contents |
|-------|----------|
| 00-guardrails | Monthly budget (actual + forecast), anomaly detection |
| 01-network | VPC, 2 AZs, public/private/db subnets, IGW, NAT, S3 endpoint |
| 02-security | KMS key (rotation), generated DB secret, chained SGs |
| 03-data | RDS PostgreSQL, KMS-encrypted, private, snapshot on delete |
| 04-app | ECR (immutable, scan on push), ECS service, ALB, WAF, autoscaling |
| 05-observability | SNS, alarms (5xx, unhealthy, p99, CPU, storage), dashboard |

## Security decisions
- No access keys anywhere: IAM roles, OIDC in CI
- Database never public; reachable only from the app security group
- Secrets generated in AWS, injected by ECS, never in templates or env vars
- Encryption at rest with KMS, WAF in count mode before blocking
- ECR tags immutable; deployment circuit breaker with rollback

## Reliability decisions
- Two AZs for ALB and tasks; ECS replaces failed tasks
- Production flag enables Multi-AZ RDS, deletion protection, longer retention
- Single NAT in staging (cost); one per AZ recommended in production

## Cost
Roughly 4-6 USD/day while running (NAT, ALB, RDS, Fargate); verify with the
AWS Pricing Calculator. Tear down after use: `scripts/teardown.sh`.

## Usage
    export ALERT_EMAIL=you@example.com
    ./scripts/deploy.sh staging
    ./scripts/verify.sh staging
    ./scripts/teardown.sh staging

## Known limitations / next steps
- HTTP only unless a certificate ARN is supplied (Route 53 + ACM, Day 65)
- Templates are linted and validated in CI; rebuild with Terraform in Phase 7A
- Add a DR region, read replica, and blue/green via CodeDeploy
