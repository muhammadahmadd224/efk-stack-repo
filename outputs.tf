output "website_url" {
  value = "https://${aws_cloudfront_distribution.cdn.domain_name}"
}
