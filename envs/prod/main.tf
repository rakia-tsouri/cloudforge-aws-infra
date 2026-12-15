module "network" {
  source = "../../modules/network"
  name   = "cloudforge-prod"
  cidr   = "10.2.0.0/16"
  azs    = ["us-east-1a", "us-east-1b"]
}

module "iam" {
  source = "../../modules/iam"
  name   = "cloudforge-prod"
}

module "eks" {
  source           = "../../modules/eks"
  name             = "cloudforge-prod"
  subnet_ids       = module.network.private_subnet_ids
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}
