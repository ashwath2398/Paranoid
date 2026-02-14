#zip python code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file  = "index.py"
  output_path = "lambda_function.zip"
  
}

#creating lambda function
resource "aws_lambda_function" "budget_alert_handler" {
    function_name = "budget_alert_handler"
    role          = aws_iam_role.lambda_role.arn
    handler       = "index.lambda_handler"
    runtime       = "python3.12"
    filename      = data.archive_file.lambda_zip.output_path
    }

#creating sns subscription from budget.tf to lambda function
resource "aws_sns_topic_subscription" "budget_alerts_lambda_subscription" {
  topic_arn = aws_sns_topic.budget_alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.budget_alert_handler.arn
}

#allowing sns to invoke lambda function
resource "aws_lambda_permission" "allow_sns_invoke_lambda" {
  statement_id  = "AllowSNSInvokeLambda"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.budget_alert_handler.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.budget_alerts.arn
}
