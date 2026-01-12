# Strapi Dev & Prod Deployment on AWS using Terraform

## Overview

This project deploys a **Strapi application** on AWS using **Terraform**, following a **proper Dev and Prod separation** at the **application level**, while using the **same infrastructure code**.

The setup uses:

* Private EC2 instance for Strapi
* RDS PostgreSQL in private subnets
* Application Load Balancer (ALB) in public subnets
* NAT Gateway for outbound internet
* AWS Systems Manager (SSM) for access (no SSH)
* Amazon ECR for container images
* Terraform `tfvars` for environment differences

---

## Key Design Decision (Very Important)

**Development and Production modes in Strapi cannot be handled by environment variables alone.**

Strapi behavior:

* `npm run develop` → Development mode (Content-Type Builder enabled)
* `npm run build + npm run start` → Production mode (schema locked)

Because of this:

* **Two Docker images are required**
* **Same ECR repository**
* **Different image tags**

---

## ECR Image Strategy

Single ECR Repository:

```
karuna-strapi
```

Tags:

* `karuna-strapi:dev`  → Development image
* `karuna-strapi:prod` → Production image

Terraform pulls the correct image based on the environment.

---

## Dockerfiles

### Development Image

* No build step
* Runs Strapi in development mode
* Used only for schema/content-type creation

### Production Image

* Build step included
* Runs Strapi in production mode
* Immutable and safe for ALB traffic

---

## Infrastructure Architecture

### Networking

* **Default VPC**
* 2 Public Subnets (for ALB, NAT)
* 2 Private Subnets (for EC2 and RDS)
* Internet Gateway (existing, default VPC)
* NAT Gateway (for private subnet outbound access)

### Compute

* EC2 instance in private subnet
* No public IP
* Access via AWS SSM only
* Runs Strapi inside Docker

### Database

* RDS PostgreSQL
* Private subnets only
* Accessible only from EC2 security group

### Load Balancer

* Application Load Balancer in public subnets
* Forwards traffic to EC2 on port 1337
* Health check path: `/admin`

---

## Terraform Structure

```
terraform/
├── main.tf
├── variables.tf
├── dev.tfvars
├── prod.tfvars
└── user-data.sh.tpl
```

* `main.tf` → Full infrastructure definition
* `variables.tf` → Input variables
* `dev.tfvars` → Development configuration
* `prod.tfvars` → Production configuration

---

## Environment Differences (tfvars)

Differences between dev and prod:

* Subnet CIDRs
* Availability Zones
* Docker image tag (`:dev` or `:prod`)
* Strapi secrets
* Database instance class (optional)
* `NODE_ENV` value

Terraform code remains the same.

---

## Accessing the Application

* EC2 is **private**
* No SSH access
* Access methods:

  * ALB DNS name (HTTP)
  * AWS SSM Session Manager (for debugging)

---

## Health Checks

ALB health checks use:

```
/admin
```

Reason:

* Strapi root (`/`) may return non-200 responses
* `/admin` reliably returns HTTP 200 when Strapi is healthy
