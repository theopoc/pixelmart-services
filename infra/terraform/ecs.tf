locals {
  # Registre ECR de floci (fixe). Sur vrai AWS, on prend l'URL renvoyée par ECR.
  floci_registry = "000000000000.dkr.ecr.us-east-1.localhost:4566"

  images = {
    for name, repo in aws_ecr_repository.services :
    name => var.use_floci ? "${local.floci_registry}/${repo.name}:${var.image_tag}" : "${repo.repository_url}:${var.image_tag}"
  }

  # Depuis un conteneur lancé par floci, "localhost" désigne le conteneur lui-même.
  # host.docker.internal désigne ton poste, où floci publie les ports des tasks et des bases RDS.
  task_host = "host.docker.internal"

  network = {
    subnet_ids         = aws_subnet.private[*].id
    security_group_ids = [aws_security_group.services.id]
  }
}

resource "aws_ecs_cluster" "pixelmart" {
  name = "pixelmart"

  tags = {
    owner = "team-platform"
  }
}

module "catalog_api" {
  source = "./modules/ecs-service"

  name               = "catalog-api"
  cluster_arn        = aws_ecs_cluster.pixelmart.arn
  image              = local.images["catalog-api"]
  container_port     = 8080
  environment        = { PORT = "8080" }
  subnet_ids         = local.network.subnet_ids
  security_group_ids = local.network.security_group_ids
  execution_role_arn = aws_iam_role.ecs_execution.arn

  tags = {
    "backstage.io/component" = "catalog-api"
    owner                    = local.services["catalog-api"].owner
    system                   = "storefront"
  }
}

module "web_frontend" {
  source = "./modules/ecs-service"

  name               = "web-frontend"
  cluster_arn        = aws_ecs_cluster.pixelmart.arn
  image              = local.images["web-frontend"]
  container_port     = 8081
  subnet_ids         = local.network.subnet_ids
  security_group_ids = local.network.security_group_ids
  execution_role_arn = aws_iam_role.ecs_execution.arn

  tags = {
    "backstage.io/component" = "web-frontend"
    owner                    = local.services["web-frontend"].owner
    system                   = "storefront"
  }
}

module "order_worker" {
  source = "./modules/ecs-service"

  name        = "order-worker"
  cluster_arn = aws_ecs_cluster.pixelmart.arn
  image       = local.images["order-worker"]
  # container_port non défini : un worker n'expose aucun port.

  environment = {
    # Sur vrai AWS : URL Service Connect ou ALB interne (voir annexe A).
    CATALOG_API_URL  = "http://${local.task_host}:8080"
    DB_HOST_OVERRIDE = var.use_floci ? local.task_host : ""
    INTERVAL_SECONDS = "10"
  }

  # ECS lit le secret et injecte son contenu (le JSON complet) dans DB_CREDENTIALS.
  secrets = {
    DB_CREDENTIALS = aws_secretsmanager_secret.orders_db.arn
  }

  subnet_ids         = local.network.subnet_ids
  security_group_ids = local.network.security_group_ids
  execution_role_arn = aws_iam_role.ecs_execution.arn

  tags = {
    "backstage.io/component" = "order-worker"
    owner                    = local.services["order-worker"].owner
    system                   = "storefront"
  }

  # Le secret doit avoir une valeur avant le démarrage de la task.
  depends_on = [aws_secretsmanager_secret_version.orders_db]
}

