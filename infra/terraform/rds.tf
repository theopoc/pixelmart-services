resource "random_password" "orders_db" {
  length  = 24
  special = false # évite les soucis d'échappement dans les URLs de connexion
}

resource "aws_db_subnet_group" "orders" {
  name       = "pixelmart-orders"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    owner = "team-checkout"
  }
}

resource "aws_db_instance" "orders_db" {
  identifier        = "orders-db"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = "db.t4g.micro"
  allocated_storage = 20

  db_name  = "orders"
  username = "orders_admin"
  password = random_password.orders_db.result

  db_subnet_group_name   = aws_db_subnet_group.orders.name
  vpc_security_group_ids = [aws_security_group.services.id]
  publicly_accessible    = false
  skip_final_snapshot    = true # lab : pas de snapshot à la destruction
  apply_immediately      = true

  tags = {
    "backstage.io/component" = "orders-db"
    owner                    = "team-checkout"
  }
}

resource "aws_secretsmanager_secret" "orders_db" {
  name                    = "pixelmart/orders-db/credentials"
  description             = "Credentials of the orders-db RDS instance"
  recovery_window_in_days = 0 # lab : suppression immédiate, permet de recréer le même nom

  tags = {
    "backstage.io/component" = "orders-db"
    owner                    = "team-checkout"
  }
}

resource "aws_secretsmanager_secret_version" "orders_db" {
  secret_id = aws_secretsmanager_secret.orders_db.id
  secret_string = jsonencode({
    username = aws_db_instance.orders_db.username
    password = random_password.orders_db.result
    host     = aws_db_instance.orders_db.address
    port     = aws_db_instance.orders_db.port
    dbname   = aws_db_instance.orders_db.db_name
  })
}

