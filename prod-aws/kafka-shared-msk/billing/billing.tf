# Topics
resource "kafka_topic" "fixed_width_file_processing_events" {
  name               = "billing.fixed-width-file-processing-events"
  replication_factor = 3
  partitions         = 2
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # keep data for 1 month
    "retention.ms" = "2629800000"
    # delete old data
    "cleanup.policy" = "delete"
  }
}

resource "kafka_topic" "bill_reconciliation_error_events" {
  name               = "billing.bill-reconciliation-error-events"
  replication_factor = 3
  partitions         = 10
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # keep data for 1 month
    "retention.ms" = "2629800000"
    # delete old data
    "cleanup.policy" = "delete"
  }
}

resource "kafka_topic" "unified_bill_ready_events" {
  name               = "billing.unified-bill-ready-events"
  replication_factor = 3
  partitions         = 10
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 1 day
    "local.retention.ms" = "86400000"
    # keep data for 1 month
    "retention.ms" = "2629800000"
    # delete old data
    "cleanup.policy" = "delete"
  }
}

resource "kafka_topic" "billing_energy_raw_data_reconciliation_diff" {
  name               = "billing.energy-raw-data-reconciliation-diff"
  replication_factor = 3
  partitions         = 10
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # keep data for 1 month
    "retention.ms" = "2629800000"
    # delete old data
    "cleanup.policy" = "delete"
  }
}

resource "kafka_topic" "billing_bill_core_model" {
  name               = "billing.bill-core-model"
  replication_factor = 3
  partitions         = 10
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # keep data for 1 month
    "retention.ms" = "2592000000"
    # delete old data
    "cleanup.policy" = "delete"
    # allow for a batch of records maximum 3MiB
    "max.message.bytes" = "3145728"
  }
}

resource "kafka_topic" "billing_bill_reporting_events" {
  name               = "billing.bill-reporting-events"
  replication_factor = 3
  partitions         = 10
  config = {
    # store data zstd compressed
    "compression.type" = "zstd"
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # keep data for 1 month
    "retention.ms" = "2592000000"
    # delete old data
    "cleanup.policy" = "delete"
  }
}

# ACLs
module "bill_composition_engine" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.bill_reconciliation_error_events.name,
    kafka_topic.unified_bill_ready_events.name,
    kafka_topic.billing_energy_raw_data_reconciliation_diff.name,
    kafka_topic.billing_bill_reporting_events.name,
  ]
  cert_common_name = "billing/bill-composition-engine"
}

module "billing_engine" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.billing_bill_reporting_events.name,
  ]
  cert_common_name = "billing/billing-engine"
}

module "billing_bill_extract_parser" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.billing_bill_reporting_events.name,
  ]
  cert_common_name = "billing/billing-bill-extract-parser"
}

module "bill_adapter" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.fixed_width_file_processing_events.name,
    kafka_topic.billing_bill_reporting_events.name,
  ]
  cert_common_name = "billing/bill-adapter"
}

module "fixed_width_file_processing_events_indexer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.fixed_width_file_processing_events.name,
  ]
  consume_groups   = ["billing.fixed-width-file-processing-events-indexer"]
  cert_common_name = "billing/fixed-width-file-processing-events-indexer"
}

module "bill_reconciliation_error_events_indexer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.bill_reconciliation_error_events.name,
  ]
  consume_groups   = ["billing.bill-reconciliation-error-events-indexer"]
  cert_common_name = "billing/bill-reconciliation-error-events-indexer"
}

module "unified_bill_ready_events_indexer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.unified_bill_ready_events.name,
  ]
  consume_groups   = ["billing.unified-bill-ready-events-indexer"]
  cert_common_name = "billing/unified-bill-ready-events-indexer"
}

module "billing_energy_raw_data_reconciliation_diff_indexer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.billing_energy_raw_data_reconciliation_diff.name,
  ]
  consume_groups   = ["billing.energy-raw-data-reconciliation-diff-indexer"]
  cert_common_name = "billing/energy-raw-data-reconciliation-diff-indexer"
}

module "ledgers_consumer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.billing_bill_core_model.name,
    kafka_topic.billing_transaction_log_v3.name,
    kafka_topic.unified_bill_ready_events.name
  ]
  consume_groups   = ["ledgers.ledger-consumer"]
  cert_common_name = "ledgers/ledger-consumer"
}

module "bill_reporting_events_kafka_source" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.billing_bill_reporting_events.name,
  ]
  consume_groups   = ["billing.bill-reporting-events-kafka-source"]
  cert_common_name = "billing/bill-reporting-events-kafka-source"
}
