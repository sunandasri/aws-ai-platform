# 1. Security Group for ECS Fargate Tasks
resource "aws_security_group" "ecs_sg" {
  name        = "p4-ecs-tasks-sg"
  description = "Allows inbound HTTP traffic to API containers"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "API Port"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # In full production, this is restricted to an ALB
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "p4-ecs-sg"
  }
}

# 2. ECS Cluster
resource "aws_ecs_cluster" "ai_cluster" {
  name = "p4-ai-microservices-cluster"

  setting {
    name  = "containerInsights"
    value = "disabled" # Keep disabled in dev to save CloudWatch cost
  }
}

# 3. ECS Task Execution Role (Allows pulling container image & reading Secrets)
resource "aws_iam_role" "ecs_execution_role" {
  name = "p4-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_exec_attach" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Allow ECS Execution Role to decrypt DB password from Secrets Manager
resource "aws_iam_policy" "ecs_secrets_policy" {
  name = "p4-ecs-secrets-decrypt-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = [aws_secretsmanager_secret.db_secret.arn]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_secrets_attach" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = aws_iam_policy.ecs_secrets_policy.arn
}

# 4. CloudWatch Log Group for Containers
resource "aws_cloudwatch_log_group" "ecs_logs" {
  name              = "/ecs/p4-ai-api"
  retention_in_days = 7 # Cost control: purge old logs after 7 days
}

# 5. ECS Fargate Task Definition
resource "aws_ecs_task_definition" "api_task" {
  family                   = "p4-ai-api-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256" # 0.25 vCPU
  memory                   = "512" # 0.5 GB RAM
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "api-gateway"
      image     = "public.ecr.aws/docker/library/python:3.12-slim"
      essential = true
      command   = ["python", "-c", "import http.server; server = http.server.HTTPServer(('0.0.0.0', 8000), http.server.SimpleHTTPRequestHandler); print('API running on 8000'); server.serve_forever()"]

      portMappings = [
        {
          containerPort = 8000
          hostPort      = 8000
        }
      ]

      environment = [
        { name = "DB_HOST", value = aws_db_instance.postgres_vector.address },
        { name = "DB_PORT", value = "5432" },
        { name = "DB_NAME", value = "rag_vector_db" },
        { name = "AWS_REGION", value = var.aws_region }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs_logs.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# 6. ECS Fargate Service
resource "aws_ecs_service" "api_service" {
  name            = "p4-ai-api-service"
  cluster         = aws_ecs_cluster.ai_cluster.id
  task_definition = aws_ecs_task_definition.api_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.private_app.id]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }

  depends_on = [aws_db_instance.postgres_vector]
}
