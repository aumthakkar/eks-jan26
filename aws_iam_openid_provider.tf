data "aws_partition" "current" {}

resource "aws_iam_openid_connect_provider" "my_eks_oidc_provider" {
  url            = aws_eks_cluster.my_eks_cluster.identity[0].oidc[0].issuer
  client_id_list = ["sts.${data.aws_partition.current.dns_suffix}"]

  thumbprint_list = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]
}