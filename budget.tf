resource "aws_sns_topic" "budget_alerts" {
  name = "budget_alerts"
  
}

resource "aws_budgets_budget" "paranoid_budget" {
  name              = "paranoid_budget"
  budget_type       = "COST"
  limit_amount      = "0.01"
  limit_unit        = "USD"
  time_unit         = "MONTHLY"

  notification {
    comparison_operator = "GREATER_THAN"
    notification_type   = "ACTUAL"
    threshold          = 100
    threshold_type     = "PERCENTAGE"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts.arn]
  }
  
}

#defining sns policy
resource "aws_sns_topic_policy" "budget_alerts_policy" {
  arn    = aws_sns_topic.budget_alerts.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowBudgetToPublish"
        Effect = "Allow"
        Principal = {
          Service = "budgets.amazonaws.com"
        }
        Action = "SNS:Publish"
        Resource = aws_sns_topic.budget_alerts.arn
      }
    ]
  })
}