provider "aws" {
  region                      = "us-east-1"
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = "http://s3.localhost.localstack.cloud:4566"
  }
}

locals {
  bucket = "aws-cloud-native"
}


resource "aws_s3_bucket" "cloud" {
  bucket = local.bucket
}

resource "aws_s3_bucket_website_configuration" "cloud-frontend" {
  bucket = aws_s3_bucket.cloud.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_public_access_block" "cloud" {
  bucket = aws_s3_bucket.cloud.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "allow_public_read" {
  bucket     = aws_s3_bucket.cloud.id
  depends_on = [aws_s3_bucket_public_access_block.cloud]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.cloud.arn}/*"
      }
    ]
  })
}

resource "aws_s3_object" "frontend" {
  bucket       = aws_s3_bucket.cloud.id
  key          = "index.html"
  source       = "${path.module}/index.html"
  content_type = "text/html"

  etag = filemd5("${path.module}/index.html")
}


output "website-url" {
  value       = "http://${aws_s3_bucket.cloud.id}.s3-website.localhost.localstack.cloud:4566"
  description = "URL para acesso ao frontend pelo LocalStack"
}
