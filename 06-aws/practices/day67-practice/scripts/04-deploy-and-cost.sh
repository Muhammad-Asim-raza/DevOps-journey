#!/bin/bash
echo "============================================"
echo "   DEPLOYING, DRAINING, AND SAVING MONEY"
echo "============================================"
cat << 'EOF'
[ INSTANCE REFRESH = rolling deployment of a new template version ]
  1. aws ec2 create-launch-template-version ... (new AMI)
  2. Start the refresh:
     aws autoscaling start-instance-refresh --auto-scaling-group-name devops-journey-asg \
       --preferences '{"MinHealthyPercentage":90,"InstanceWarmup":120,
                       "AutoRollback":true,
                       "CheckpointPercentages":[20,50],"CheckpointDelay":300}'
  3. Watch:
     aws autoscaling describe-instance-refreshes --auto-scaling-group-name devops-journey-asg
  MinHealthyPercentage 90 keeps capacity during the roll.
  Checkpoints pause at 20% and 50% so you can verify (a canary).
  AutoRollback reverts if the refresh fails or alarms fire.
  Same idea as Day 50 rolling updates, for VMs.

[ LIFECYCLE HOOKS: run code at launch/terminate ]
  Pending:Wait    configure before the instance joins the ALB
  Terminating:Wait drain jobs, upload logs, deregister from systems
  The instance waits (up to a heartbeat timeout) until you call:
  aws autoscaling complete-lifecycle-action ...
  Common uses: finish in-flight queue work, copy logs to S3,
  run Ansible, graceful shutdown of stateful services.

[ MIXED INSTANCES POLICY + SPOT (Day 53 pricing) ]
  Run a base of On-Demand and burst on cheaper Spot, across
  several instance types so Spot capacity pools are plentiful:
  {
    "InstancesDistribution": {
      "OnDemandBaseCapacity": 2,
      "OnDemandPercentageAboveBaseCapacity": 25,
      "SpotAllocationStrategy": "price-capacity-optimized"},
    "LaunchTemplate": {"Overrides": [
      {"InstanceType":"t3.small"},{"InstanceType":"t3a.small"},
      {"InstanceType":"m5.large"},{"InstanceType":"m5a.large"}]}
  }
  Spot can be reclaimed with a 2-minute warning: apps must be
  stateless and handle SIGTERM. Enable Capacity Rebalancing.
  Never run your only baseline capacity on Spot.

[ WARM POOLS ]
  Pre-initialized stopped instances for faster scale-out when
  boot/bake time is long. Pay only storage while stopped.

[ COST CONTROL ]
  Max size is your bill's safety brake.
  Scale on a real demand metric, scale in steadily.
  Use Savings Plans/Reserved for the steady baseline,
  Spot for the burst, scheduled scale-down for non-prod.
  Verify with Cost Explorer filtered by the Project tag.

[ ECS / EKS EQUIVALENTS ]
  ECS service auto scaling (Day 59), HPA + Cluster Autoscaler or
  Karpenter (Day 60). Same ideas: scale on demand, keep headroom.
EOF
echo "============================================"
