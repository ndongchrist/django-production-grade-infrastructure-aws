# ──────────────────────────────────────────────────────────────
# Jour 55 : ArgoCD fait partie de la PLATEFORME, au même titre que le VPC
# ou le cluster. Il est donc installé par Terraform, dans ce dépôt.
# Ce que ArgoCD déploie (l'application Django) est décrit dans le dépôt
# django-production-grade-gitops-aws.
# ──────────────────────────────────────────────────────────────

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = "argocd"
  create_namespace = true

  values = [file("${path.module}/argocd-values.yaml")]

  # Attendre que tous les pods d'ArgoCD soient prêts
  wait    = true
  timeout = 600

  # ArgoCD doit être installé APRÈS le cluster et ses nœuds,
  # et donc désinstallé AVANT eux lors d'un terraform destroy
  depends_on = [module.eks]
}
