# Well-Architected Review: DevOps Journey (Phase 6 stack)
Reviewer: Asim Raza | Date: Day 69
Mark each: OK / RISK / N/A, and write the fix.

## Operational Excellence
- [ ] All infrastructure defined in CloudFormation (Days 61-68)?
- [ ] Deployments automated through CI/CD, no console changes?
- [ ] Runbook link in every alarm description?
- [ ] Dashboards for golden signals (Day 64)?
- [ ] Post-incident reviews written and tracked?

## Security
- [ ] No long-lived access keys; roles/OIDC everywhere (Day 54)?
- [ ] MFA on root and humans; root keys deleted?
- [ ] Data in private subnets; SGs chain from the ALB SG (55, 66)?
- [ ] KMS encryption at rest, TLS in transit, secrets in Secrets Manager (68)?
- [ ] WAF on public entry points; CloudTrail multi-region; GuardDuty on?
- [ ] IMDSv2 required on instances (56, 67)?

## Reliability
- [ ] Two or more AZs for ALB, ASG, RDS (66, 67, 58)?
- [ ] Health checks cheap and correct; self-healing verified by killing an instance?
- [ ] RDS backups on; a restore actually tested (58)?
- [ ] Alarms on errors, latency, saturation, disk (64)?
- [ ] Service quotas checked (vCPU, ENIs, Lambda concurrency)?
- [ ] DR plan: RPO/RTO written down and tested?

## Performance Efficiency
- [ ] Instance types chosen from data (Compute Optimizer)?
- [ ] Scaling on a demand metric, load tested (67)?
- [ ] Caching considered (CloudFront, ElastiCache)?
- [ ] p95/p99 latency tracked, not averages?

## Cost Optimization
- [ ] All resources tagged Project/Environment/Owner?
- [ ] Budget + anomaly alerts active (today)?
- [ ] Waste audit run, orphans removed (today)?
- [ ] Non-prod scheduled off; Multi-AZ only in prod?
- [ ] S3 lifecycle + log retention set (57, 64)?
- [ ] Commitments sized to the stable floor only?
- [ ] NAT/data-transfer reviewed, gateway endpoints in place?

## Sustainability
- [ ] Graviton evaluated for compute?
- [ ] Idle resources removed, scale-to-demand enabled?
- [ ] Data retention minimized and tiered?

## Top 3 risks to fix first
1.
2.
3.
