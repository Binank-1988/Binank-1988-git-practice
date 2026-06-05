# Module: Metrics Server - Main

# Resource: Helm Release - Metrics Server
resource "helm_release" "metrics_server_release" {
  name       = "${var.name}-metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  namespace  = "kube-system"
}
