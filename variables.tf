# VPC Network Variables
variable "vpc_cidr" {}
variable "name_prefix" {}
variable "aws_region" {}

variable "public_subnet_count" {}
variable "private_subnet_count" {}

variable "auto_create_public_subnet_cidr" {}
variable "auto_create_private_subnet_cidr" {}

variable "manual_public_cidr_block" {}
variable "manual_private_cidr_block" {}

# EKS Cluster Variables
variable "cluster_name" {}
variable "cluster_version" {}

variable "nodegroup_keyname" {}

variable "nodegroup_name" {}

variable "ami_type" {}
variable "capacity_type" {}
variable "instance_types" {}
variable "disk_size" {}

variable "nodegroup_desired_size" {}
variable "nodegroup_max_size" {}
variable "nodegroup_min_size" {}

variable "create_ebs_controller" {}
variable "create_efs_controller" {}
variable "create_cw_controller" {}
variable "create_lb_controller" {}
