output "cluster_arn" {
  value = aws_ecs_cluster.pixelmart.arn
}

output "service_arns" {
  description = "ARN des services ECS (annotation Backstage du module 09)."
  value = {
    "catalog-api"  = module.catalog_api.service_arn
    "order-worker" = module.order_worker.service_arn
    "web-frontend" = module.web_frontend.service_arn
  }
}

output "log_groups" {
  value = {
    "catalog-api"  = module.catalog_api.log_group_name
    "order-worker" = module.order_worker.log_group_name
    "web-frontend" = module.web_frontend.log_group_name
  }
}

output "ecr_repository_urls" {
  value = { for name, repo in aws_ecr_repository.services : name => repo.repository_url }
}

output "orders_db_endpoint" {
  value = aws_db_instance.orders_db.endpoint
}

output "orders_db_secret_arn" {
  value = aws_secretsmanager_secret.orders_db.arn
}

output "local_urls" {
  description = "Ports publiés par floci sur ton poste."
  value = {
    "catalog-api"  = "http://localhost:8080"
    "web-frontend" = "http://localhost:8081"
  }
}

