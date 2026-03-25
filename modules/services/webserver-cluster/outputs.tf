# outputs.tf for webserver-cluster module
output "alb_dns_name" {
  value       = aws_lb.web_alb[0].dns_name
  description = "public url for our cluster web server"
}
