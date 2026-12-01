output "kafka_id" {
  description = "ID of the Kafka instance"
  value       = huaweicloud_dms_kafka_instance.kafka.id
}

output "connect_address" {
  description = "Broker connection address(es)"
  value       = huaweicloud_dms_kafka_instance.kafka.connect_address
}

output "port" {
  description = "Broker port"
  value       = huaweicloud_dms_kafka_instance.kafka.port
}
