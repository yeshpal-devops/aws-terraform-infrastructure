# AWS Isolated VPC Foundation

**AWS · Terraform · Cloud Networking · DevSecOps · Azure DevOps**

![AWS isolated VPC reference architecture](docs/engineering-architecture.svg)

[Engineering design notes](docs/engineering-notes.md) · [Validation workflow](.github/workflows/verify.yml)

## Network topology

![Detailed default network topology](docs/network-topology.svg)

The diagram illustrates default sample CIDRs; real sandbox choices must be reviewed against existing networks and state.

## Engineering objective

Build a reproducible, isolated two-AZ IPv4 VPC with modular Terraform. This reference lab deliberately does not provide internet access, workloads or automatic deployment. It demonstrates network isolation, declarative resource dependencies and credential-free change validation.

| Component | Implemented design |
| --- | --- |
| VPC | Private RFC1918 CIDR, DNS hostnames and resolution |
| Availability | Two distinct configurable AZs with non-overlapping subnets |
| Routing | Explicit isolated route-table associations, no internet/NAT gateway |
| Security | No public IPv4 assignment; empty VPC default security group |
| Validation | Pinned CLI, format check, provider initialization without remote state, validate, mock-plan tests |
| Release boundary | Sandbox plan only, manual reviewed apply outside CI |

## Repository layout

```text
environment/dev/          # Runnable Terraform root, variables, outputs, mock tests
modules/vpc/              # VPC, subnets, route table, security group
.github/workflows/        # GitHub Actions checks
azure-pipelines.yml       # Optional Azure DevOps validation pipeline
docs/                     # Architecture image and design notes
SECURITY.md               # Safe use and reporting
```

## Verify without an AWS account

Terraform 1.9.8+ (CI uses 1.10.5); AWS provider 6.x. Provider installation requires access to the official registry. From the repository root:

```bash
terraform fmt -check -recursive
terraform -chdir=environment/dev init -backend=false -input=false
terraform -chdir=environment/dev validate
terraform -chdir=environment/dev test
```

Mock plan tests check two distinct subnets, DNS configuration, public-IP assignment and invalid AZ inputs. They do not create cloud resources or establish real routing or IAM enforcement. GitHub Actions and the opt-in Azure DevOps pipeline run equivalent checks; Azure DevOps requires the Terraform Installer extension. Configure PR/build validation externally if desired.

## Review a sandbox plan

Authenticate to an approved AWS sandbox using a least-privilege temporary/federated role. Ensure that both configured AZs are available in that account and region. Never pass an access key into Terraform source or a public pipeline.

```bash
cd environment/dev
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan -input=false
```

The default CIDR is preserved from the earlier minimal VPC. Adding subnet, route and default security group management changes the planned resource set. Inspect replacements and state carefully before applying; do not adopt an existing production VPC. This isolated lab cannot reach the public internet by design. No NAT, endpoints, flow logs or compute are created. A real deployment, actual AWS-side network tests and cost verification are pending.

## Acceptance criteria and evolution

- Mock verification passes with provider installation; invalid duplicate AZs fail.
- A reviewed sandbox plan contains a VPC, two isolated subnets, explicit route associations and restricted default SG; no public gateway or default internet route.
- Before any shared workload: bootstrap encrypted remote state with locking, design explicit egress, workload SGs, VPC Flow Logs, endpoints, policy scanning and recovery requirements.

See [SECURITY.md](SECURITY.md). This project is a portfolio lab, not an assertion of professional AWS deployment experience.
