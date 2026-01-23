data "aws_eks_addon_version" "efs_latest_driver" {
  count      = var.create_efs_controller ? 1 : 0
  addon_name = "aws-efs-csi-driver"

  kubernetes_version = aws_eks_cluster.my_eks_cluster.version
  most_recent        = true
}

resource "aws_eks_addon" "efs_controller" {
  count = var.create_efs_controller ? 1 : 0

  cluster_name  = aws_eks_cluster.my_eks_cluster.name
  addon_name    = "aws-efs-csi-driver"
  addon_version = data.aws_eks_addon_version.ebs_latest_driver[count.index].version

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  service_account_role_arn = aws_iam_role.efs_irsa_role[count.index].arn
  preserve                 = false
  configuration_values     = null
}