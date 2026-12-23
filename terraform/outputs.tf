output "server_ipv4" {
  description = "Public IPv4 of the server"
  value       = hcloud_server.main.ipv4_address
}
