terraform {
  backend "s3" {
    # Replace this with your bucket name!
    bucket         = "parth-alchemyst-devops-tfstate-backend-2026"
    key            = "devops-quickstart/terraform.tfstate"
    region         = "ap-south-1"
    use_lockfile   = true
    encrypt        = true
  }
}
