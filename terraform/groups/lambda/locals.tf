locals {

  service_name             = "search-service-comparison-utility"
  stack_name               = "search-service"
  lambda_function_name     = local.service_name
  kms_alias                = "alias/aws/ssm"
  json_folder              = "input_json/${var.aws_profile}/${var.environment}"
  s3_bucket_name           = "${var.environment}-search-comparison-reports"
  s3_report_retention_days = var.s3_report_retention_days

  vpc_name                     = local.stack_secrets["vpc_name"]
  lambda_vpc_access_subnet_ids = data.aws_subnets.application.ids
  application_subnet_pattern   = local.stack_secrets["application_subnet_pattern"]

  additional_iam_policies_json = [data.aws_iam_policy_document.ssm_access_policy.json, data.aws_iam_policy_document.opensearch_access_policy.json, data.aws_iam_policy_document.s3_access_policy.json]

  lambda_cloudwatch_event_rules = [
    {
      name                = "${local.lambda_function_name}-${var.environment}-report"
      description         = "Trigger Lambda to generate a search comparison report"
      schedule_expression = "cron(0 7 ? * MON-FRI *)"
      target_input        = data.local_file.report.content
    }
  ]

  # Secrets
  stack_secrets        = data.vault_generic_secret.stack_secrets.data
  stack_secrets_path   = "applications/${var.aws_profile}/${var.environment}/${local.stack_name}-stack"
  service_secrets      = data.vault_generic_secret.service_secrets.data
  service_secrets_path = "${local.stack_secrets_path}/${local.service_name}"
}
