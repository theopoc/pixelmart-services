# Un seul provider pour floci ET pour un vrai compte AWS.
# - use_floci = true  (défaut) : endpoints redirigés vers http://localhost:4566
# - use_floci = false (annexe A) : comportement AWS standard
# Les credentials viennent des variables d'environnement (floci.env : test/test).

locals {
  floci_endpoint = "http://localhost:4566"
}

provider "aws" {
  region = "us-east-1"

  skip_credentials_validation = var.use_floci
  skip_metadata_api_check     = var.use_floci
  skip_requesting_account_id  = var.use_floci
  s3_use_path_style           = var.use_floci

  # Le bloc endpoints n'existe que si use_floci = true.
  dynamic "endpoints" {
    for_each = var.use_floci ? [1] : []
    content {
      ec2            = local.floci_endpoint
      ecs            = local.floci_endpoint
      ecr            = local.floci_endpoint
      iam            = local.floci_endpoint
      sts            = local.floci_endpoint
      logs           = local.floci_endpoint
      rds            = local.floci_endpoint
      secretsmanager = local.floci_endpoint
      ssm            = local.floci_endpoint
      s3             = local.floci_endpoint
      elbv2          = local.floci_endpoint
    }
  }

  default_tags {
    tags = {
      system        = "storefront"
      "managed-by"  = "terraform"
      "source-repo" = "github.com/${var.github_user}/pixelmart-services"
    }
  }
}

