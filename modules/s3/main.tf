resource "aws_s3_bucket" "contentsphere_bucket" {
  bucket = "${lower(var.project_name)}-${var.account_id}-storage"

  tags = {
    Name = "${var.project_name}-S3"
  }
}
