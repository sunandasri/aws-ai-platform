# 1. Random Password for Database
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 2. Store DB Password in AWS Secrets Manager (Security Best Practice)
resource "aws_secretsmanager_secret" "db_secret" {
  name                    = "p4-rds-db-credentials-${random_id.bucket_suffix.hex}"
  recovery_window_in_days = 0 # Immediate deletion on destroy to avoid charges
}

resource "aws_secretsmanager_secret_version" "db_secret_val" {
  secret_id = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "uma_admin"
    password = random_password.db_password.result
    dbname   = "rag_vector_db"
  })
}

# 3. DB Subnet Group (Spans our two private subnets across Multi-AZ)
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "p4-rds-private-subnet-group"
  subnet_ids = [aws_subnet.private_app.id, aws_subnet.private_db.id]

  tags = {
    Name = "p4-db-subnet-group"
  }
}

# 4. Security Group for RDS (Allows ingress ONLY from ECS Fargate)
resource "aws_security_group" "rds_sg" {
  name        = "p4-rds-security-group"
  description = "Allows inbound PostgreSQL traffic strictly from ECS Fargate tasks"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL from ECS Tasks"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs_sg.id] # Tied directly to ECS
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "p4-rds-sg"
  }
}

# 5. RDS PostgreSQL Instance (db.t4g.micro for minimal cost footprint)
resource "aws_db_instance" "postgres_vector" {
  identifier        = "p4-pgvector-instance"
  engine            = "postgres"
  engine_version    = "16.3"
  instance_class    = "db.t4g.micro" # Free-tier / lowest cost class
  allocated_storage = 20             # 20 GB gp3
  storage_type      = "gp3"

  db_name  = "rag_vector_db"
  username = "uma_admin"
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  publicly_accessible = false # Enforce zero public access
  skip_final_snapshot = true  # Enables clean 'terraform destroy'

  tags = {
    Name = "p4-rds-pgvector"
  }
}
