provider "aws" {
    region      = "ap-south-1"
    access_key  = "***********************************"
    secret_key  = "***********************************"
}

#variable "subnet_cidr_block_1" {
    #description = "CIDR block for the subnet"
    #default    = "10.0.10.0/24"
    #type = string
#}
variable "cidir_block_ip" {
    description = "value"
    type = list(string)
  
}
variable "cidir_blocks" {
    description = "CIDIR blocks for vpc and subnets "
  type = list(object({
    cidir_block = string
    name        = string
  }))
}

resource "aws_vpc" "tomcat_VPC" {
    cidr_block = var.cidir_blocks[0].cidir_block
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = {
        Name = var.cidir_blocks[0].name
    }
}
resource "aws_subnet" "tomcat_subnet_1" {
    vpc_id           = aws_vpc.tomcat_VPC.id
    cidr_block        = var.cidir_blocks[1].cidir_block
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = true
    tags = {
        Name = var.cidir_blocks[1].name
    }
}
resource "aws_subnet" "tomcat_subnet_2" {
    vpc_id           = aws_vpc.tomcat_VPC.id
    cidr_block        = var.cidir_blocks[2].cidir_block
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = true
    tags = {
        Name = var.cidir_blocks[2].name
    } 
}
data "aws_vpc" "tomcat_vpc" {
    default = false
    filter {
        name   = "tag:Name"
        values = ["sep_terra"]
    }
}
resource "aws_subnet" "tomcat_subnet_3" {
    vpc_id           = data.aws_vpc.tomcat_vpc.id
    cidr_block        = var.cidir_block_ip[0]
    availability_zone = "ap-south-1c"
    map_public_ip_on_launch = true
    tags = {
        Name = "Tomcat_Subnet_3"
    }   
}

output "dev_vpc_id" {
    value = [
    aws_vpc.tomcat_VPC.id,
    data.aws_vpc.tomcat_vpc.id,
    aws_subnet.tomcat_subnet_1.id,
    aws_subnet.tomcat_subnet_2.id,
    data.aws_vpc.tomcat_vpc.id,
    aws_subnet.tomcat_subnet_3.id
    ]
}