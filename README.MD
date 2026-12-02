# Huawei Cloud Infrastructure (Terraform)

Terraform for a single environment (staging) on Huawei Cloud **af-south-1**, with most resources running in the **Lagos edge zone (`af-south-1-los1a`)**.

It creates a VPC with four subnets, a CCE (Kubernetes) cluster with an edge node pool, RDS (MySQL), Redis, Kafka, a dedicated ELB, an ECS instance and an OBS bucket.

---

## Architecture

| Resource | Module | Zone | Subnet |
|---|---|---|---|
| VPC `10.0.0.0/16` | `vpc` | — | — |
| Subnets (central, compute, data, network) | `subnet` | see below | — |
| NAT gateway | `nat` | az[0] (edge) | `network` |
| Public IPs (EIPs) | `eip` | — | — |
| Security groups (data, ecs) | `security-group` | — | — |
| CCE cluster (control plane) | `cce` | **central AZ** (any AZ except az[0]) | `central` 10.0.0.0/24 |
| CCE partition and node pool | `cce` | az[0] (edge) | `compute` 10.0.1.0/24 |
| ECS instance | `ecs` | az[0] (edge) | `compute` |
| RDS MySQL 8.0 | `rds` | az[0] (edge) | `data` 10.0.2.0/24 |
| Redis 6.0 (DCS) | `redis` | az[0] (edge) | `data` |
| Kafka 2.7, single node (DMS) | `kafka` | az[0] (edge) | `data` |
| Dedicated ELB, network (L4) and application (L7) | `elb` | az[0] (edge) | `network` 10.0.3.0/24 |
| Auto scaling ELB (separate) + listener/pool | `elb`, `elb-listener` | az[0] (edge) | `network` |
| Auto scaling group (CPU scale out/in) | `autoscaling` | az[0] (edge) | `compute` |
| OBS bucket | `obs` | edge site `af-south-1-los1a` | — |

**Placement rules**
- **CCE cluster:** everything in `huaweicloud_cce_cluster` goes in the `central` subnet, in a regular regional AZ.
- **Everything else:** goes in **az[0]**, the first AZ the region returns, which should be the edge zone. A `check` block warns if az[0] is not in the `af-south-1-los1` border group.
- **Public IP types (EIPs):**
  - Only the **CCE API server** EIP uses `5_bgp`.
  - Every other EIP uses the edge line `5_bgp-af-south-1-los1a`.
- **Security groups:**
  - **Data tier (`sg-db-staging`):** shared by RDS and Kafka. It allows these ports from inside the VPC only (`10.0.0.0/16`): 3306 (MySQL) and 9092-9095 (Kafka).
  - **Redis:** DCS Redis does not use security groups. Anything inside the VPC can reach it on 6379, and it uses a password if `TF_VAR_redis_password` is set.
  - **ECS (`sg-ecs-staging`):** the ECS instance's own group. By default it allows SSH (22) from inside the VPC only.
- **NAT gateway (`nat-staging`):** attached to the `network` subnet. The `compute`, `data` and `network` subnets get outbound internet through it (one SNAT rule each), using an EIP on the edge line.

---

## Repository layout

```
.
├── infra/                    # Root module: the only place you run terraform
│   ├── backend.tf            # Remote state in OBS (S3-compatible backend)
│   ├── versions.tf           # Terraform >= 1.9, huaweicloud ~> 1.101.0
│   ├── providers.tf
│   ├── main.tf               # Wires all modules together and sets AZ placement
│   ├── variables.tf
│   ├── terraform.tfvars      # All environment values (non-secret)
│   ├── outputs.tf
│   ├── moved.tf              # State moves from the old vpc/subnet modules
│   └── .terraform.lock.hcl   # Provider lock file (commit it)
└── modules/
    ├── vpc/            # VPC
    ├── subnet/         # Subnets (for_each over a map)
    ├── eip/            # One EIP (used for_each by the root for every public IP)
    ├── nat/            # NAT gateway + one SNAT rule per subnet
    ├── security-group/ # One security group + rules (used for_each by the root)
    ├── cce/            # CCE cluster, HomeZone partition, node pool
    ├── rds/            # RDS instance, optional EIP binding
    ├── redis/          # DCS Redis instance
    ├── kafka/          # DMS Kafka instance
    ├── elb/            # Dedicated ELB (L4 + L7 flavors)
    ├── elb-listener/   # Listener + backend pool + health check for a dedicated ELB
    ├── autoscaling/    # AS configuration + AS group + optional CPU scaling policies
    ├── ecs/            # ECS instance, optional EIP binding
    └── obs/            # OBS bucket (edge location supported)
```

Each module follows the standard file layout: `main.tf`, `variables.tf`, `outputs.tf` and `versions.tf`.

Each module has one job. Networking pieces (VPC, subnets, NAT, security groups, EIPs) are separate modules, and the service modules receive their IDs from `infra/main.tf`:
- **EIPs:** all of them come from the `eip` module, created for each entry in `local.eips` (`cce`, `elb`, `nat`, plus `rds` and `ecs` when enabled). The CCE cluster gets an EIP address, the ELB and NAT get an EIP ID, and RDS and ECS bind an address only when `bind_eip` is true.
- **Security groups:** they come from the `security-group` module, created for each entry in `local.security_groups` (`data`, `ecs`).

---

## Prerequisites

- **Terraform:** 1.9 or later. It has been tested with 1.15.x.
- **Huawei Cloud:** an access key and secret key (AK/SK) with permissions for VPC, CCE, ECS, RDS, DCS, DMS, ELB, EIP and OBS.
- **State bucket:** the OBS bucket **`ralf-tf`** must already exist in `af-south-1`.

