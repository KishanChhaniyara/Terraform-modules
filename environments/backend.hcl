# Shared S3 backend settings for all environments (non-secret).
# Local usage: terraform -chdir=environments/<env> init -backend-config=../backend.hcl
# CI passes the same values from repo variables TF_STATE_BUCKET, TF_STATE_REGION, TF_STATE_LOCK_TABLE.
bucket         = "CHANGE-ME-terraform-state"
region         = "us-east-1"
dynamodb_table = "CHANGE-ME-terraform-locks"
