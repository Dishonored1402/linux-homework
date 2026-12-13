output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "cluster_ca_certificate" {
  value = aws_eks_cluster.main.certificate_authority[0].data
}

output "ebs_csi_driver" {
  value = aws_eks_addon.ebs_csi_driver.id
}

output "kaniko_role_arn" {
  value = aws_iam_role.kaniko_ecr.arn
}
