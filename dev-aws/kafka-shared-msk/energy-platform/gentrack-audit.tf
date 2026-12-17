resource "kafka_topic" "gentrack_audit_webhooks" {
  name               = "energy-platform.gentrack.audit.webhooks.v1"
  replication_factor = 3
  partitions         = 3

  config = {
    "remote.storage.enable" = "true"
    # keep data for 7 days
    "retention.ms"       = "604800000"
    "local.retention.ms" = "172800000" # keep data in primary storage for 2 days
    "max.message.bytes"  = "1048576"   # allow for a batch of records maximum 1MiB
    "compression.type"   = "zstd"
    "cleanup.policy"     = "delete"
  }
}

resource "kafka_topic" "gentrack_audit_api_requests" {
  name               = "energy-platform.gentrack.audit.api_requests.v1"
  replication_factor = 3
  partitions         = 3

  config = {
    "remote.storage.enable" = "true"
    # keep data for 7 days
    "retention.ms"       = "604800000"
    "local.retention.ms" = "172800000" # keep data in primary storage for 2 days
    "max.message.bytes"  = "1048576"   # allow for a batch of records maximum 1MiB
    "compression.type"   = "zstd"
    "cleanup.policy"     = "delete"
  }
}

module "gentrack_audit_publisher" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.gentrack_audit_webhooks.name,
    kafka_topic.gentrack_audit_api_requests.name,
  ]
  cert_common_name = "energy-platform/gentrack-audit-publisher"
}

module "gentrack_audit_webhooks_di_source" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.gentrack_audit_webhooks.name]
  consume_groups   = ["energy-platform.gentrack-audit-webhooks-di-source"]
  cert_common_name = "energy-platform/gentrack-audit-webhooks-di-source"
}

module "gentrack_audit_api_requests_di_source" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.gentrack_audit_api_requests.name]
  consume_groups   = ["energy-platform.gentrack-audit-api-requests-di-source"]
  cert_common_name = "energy-platform/gentrack-audit-api-requests-di-source"
}
