# 1. SNS Topic for Operational Alerts
resource "aws_sns_topic" "alerts_topic" {
  name = "p4-operational-alerts"
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.alerts_topic.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# 2. CloudWatch Alarm: Lambda Ingestion Errors
resource "aws_cloudwatch_metric_alarm" "lambda_error_alarm" {
  alarm_name          = "p4-lambda-ingestion-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300 # 5 minutes
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Triggers if document ingestion Lambda fails"
  alarm_actions       = [aws_sns_topic.alerts_topic.arn]

  dimensions = {
    FunctionName = aws_lambda_function.ingestion_lambda.function_name
  }
}

# 3. CloudWatch Alarm: ECS Memory High Utilization
resource "aws_cloudwatch_metric_alarm" "ecs_memory_alarm" {
  alarm_name          = "p4-ecs-high-memory-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 80 # Alert if memory exceeds 80%
  alarm_description   = "Triggers if API container memory utilization exceeds 80%"
  alarm_actions       = [aws_sns_topic.alerts_topic.arn]

  dimensions = {
    ClusterName = aws_ecs_cluster.ai_cluster.name
    ServiceName = aws_ecs_service.api_service.name
  }
}

# 4. CloudWatch Operational Dashboard (Single Pane of Glass)
resource "aws_cloudwatch_dashboard" "platform_dashboard" {
  dashboard_name = "p4-ai-platform-operational-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", aws_lambda_function.ingestion_lambda.function_name],
            [".", "Errors", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "Document Ingestion Lambda: Invocations vs Errors"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ServiceName", aws_ecs_service.api_service.name, "ClusterName", aws_ecs_cluster.ai_cluster.name],
            [".", "MemoryUtilization", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "ECS Fargate API: CPU & Memory Utilization (%)"
        }
      }
    ]
  })
}
