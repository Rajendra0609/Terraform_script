terraform {
    required_providers {
        aws = {
        source  = "hashicorp/aws"
        version = "~> 6.0"
        }
    }
}
variable availability_zones { }
variable main_zone { }
variable cidir_main_block { }
variable vpc_name {}
variable subnet_block_1 {}
variable subnet_zone_1 {}
variable aws__subnet_name_1 {}
variable subnet_block_2 {}
variable subnet_zone_2 {}
variable aws__subnet_name_2 {}
variable subnet_block_3 {}
variable subnet_zone_3 {}
variable aws__subnet_name_3 {}
variable cidir_route_ip { }
variable aws_access { }
variable aws_secret { }
variable user_public_key_path{ }
variable project_name{ }
variable ami_name_filter { }
variable ami_onwers { }
variable user_data_file { }

provider "aws" {
    region = var.main_zone
    access_key  = var.aws_access
    secret_key  = var.aws_secret
}

resource "aws_vpc" "aws_vpc" {
    cidr_block = var.cidir_main_block
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = {
        Name = var.vpc_name
    }
}
output "vpc_details" {
    value = {
        id= aws_vpc.aws_vpc.id
        cidir_block= aws_vpc.aws_vpc.cidr_block
    }  
}
resource "aws_subnet" "aws__subnet_1" {
  vpc_id            = aws_vpc.aws_vpc.id
  cidr_block        = var.subnet_block_1
  availability_zone = var.subnet_zone_1
  map_public_ip_on_launch = true
  tags = {
    Name = var.aws__subnet_name_1
  }
}
resource "aws_subnet" "aws__subnet_2" {
  vpc_id            = aws_vpc.aws_vpc.id
  cidr_block        = var.subnet_block_2
  availability_zone = var.subnet_zone_2
  map_public_ip_on_launch = true
  tags = {
    Name = var.aws__subnet_name_2
  }
}
resource "aws_subnet" "aws__subnet_3" {
  vpc_id            = aws_vpc.aws_vpc.id
  cidr_block        = var.subnet_block_3
  availability_zone = var.subnet_zone_3
  map_public_ip_on_launch = true
  tags = {
    Name = var.aws__subnet_name_3
  }
}
resource "aws_internet_gateway" "aws_igw" {
    vpc_id = aws_vpc.aws_vpc.id
    tags = {
        Name = "${var.project_name}_igw"
    }
}
resource "aws_default_route_table" "aws_route_table" {
    default_route_table_id = aws_vpc.aws_vpc.default_route_table_id
    route {
        cidr_block = var.cidir_route_ip
        gateway_id = aws_internet_gateway.aws_igw.id
    }
    tags = {
        Name = "${var.project_name}_route_table"
    }
}
resource "aws_route_table_association" "aws_rta_assocation" {
    for_each = {
        subnet1 = aws_subnet.aws__subnet_1.id
        subnet2 = aws_subnet.aws__subnet_2.id
        subnet3 = aws_subnet.aws__subnet_3.id
    }
    subnet_id      = each.value
    route_table_id = aws_default_route_table.aws_route_table.id
}
output "subnet_details" {
    value = {
        subnet_1_id= aws_subnet.aws__subnet_1.id
        subnet_1_cidir= aws_subnet.aws__subnet_1.cidr_block
        subnet_2_id= aws_subnet.aws__subnet_2.id
        subnet_2_cidir= aws_subnet.aws__subnet_2.cidr_block
        subnet_3_id= aws_subnet.aws__subnet_3.id
        subnet_3_cidir= aws_subnet.aws__subnet_3.cidr_block
    }  
}
output "internet_gateway_details" {
    value = {
        id= aws_internet_gateway.aws_igw.id
    }  
}
output "route_table_details" {
    value = {
        id= aws_default_route_table.aws_route_table.id
    }  
}
/*resource "aws_security_group" "tomcat_sg" {
    name        = "tomcat_sg"
    description = "Security group for Tomcat servers"
    vpc_id      = aws_vpc.aws_vpc.id

    ingress {
        from_port   = 8080
        to_port     = 8080
        protocol    = "tcp"
        cidr_blocks = [var.cidir_route_ip]
    }
    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = [var.cidir_route_ip]
    }

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = [var.cidir_route_ip]
    }
    tags = {
        Name = "${var.project_name}_sg"
    }
}*/
resource "aws_default_security_group" "default_sg" {
  vpc_id = aws_vpc.aws_vpc.id

  # Remove all default ingress rules
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.cidir_route_ip]
  }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.cidir_route_ip]
  }

  # Define custom egress
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.cidir_route_ip]
  }

  tags = {
    Name = "${var.project_name}_Default_SG"
  }
}
output "security_group_details" {
    value = {
        id= aws_default_security_group.default_sg.id
    }  
}

/*data "aws_ami" "ec2_ami" {
    owners      = ["099720109477"] # Canonical
    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-20251022"]
    }
    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    } 
}*/
data "aws_ami" "ec2_ami" {
    most_recent = true
    owners      = var.ami_onwers # Canonical
    filter {
        name   = "name"
        values = var.ami_name_filter
    }
    filter {
        name   = "virtualization-type"
        values = ["hvm"]
    } 
}
output "ami_id" {
    value = data.aws_ami.ec2_ami
}
resource "aws_key_pair" "mykey" {
    key_name   = "mykey"
    public_key = "${file(var.user_public_key_path)}"
}
resource "aws_instance" "tomcat_instance" {
    ami           = data.aws_ami.ec2_ami.id
    instance_type = "t2.micro"
    subnet_id     = aws_subnet.aws__subnet_1.id
    associate_public_ip_address = true
    vpc_security_group_ids = [aws_default_security_group.default_sg.id]
    count = 1
    key_name = aws_key_pair.mykey.key_name
    user_data = file(var.user_data_file)
    tags = {
        Name = "${var.project_name}_node${count.index + 1}"
    }  
}
output "instance_details" {
    value = {
        id= aws_instance.tomcat_instance.*.id
        public_ip= aws_instance.tomcat_instance.*.public_ip
        public_dns= aws_instance.tomcat_instance.*.public_dns
        private_ip= aws_instance.tomcat_instance.*.private_ip
        private_dns= aws_instance.tomcat_instance.*.private_dns
    }  
}
