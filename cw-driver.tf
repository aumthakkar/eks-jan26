data "aws_eks_addon_version" "cw_latest_driver" {
  count = var.create_cw_controller ? 1 : 0

  addon_name         = "amazon-cloudwatch-observability"
  kubernetes_version = aws_eks_cluster.my_eks_cluster.version
  most_recent        = true
}

resource "aws_eks_addon" "cw_controller" {
  count = var.create_cw_controller ? 1 : 0

  cluster_name  = aws_eks_cluster.my_eks_cluster.name
  addon_name    = "amazon-cloudwatch-observability"
  addon_version = data.aws_eks_addon_version.cw_latest_driver[count.index].version

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  service_account_role_arn = aws_iam_role.cw_irsa_role[count.index].arn
  preserve                 = false
  configuration_values     = null

}
