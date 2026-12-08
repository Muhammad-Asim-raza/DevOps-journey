#!/bin/bash
# ================================================
# 03-savings-levers.sh
# Right-sizing data, schedule math, endpoint fix, retention
# Author: Asim Raza - Day 69
# ================================================
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
echo "============================================"
echo "   SAVINGS LEVERS"
echo "============================================"

echo ""
echo "[ 1. Compute Optimizer recommendations ]"
echo "  aws compute-optimizer update-enrollment-status --status Active"
echo "  (needs ~14 days of metrics to recommend)"
echo "aws compute-optimizer get-ec2-instance-recommendations \\"
echo "  --query 'instanceRecommendations[].[instanceArn,finding,currentInstanceType]' \\"
echo "  --output table --region \"\$REGION\" 2>/dev/null || echo \"  (opt in first; needs credentials)\""

echo ""
echo "[ 2. Schedule math: is it worth it? ]"
python3 - << 'PY'
HOURS_MONTH = 730
def monthly(rate, hours): return rate * hours
rate = 0.0416   # example t3.medium On-Demand $/hr (verify current price!)
always = monthly(rate, HOURS_MONTH)
office = monthly(rate, 12 * 22)          # 12h x ~22 weekdays
print(f"  Example rate ${rate}/hr (illustrative, check pricing page)")
print(f"  24x7:           ${always:7.2f}/month")
print(f"  Office hours:   ${office:7.2f}/month  (saves {100*(1-office/always):.0f}%)")
PY

echo ""
echo "[ 3. NAT Gateway bypass for S3 (free Gateway endpoint) ]"
echo "  aws ec2 create-vpc-endpoint --vpc-id vpc-xxx \\"
echo "    --service-name com.amazonaws.\${REGION}.s3 --vpc-endpoint-type Gateway \\"
echo "    --route-table-ids rtb-PRIVATE"
echo "  Large S3/ECR-layer downloads from private subnets stop flowing"
echo "  through (and being billed by) the NAT Gateway."
echo "  Find the culprit: VPC Flow Logs + Athena, or CloudWatch"
echo "  BytesOutToDestination on the NAT gateway."

echo ""
echo "[ 4. Gp2 -> gp3, no downtime ]"
echo "  aws ec2 modify-volume --volume-id vol-xxx --volume-type gp3"

echo ""
echo "[ 5. Set retention on every log group lacking it ]"
echo "  for g in \$(aws logs describe-log-groups --query 'logGroups[?retentionInDays==null].logGroupName' --output text); do"
echo "    aws logs put-retention-policy --log-group-name \"\$g\" --retention-in-days 30"
echo "  done"
echo "  Review before running: some groups may be compliance-required."

echo ""
echo "[ 6. Savings Plan sizing method ]"
echo "  Look at the last 30-60 days of the hourly On-Demand spend in"
echo "  Cost Explorer. Commit to roughly the LOWEST sustained hourly"
echo "  level (the floor), not the average. Leave peaks On-Demand/Spot."
echo "  Check Cost Explorer > Savings Plans > Recommendations."
echo "  Commitments are binding: be conservative until usage is predictable."
echo "============================================"
