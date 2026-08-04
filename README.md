# terraform-k8s-iac — Infrastructure as Code trên Kubernetes

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)

> Khai báo hạ tầng bằng **code** (Terraform) và dựng lên cụm **Kubernetes** thật bằng một lệnh
> `terraform apply`. Namespace, Deployment (nginx), Service, Ingress và cả trang web (ConfigMap) —
> tất cả là code, không bấm tay, có thể `destroy` sạch sẽ.

Đi kèm [cicd-k8s-lab](https://github.com/Tranletrungkien1705/cicd-k8s-lab) (cụm k3d + Argo CD).
Terraform quản lý namespace **riêng** `tf-demo` để không đụng phần Argo CD quản lý.

```mermaid
flowchart LR
  A["main.tf · variables.tf"] -->|terraform apply| B["Terraform"]
  B --> C["Namespace"]
  B --> D["ConfigMap (trang web)"]
  B --> E["Deployment (nginx ×2)"]
  B --> F["Service"]
  B --> G["Ingress"]
  E --> H["Kubernetes cluster (k3d)"]
```

## Chứng minh điều gì
IaC (Infrastructure as Code) · Terraform (provider, resource, variable, output, state) · quản lý tài
nguyên Kubernetes khai báo (namespace/deployment/service/ingress/configmap) · idempotent (`plan` trước
`apply`) · tách biệt trách nhiệm với GitOps/Argo.

## Cách chạy
```bash
# Cần: 1 cluster k8s (vd k3d từ cicd-k8s-lab) + kubeconfig context k3d-lab
terraform init
terraform plan          # xem trước sẽ tạo gì (không đổi gì)
terraform apply         # dựng thật
terraform output        # xem namespace / url
# ...
terraform destroy       # gỡ sạch
```

## Biến chính (variables.tf)
| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `kube_context` | `k3d-lab` | context k8s |
| `namespace` | `tf-demo` | ns Terraform quản lý |
| `image` | `nginx:1.27-alpine` | image chạy |
| `replicas` | `2` | số bản sao |
| `host` | `tf-demo.localhost` | host ingress (`:8080`) |

## Mở rộng
- Đổi `provider "kubernetes"` sang `provider "aws" / "azurerm"` để provision cloud thật (EKS/AKS + VPC).
- Thêm `helm_release` để cài chart bằng Terraform.
- Quản lý state từ xa (S3/Azure Blob backend) thay vì local.

---
*Trần Lê Trung Kiên — [Portfolio](https://tranletrungkien1705.github.io/) · [GitHub](https://github.com/Tranletrungkien1705)*
