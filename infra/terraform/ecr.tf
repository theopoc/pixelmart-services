# Les 3 services du fil rouge et leur équipe propriétaire (réutilisé dans ecs.tf).
locals {
  services = {
    "catalog-api"  = { owner = "team-catalog" }
    "order-worker" = { owner = "team-checkout" }
    "web-frontend" = { owner = "team-catalog" }
  }
}

resource "aws_ecr_repository" "services" {
  for_each = local.services

  name                 = "pixelmart/${each.key}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true # permet terraform destroy même s'il reste des images

  tags = {
    "backstage.io/component" = each.key
    owner                    = each.value.owner
  }
}

