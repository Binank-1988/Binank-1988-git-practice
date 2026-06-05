# Module: Kubernetes RBAC & Config - Outputs

output "eksreadonly_clusterrole_name" {
  description = "EKS Read-Only ClusterRole name"
  value       = kubernetes_cluster_role_v1.eksreadonly_clusterrole.metadata.0.name
}

output "eksdeveloper_clusterrole_name" {
  description = "EKS Developer ClusterRole name"
  value       = kubernetes_cluster_role_v1.eksdeveloper_clusterrole.metadata.0.name
}

output "dev_namespace_name" {
  description = "Kubernetes dev namespace name"
  value       = kubernetes_namespace_v1.k8s_dev.metadata[0].name
}
