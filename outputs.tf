output "namespace" {
  description = "Namespace Terraform da tao"
  value       = kubernetes_namespace.demo.metadata[0].name
}

output "service" {
  value = "${kubernetes_service.web.metadata[0].name}.${kubernetes_namespace.demo.metadata[0].name}.svc.cluster.local"
}

output "replicas" {
  value = var.replicas
}

output "url" {
  description = "Truy cap qua ingress (cong 8080 cua k3d)"
  value       = "http://${var.host}:8080/"
}
