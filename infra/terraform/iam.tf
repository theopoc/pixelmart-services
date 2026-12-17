# Rôle d'exécution ECS : utilisé par l'agent ECS (pas par ton code) pour
# tirer l'image ECR, écrire dans CloudWatch Logs et lire les secrets injectés.

resource "aws_iam_role" "ecs_execution" {
  name = "pixelmart-ecs-execution"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    owner = "team-platform"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_execution_managed" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# La policy managée ne couvre pas Secrets Manager : on autorise la lecture du secret de orders-db.
resource "aws_iam_role_policy" "ecs_execution_secrets" {
  name = "read-pixelmart-secrets"
  role = aws_iam_role.ecs_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = [aws_secretsmanager_secret.orders_db.arn]
    }]
  })
}

