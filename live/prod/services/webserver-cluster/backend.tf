terraform {
  backend "s3" {
    bucket = "my-bucketterraform-state2"
    key    = "prod/terraform.tfstate"
    region = "ca-central-1"
    encrypt = true
    use_lockfile = true
  }
}
