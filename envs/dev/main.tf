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

module "eks" {
  source           = "../../modules/eks"
  name             = "cloudforge-dev"
  subnet_ids       = module.network.private_subnet_ids
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}