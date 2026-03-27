provider "aws" {
  alias = "primary"
  region = "ca-central-1"
}

provider "aws" {
  alias  = "replica"
  region = "us-west-2"
}

