#!/bin/bash
# ================================================
# 03-scaling-policies.sh
# Target tracking, step, scheduled, predictive
# Author: Asim Raza - Day 67
# ================================================
APP="devops-journey"; ASG="${APP}-asg"
echo "============================================"
echo "   SCALING POLICIES"
echo "============================================"

echo ""
echo "[ 1. TARGET TRACKING (start here) ]"
echo "  You state a target; AWS creates and manages the alarms."
echo ""
echo "  CPU example:"
cat << 'EOF'
  aws autoscaling put-scaling-policy --auto-scaling-group-name devops-journey-asg \
    --policy-name cpu-50 --policy-type TargetTrackingScaling \
    --target-tracking-configuration '{
      "TargetValue": 50.0,
      "PredefinedMetricSpecification":
        {"PredefinedMetricType": "ASGAverageCPUUtilization"}}'
EOF
echo ""
echo "  Better for web fleets: requests per target (configs/target-tracking.json):"
echo "  aws autoscaling put-scaling-policy --auto-scaling-group-name $ASG \\"
echo "    --policy-name rps-per-target --policy-type TargetTrackingScaling \\"
echo "    --target-tracking-configuration file://../configs/target-tracking.json"
echo ""
echo "  Why requests/target beats CPU: it measures the work arriving,"
echo "  so it reacts BEFORE CPU climbs, and it works for I/O-bound apps."
echo "  ResourceLabel format: app/<lb-name>/<lb-id>/targetgroup/<tg-name>/<tg-id>"
echo "  Scale-out is aggressive; scale-in is deliberately conservative."

echo ""
echo "[ 2. STEP SCALING (needs your own alarm) ]"
echo "  Different response by breach size:"
echo "    CPU 60-75%  → +1 instance"
echo "    CPU 75-90%  → +2 instances"
echo "    CPU >90%    → +4 instances"
echo "  aws autoscaling put-scaling-policy --auto-scaling-group-name $ASG \\"
echo "    --policy-name cpu-steps --policy-type StepScaling \\"
echo "    --adjustment-type ChangeInCapacity --metric-aggregation-type Average \\"
echo "    --estimated-instance-warmup 120 \\"
echo "    --step-adjustments MetricIntervalLowerBound=0,MetricIntervalUpperBound=15,ScalingAdjustment=1 \\"
echo "                       MetricIntervalLowerBound=15,ScalingAdjustment=3"
echo "  Intervals are relative to the alarm threshold. Then point a"
echo "  CloudWatch alarm's --alarm-actions at the returned PolicyARN."
echo "  Use when you need custom shape; otherwise prefer target tracking."

echo ""
echo "[ 3. SCHEDULED ]"
echo "  Known patterns: pre-scale before the 9am rush, shrink at night."
echo "  aws autoscaling put-scheduled-update-group-action \\"
echo "    --auto-scaling-group-name $ASG --scheduled-action-name weekday-morning \\"
echo "    --recurrence '0 8 * * MON-FRI' --time-zone Asia/Karachi \\"
echo "    --min-size 4 --max-size 12 --desired-capacity 4"
echo "  aws autoscaling put-scheduled-update-group-action \\"
echo "    --auto-scaling-group-name $ASG --scheduled-action-name night \\"
echo "    --recurrence '0 22 * * *' --time-zone Asia/Karachi \\"
echo "    --min-size 2 --max-size 6 --desired-capacity 2"
echo "  Dev/test: scale to 0 outside work hours for big savings."

echo ""
echo "[ 4. PREDICTIVE ]"
echo "  Learns daily/weekly cycles (needs about 24 h+ of history) and"
echo "  scales ahead of the load. Start in forecast-only mode to compare"
echo "  with reality before letting it act."
echo "  Combine: predictive (anticipate) + target tracking (react)."

echo ""
echo "[ COOLDOWN vs WARMUP ]"
echo "  Warmup   : time a new instance needs before its metrics count."
echo "             Without it, the group sees 'still high load' from"
echo "             instances not yet serving and over-scales."
echo "  Cooldown : minimum gap between scaling actions (mainly simple"
echo "             scaling; target tracking uses warmup + its own logic)."
echo "  Flapping (out, in, out, in) = thresholds too close, warmup too"
echo "  short, or scale-in too eager. Fix with longer warmup and scale-in"
echo "  conservatism."

echo ""
echo "[ MULTIPLE POLICIES ]"
echo "  If several target-tracking policies exist, the group scales out"
echo "  when ANY needs capacity and scales in only if ALL agree."

echo ""
echo "[ LOAD TEST IT ]"
echo "  hey -z 5m -c 50 http://YOUR-ALB/health      (or: ab, wrk, k6)"
echo "  watch: aws autoscaling describe-scaling-activities ..."
echo "============================================"
