
variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet"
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

