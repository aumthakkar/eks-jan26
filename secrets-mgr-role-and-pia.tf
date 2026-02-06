resource "aws_iam_role" "my_secrets_manager_role" {
  name = "test_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
          ]

        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    tag-key = "${local.name}-secrets-manager-role"
  }
}

resource "aws_iam_policy" "my_secrets_manager_permissions_policy" {
  name        = "test_policy"
  path        = "/"
  description = "My test policy"

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "secretsManager:DescribeSecret",
          "secretsManager:GetSecretValue"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "my_secrets_manager_role_policy_attachment" {
  
  role = aws_iam_role.my_secrets_manager_role.name
  policy_arn = aws_iam_policy.my_secrets_manager_permissions_policy.arn
}

resource "aws_eks_pod_identity_association" "my_secrets_manager_pia" {
  cluster_name    = aws_eks_cluster.my_eks_cluster.name
  namespace       = "kube-system"

  service_account = "secrets-store-csi-driver-provider-aws"
  role_arn        = aws_iam_role.my_secrets_manager_role.arn
}