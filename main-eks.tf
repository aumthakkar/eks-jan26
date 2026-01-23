resource "aws_eks_cluster" "my_eks_cluster" {
  name = var.cluster_name

  role_arn = aws_iam_role.my_eks_cluster_role.arn
  version  = var.cluster_version

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  vpc_config {
    subnet_ids              = aws_subnet.my_public_subnets[*].id
    endpoint_private_access = false
    endpoint_public_access  = true
  }

  kubernetes_network_config {
    service_ipv4_cidr = "172.20.0.0/16"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.eks_AmazonVPCResourceController
  ]

  tags = {
    Name = "${var.name_prefix}-eks-cluster"
  }

}

resource "aws_key_pair" "my_nodegroup_keypair" {
  key_name   = var.nodegroup_keyname
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJUdSWoZx/kv4XPHSBr7yBgnt/DkCiOWUeUHxhAoHdIP"
}

resource "aws_eks_node_group" "my_eks_nodegroup" {
  cluster_name    = aws_eks_cluster.my_eks_cluster.name
  node_group_name = var.nodegroup_name

  node_role_arn = aws_iam_role.my_eks_nodegroup_role.arn
  subnet_ids    = aws_subnet.my_public_subnets[*].id

  scaling_config {
    desired_size = var.nodegroup_desired_size
    max_size     = var.nodegroup_max_size
    min_size     = var.nodegroup_min_size
  }

  ami_type       = var.ami_type
  capacity_type  = var.capacity_type
  instance_types = var.instance_types
  disk_size      = var.disk_size

  remote_access {
    ec2_ssh_key = aws_key_pair.my_nodegroup_keypair.key_name
  }

  update_config {
    max_unavailable_percentage = 50
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.eks_AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.eks_AmazonEKSWorkerNodePolicy
  ]

  tags = {
    Name = "${var.name_prefix}-eks-nodegroup"
  }
}