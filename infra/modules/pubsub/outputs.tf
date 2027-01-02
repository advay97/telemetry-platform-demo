output "topic_name" {
  description = "Topic name (the scorer publishes here)."
  value       = google_pubsub_topic.events.name
}

output "subscription_name" {
  description = "Subscription that writes into BigQuery."
  value       = google_pubsub_subscription.to_bigquery.name
}
