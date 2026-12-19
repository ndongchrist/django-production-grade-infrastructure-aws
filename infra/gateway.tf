# ──────────────────────────────────────────────────────────────
# Jour 56 : l'entrée HTTPS du cluster
#
#   Envoy Gateway → implémente la Gateway API (le successeur d'Ingress)
#   cert-manager  → obtient et renouvelle les certificats Let's Encrypt
#
# Comme ArgoCD, ce sont des briques de la PLATEFORME : Terraform les installe.
# Leur configuration (Gateway, émetteurs de certificats, routes) vit dans le
# dépôt GitOps, dossier platform/, et c'est ArgoCD qui l'applique.
# ──────────────────────────────────────────────────────────────

resource "helm_release" "envoy_gateway" {
  name             = "envoy-gateway"
  repository       = "oci://docker.io/envoyproxy"
  chart            = "gateway-helm"
  version          = var.envoy_gateway_version
  namespace        = "envoy-gateway-system"
  create_namespace = true

  # Installe aussi les CRDs de la Gateway API (Gateway, HTTPRoute...)
  values = [file("${path.module}/envoy-gateway-values.yaml")]

  wait    = true
  timeout = 600

  depends_on = [module.eks]
}

resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.cert_manager_version
  namespace        = "cert-manager"
  create_namespace = true

  values = [file("${path.module}/cert-manager-values.yaml")]

  wait    = true
  timeout = 600

  # cert-manager doit démarrer APRÈS l'installation des CRDs de la Gateway API,
  # sinon il ne détecte pas les Gateways
  depends_on = [helm_release.envoy_gateway]
}
