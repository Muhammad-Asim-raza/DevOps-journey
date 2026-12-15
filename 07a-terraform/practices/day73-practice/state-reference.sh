#!/bin/bash
echo "[ BACKEND ]  S3 + encrypt + versioning + lock (DynamoDB or use_lockfile)"
echo "[ KEY ]      one state per environment: path/env/terraform.tfstate"
echo "[ MIGRATE ]  terraform init -migrate-state"
echo "[ SURGERY ]  state pull (backup) > mv/rm > plan"
echo "[ REFACTOR ] moved {} ; ADOPT: import {} + plan"
echo "[ RECOVER ]  restore S3 object version; force-unlock last resort"
echo "[ SECURITY ] state holds secrets: private bucket, TLS, IAM-limited"
