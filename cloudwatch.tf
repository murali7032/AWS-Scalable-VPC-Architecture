resource "aws_iam_role_policy" "cw_policy" {
  name = "cw-policy"
  role = aws_iam_role.s3_cw_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "cloudwatch:PutMetricData",
        "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_ssm_parameter" "cw_config" {
  name  = "cloudwatch-agent-config"
  type  = "String"
  value = file("cw-agent-config.json")
}

resource "aws_sns_topic" "terraform-cloudwatch-topic" {
  name = "terraform-cloudwatch-topic"
  tags = {
    Owner = "murali.gajulapalli@outlook.com"
  }
}

resource "aws_sns_topic_subscription" "terraform-cloudwatch-topic-subscription" {
  topic_arn = aws_sns_topic.terraform-cloudwatch-topic.arn
  protocol  = "email"
  endpoint  = "murali.gajulapalli@outlook.com"
}

resource "aws_cloudwatch_metric_alarm" "example" {
  alarm_name          = "terraform-cloudwatch-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors EC2 CPU utilization"
  alarm_actions       = [aws_sns_topic.terraform-cloudwatch-topic.arn]

  tags = {
    Owner = "murali.gajulapalli@outlook.com"
  }
}



# resource "aws_cloudwatch_log_group" "terraform-cloudwatch-log-group" {
#   name = "terraform-cloudwatch-log-group"
#   retention_in_days = 30
#   tags = {
#     Owner = "murali.gajulapalli@outlook.com"
#   }
# }

# resource "aws_cloudwatch_log_stream" "terraform-cloudwatch-log-stream" {
#   name = "terraform-cloudwatch-log-stream"
#   log_group_name = aws_cloudwatch_log_group.terraform-cloudwatch-log-group.name
# }

# resource "aws_cloudwatch_metric_filter" "terraform-cloudwatch-metric-filter" {
#   name = "terraform-cloudwatch-metric-filter"
#   pattern = "ERROR"
#   log_group_name = aws_cloudwatch_log_group.terraform-cloudwatch-log-group.name
#   metric_transformation {
#     name = "terraform-cloudwatch-metric-transformation"
#     namespace = "terraform-cloudwatch-namespace"
#     value = "1"
#     unit = "Count"
#   }
# }

# resource "aws_cloudwatch_metric_alarm" "terraform-cloudwatch-metric-alarm" {
#   alarm_name = "terraform-cloudwatch-metric-alarm"
#   comparison_operator = "GreaterThanOrEqualToThreshold"
#   evaluation_periods = 2
#   metric_name = "terraform-cloudwatch-metric-transformation"
#   namespace = "terraform-cloudwatch-namespace"
#   period = 300
#   statistic = "Average"
#   threshold = 1
#   alarm_description = "This metric monitors EC2 CPU utilization"
#   alarm_actions = [aws_sns_topic.terraform-cloudwatch-topic.arn]
# }

# resource "aws_cloudwatch_log_subscription_filter" "terraform-cloudwatch-log-subscription-filter" {
#   name = "terraform-cloudwatch-log-subscription-filter"
#   log_group_name = aws_cloudwatch_log_group.terraform-cloudwatch-log-group.name
#   filter_pattern = "ERROR"
#   destination_arn = aws_sns_topic.terraform-cloudwatch-topic.arn
#   distribution = "ByLogStream"
# }

# resource "aws_cloudwatch_log_metric_filter" "terraform-cloudwatch-log-metric-filter" {
#   name = "terraform-cloudwatch-log-metric-filter"
#   pattern = "ERROR"
#   log_group_name = aws_cloudwatch_log_group.terraform-cloudwatch-log-group.name
#   metric_transformation {
#     name = "terraform-cloudwatch-metric-transformation"
#     namespace = "terraform-cloudwatch-namespace"
#     value = "1"
#     unit = "Count"
#   }
# }

# resource "aws_cloudwatch_dashboard" "terraform-cloudwatch-dashboard" {
#     dashboard_name = "terraform-cloudwatch-dashboard"
#     dashboard_body = jsonencode({
#       "widgets": [
#         {
#           "type": "metric",
#           "x": 0,
#           "y": 0,
#           "width": 12,
#           "height": 6
#         }
#       ]
#     })
# }

