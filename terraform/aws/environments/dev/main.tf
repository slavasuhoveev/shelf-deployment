module "networking" {
  source = "../../modules/networking"

  environment  = var.environment
  project_name = var.project_name
  vpc_cidr     = "10.0.0.0/16"

  public_subnet_1a_cidr  = "10.0.0.0/20"
  public_subnet_1b_cidr  = "10.0.16.0/20"
  private_subnet_1a_cidr = "10.0.128.0/20"
  private_subnet_1b_cidr = "10.0.144.0/20"

  availability_zone_1a = "eu-central-1a"
  availability_zone_1b = "eu-central-1b"
}

module "iam" {
  source       = "../../modules/iam"
  environment  = var.environment
  project_name = var.project_name
}

module "eks" {
  source = "../../modules/eks"

  environment        = var.environment
  project_name       = var.project_name
  kubernetes_version = var.kubernetes_version

  public_access_cidrs = var.eks_public_access_cidrs

  vpc_cni_role_arn = module.iam.vpc_cni_role_arn

  eks_cluster_role_arn              = module.iam.eks_cluster_role_arn
  eks_node_role_arn                 = module.iam.eks_node_role_arn
  load_balancer_controller_role_arn = module.iam.load_balancer_controller_role_arn

  private_subnet_ids = module.networking.private_subnet_ids
  public_subnet_ids  = module.networking.public_subnet_ids

  instance_types = var.instance_types
  disk_size      = var.disk_size
  min_size       = var.min_size
  max_size       = var.max_size
  desired_size   = var.desired_size
}

module "rds" {
  source = "../../modules/rds"

  environment           = var.environment
  project_name          = var.project_name
  vpc_id                = module.networking.vpc_id
  private_subnet_ids    = module.networking.private_subnet_ids
  eks_security_group_id = module.eks.cluster_security_group_id

  engine_version          = var.rds_engine_version
  instance_class          = var.rds_instance_class
  allocated_storage       = var.rds_allocated_storage
  multi_az                = var.rds_multi_az
  backup_retention_period = var.rds_backup_retention_period
  master_username         = var.rds_master_username
}

data "aws_route53_zone" "shelful" {
  name         = var.root_domain
  private_zone = false
}

module "acm" {
  source = "../../modules/acm"

  domain_name = "${var.environment}.${var.root_domain}"
  zone_id     = data.aws_route53_zone.shelful.zone_id
}

module "dns" {
  count  = var.enable_dns ? 1 : 0
  source = "../../modules/dns"

  cluster_name = module.eks.cluster_name
  zone_id      = data.aws_route53_zone.shelful.zone_id

  domain_names = [
    "${var.environment}.${var.root_domain}",
    "api.${var.environment}.${var.root_domain}",
    "auth.${var.environment}.${var.root_domain}",
  ]
}
