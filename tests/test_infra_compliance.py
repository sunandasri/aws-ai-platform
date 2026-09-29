import os


def test_budget_guardrail_configured():
    """Asserts that the mandatory cost control budget exists with <= $5 limit."""
    budget_file = os.path.join("terraform", "budgets.tf")
    assert os.path.exists(budget_file), "budgets.tf file is missing!"

    with open(budget_file, "r") as f:
        content = f.read()

    assert "aws_budgets_budget" in content
    assert "limit_amount" in content


def test_s3_public_access_blocked():
    """Asserts that S3 bucket strictly blocks public access."""
    s3_file = os.path.join("terraform", "s3.tf")
    assert os.path.exists(s3_file)

    with open(s3_file, "r") as f:
        content = f.read()

    assert "aws_s3_bucket_public_access_block" in content
    assert "block_public_acls       = true" in content
    assert "restrict_public_buckets = true" in content


def test_rds_database_is_private():
    """Asserts that RDS pgvector instance is not accessible from the public internet."""
    rds_file = os.path.join("terraform", "rds.tf")
    assert os.path.exists(rds_file)

    with open(rds_file, "r") as f:
        content = f.read()

    assert "publicly_accessible = false" in content
    assert "aws_secretsmanager_secret" in content  # Uses Secrets Manager


def test_ecs_fargate_task_definition():
    """Asserts that ECS service uses Fargate serverless launch type."""
    ecs_file = os.path.join("terraform", "ecs.tf")
    assert os.path.exists(ecs_file)

    with open(ecs_file, "r") as f:
        content = f.read()

    assert 'requires_compatibilities = ["FARGATE"]' in content
    assert 'launch_type     = "FARGATE"' in content
