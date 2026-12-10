resource "kafka_topic" "supply_events" {
  name               = "energy-platform.supply.events"
  replication_factor = 3
  partitions         = 3
  config = {
    # Use tiered storage
    "remote.storage.enable" = "true"
    # keep data for 1 month
    "retention.ms" = "2628992000"
    # keep data in primary storage for 2 days
    "local.retention.ms" = "172800000"
    # allow for a batch of records maximum 1MiB
    "max.message.bytes" = "1048576"
    "compression.type"  = "zstd"
    "cleanup.policy"    = "delete"
  }
}

# energy-meterpoints / meterpoints/v2/supply-event-outbox -- the only producer
module "meterpoints_supply_event_outbox" {
  source           = "../../../modules/tls-app"
  produce_topics   = [kafka_topic.supply_events.name]
  cert_common_name = "energy-platform/meterpoints-v2-supply-event-outbox"
}

# energy-meterpoints / meterpoints/v2/supply-projector -- the supply consumer and the
# supply lifecycle consumer, each in its own consumer group
module "meterpoints_supply_projector" {
  source         = "../../../modules/tls-app"
  consume_topics = [kafka_topic.supply_events.name]
  consume_groups = [
    "energy-platform.meterpoints-v2-supply-projector",
    "energy-platform.meterpoints-v2-supply-projector-supply-lifecycle",
  ]
  cert_common_name = "energy-platform/meterpoints-v2-supply-projector"
}

# energy-service / energy-service/consumers/services-lifecycle-emitter
module "services_lifecycle_emitter" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.services-lifecycle-emitter"]
  cert_common_name = "energy-platform/services-lifecycle-emitter"
}

# energy-tariff-assignment / tariffs/tariff-assignment/projector -- reuses the client
# certificate of its bundle tier consumer (customer-proposition/bundle-tier.tf), with its
# own consumer group for supply events
module "tariff_assignment_supply_consumer" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.tariff-assignment-supply-consumer"]
  cert_common_name = "energy-platform/tariff-assignment-events-consumer"
}

# energy-billing / budget-plan/consumer -- external namespace, with a consumer group for
# supply events apart from the one of its other consumers (properties.tf)
module "budget_plan_supply_consumer" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-billing.budget-plan-supply-consumer"]
  cert_common_name = "energy-billing/budget-plan-events-consumer"
}

# energy-comms-orchestrator / comms/orchestrator -- consumes supply events in the
# consumer group it uses for order events, whose ACL is in orders.tf
module "comms_orchestrator_supply" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  cert_common_name = "energy-platform/comms-orchestrator"
}

# energy-bq-connector / bigquery-connector -- consumes supply events in the consumer
# group it uses for order events, whose ACL is in orders.tf
module "energy_bq_connector_supply" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  cert_common_name = "energy-platform/energy-bq-connector"
}

# energy-smart-provisioner / smart-business-workflows/provisioner
module "smart_provisioner" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-smart.smart-provisioner"]
  cert_common_name = "energy-smart/smart-provisioner"
}

# energy-systems-alignment / systems-alignment/projector -- the supply consumer and the
# supply state builder, each in its own consumer group
module "systems_alignment_projector" {
  source         = "../../../modules/tls-app"
  consume_topics = [kafka_topic.supply_events.name]
  consume_groups = [
    "energy-platform.systems-alignment-projector",
    "energy-platform.systems-alignment-projector-supply-state-builder",
  ]
  cert_common_name = "energy-platform/systems-alignment-projector"
}

# energy-bill-switch-producer / provisioning/bill-switch-producer
module "bill_switch_producer" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.bill-switch-producer"]
  cert_common_name = "energy-platform/bill-switch-producer"
}

# energy-bill-loss-objection-producer / bill-connectors/loss-objection-producer
module "bill_loss_objection_producer" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.bill-loss-objection-producer"]
  cert_common_name = "energy-platform/bill-loss-objection-producer"
}

# energy-platform-events-indexer / elasticsearch/indexers/supply-events-indexer
module "supply_events_indexer" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.supply-events-indexer"]
  cert_common_name = "energy-platform/supply-events-indexer"
}

# di-kafka-source / data-platform/platform/gas-supply-loss
module "gas_supply_loss_di_kafka_source" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.gas-supply-loss-di-kafka-source"]
  cert_common_name = "energy-platform/gas-supply-loss-di-kafka-source"
}

# di-kafka-source / data-platform/platform/electricity-supply-loss
module "electricity_supply_loss_di_kafka_source" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  consume_groups   = ["energy-platform.electricity-supply-loss-di-kafka-source"]
  cert_common_name = "energy-platform/electricity-supply-loss-di-kafka-source"
}
