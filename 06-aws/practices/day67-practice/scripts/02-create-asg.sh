#!/bin/bash
# ================================================
# 02-create-asg.sh
# ASG across 2 AZs attached to the Day 66 target group
# Author: Asim Raza - Day 67
# ================================================
source ../../day66-practice/configs/alb-config.sh 2>/dev/null || {
  TG_ARN="arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/demo/x"; }
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
APP="devops-journey"
SUBNETS="${PRIVATE_SUBNETS:-subnet-aaa,subnet-bbb}"   # PRIVATE subnets, 2 AZs

echo "============================================"
echo "   CREATE AUTO SCALING GROUP"
echo "============================================"

echo "aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name \"\${APP}-asg\" \
  --launch-template LaunchTemplateName=\"\${APP}-lt\",Version='\$Latest' \
  --min-size 2 --max-size 6 --desired-capacity 2 \
  --vpc-zone-identifier \"\$SUBNETS\" \
  --target-group-arns \"\$TG_ARN\" \
  --health-check-type ELB --health-check-grace-period 120 \
  --default-instance-warmup 120 \
  --new-instances-protected-from-scale-in \
  --tags Key=Project,Value=devops-journey,PropagateAtLaunch=true \
  --region \"\$REGION\" 2>/dev/null && echo \"✅ ASG created\" || echo \"(would create)\""

echo ""
echo "[ FLAG BY FLAG ]"
echo "  --min 2 --max 6 --desired 2  HA floor of 2 (one per AZ), cost cap 6"
echo "  --vpc-zone-identifier        PRIVATE subnets in 2+ AZs (Day 55)"
echo "  --target-group-arns          auto register/deregister with the ALB"
echo "  --health-check-type ELB      replace instances the ALB calls unhealthy"
echo "                               (default EC2 type misses a hung app)"
echo "  --health-check-grace-period  seconds before health checks count"
echo "                               (> boot + app start; too low = kill loop)"
echo "  --default-instance-warmup    new instances excluded from metric"
echo "                               averages until warmed up"
echo ""
echo "  Note: the last flag above protects NEW instances from scale-in."
echo "  Remove it unless you manage protection yourself; most ASGs"
echo "  should NOT use it."

echo ""
echo "[ INSPECT ]"
echo "  aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names ${APP}-asg"
echo "  aws autoscaling describe-scaling-activities --auto-scaling-group-name ${APP}-asg \\"
echo "    --max-items 10     <- WHY it launched/terminated (first debug stop)"
echo "  aws autoscaling describe-auto-scaling-instances"

echo ""
echo "[ SELF-HEALING DEMO ]"
echo "  Terminate one instance manually and watch a replacement appear:"
echo "  aws autoscaling terminate-instance-in-auto-scaling-group \\"
echo "    --instance-id i-XXXX --no-should-decrement-desired-capacity"
echo "  (--should-decrement-desired-capacity would shrink the group instead)"
echo "============================================"
