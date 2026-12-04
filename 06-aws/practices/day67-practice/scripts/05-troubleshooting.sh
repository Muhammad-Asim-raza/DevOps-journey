#!/bin/bash
echo "============================================"
echo "   ASG TROUBLESHOOTING"
echo "============================================"
cat << 'EOF'
FIRST COMMAND ALWAYS:
  aws autoscaling describe-scaling-activities --auto-scaling-group-name NAME
  The StatusMessage explains most failures.

SYMPTOM → CAUSE
  Launch fails "InsufficientInstanceCapacity"
      AZ/type out of capacity: add more subnets/AZs and instance types
  Launch fails "VcpuLimitExceeded"
      Account quota: request a Service Quotas increase
  Launch fails (AMI / key / SG / profile errors)
      Launch template references something deleted or in another VPC/region
  Instances launch then terminate repeatedly (a boot loop)
      Health check grace period too short, app slow to start, or the
      health check path fails; ELB health type kills them
  Never scales out
      Already at max; metric not reporting (alarm INSUFFICIENT_DATA);
      still within warmup; CPU low because app is I/O bound
  Never scales in
      Min reached; instance scale-in protection; one of several policies
      still wants capacity; ALB request metric above target
  Flapping out/in
      Targets too close, warmup too short; widen and lengthen
  Instances healthy in EC2 but unhealthy in ALB
      Check SG from ALB SG, app port, path, bound address (Day 66)
  Scale-out too slow
      Long user-data installs: bake an AMI; add warm pool;
      predictive/scheduled scaling for known peaks
  Unexpected bill
      Max too high, forgotten dev ASG, scale-in blocked, NAT/ALB costs
EOF
echo "============================================"
