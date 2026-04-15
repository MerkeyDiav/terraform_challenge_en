# Backend distant pour stocker l’état Terraform

terraform {
  # Pour activer le backend S3, décommentez le bloc ci-dessous et configurez vos accès AWS
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "day26/scalable-web-app/dev/terraform.tfstate"
  #   region         = "eu-west-2"
  #   encrypt        = true
  #   use_lockfile   = true
  # }
  backend "local" {}
}
