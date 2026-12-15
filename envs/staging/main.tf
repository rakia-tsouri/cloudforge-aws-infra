module "network" {
  source = "../../modules/network"
  name   = "cloudforge-staging"
  cidr   = "10.1.0.0/16"
  azs    = ["us-east-1a", "us-east-1b"]
}

module "iam" {
  source = "../../modules/iam"
  name   = "cloudforge-staging"
}

module "eks" {
  source           = "../../modules/eks"
  name             = "cloudforge-staging"
  subnet_ids       = module.network.private_subnet_ids
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}
