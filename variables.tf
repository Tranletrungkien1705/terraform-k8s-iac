variable "kubeconfig" {
  description = "Duong dan kubeconfig cua cluster k3d"
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Context k8s (k3d dat ten k3d-<cluster>)"
  type        = string
  default     = "k3d-lab"
}

variable "namespace" {
  description = "Namespace cho tai nguyen Terraform quan ly (tach khoi ns 'lab' cua Argo)"
  type        = string
  default     = "tf-demo"
}

variable "app_name" {
  type    = string
  default = "tf-web"
}

variable "image" {
  type    = string
  default = "nginx:1.27-alpine"
}

variable "replicas" {
  type    = number
  default = 2
}

variable "host" {
  description = "Hostname ingress (them vao /etc/hosts -> 127.0.0.1)"
  type        = string
  default     = "tf-demo.localhost"
}
