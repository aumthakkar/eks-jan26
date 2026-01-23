resource "aws_iam_role" "efs_irsa_role" {
  count = var.create_efs_controller ? 1 : 0

  name = "${var.name_prefix}-efs-irsa-role"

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
            "${local.iam_openid_connect_provider_extract_from_arn}:aud" = "aws.amazonsts.com"
            "${local.iam_openid_connect_provider_extract_from_arn}:sub" = "system:serviceaccount:kube-system:efs-csi-controller-sa"
          }
        }
      },
    ]
  })

  tags = {
    tag-key = "${var.name_prefix}-efs-irsa-iam_role"
  }
}