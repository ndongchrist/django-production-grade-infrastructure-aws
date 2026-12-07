terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # Jour 55 : pour installer ArgoCD (un chart Helm) dans le cluster
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }

  # Le backend ne peut pas utiliser de variables : valeurs écrites en dur.
  # Remplace le nom du bucket par celui créé avec scripts/bootstrap-backend.sh
  backend "s3" {
    bucket       = "devops-goldenbrain-tf-state"
    key          = "eks/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # verrouillage directement dans S3, plus besoin de DynamoDB
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "devops-60-jours"
      ManagedBy = "terraform"
    }
  }
}

# Jour 55 : le provider Helm se connecte au cluster EKS créé dans ce même projet.
# Le jeton d'accès est demandé à AWS à chaque exécution (aws eks get-token) :
# aucun fichier kubeconfig n'est nécessaire.
provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region]
    }
  }
}
