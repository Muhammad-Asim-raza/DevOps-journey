#!/bin/bash
# guard.sh - refuse to run terraform in production without confirmation
set -euo pipefail
DIR=$(basename "$PWD")
ACCT=$(aws sts get-caller-identity --query Account --output text)
echo "Directory: $DIR   AWS account: $ACCT"
if [ "$DIR" = "production" ]; then
  read -p "You are in PRODUCTION. Type the word production to continue: " A
  [ "$A" = "production" ] || { echo "aborted"; exit 1; }
fi
terraform "$@"
