#!/bin/bash
# ================================================
# 01-visibility.sh
# Budgets, tags, Cost Explorer queries, anomaly detection
# Author: Asim Raza - Day 69
# ================================================
ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null || echo 123456789012)
EMAIL="${ALERT_EMAIL:-you@example.com}"
START=$(date -u -d '30 days ago' +%F 2>/dev/null || date -u -v-30d +%F)
END=$(date -u +%F)

echo "============================================"
echo "   COST VISIBILITY"
echo "============================================"

echo ""
echo "[ 1. Monthly budget with 80% actual + 100% forecast alerts ]"
cat > ../configs/budget.json << EOF
{"BudgetName":"devops-journey-monthly","BudgetType":"COST","TimeUnit":"MONTHLY",
 "BudgetLimit":{"Amount":"20","Unit":"USD"}}
EOF
cat > ../configs/budget-notifications.json << EOF
[
 {"Notification":{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN",
   "Threshold":80,"ThresholdType":"PERCENTAGE"},
  "Subscribers":[{"SubscriptionType":"EMAIL","Address":"$EMAIL"}]},
 {"Notification":{"NotificationType":"FORECASTED","ComparisonOperator":"GREATER_THAN",
   "Threshold":100,"ThresholdType":"PERCENTAGE"},
  "Subscribers":[{"SubscriptionType":"EMAIL","Address":"$EMAIL"}]}
]
EOF
echo "aws budgets create-budget --account-id \"$ACCOUNT\" \\"
echo "  --budget file://../configs/budget.json \\"
echo "  --notifications-with-subscribers file://../configs/budget-notifications.json"
echo "  (would create; needs billing permissions)"
echo "  FORECASTED alerts warn you BEFORE you overspend. (Day 53 + 64 promise,"
echo "  now with forecasting.) Budgets can also trigger actions (e.g. apply"
echo "  an IAM deny policy) when a limit is reached."

echo ""
echo "[ 2. Cost by service, last 30 days ]"
echo "  aws ce get-cost-and-usage --time-period Start=$START,End=$END \\"
echo "    --granularity MONTHLY --metrics UnblendedCost \\"
echo "    --group-by Type=DIMENSION,Key=SERVICE"
echo "  (needs Cost Explorer enabled + credentials)"
echo "  Cost Explorer API calls cost about \$0.01 each; the console is free."

echo ""
echo "[ 3. Cost by tag (works only after the tag is ACTIVATED) ]"
echo "  aws ce get-cost-and-usage --time-period Start=$START,End=$END \\"
echo "    --granularity MONTHLY --metrics UnblendedCost \\"
echo "    --group-by Type=TAG,Key=Project"
echo "  A big 'No tag' bucket = untagged spend nobody owns."

echo ""
echo "[ 4. Tagging policy that actually works ]"
echo "  Required tags: Project, Environment, Owner."
echo "  Enforce in IaC (CloudFormation Tags, stack-level tags propagate)."
echo "  Enforce in AWS Organizations with tag policies; detect gaps with"
echo "  AWS Config rule required-tags; Checkov in CI (Day 51)."
echo "  Find untagged resources:"
echo "  aws resourcegroupstaggingapi get-resources --tag-filters Key=Project"

echo ""
echo "[ 5. Cost Anomaly Detection ]"
echo "  aws ce create-anomaly-monitor --anomaly-monitor \\"
echo "    MonitorName=services,MonitorType=DIMENSIONAL,MonitorDimension=SERVICE"
echo "  aws ce create-anomaly-subscription ...   # alert threshold + email/SNS"
echo "  Catches the runaway Lambda loop or crypto-mining incident within a day."
echo "============================================"
