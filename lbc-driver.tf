resource "helm_release" "lbc_helm_release" {
  count = var.create_lb_controller ? 1 : 0

  name      = "aws-load-balancer-controller"
  namespace = "kube-system"

  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller "

  set = [
    {
      name  = "cluster.name"
      value = aws_eks_cluster.my_eks_cluster.name
    },
    {
      name  = "region"
      value = var.aws_region
    },
    {
      name  = "vpcId"
      value = aws_vpc.my_vpc.id
    },
    {
      name  = "serviceAccount.create"
      value = "true"
    },
    {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
    },
    {
      name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
      value = aws_iam_role.lbc_irsa_iam_role[count.index].arn
    },
    {
      name  = "image.repository"
      value = "602401143452.dkr.ecr.eu-north-1.amazonaws.com/amazon/aws-load-balancer-controller"
    }

  ]

  depends_on = [
    aws_eks_cluster.my_eks_cluster,
    aws_iam_role.lbc_irsa_iam_role,
    aws_iam_role_policy_attachment.lbc_iam_policy_attachment
  ]
}