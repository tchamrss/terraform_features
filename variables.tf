
variable "subnet_cidr_block" {
  description = "The CIDR block for the development subnet"
  type        = string
}

variable "vpc_cidr_block" {
  description = "The CIDR block for the development VPC"
  type        = string
}



variable "avail_zone" {
  description = "The availability zone for the subnet"
  type        = string
}

variable "env_prefix" {
  description = "The name of the environment"
  type        = string
}

variable "my_ip" {
  description = "Your public IP address"
  type        = string
}

variable "instance_type" {
  description = "The instance type for the EC2 instance"
  type        = string
  
}

variable "public_key_path" {
  description = "The path to the public key file"
  type        = string
}

variable "script_path" {
  description = "The path to the script file"
  type        = string
  default     = "./modules/webserver/entry-script.sh"
}

variable "private_key_path" {
  description = "The path to the private key file"
  type        = string
  default     = "~/.ssh/id_rsa"
}
