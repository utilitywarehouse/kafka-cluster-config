# Topic
resource "kafka_topic" "inlife_energy_renewal_date_v1" {
  name               = "acquisition.inlife.energy-renewal-date.v1"
  replication_factor = 3
  partitions         = 3

  # in-life energy renewal date events, consumed by di-kafka-source into BigQuery and Braze
  # 7 days retention (vs 3 elsewhere) gives more time to replay if the consumer breaks
  config = {
    "remote.storage.enable" = "true"
    # keep data in primary storage for 1 hour
    "local.retention.ms" = "3600000"
    # keep data for 3 days
    "retention.ms" = "259200000"
    # allow for a batch of records maximum 1MiB
    "max.message.bytes" = "1048576"
    "compression.type"  = "zstd"
    "cleanup.policy"    = "delete"
  }
}

# ACLs
module "in_life" {
  source = "../../../modules/tls-app"
  produce_topics = [
    kafka_topic.inlife_energy_renewal_date_v1.name,
  ]
  cert_common_name = "acquisition/in-life"
}

module "acquisition_di_kafka_source_inlife_energy_renewal_date" {
  source = "../../../modules/tls-app"
  consume_topics = [
    kafka_topic.inlife_energy_renewal_date_v1.name,
  ]
  consume_groups = [
    "acquisition.di-kafka-source-inlife-energy-renewal-date"
  ]
  cert_common_name = "acquisition/di-kafka-source-inlife-energy-renewal-date"
}
