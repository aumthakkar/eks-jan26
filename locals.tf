locals {
  name = var.name_prefix
}

locals {
  public_subnet_cidr  = [for i in range(2, 255, 2) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnet_cidr = [for i in range(1, 255, 2) : cidrsubnet(var.vpc_cidr, 8, i)]
}

locals {
  public_subnet_cidr_block  = var.auto_create_public_subnet_cidr ? local.public_subnet_cidr : var.manual_public_cidr_block
  private_subnet_cidr_block = var.auto_create_private_subnet_cidr ? local.private_subnet_cidr : var.manual_private_cidr_block
}

locals {
  security_groups = {
    my_public_security_group = {
      name        = "${var.name_prefix}-public-security-group"
      description = "Public Security Group"
      tags = {
        Name = "${var.name_prefix}-public-security-group"
      }
      ingress = {
        ssh = {
          from_port  = 22
          to_port    = 22
          protocol   = "tcp"
          cidr_block = ["0.0.0.0/0"]
        }
      }
    }
  }
}

locals {
  iam_openid_connect_provider_extract_from_arn = element(split("oidc-provider/", aws_iam_openid_connect_provider.my_eks_oidc_provider.arn), 1)

}


