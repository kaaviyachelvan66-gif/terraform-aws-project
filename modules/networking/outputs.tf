output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id

  # Make sure internet routing exists before the EC2 instance boots
  depends_on = [aws_route_table_association.public]
}
