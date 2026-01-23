resource "aws_iam_role" "cw_irsa_role" {
  count = var.create_cw_controller ? 1 : 0
  name  = "${var.name_prefix}-cw-obs-irsa-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Federated = {
          StringEquals = aws_iam_openid_connect_provider.my_eks_oidc_provider.arn
        }
        Condition = {
          StringEquals = {
            "${local.iam_openid_connect_provider_extract_from_arn}:aud" = "sts.amazonaws.com",
            "${local.iam_openid_connect_provider_extract_from_arn}:sub" = "system:serviceaccount:kube-system:cloudwatch-agent"
          }
        }
      },
    ]
  })

  tags = {
    tag-key = "${var.name_prefix}-cw-obs-irsa-role"
  }
}

resource "aws_iam_role_policy_attachment" "eks-CloudWatchAgentServerPolicy" {
  count = var.create_cw_controller ? 1 : 0

  role       = aws_iam_role.cw_irsa_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}