# django-production-grade-infrastructure-aws

L'**infrastructure** du projet *DevOps 60 jours*, en Terraform : réseau, cluster Kubernetes, registre d'images et ArgoCD.

## Les trois dépôts du projet

| Dépôt | Contenu |
|---|---|
| 🏗️ **`django-production-grade-infrastructure-aws`** (ce dépôt) | Terraform : réseau, cluster EKS, ECR et ArgoCD |
| 🐍 [`django-production-grade-app-aws`](https://github.com/ndongchrist/django-production-grade-app-aws) | Le code Django, le Dockerfile, le pipeline CI |
| 📦 [`django-production-grade-gitops-aws`](https://github.com/ndongchrist/django-production-grade-gitops-aws) | Ce qui tourne dans le cluster : chart Helm, réglages dev et prod, applications ArgoCD |

## Ce que crée Terraform (`infra/`)

| Fichier | Ressources |
|---|---|
| `vpc.tf` | VPC sur 2 zones, sous-réseaux publics et privés, une NAT gateway |
| `eks.tf` | Le cluster EKS `devops60-eks` et ses nœuds |
| `ecr.tf` | Le dépôt d'images `django-app` |
| `argocd.tf` + `argocd-values.yaml` | ArgoCD (chart Helm officiel), installé dans le namespace `argocd` — **jour 55** |

## Utilisation

```bash
cd infra
terraform init
terraform apply

$(terraform output -raw kubeconfig_cmd)   # connecter kubectl
terraform output argocd_password_cmd      # mot de passe admin d'ArgoCD
terraform output argocd_ui_cmd            # ouvrir l'interface sur https://localhost:8080
```

Puis, une seule fois, brancher ArgoCD sur le dépôt GitOps :

```bash
kubectl apply -f argocd/root.yaml   # depuis le dépôt django-production-grade-gitops-aws
```

## ⚠️ Destruction : dans cet ordre

Les load balancers sont créés par Kubernetes, pas par Terraform. Supprime-les d'abord, sinon la suppression du VPC reste bloquée :

```bash
kubectl delete -f argocd/root.yaml   # depuis le dépôt GitOps : supprime les applications et leurs load balancers
cd infra && terraform destroy
```

## 💰 Coût

Environ 0,25 à 0,35 $ par heure (plan de contrôle EKS, 2 nœuds `t3.small`, NAT gateway), plus les load balancers.
Détruis l'infrastructure après chaque session de travail.