---

## Credentials and secrets

Secrets are **never** stored in `.tf` or `.tfvars` files. Set them as environment variables before running Terraform.

**PowerShell**
```powershell
# Remote state backend (OBS via the S3 protocol)
$env:AWS_ACCESS_KEY_ID                = "<AK>"
$env:AWS_SECRET_ACCESS_KEY            = "<SK>"
$env:AWS_REQUEST_CHECKSUM_CALCULATION = "when_required"   # required for Terraform >= 1.11.1
$env:AWS_RESPONSE_CHECKSUM_VALIDATION = "when_required"   # required for Terraform >= 1.11.1

# Provider
$env:TF_VAR_access_key = "<AK>"
$env:TF_VAR_secret_key = "<SK>"

# Resource passwords
$env:TF_VAR_node_password      = "<8-26 chars>"
$env:TF_VAR_db_password        = "<8-32 chars>"
$env:TF_VAR_ecs_admin_password = "<password>"
# Optional
$env:TF_VAR_redis_password        = "<8-64 chars>"
$env:TF_VAR_kafka_access_password = "<8-32 chars>"   # only if kafka_ssl_enable = true
```

**bash**
```bash
export AWS_ACCESS_KEY_ID="<AK>" AWS_SECRET_ACCESS_KEY="<SK>"
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required AWS_RESPONSE_CHECKSUM_VALIDATION=when_required
export TF_VAR_access_key="<AK>" TF_VAR_secret_key="<SK>"
export TF_VAR_node_password="..." TF_VAR_db_password="..." TF_VAR_ecs_admin_password="..."
```

---

## Usage

Run every command from `infra/`:

```sh
cd infra
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Useful outputs (`terraform output`):
- **Network:** `primary_availability_zone`, `central_availability_zone`
- **Cluster:** `cluster_id`
- **Databases:** `rds_private_ips`, `rds_public_ip`, `redis_endpoint`, `kafka_connect_address`
- **Load balancer:** `elb_id`, `elb_l4_flavor_id`, `elb_l7_flavor_id`
- **ECS:** `ecs_private_ip`, `ecs_public_ip`
- **OBS:** `obs_bucket_domain_name`

---

## Configuration

All values live in [`infra/terraform.tfvars`](infra/terraform.tfvars):

- **Main sections** (network, EIP types, cluster, node pool, RDS, Redis, ELB, ECS, OBS, Kafka): the values you would normally change.
- **ADVANCED SETTINGS** (at the end of the file): values that used to be module defaults, such as disk types and sizes, billing modes, engine versions and network type. Each line notes that **changing it might cause an error or recreate the resource**, so run `terraform plan` first.

Optional features (set to `null` to turn off):

| Variable | Effect |
|---|---|
| `rds_eip_bandwidth_size` | Binds a public IP to RDS. The security group must also allow 3306 from the client IPs. |
| `ecs_eip_bandwidth_size` | Binds a public IP to the ECS instance. |
| `central_availability_zone` | Pins the central AZ. `null` uses az[1]. |
| `elb_l4_flavor_id` / `elb_l7_flavor_id` | Overrides the automatic ELB flavor lookup. |

---

## Known behaviour and gotchas

**Node pool labels and taint are managed by CCE.**
- **What CCE adds:** every node pool in a HomeZone (edge) partition gets these from CCE:
  - Labels: `distribution.io/category`, `distribution.io/partition` and `distribution.io/publicbordergroup`
  - Taint: `distribution.io/category=HomeZone:NoSchedule`
- **How Terraform handles it:** the `cce` module ignores changes to labels and taints, so plans stay clean.
- **The taint cannot be removed permanently.** CCE puts it back, because it is how distributed clusters keep pods off edge nodes unless the pods opt in. To run a workload on the edge nodes, add a toleration to it:
  ```yaml
  tolerations:
    - key: distribution.io/category
      operator: Equal
      value: HomeZone
      effect: NoSchedule
  nodeSelector:
    distribution.io/category: HomeZone
  ```

**Kafka flavor IDs differ from the console names.**
- **Use the API ID:** the console shows `kafka.2u4g.single`, but the API ID is `c6.2u4g.single`. Use the API ID in `kafka_flavor_id`.
- **Why it matters:** a mismatch shows up as a change on every plan, and applying it fails with `DMS.00400830 Invalid command parameter`.

**ELB flavors**
- **Both layers are set:** the module always sets an L4 (network) and an L7 (application) flavor. With autoscaling, it uses the `L4_elastic_max` and `L7_elastic_max` flavors, preferring those for the edge border group.
- **Why:** if neither is set, Huawei Cloud uses a default that can be L4 only, and the API refuses to clear both later (`ELB.8959`).

**Edge zone limits**
- **Check availability first:** not every flavor, disk type or service is available in `af-south-1-los1a`. Check the console before changing flavors or disk types.
- **Edge-specific values:** RDS uses `IECSSD` storage, and OBS uses `edge_location`.

**Recreation warnings:** changing these recreates the resource:
- Subnet AZs
- RDS, Redis and Kafka engine or storage type
- Kafka SSL or billing mode
- The OBS `edge_location`

---

## Conventions

- **Provider versions:** the root pins `huaweicloud ~> 1.101.0`. Modules accept `>= 1.101.0, < 2.0.0`.
- **Lock file:** commit `.terraform.lock.hcl`. To regenerate it for CI on Linux, run:
  ```sh
  terraform providers lock -platform=windows_amd64 -platform=linux_amd64
  ```
- **Formatting:** run `terraform fmt -recursive` before committing.
- **Never commit:** state files, `.terraform/` or real credentials. `.gitignore` covers state and `.terraform/`.
