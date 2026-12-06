#!/bin/bash
# ================================================
# 03-waf.sh
# Web ACL with rate limit + managed rules (Count mode first)
# Author: Asim Raza - Day 68
# ================================================
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
echo "============================================"
echo "   AWS WAF"
echo "============================================"

echo ""
echo "[ 1. Create the web ACL ]"
echo "  aws wafv2 create-web-acl --name devops-journey-acl --scope REGIONAL \\"
echo "    --default-action Allow={} \\"
echo "    --rules file://../configs/web-acl-rules.json \\"
echo "    --visibility-config SampledRequestsEnabled=true,CloudWatchMetricsEnabled=true,MetricName=devops-journey-acl \\"
echo "    --region $REGION"

echo 'ACL_ARN=$(aws wafv2 create-web-acl --name devops-journey-acl --scope REGIONAL \'
echo '    --default-action Allow={} --rules file://../configs/web-acl-rules.json \'
echo '    --visibility-config SampledRequestsEnabled=true,CloudWatchMetricsEnabled=true,MetricName=devops-journey-acl \'
echo '    --query Summary.ARN --output text --region "$REGION" 2>/dev/null) || ACL_ARN="arn:aws:wafv2:${REGION}:123456789012:regional/webacl/devops-journey-acl/demo"'

echo ""
echo "[ 2. Associate with the Day 66 ALB ]"
echo "  aws wafv2 associate-web-acl --web-acl-arn \$ACL_ARN --resource-arn \$LB_ARN"

echo ""
echo "[ 3. THE SAFE ROLLOUT ]"
echo "  a) Deploy managed groups in COUNT (OverrideAction Count) as above."
echo "  b) Watch sampled requests + CloudWatch metrics for 1-2 weeks."
echo "  c) Find false positives (legit requests that would be blocked),"
echo "     add exclusions/scope-down for them."
echo "  d) Switch groups to block (OverrideAction None = use group's actions)."
echo "  Going straight to block can take down legitimate traffic,"
echo "  e.g. large JSON bodies tripping size rules."
echo "  The rate rule above blocks right away because 1000 req/5min per IP"
echo "  is generous; tune for your traffic."

echo ""
echo "[ 4. Test ]"
echo "  curl -i \"http://ALB/?id=1'%20OR%20'1'='1\"        # SQLi-like probe"
echo "  Look in WAF sampled requests / metrics for the rule that matched."
echo "  Only test against systems you own."

echo ""
echo "[ 5. Logging ]"
echo "  aws wafv2 put-logging-configuration --logging-configuration \\"
echo "    ResourceArn=\$ACL_ARN,LogDestinationConfigs=arn:aws:logs:...:log-group:aws-waf-logs-devops"
echo "  Destination name must start with  aws-waf-logs-."
echo "  Redact headers like authorization/cookie."

echo ""
echo "[ WAF IS NOT A SUBSTITUTE FOR SECURE CODE ]"
echo "  It reduces noise and blocks known patterns. Fix the SQL injection"
echo "  in the app (Day 51 SAST); WAF is a seatbelt, not the brakes."
echo "============================================"
