#!/bin/bash
# ================================================
# 04-detection.sh
# CloudTrail, GuardDuty, Config, alarms on risky events
# Author: Asim Raza - Day 68
# ================================================
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
echo "============================================"
echo "   DETECTION AND AUDIT"
echo "============================================"

echo ""
echo "[ 1. CloudTrail trail (all regions, validated, to S3) ]"
echo "  aws cloudtrail create-trail --name org-audit --s3-bucket-name MY-TRAIL-BUCKET \\"
echo "    --is-multi-region-trail --enable-log-file-validation"
echo "  aws cloudtrail start-logging --name org-audit"
echo "  The bucket needs the CloudTrail bucket policy; block public access;"
echo "  lifecycle old logs to Glacier (Day 57)."

echo ""
echo "[ 2. Query recent events (works without a trail, 90 days) ]"
echo "  aws cloudtrail lookup-events --lookup-attributes \\"
echo "    AttributeKey=EventName,AttributeValue=DeleteSecurityGroup --max-results 5"
echo "  aws cloudtrail lookup-events --lookup-attributes \\"
echo "    AttributeKey=Username,AttributeValue=root"

echo 'aws cloudtrail lookup-events --max-results 3 \'
echo '    --query '\''Events[].[EventTime,EventName,Username]'\'' --output table \'
echo '    --region "$REGION" 2>/dev/null || echo "  (configure credentials to run live)"'

echo ""
echo "[ 3. Enable GuardDuty ]"
echo "  aws guardduty create-detector --enable --finding-publishing-frequency FIFTEEN_MINUTES"
echo "  aws guardduty list-findings --detector-id DETECTOR_ID"
echo "  Route findings: EventBridge rule on  source=aws.guardduty  → SNS."

echo ""
echo "[ 4. Example EventBridge pattern: high-severity findings ]"
cat << 'EOF'
  {"source": ["aws.guardduty"],
   "detail-type": ["GuardDuty Finding"],
   "detail": {"severity": [{"numeric": [">=", 7]}]}}
EOF

echo ""
echo "[ 5. AWS Config managed rules (examples) ]"
echo "  s3-bucket-public-read-prohibited   rds-storage-encrypted"
echo "  iam-user-mfa-enabled               restricted-ssh"
echo "  root-account-mfa-enabled           encrypted-volumes"
echo "  aws configservice put-config-rule --config-rule file://rule.json"

echo ""
echo "[ 6. Alarm: root account usage (CloudTrail → CloudWatch Logs) ]"
echo "  Metric filter pattern on the trail's log group:"
echo "  { \$.userIdentity.type = \"Root\" && \$.userIdentity.invokedBy NOT EXISTS &&"
echo "    \$.eventType != \"AwsServiceEvent\" }"
echo "  → metric → alarm → SNS (Day 64 mechanics)."
echo "  Do the same for: StopLogging/DeleteTrail, ScheduleKeyDeletion,"
echo "  ConsoleLogin failures, IAM policy changes, SG changes."

echo ""
echo "[ 7. Incident first steps (compromised key) ]"
echo "  1. Deactivate the key (don't delete yet: keep evidence)"
echo "     aws iam update-access-key --access-key-id AKIA... --status Inactive"
echo "  2. Review CloudTrail for what it did and where from"
echo "  3. Revoke active sessions for roles (attach an inline deny policy"
echo "     with aws:TokenIssueTime condition)"
echo "  4. Rotate dependent secrets, check for new IAM users/keys/roles"
echo "  5. Check unexpected EC2 (crypto mining) in all regions"
echo "  6. Write the post-mortem; add a preventive control"
echo "============================================"
