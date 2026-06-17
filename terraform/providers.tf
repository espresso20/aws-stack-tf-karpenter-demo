terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    # Configured later, once the cluster exists (Step 6+). Declared now so the
    # lock file stays stable and `init` pulls them in one shot.
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.16"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.33"
    }
    # gavinbunney/kubectl — applies raw CRD YAML (Karpenter's EC2NodeClass /
    # NodePool) that the kubernetes provider can't model natively.
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.14"
    }
  }

  # State lives in S3. Bucket/key/region come from env/<env>/<env>.backend.tfvars
  # via `-backend-config` (see the Makefile's init target).
  backend "s3" {}
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  # Applied to every resource that supports tags — so we don't repeat the
  # Project/Environment/ManagedBy block on each resource below.
  default_tags {
    tags = var.tags
  }
}
