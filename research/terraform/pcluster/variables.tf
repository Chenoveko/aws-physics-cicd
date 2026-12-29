variable "region" {
  description = "Region to deploy the ParallelCluster API CloudFormation templates."
  type        = string
}

variable "profile" {
  type        = string
  description = "The AWS profile used to deploy the clusters."
}

variable "api_stack_name" {
  type        = string
  description = "The name of the CloudFormation stack used to deploy the ParallelCluster API."
}

variable "api_version" {
  type        = string
  description = "The version of the ParallelCluster API."
}

variable "private_subnet_az" {
  type        = string
  description = "The availability zone to create the private subnets in."
}

variable "public_subnet_az" {
  type        = string
  description = "The availability zone to create the public subnets in."
}