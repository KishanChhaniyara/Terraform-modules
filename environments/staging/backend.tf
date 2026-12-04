# Remote state in S3 with DynamoDB locking.
# bucket, region and dynamodb_table come from ../backend.hcl:
#   terraform init -backend-config=../backend.hcl
terraform {
  backend "s3" {
    key     = "newrelic/staging/terraform.tfstate"
    encrypt = true
  }
}
