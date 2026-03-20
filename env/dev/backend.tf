terraform {
  backend "s3" {
    bucket = "my-bucketterraform-state"
    key    = "dev/terraform.tfstate"
    region = "ca-central-1"
    encrypt = true
    dynamodb_table = "terraform-state-locks"
    use_lockfile = true
  }
}
