variable "kubeconfig" {
  description = "path ของ kubeconfig ของ k3s (lab.env ตั้ง TF_VAR_kubeconfig=$HOME/.kube/config)"
  type        = string
}

variable "argocd_chart_version" {
  description = "เวอร์ชัน chart argo-cd (ตรวจด้วย: helm search repo argo/argo-cd --versions)"
  type        = string
  default     = "7.7.0"
}
