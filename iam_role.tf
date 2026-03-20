resource "aws_iam_role" "s3_cw_role" {
  name = "s3-cw-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

# resource "aws_iam_role_policy_attachment" "s3_policy_attachment" {
#   role       = aws_iam_role.s3_cw_role.name
#   policy_arn = aws_iam_role_policy.s3_policy.name
# }

resource "aws_iam_role_policy_attachment" "cloudwatch_policy" {
  role       = aws_iam_role.s3_cw_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.s3_cw_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "s3_cw_profile" {
  name = "s3-cw-instance-profile"
  role = aws_iam_role.s3_cw_role.name
}

#############################

resource "aws_iam_role" "vpc_flowlogs_role" {
    name = "vpc-flowlogs-role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Effect = "Allow"
            Principal = { Service = "vpc-flow-logs.amazonaws.com" }
            Action = "sts:AssumeRole"
        }]
    })
}

resource "aws_iam_role_policy" "vpc_flowlogs_policy" {
  name = "vpc-flowlogs-policy"
  role = aws_iam_role.vpc_flowlogs_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Resource = "arn:aws:logs:*:*:log-group:vpc-flowlogs:*"
    }]
  })
}