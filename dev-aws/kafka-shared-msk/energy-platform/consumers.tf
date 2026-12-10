# Clients of the energy-platform topics that consume supply events
# (energy-platform.supply.events), and its producer. A client certificate can only be
# used by one module in this folder, so a client consuming several topics has a single
# module listing all of them.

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

# energy-tariff-assignment / tariffs/tariff-assignment/projector -- consumes supply
# events in the consumer group of its bundle tier consumer, whose ACL is in
# customer-proposition/bundle-tier.tf
module "tariff_assignment_supply" {
  source           = "../../../modules/tls-app"
  consume_topics   = [kafka_topic.supply_events.name]
  cert_common_name = "energy-platform/tariff-assignment-events-consumer"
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

# energy-comms-orchestrator / comms/orchestrator
module "comms_orchestrator" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.order_events.name,
    kafka_topic.supply_events.name,
  ]
  consume_groups   = ["energy-platform.comms-orchestrator"]
  cert_common_name = "energy-platform/comms-orchestrator"
}

# energy-bq-connector / bigquery-connector
module "energy_bq_connector" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.order_events.name,
    kafka_topic.supply_events.name,
  ]
  consume_groups   = ["energy-platform.energy-bq-connector"]
  cert_common_name = "energy-platform/energy-bq-connector"
}

# energy-billing / budget-plan/consumer -- external namespace
module "energy_billing_consumer" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.property_migration_events.name,
    kafka_topic.gentrack_electronic_payment_events.name,
    kafka_topic.property_events.name,
    kafka_topic.supply_events.name,
  ]
  consume_groups   = ["energy-billing.budget-plan-events-consumer"]
  cert_common_name = "energy-billing/budget-plan-events-consumer"
}
