# List of availability zones
availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]

# Aws Credentails
aws_access = "###############################"
aws_secret = "#############################"

# Main AWS region
main_zone = "ap-south-1"

# VPC CIDR block
cidir_main_block = "10.0.0.0/16"

# VPC name
vpc_name = "tomcat-vpc"

# Subnet 1
subnet_block_1      = "10.0.1.0/24"
subnet_zone_1       = "ap-south-1a"
aws__subnet_name_1 = "tomcat-subnet-1"

# Subnet 2
subnet_block_2      = "10.0.2.0/24"
subnet_zone_2       = "ap-south-1b"
aws__subnet_name_2 = "tomcat-subnet-2"

# Subnet 3
subnet_block_3      = "10.0.3.0/24"
subnet_zone_3       = "ap-south-1c"
aws__subnet_name_3 = "tomcat-subnet-3"

# Default route (Internet access)
cidir_route_ip = "0.0.0.0/0"

#project name
project_name = "tomcat"

# Path to your public key
user_public_key_path= "C:/Users/rajen/.ssh/mykey.pub"



# AMI name filter
ami_name_filter = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]   # Ubuntu 24.04

# AMI owners
ami_onwers = ["099720109477"]  # Ubuntu

# User data file path
user_data_file = "C:/Users/rajen/Desktop/terraform_beginning_to_advanced/terraform_Infra/tomcat.sh"