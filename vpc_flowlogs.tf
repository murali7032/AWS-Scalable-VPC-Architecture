# Create Cloudwatch Log Group with two Log Streams to store the VPC Flow Logs of both VPCs.
resource "aws_cloudwatch_log_group" "vpc_flowlogs" {
    name = "vpc-flowlogs"
    retention_in_days = 30
    tags = {
        Name = "vpc-flowlogs"
        Owner = "murali.gajulapalli@outlook.com"
    }
}

resource "aws_cloudwatch_log_stream" "main_vpc_flowlogs_stream" {
    name = "vpc-flowlogs-stream"
    log_group_name = aws_cloudwatch_log_group.vpc_flowlogs.name
}

resource "aws_cloudwatch_log_stream" "bastion_vpc_flowlogs_stream" {
    name = "bastion-vpc-flowlogs-stream"
    log_group_name = aws_cloudwatch_log_group.vpc_flowlogs.name
}

# Create VPC Flow Logs for both VPCs.
# resource "aws_flow_log" "main_vpc_flowlogs" {
#     vpc_id = aws_vpc.main.id
#     iam_role_arn = aws_iam_role.vpc_flowlogs_role.arn
#     log_group_name = aws_cloudwatch_log_group.vpc_flowlogs.arn
#     traffic_type = "ALL"
# }
# resource "aws_flow_log" "bastion_vpc_flowlogs" {
#     vpc_id = aws_vpc.bastion.id
#     log_group_name = aws_cloudwatch_log_group.bastion_vpc_flowlogs_stream.name
#     traffic_type = "ALL"
# }



