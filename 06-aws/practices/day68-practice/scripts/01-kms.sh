#!/bin/bash
# ================================================
# 01-kms.sh
# Customer managed key, alias, rotation, encrypt/decrypt,
# envelope encryption, S3 default encryption
# Author: Asim Raza - Day 68
# ================================================
echo 'REGION="${AWS_DEFAULT_REGION:-us-east-1}"'
echo 'ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null || echo 123456789012)'

echo "============================================"
echo "   KMS"
echo "============================================"

echo ""
echo "[ 1. Create a customer managed key + alias ]"
echo 'KEY_ID=$(aws kms create-key --description "devops-journey app data key" \'
echo '    --tags TagKey=Project,TagValue=devops-journey \'
echo '    --query KeyMetadata.KeyId --output text --region "$REGION" 2>/dev/null) || KEY_ID="1234abcd-demo"'
echo 'aws kms create-alias --alias-name alias/devops-journey-app --target-key-id "$KEY_ID" \'
echo '    --region "$REGION" 2>/dev/null'
echo "  Key: $KEY_ID   Alias: alias/devops-journey-app"
echo "  Use ALIASES in code/config so you can swap the key later."

echo ""
echo "[ 2. Enable automatic rotation ]"
echo 'aws kms enable-key-rotation --key-id "$KEY_ID" --region "$REGION" 2>/dev/null && \'
echo '    echo "  ✅ rotation on (yearly, old material kept)" || echo "  (would enable)"'

echo ""
echo "[ 3. Encrypt and decrypt a small secret (<= 4 KB) ]"
echo "  echo -n 'hello' > /tmp/plain.txt"
echo "  aws kms encrypt --key-id alias/devops-journey-app \\"
echo "    --plaintext fileb:///tmp/plain.txt \\"
echo "    --query CiphertextBlob --output text | base64 -d > /tmp/cipher.bin"
echo "  aws kms decrypt --ciphertext-blob fileb:///tmp/cipher.bin \\"
echo "    --query Plaintext --output text | base64 -d"
echo "  (decrypt needs no key ID: the ciphertext records which key)"

echo ""
echo "[ 4. Envelope encryption: data keys ]"
echo "  aws kms generate-data-key --key-id alias/devops-journey-app --key-spec AES_256"
echo "  Returns Plaintext (use then DISCARD) + CiphertextBlob (store with data)."
echo "  Libraries (AWS Encryption SDK) do this for you. Don't invent crypto."

echo ""
echo "[ 5. Use the key across services ]"
echo "  S3 default encryption (Day 57), SSE-KMS:"
echo "  aws s3api put-bucket-encryption --bucket BUCKET --server-side-encryption-configuration \\"
echo "   '{\"Rules\":[{\"ApplyServerSideEncryptionByDefault\":{\"SSEAlgorithm\":\"aws:kms\","
echo "     \"KMSMasterKeyID\":\"alias/devops-journey-app\"},\"BucketKeyEnabled\":true}]}'"
echo "  BucketKeyEnabled cuts KMS request cost sharply."
echo "  RDS: --storage-encrypted --kms-key-id alias/...   (Day 58)"
echo "  EBS/EC2: Encrypted + KmsKeyId in the launch template (Day 67)"
echo "  Secrets Manager / SSM SecureString: choose the key too."
echo "  NOTE: RDS/EBS encryption must be chosen AT CREATION. To encrypt an"
echo "  existing one: snapshot > copy snapshot with encryption > restore."

echo ""
echo "[ 6. Key policy skeleton ]"
echo 'cat > ../configs/kms-key-policy.json << EOF'
echo '{'
echo '  "Version": "2012-10-17",'
echo '  "Statement": ['
echo '    {"Sid": "EnableIAMPolicies", "Effect": "Allow",'
echo '     "Principal": {"AWS": "arn:aws:iam::${ACCOUNT}:root"},'
echo '     "Action": "kms:*", "Resource": "*"},'
echo '    {"Sid": "AppRoleCanUseKeyViaS3Only", "Effect": "Allow",'
echo '     "Principal": {"AWS": "arn:aws:iam::${ACCOUNT}:role/devops-journey-ec2-role"},'
echo '     "Action": ["kms:Decrypt", "kms:GenerateDataKey"], "Resource": "*",'
echo '     "Condition": {"StringEquals": {"kms:ViaService": "s3.${REGION}.amazonaws.com"}}}'
echo '  ]'
echo '}'
echo 'EOF'
echo "  Saved configs/kms-key-policy.json"
echo "  First statement delegates to IAM. Never remove it carelessly:"
echo "  a key policy that locks out everyone needs AWS Support to fix."

echo ""
echo "[ 7. Cost and throttling ]"
echo "  ~\$1/key/month + ~\$0.03 per 10,000 requests. Heavy per-object"
echo "  KMS calls can throttle (shared quota): use S3 Bucket Keys,"
echo "  cache data keys, avoid KMS per request in hot loops."
echo "============================================"
