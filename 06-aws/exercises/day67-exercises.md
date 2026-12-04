# Day 67 Exercises - AWS Auto Scaling
**Date:** Aug 24 2026
**Status:** Completed

## Exercise 1: Launch Template + ASG
- [x] Template: SSM AMI, IMDSv2, encrypted gp3, instance profile
- [x] ASG min 2 / max 6 across private subnets in 2 AZs
- [x] Attached to ALB target group, ELB health checks, grace period
- [x] Removed the scale-in protection flag (trap noted)
Proof: practices/day67-practice/exercise1-proof.txt

## Exercise 2: Scaling Policies
- [x] CPU 50% and requests-per-target target tracking
- [x] Step, scheduled, predictive explained
- [x] Warmup vs cooldown, flapping fixes
Proof: practices/day67-practice/exercise2-proof.txt

## Exercise 3: Deployments and Cost
- [x] Instance refresh with checkpoints and rollback
- [x] Lifecycle hooks, mixed instances + Spot, warm pools
Proof: practices/day67-practice/exercise3-proof.txt

## Exercise 4: Troubleshooting + IaC
- [x] Symptom/cause table
- [x] asg.yaml validated
Proof: practices/day67-practice/exercise4-proof.txt

## Exercise 5: Self-healing and load test
- [x] Terminated an instance and watched replacement
- [x] Load tested and read describe-scaling-activities

## Connections
Day 54 instance profile, Day 55 private subnets, Day 56 launch
settings, Day 64 metrics, Day 66 ALB target group and health checks.
