terraform {
	backend "s3" {
		bucket = "your-terraform-state-bucket"
		key    = "day25/static-website/dev/terraform.tfstate"
		region = "us-east-1"
		encrypt = true
        use_lockfile = true
	}
}
