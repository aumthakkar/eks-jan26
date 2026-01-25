data "http" "lbc_iam_raw_policy" {
  count = var.create_lb_controller ? 1 : 0

  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json"

  request_headers = {
    Accept = "application/json"
  }
}

resource "aws_iam_policy" "lbc_iam_policy" {
  count = var.create_lb_controller ? 1 : 0

  name        = "${var.name_prefix}-lbc-iam-policy"
  path        = "/"
  description = "My LBC IAM Policy"

  policy = data.http.lbc_iam_raw_policy[count.index].response_body

  tags = {
    Name = "${var.name_prefix}-lbc-iam-role-policy"
  }

}

resource "aws_iam_role" "lbc_irsa_iam_role" {
  count = var.create_lb_controller ? 1 : 0

  name = "${var.name_prefix}-lbc-irsa-iam-role"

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
            "${local.iam_openid_connect_provider_extract_from_arn}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
          }
        }
      },
    ]
  })

  tags = {
    tag-key = "${var.name_prefix}-lbc-iam-irsa-role"
  }
}

resource "aws_iam_role_policy_attachment" "lbc_iam_policy_attachment" {
  count = var.create_lb_controller ? 1 : 0

  role       = aws_iam_role.lbc_irsa_iam_role[count.index].name
  policy_arn = aws_iam_policy.lbc_iam_policy[count.index].arn
}