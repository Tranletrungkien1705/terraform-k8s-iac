# ============================================================================
#  Terraform IaC — provision tai nguyen len cum Kubernetes (k3d) da co.
#  Chung minh: ha tang khai bao bang code, `terraform apply` la co that tren cluster.
#  Tach namespace rieng (tf-demo) de KHONG dung cham ns 'lab' cua Argo CD.
# ============================================================================

provider "kubernetes" {
  config_path    = var.kubeconfig
  config_context = var.kube_context
}

locals {
  labels = {
    "app"                       = var.app_name
    "app.kubernetes.io/managed-by" = "terraform"
    "project"                   = "terraform-k8s-iac"
  }
}

resource "kubernetes_namespace" "demo" {
  metadata {
    name   = var.namespace
    labels = local.labels
  }
}

# Trang tinh nhung vao ConfigMap -> gan vao nginx (IaC ca noi dung)
resource "kubernetes_config_map" "site" {
  metadata {
    name      = "site"
    namespace = kubernetes_namespace.demo.metadata[0].name
  }
  data = {
    "index.html" = file("${path.module}/site/index.html")
  }
}

resource "kubernetes_deployment" "web" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace.demo.metadata[0].name
    labels    = local.labels
  }
  spec {
    replicas = var.replicas
    selector {
      match_labels = { app = var.app_name }
    }
    template {
      metadata {
        labels = local.labels
      }
      spec {
        container {
          name  = "web"
          image = var.image
          port {
            container_port = 80
          }
          volume_mount {
            name       = "site"
            mount_path = "/usr/share/nginx/html"
            read_only  = true
          }
          resources {
            requests = { cpu = "10m", memory = "16Mi" }
            limits   = { cpu = "100m", memory = "64Mi" }
          }
          liveness_probe {
            http_get {
              path = "/"
              port = 80
            }
            initial_delay_seconds = 3
            period_seconds        = 10
          }
          readiness_probe {
            http_get {
              path = "/"
              port = 80
            }
            initial_delay_seconds = 2
            period_seconds        = 5
          }
        }
        volume {
          name = "site"
          config_map {
            name = kubernetes_config_map.site.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "web" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace.demo.metadata[0].name
    labels    = local.labels
  }
  spec {
    selector = { app = var.app_name }
    port {
      port        = 80
      target_port = 80
    }
  }
}

resource "kubernetes_ingress_v1" "web" {
  metadata {
    name      = var.app_name
    namespace = kubernetes_namespace.demo.metadata[0].name
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }
  spec {
    ingress_class_name = "nginx"
    rule {
      host = var.host
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.web.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}
