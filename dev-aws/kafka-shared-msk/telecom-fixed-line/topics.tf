resource "kafka_topic" "telecom_fixed_line_cpe_telemetry_bulkdata_reports_v1" {
  name               = "telecom-fixed-line.cpe-telemetry.bulkdata-reports.v1"
  partitions         = 12
  replication_factor = 3

  config = {
    "cleanup.policy"   = "delete"
    "compression.type" = "zstd"
    # keep data for 3 hours
    "retention.ms" = "10800000"
    # roll segments every hour, so retention deletes data in 1 hour steps
    "segment.ms" = "3600000"
  }
}
