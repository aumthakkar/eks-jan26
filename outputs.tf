output "eks_cluster_name" {
  value = aws_eks_cluster.my_eks_cluster.id
}