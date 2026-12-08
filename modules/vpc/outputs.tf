output "vpc_id" {
  value = aws_vpc.contentsphere_vpc.id
}

output "subnet_id" {
  value = aws_subnet.contentsphere_subnet.id
}
