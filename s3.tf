resource "aws_s3_bucket" "assets" {
  bucket        = var.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket                  = aws_s3_bucket.assets.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id
  versioning_configuration {
    status = "Enabled"
  }
}

locals {
  site_files = fileset(var.web_build_dir, "**")
  mime_types = {
    html  = "text/html"
    css   = "text/css"
    js    = "application/javascript"
    json  = "application/json"
    png   = "image/png"
    jpg   = "image/jpeg"
    jpeg  = "image/jpeg"
    gif   = "image/gif"
    svg   = "image/svg+xml"
    ico   = "image/x-icon"
    webp  = "image/webp"
    txt   = "text/plain"
    woff  = "font/woff"
    woff2 = "font/woff2"
    ttf   = "font/ttf"
    mp4   = "video/mp4"
  }
}

# Same as: aws s3 sync ./web-build s3://BUCKET/static/
resource "aws_s3_object" "site" {
  for_each     = local.site_files
  bucket       = aws_s3_bucket.assets.id
  key          = "static/${each.value}"
  source       = "${var.web_build_dir}/${each.value}"
  etag         = filemd5("${var.web_build_dir}/${each.value}")
  content_type = lookup(local.mime_types, lower(regex("[^.]+$", each.value)), "application/octet-stream")
}
