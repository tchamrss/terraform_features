
variable "avail_zone" {
  description = "The availability zone for the subnet"
  type        = string
}

variable "env_prefix" {
  description = "The name of the environment"
  type        = string
}

variable "subnet_cidr_block" {
  description = "The CIDR block for the development subnet"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}