# Changelog

## [Unreleased]

## [1.1.0] - 2026-12-04

### Added
- `alarm_name_override` (opcional, por alarma): nombre físico exacto de la alarma. Permite adoptar alarmas existentes con `moved` sin recrearlas. Si se omite, el nombre sigue siendo `{client}-{project}-{environment}-cw-alarm-{key}`. El tag `Name` sigue al nombre efectivo. Máx 255 caracteres.
- `tests/`: pruebas con `terraform test` y `mock_provider` (retrocompatibilidad de nombres, claves y atributos; metric math; `alarm_name_override`). Solo para desarrollo; requieren Terraform >= 1.7.
- README: ejemplo de alarma con metric math y sección de adopción de alarmas existentes.

### Fixed
- Las alarmas con `metric_queries` fallaban con `"dimensions": conflicts with metric_query` porque el módulo enviaba siempre `dimensions` (`{}` por el `optional` con default). Ahora `dimensions`, `metric_name`, `namespace`, `period` y `statistic` se envían como `null` cuando la alarma usa `metric_queries`.

### Changed
- `versions.tf`: `required_version` baja de `>= 1.14.0` a `>= 1.3.0`. El módulo solo usa `optional()` con valores por defecto (Terraform 1.3, verificado: 1.2.9 rechaza la sintaxis y 1.3.9 valida el módulo y `sample/`) y la función `alltrue` (0.14). No se usa ninguna característica de 1.14. Bajar el piso no afecta a quien ya usa versiones superiores.

### Compatibilidad
- Retrocompatible. Una configuración que no usa `alarm_name_override` produce el mismo plan que v1.0.0: mismas claves de `for_each`, mismos nombres físicos y tag `Name`, mismos atributos en alarmas simples.
- Las alarmas con `metric_queries` no funcionaban en v1.0.0 (el provider rechazaba el plan), por lo que no hay consumidores existentes afectados por el fix.
- Sin cambios en variables, outputs ni recursos existentes. `required_version` solo se relaja.

## [1.0.0] - 2026-11-03

### Added
- Recurso `aws_cloudwatch_metric_alarm` con `for_each` para alarmas dinámicas.
- Soporte para `metric_queries` con bloques `dynamic` anidados.
- Variables de gobernanza (`client`, `project`, `environment`).
- Nomenclatura estándar `{client}-{project}-{environment}-cw-alarm-{key}`.
- Directorio `sample/` con ejemplo funcional (PC-IAC-026) y `terraform.tfvars.sample`.

### Changed
- `environment` acepta `dev`, `qa`, `staging`, `pdn`, `prod`, `poc`.
- Límites de longitud en `client` (máx 10) y `project` (máx 15) por PC-IAC-003.
- `versions.tf`: `required_version >= 1.14.0`, `aws >= 4.31.0`.
- `sample/`: etiquetas vía `common_tags` en `default_tags` del provider (sin tags quemadas).
