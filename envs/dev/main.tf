module "network" {
  source = "../../modules/network"
  name   = "cloudforge-dev"
  cidr   = "10.0.0.0/16"
  azs    = ["us-east-1a", "us-east-1b"]
}

module "iam" {
  source = "../../modules/iam"
  name   = "cloudforge-dev"
}