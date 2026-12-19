output "cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_url" {
  value = aws_ecr_repository.django.repository_url
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "kubeconfig_cmd" {
  description = "Commande pour connecter kubectl au cluster"
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.region}"
}

# Jour 55 : comment se connecter à l'interface d'ArgoCD
output "argocd_password_cmd" {
  description = "Commande pour lire le mot de passe initial de l'utilisateur admin d'ArgoCD"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
}

output "argocd_ui_cmd" {
  description = "Accès de secours à ArgoCD sur http://localhost:8080 (adresse normale : https://argocd.<ton-domaine>)"
  value       = "kubectl -n argocd port-forward svc/argocd-server 8080:80"
}

# Jour 56 : l'adresse du load balancer de la Gateway, à mettre dans les DNS (Namecheap)
output "gateway_dns_cmd" {
  description = "Commande pour lire l'adresse du load balancer de la Gateway"
  value       = "kubectl get gateway main -n gateway -o jsonpath='{.status.addresses[0].value}'; echo"
}
