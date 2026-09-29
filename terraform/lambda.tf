# 1. Package Python Code into Zip
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../src/lambda_handler.py"
  output_path = "${path.module}/lambda_function.zip"
}

# 2. Ingestion Lambda Function
resource "aws_lambda_function" "ingestion_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "p4-s3-doc-ingestion"
  role             = aws_iam_role.lambda_ingestion_role.arn
  handler          = "lambda_handler.handler"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  runtime          = "python3.12"
  timeout          = 60
  memory_size      = 256

  environment {
    variables = {
      AWS_REGION_NAME = var.aws_region
      ENVIRONMENT     = var.environment
    }
  }

  tags = {
    Name = "p4-doc-ingestion-lambda"
  }
}

# 3. Permission for S3 to invoke Lambda
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ingestion_lambda.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.docs_bucket.arn
}

# 4. S3 Event Notification Trigger on Object Upload
resource "aws_s3_bucket_notification" "s3_trigger" {
  bucket = aws_s3_bucket.docs_bucket.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.ingestion_lambda.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
