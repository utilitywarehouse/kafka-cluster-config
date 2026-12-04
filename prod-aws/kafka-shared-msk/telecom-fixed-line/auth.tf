module "telecom_fixed_line_cpe_telemetry_collector" {
  source           = "../../../modules/tls-app"
  produce_topics   = [kafka_topic.telecom_fixed_line_cpe_telemetry_bulkdata_reports_v1.name]
  cert_common_name = "telecom-fixed-line/cpe-telemetry-collector"
}

module "telecom_fixed_line_cpe_telemetry_ingester" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.telecom_fixed_line_cpe_telemetry_bulkdata_reports_v1.name]
  consume_groups   = ["telecom-fixed-line.cpe-telemetry-ingester"]
  cert_common_name = "telecom-fixed-line/cpe-telemetry-ingester"
}
