variable "region" {
  type = string
}

variable "environment" {
  type = string
}

# Availability Zones
variable "az_1" {
  type = string
}

variable "az_2" {
  type = string
}

# Subnets
variable "public_subnet_cidr_1" {
  type = string
}

variable "public_subnet_cidr_2" {
  type = string
}

variable "private_subnet_cidr_1" {
  type = string
}

variable "private_subnet_cidr_2" {
  type = string
}

# EC2
variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  type = string
}

# App
variable "ecr_image" {
  type = string
}

variable "node_env" {
  type = string
}

# RDS
variable "db_instance_class" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

# Strapi secrets
variable "admin_jwt_secret" {
  type      = string
  sensitive = true
}

variable "api_token_salt" {
  type      = string
  sensitive = true
}

variable "app_keys" {
  type      = string
  sensitive = true
}
