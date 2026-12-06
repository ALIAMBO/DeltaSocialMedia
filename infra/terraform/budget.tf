# Email alert as soon as the account spends anything. Everything here is
# meant to be Always Free, so any charge means something unexpected exists.
data "oci_identity_user" "alerts" {
  user_id = var.budget_alert_user_ocid
}

resource "oci_budget_budget" "account" {
  compartment_id = var.tenancy_ocid
  display_name   = "${var.project_name}-account"
  description    = "Alert on any spend; this account should cost nothing"
  amount         = var.budget_amount
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [var.tenancy_ocid] # the whole account, not just this project
}

resource "oci_budget_alert_rule" "actual" {
  budget_id      = oci_budget_budget.account.id
  display_name   = "actual-spend"
  type           = "ACTUAL"
  threshold      = 1
  threshold_type = "PERCENTAGE"
  recipients     = data.oci_identity_user.alerts.email
  message        = "Oracle Cloud has started charging this account. Check Billing > Cost Analysis for what is not Always Free."
}

resource "oci_budget_alert_rule" "forecast" {
  budget_id      = oci_budget_budget.account.id
  display_name   = "forecast-over-budget"
  type           = "FORECAST"
  threshold      = 100
  threshold_type = "PERCENTAGE"
  recipients     = data.oci_identity_user.alerts.email
  message        = "Oracle Cloud forecasts this month's spend above the budget. Check Billing > Cost Analysis."
}
