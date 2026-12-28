resource "aws_vpc" "lab" {
  cidr_block                           = "10.42.0.0/16"
  enable_dns_hostnames                 = false
  enable_dns_support                   = true
  enable_network_address_usage_metrics = false
  instance_tenancy                     = "default"

  tags = {
    Name    = "terraform-import-lab-vpc"
    Project = "TerraformImportLab"
  }
}

output "vpc_id" {
  value = aws_vpc.lab.id
}