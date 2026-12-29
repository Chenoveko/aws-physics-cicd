module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = "pcluster-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["eu-south-1a"]
  public_subnets  = ["10.0.1.0/24"]
  private_subnets = ["10.0.2.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true
}

module "pcluster" {
  source  = "aws-tf/parallelcluster/aws"
  version = "1.2.0"

  region                = var.region
  api_stack_name        = var.api_stack_name
  api_version           = var.api_version
  deploy_pcluster_api   = true  # Deploys the ParallelCluster API CloudFormation template
  deploy_required_infra = false # Deploys infrastructure required for clusters
  public_subnet_az      = var.public_subnet_az # Head node will be launched in this availability zone
  private_subnet_az     = var.private_subnet_az # Compute nodes will be launched in this availability zone
  parameters = { # Parameters to pass to the ParallelCluster API CloudFormation template
    EnableIamAdminAccess = "true" # # Allows the API to create the IAM roles required by ParallelCluster
  }

  config_path = "config/clusters.yaml"

  template_vars = {
    region         = var.region
    public_subnet  = module.vpc.public_subnets[0]
    private_subnet = module.vpc.private_subnets[0]
  }
  
  depends_on = [module.vpc]
}