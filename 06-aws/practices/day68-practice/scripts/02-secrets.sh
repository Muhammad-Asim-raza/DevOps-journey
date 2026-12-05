#!/bin/bash
# ================================================
# 02-secrets.sh
# Secrets Manager + rotation + least-privilege read + SSM
# Author: Asim Raza - Day 68
# ================================================
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "============================================"
echo "   SECRETS MANAGER"
echo "============================================"

echo ""
echo "[ 1. Create a secret (never put the value in shell history) ]"
echo "  Generate the password inside AWS, nobody types it:"
echo "  aws secretsmanager create-secret --name prod/devops-journey/db \\"
echo "    --kms-key-id alias/devops-journey-app \\"
echo "    --secret-string '{\"username\":\"dbadmin\",\"password\":\"PLACEHOLDER\"}'"
echo "  Better: let RDS own it:"
echo "  aws rds create-db-instance ... --manage-master-user-password"
echo "  RDS then creates AND rotates the master secret itself (Day 58 upgrade)."
echo "  Name with a path (env/app/name) so IAM can scope by prefix."

echo ""
echo "[ 2. Read it in code (cache it!) ]"
cat << 'EOF'
  import boto3, json
  _sm = boto3.client("secretsmanager")          # module level (Day 62 pattern)
  _cache = {}
  def get_db_secret():
      if "db" not in _cache:
          r = _sm.get_secret_value(SecretId="prod/devops-journey/db")
          _cache["db"] = json.loads(r["SecretString"])
      return _cache["db"]
EOF
echo "  Calling GetSecretValue on every request is slow and costs money."
echo "  AWS provides caching clients/extensions (e.g. the Lambda extension)."
echo "  On auth failure, refetch once (the secret may have rotated)."

echo ""
echo "[ 3. Rotation ]"
echo "  aws secretsmanager rotate-secret --secret-id prod/devops-journey/db \\"
echo "    --rotation-lambda-arn LAMBDA_ARN --rotation-rules AutomaticallyAfterDays=30"
echo "  Four steps: createSecret → setSecret → testSecret → finishSecret."
echo "  Stages: AWSCURRENT, AWSPENDING, AWSPREVIOUS."
echo "  Apps must tolerate rotation: fetch at startup and refetch on failure."
echo "  Alternating-users strategy avoids brief auth failures."

echo ""
echo "[ 4. Least-privilege read policy (attach to the task/instance role) ]"
cat > ../configs/read-secret-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": "secretsmanager:GetSecretValue",
    "Resource": "arn:aws:secretsmanager:us-east-1:ACCOUNT:secret:prod/devops-journey/*"
  }]
}
EOF
echo "  Saved configs/read-secret-policy.json (also needs kms:Decrypt on the key"
echo "  if you used a customer managed key)."

echo ""
echo "[ 5. How it reaches containers and functions ]"
echo "  ECS (Day 59): task def 'secrets' → valueFrom secret ARN"
echo "  EKS (Day 60): External Secrets Operator / CSI driver + IRSA"
echo "  Lambda (Day 62): env var holds the secret NAME, code fetches it"

echo ""
echo "[ 6. SSM Parameter Store for config ]"
echo "  aws ssm put-parameter --name /devops-journey/prod/log-level --type String --value INFO"
echo "  aws ssm put-parameter --name /devops-journey/prod/api-key --type SecureString \\"
echo "    --key-id alias/devops-journey-app --value 'PLACEHOLDER'"
echo "  aws ssm get-parameters-by-path --path /devops-journey/prod/ --with-decryption"

echo ""
echo "[ 7. If a secret leaks ]"
echo "  1) Rotate NOW (assume compromised)  2) Check CloudTrail for use"
echo "  3) Fix the leak source               4) Add secret scanning (Day 51)"
echo "============================================"
