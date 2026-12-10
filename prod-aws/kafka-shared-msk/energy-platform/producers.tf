# Producers of the energy-platform topics. A client certificate can only be used by one
# module in this folder, so each producer has a single module listing every topic it
# produces to.

# energy-meterpoints / meterpoints/v2/supply-event-outbox -- the only producer of supply events
module "meterpoints_supply_event_outbox" {
  source           = "../../../modules/tls-app"
  produce_topics   = [kafka_topic.supply_events.name]
  cert_common_name = "energy-platform/meterpoints-v2-supply-event-outbox"
}
