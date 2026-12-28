variable "vpc_id" {
  type = string
}

resource "aws_security_group" "lab" {
  name        = "terraform-import-lab-sg"
  description = "Security group for Terraform import lab"
  vpc_id      = var.vpc_id

  tags = {
    Name    = "terraform-import-lab-sg"
    Project = "TerraformImportLab"
  }
}

resource "aws_vpc_security_group_egress_rule" "lab" {
  security_group_id = aws_security_group.lab.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}