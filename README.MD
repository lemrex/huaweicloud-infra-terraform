

# Terraform Infrastructure Deployment

This Terraform configuration deploys a cloud infrastructure setup named **Demo** with various modules, including networking, databases, caching, message queues, and load balancing.

## Modules Overview

### 1. **VPC**
Defines the Virtual Private Cloud (VPC) for the infrastructure.
- **VPC Name:** Demo
- **CIDR:** 10.0.0.0/16

### 2. **Subnets**
Creates subnets for different purposes.
- **Data Subnet:** 10.0.1.0/24 (Gateway: 10.0.1.1)
- **Compute Subnet:** 10.0.2.0/24 (Gateway: 10.0.2.1)

### 3. **CCE (Kubernetes Cluster)**
Provisions a Huawei Cloud CCE cluster with the following properties:
- **Cluster OS:** Ubuntu 22.04
- **Node Pool Name:** Demo-nodepool

### 4. **SWR (Software Repository)**
Creates a container image repository.
- **Organization Name:** Demo

### 5. **NSG (Security Groups)**
Manages security groups for networking security.
- **Security Group:** data-nsg

### 6. **Redis**
Deploys a managed Redis instance.
- **Version:** 6.0
- **Capacity:** 0.125
- **Flavor:** redis.ha.xu1.tiny.r2.128

### 7. **RDS (Relational Database Service)**
Provisions a PostgreSQL database.
- **Version:** 16
- **Instance Type:** rds.pg.n1.large.2
- **Storage:** 40GB

### 8. **RabbitMQ**
Deploys a managed RabbitMQ message broker.
- **Version:** 3.8.35
- **Brokers:** 3
- **Storage:** 300GB

### 9. **NAT Gateway**
Configures a NAT gateway for outbound internet access.
- **Name:** Demo

### 10. **Kafka**
Deploys a Kafka cluster.
- **Version:** 3.x
- **Storage:** 600GB
- **Brokers:** 3

### 11. **ELB (Load Balancer)**
Creates an Elastic Load Balancer for distributing traffic.
- **Name:** basic

### 12. **DDS (Document Database Service - MongoDB)**
Deploys a managed MongoDB cluster.
- **Version:** 5.0
- **Storage Engine:** RocksDB
- **Mode:** ReplicaSet

## Usage
1. **Initialize Terraform:**
   ```sh
   terraform init
   ```
2. **Plan the deployment:**
   ```sh
   terraform plan
   ```
3. **Apply the configuration:**
   ```sh
   terraform apply -auto-approve
   ```

## Notes
- Update passwords and secrets before deploying.
- Ensure the necessary cloud provider credentials are configured.
- Modify CIDR blocks as needed for your networking requirements.

## Author
This Terraform setup was created to manage cloud infrastructure efficiently and securely. 🚀

