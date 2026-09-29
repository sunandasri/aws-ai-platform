# 1. Lambda Execution Assume Role Policy
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# 2. IAM Role for Ingestion Lambda
resource "aws_iam_role" "lambda_ingestion_role" {
  name               = "p4-lambda-ingestion-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# 3. Least-Privilege Policy: S3 Read + Bedrock Invoke + CloudWatch Logs
resource "aws_iam_policy" "lambda_ingestion_policy" {
  name        = "p4-lambda-ingestion-policy"
  description = "Allows Lambda to read S3 documents, invoke Bedrock embeddings, and log to CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3ReadAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.docs_bucket.arn,
          "${aws_s3_bucket.docs_bucket.arn}/*"
        ]
      },
      {
        Sid    = "BedrockEmbeddingAccess"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel"
        ]
        Resource = "arn:aws:bedrock:${var.aws_region}::foundation-model/amazon.titan-embed-text-v2:0"
      },
      {
        Sid    = "CloudWatchLogging"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "lambda_attach" {
  role       = aws_iam_role.lambda_ingestion_role.name
  policy_arn = aws_iam_policy.lambda_ingestion_policy.arn
}
