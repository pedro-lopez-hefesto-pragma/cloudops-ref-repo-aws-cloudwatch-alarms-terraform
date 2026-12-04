###########################################################
# Alarmas con metric_queries (metric math): el provider rechaza
# `dimensions` (y metric_name/namespace/period/statistic) junto con
# metric_query ("conflicts with metric_query"), por lo que el módulo
# debe pasarlos como null cuando la alarma usa metric_queries.
###########################################################

mock_provider "aws" {
  alias = "project"
}

variables {
  client      = "dtl"
  project     = "vin"
  environment = "dev"

  alarm_config = {
    "waf-blocked" = {
      alarm_description   = "Suma de peticiones bloqueadas por varias reglas"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 3
      datapoints_to_alarm = 2
      threshold           = 100
      treat_missing_data  = "notBreaching"
      metric_queries = [
        {
          id          = "total"
          expression  = "SUM(METRICS())"
          label       = "Total bloqueadas"
          return_data = true
        },
        {
          id          = "r1"
          return_data = false
          metric = {
            metric_name = "BlockedRequests"
            namespace   = "AWS/WAFV2"
            period      = 300
            stat        = "Sum"
            dimensions  = { WebACL = "acl", Rule = "regla-1", Region = "us-east-1" }
          }
        },
        {
          id          = "r2"
          return_data = false
          metric = {
            metric_name = "BlockedRequests"
            namespace   = "AWS/WAFV2"
            period      = 300
            stat        = "Sum"
            dimensions  = { WebACL = "acl", Rule = "regla-2", Region = "us-east-1" }
          }
        }
      ]
    }
    "simple" = {
      alarm_description   = "Alarma simple en el mismo mapa"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 1
      threshold           = 5
      metric_name         = "Errors"
      namespace           = "AWS/Lambda"
      period              = 60
      statistic           = "Sum"
      dimensions          = { FunctionName = "fn" }
    }
  }
}

run "metric_math_no_envia_atributos_de_metrica_simple" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["waf-blocked"].dimensions == null
    error_message = "dimensions debe ser null cuando hay metric_queries"
  }

  assert {
    condition = (
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].metric_name == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].namespace == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].period == null &&
      aws_cloudwatch_metric_alarm.alarm["waf-blocked"].statistic == null
    )
    error_message = "metric_name, namespace, period y statistic deben ser null cuando hay metric_queries"
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.alarm["waf-blocked"].metric_query) == 3
    error_message = "Deben conservarse las 3 metric_query"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["waf-blocked"].threshold == 100
    error_message = "threshold se mantiene (es compatible con metric_query)"
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.alarm["simple"].dimensions == tomap({ FunctionName = "fn" })
    error_message = "Una alarma simple del mismo mapa no debe verse afectada"
  }
}
