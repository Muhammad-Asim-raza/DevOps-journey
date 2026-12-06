# Day 68 Exercises - AWS Security
**Date:** Aug 25 2026
**Status:** Completed

## Exercise 1: KMS
- [x] Customer managed key + alias + rotation
- [x] Encrypt/decrypt, data key (envelope) explained
- [x] Key policy with kms:ViaService condition
Proof: practices/day68-practice/exercise1-proof.txt

## Exercise 2: Secrets
- [x] Secret created, cached read pattern, rotation steps
- [x] Least-privilege read policy
- [x] Secrets Manager vs Parameter Store decision
Proof: practices/day68-practice/exercise2-proof.txt

## Exercise 3: WAF
- [x] Web ACL: rate limit + managed rules in COUNT mode
- [x] Associated to ALB, safe rollout plan
Proof: practices/day68-practice/exercise3-proof.txt

## Exercise 4: Detection
- [x] CloudTrail lookup, trail design
- [x] GuardDuty, Config rules, risky-event alarms
- [x] Compromised-key response steps
Proof: practices/day68-practice/exercise4-proof.txt

## Exercise 5: Baseline as code
- [x] security-baseline.yaml validated

## Connections
Day 54 IAM + Access Analyzer, Day 56 IMDSv2, Day 57 S3 encryption,
Day 58 RDS secrets, Day 51 scanning, Day 63/66 WAF attachment points,
Day 64 alarms on CloudTrail events.
