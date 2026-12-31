# secure-bucket

S3 bucket with public access blocked, TLS-only policy, encryption,
versioning, and lifecycle rules.

## Usage
    module "artifacts" {
      source = "../../modules/secure-bucket"
      name   = "myapp-staging-artifacts-123456789012"
      lifecycle_rules = { transition_ia_days = 30 }
    }

## Inputs
| Name | Type | Default | Description |
|------|------|---------|-------------|
| name | string | n/a (required) | Globally unique bucket name |
| versioning_enabled | bool | true | Keep versions |
| force_destroy | bool | false | Allow non-empty destroy (labs only) |
| kms_key_arn | string | null | SSE-KMS key; null = AES256 |
| lifecycle_rules | object | {} | noncurrent_expiration_days, abort_multipart_days, transition_ia_days |
| tags | map(string) | {} | Extra tags |

## Outputs
id, arn, bucket_regional_domain_name

## Requirements
Terraform >= 1.5, AWS provider >= 5, < 6
