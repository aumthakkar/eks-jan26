resource "aws_iam_role" "ebs_irsa_role" {
  count = var.create_ebs_controller ? 1 : 0

  name = "ebs-irsa-iam-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = aws_iam_openid_connect_provider.my_eks_oidc_provider.arn
        }
        Condition = {
          StringEquals = {
            "${local.iam_openid_connect_provider_extract_from_arn}:aud" = "sts.amazonaws.com",
            "${local.iam_openid_connect_provider_extract_from_arn}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
          }
        }
      },
    ]
  })

  tags = {
    tag-key = "${var.name_prefix}-ebs-irsa-iam-role"
  }
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEBSCSIDriverPolicy" {
  count = var.create_ebs_controller ? 1 : 0

  role       = aws_iam_role.ebs_irsa_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}
