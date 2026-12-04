###########################################################
# alarm_name_override: nombre físico exacto, opcional por alarma.
# Si no se indica, el nombre sigue siendo <cliente>-<proyecto>-<entorno>-cw-alarm-<clave>.
###########################################################

mock_provider "aws" {
  alias = "project"
}

variables {
  client      = "dtl"
  project     = "vin"
  environment = "dev"

  alarm_config = {
    "con-override" = {
      alarm_name_override = "mi-alarma-existente-waf-bloqueadas"
      alarm_description   = "Alarma adoptada con su nombre original"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 1
      threshold           = 1
      metric_name         = "Errors"
      namespace           = "AWS/Lambda"
      period              = 60
      statistic           = "Sum"
    }
    "sin-override" = {
      alarm_description   = "Alarma con nombre estándar"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 1
      threshold           = 1
      metric_name         = "Errors"
      namespace           = "AWS/Lambda"
      period              = 60
      statistic           = "Sum"
    }
  }
}

run "override_define_nombre_y_tag_name" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["con-override"].alarm_name == "mi-alarma-existente-waf-bloqueadas"
    error_message = "alarm_name_override debe usarse como nombre físico exacto"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["con-override"].tags["Name"] == "mi-alarma-existente-waf-bloqueadas"
    error_message = "El tag Name debe seguir al nombre efectivo"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["sin-override"].alarm_name == "dtl-vin-dev-cw-alarm-sin-override"
    error_message = "Sin override el nombre debe ser el estándar"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["sin-override"].tags["Name"] == "dtl-vin-dev-cw-alarm-sin-override"
    error_message = "Sin override el tag Name debe ser el nombre estándar"
  }

  assert {
    condition     = join(",", sort(keys(aws_cloudwatch_metric_alarm.alarm))) == "con-override,sin-override"
    error_message = "El override no debe cambiar las claves de for_each"
  }
}

run "override_con_null_usa_nombre_estandar" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_name_override = null
        alarm_description   = "override null"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        metric_name         = "Errors"
        namespace           = "AWS/Lambda"
        period              = 60
        statistic           = "Sum"
      }
    }
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["k"].alarm_name == "dtl-vin-dev-cw-alarm-k"
    error_message = "alarm_name_override = null equivale a no definirlo"
  }
}

run "override_demasiado_largo_falla" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    alarm_config = {
      "k" = {
        alarm_name_override = join("", [for i in range(256) : "a"])
        alarm_description   = "nombre de 256 caracteres"
        comparison_operator = "GreaterThanThreshold"
        evaluation_periods  = 1
        threshold           = 1
        metric_name         = "Errors"
        namespace           = "AWS/Lambda"
        period              = 60
        statistic           = "Sum"
      }
    }
  }

  expect_failures = [var.alarm_config]
}
