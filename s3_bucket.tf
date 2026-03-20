resource "aws_s3_bucket" "devopsrealtime-index-bucket" {
  bucket = var.s3_index_bucket

  tags = {
    Name        = "devopsrealtime-index-bucket"
    Environment = "Development"
  }
}

# IAM role to grant access to the s3 bucket for the instance
resource "aws_iam_role" "s3_role" {
  name = "s3-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "s3_policy" {
  name = "s3-policy"
  role = aws_iam_role.s3_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:ListBucket",
        "s3:GetBucketLocation"
      ]
      Resource = [
        "arn:aws:s3:::${aws_s3_bucket.devopsrealtime-index-bucket.id}",
        "arn:aws:s3:::${aws_s3_bucket.devopsrealtime-index-bucket.id}/*"
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "s3_profile" {
  name = "s3-instance-profile"
  role = aws_iam_role.s3_role.name
}



