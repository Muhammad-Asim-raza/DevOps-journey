#!/bin/bash
# ================================================
# 01-launch-template.sh
# Create a versioned launch template
# Author: Asim Raza - Day 67
# ================================================
echo 'source ../../day66-practice/configs/alb-config.sh 2>/dev/null || { APP_SG=sg-app-demo; }'
echo 'REGION="${AWS_DEFAULT_REGION:-us-east-1}"'
echo 'APP="devops-journey"'

echo "============================================"
echo "   LAUNCH TEMPLATE"
echo "============================================"

# Latest Amazon Linux 2023 AMI via SSM (never hardcode AMI IDs)
echo '# Latest Amazon Linux 2023 AMI via SSM (never hardcode AMI IDs)'
echo 'AMI=$(aws ssm get-parameter \'
echo '  --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \'
echo '  --query Parameter.Value --output text --region "$REGION" 2>/dev/null) || AMI="ami-0demo123456"'
echo 'echo "AMI: $AMI  (resolved from the public SSM parameter)"'

echo 'USERDATA=$(base64 -w0 ../configs/userdata.sh 2>/dev/null || base64 ../configs/userdata.sh | tr -d '"'"'\n'"'"')'

echo 'cat > ../configs/launch-template.json << EOF'
echo '{'
echo '  "ImageId": "$AMI",'
echo '  "InstanceType": "t3.micro",'
echo '  "SecurityGroupIds": ["$APP_SG"],'
echo '  "IamInstanceProfile": {"Name": "${APP}-ec2-profile"},'
echo '  "MetadataOptions": {"HttpTokens": "required", "HttpPutResponseHopLimit": 1},'
echo '  "BlockDeviceMappings": [{"DeviceName": "/dev/xvda",'
echo '    "Ebs": {"VolumeSize": 20, "VolumeType": "gp3", "Encrypted": true,'
echo '            "DeleteOnTermination": true}}],'
echo '  "Monitoring": {"Enabled": true},'
echo '  "UserData": "$USERDATA",'
echo '  "TagSpecifications": [{"ResourceType": "instance",'
echo '    "Tags": [{"Key": "Name", "Value": "${APP}-asg-instance"},'
echo '             {"Key": "ManagedBy", "Value": "AutoScaling"}]}]'
echo '}'
echo 'EOF'

echo 'aws ec2 create-launch-template --launch-template-name "${APP}-lt" \'
echo '    --version-description "v1 baseline" \'
echo '    --launch-template-data file://../configs/launch-template.json \'
echo '    --region "$REGION" >/dev/null 2>&1 && echo "✅ Launch template created" \'
echo '    || echo "(would create; needs credentials and an instance profile)"'

echo ""
echo "[ KEY POINTS ]"
echo "  HttpTokens=required      IMDSv2 only (Day 56 SSRF protection)"
echo "  IamInstanceProfile       role not keys (Day 54)"
echo "  Encrypted gp3 root       Day 56 best practice"
echo "  Monitoring.Enabled       1-minute metrics so scaling reacts faster"
echo "  AMI via SSM parameter    always current, no stale hardcoded IDs"
echo ""
echo "[ NEW VERSION ON CHANGE ]"
echo 'echo "  aws ec2 create-launch-template-version --launch-template-name ${APP}-lt \\"'
echo 'echo "    --source-version 1 --version-description '"'"'v2 new AMI'"'"' \\"'
echo 'echo "    --launch-template-data '"'"'{"ImageId":"ami-NEW"}'"'"'"'
echo "  Templates are immutable per version: change = new version."
echo ""
echo "[ GOLDEN AMI vs USER DATA ]"
echo "  User data runs on every launch: slow scale-out, can fail on"
echo "  package mirrors. Bake the app into an AMI (Packer, EC2 Image"
echo "  Builder) so new instances serve traffic in seconds."
echo "============================================"
