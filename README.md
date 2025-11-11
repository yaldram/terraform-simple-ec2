## Simple EC2 on AWS (Terraform)

This project provisions a minimal yet production-sane AWS environment for a single Amazon Linux 2 EC2 instance fronted by nginx. It creates its own VPC, public subnet, internet gateway, route table, security group, an EC2 key pair, and the instance itself. A 4096‑bit RSA SSH private key is generated locally for access, and nginx is installed via user data with a simple landing page.

### What this deploys
- VPC `10.0.0.0/16` with DNS support enabled
- Internet Gateway and public route table with `0.0.0.0/0` route
- One public subnet `10.0.1.0/24` in the first available AZ
- Security Group allowing:
  - Inbound HTTP/HTTPS from anywhere (`var.allowed_ports`, defaults `[80, 443]`)
  - Inbound SSH from your IP only (`var.admin_cidr` + `/32` applied in SG)
  - All outbound
- EC2 key pair created from a locally generated 4096‑bit RSA key
- Amazon Linux 2 EC2 instance (`t3.micro`), with:
  - User data installing and starting nginx
  - Custom index page
  - Tagging with `Project`, `Environment`, `ManagedBy`

### Prerequisites
- Terraform `>= 1.5.0, < 2.0.0`
- AWS provider `~> 6.0`
- TLS provider `~> 4.0`
- AWS credentials configured (any supported method, e.g. environment variables, shared credentials file, or SSO). Example with environment variables:

```bash
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_DEFAULT_REGION=ap-south-1
```

### Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `aws_region` | string | `ap-south-1` | AWS region for all resources |
| `project_name` | string | `simple-ec2` | Prefix for resource names and tags |
| `environment` | string | `dev` | Environment tag and name prefix segment |
| `allowed_ports` | list(number) | `[80, 443]` | Ports allowed from anywhere (e.g., HTTP/HTTPS) |
| `admin_cidr` | string | n/a (required) | Your public IPv4 address without mask; SG applies `/32` |

Notes:
- Set `admin_cidr` to your current public IPv4 (no CIDR suffix). The security group configuration will append `/32`. For example, if your IP is `203.0.113.5`, set `admin_cidr = "203.0.113.5"`.
- You can obtain your IP quickly:

```bash
curl -s https://ifconfig.me
```

### Outputs

| Name | Description |
|------|-------------|
| `public_ip` | Public IP of the EC2 instance |
| `ssh_private_key_file` | Path to the generated PEM key saved locally |
| `web_url` | Convenience URL to access nginx default page |

### File layout
- `providers.tf`: AWS provider with region from `var.aws_region`
- `versions.tf`: Terraform and provider constraints
- `locals.tf`: Common name prefix and tags
- `data.tf`: Fetches AZs and latest Amazon Linux 2 AMI
- `variables.tf`: User-configurable inputs
- `userdata.sh`: Script that installs and starts nginx; writes index page
- `main.tf`: Core resources (VPC, subnet, IGW, route table, SG, key pair, EC2)
- `outputs.tf`: Useful values post-deploy

### Usage

1) Clone the repo.

2) Set your admin IP and any overrides using a `terraform.tfvars` (recommended) or `-var` flags. Example `terraform.tfvars`:

```hcl
admin_cidr   = "203.0.113.5"
aws_region   = "ap-south-1"
project_name = "simple-ec2"
environment  = "dev"
allowed_ports = [80, 443]
```

3) Initialize

```bash
terraform init
```

4) Review the plan

```bash
terraform plan
```

5) Apply

```bash
terraform apply -auto-approve
```

When complete, Terraform prints outputs including `public_ip`, `ssh_private_key_file`, and `web_url`.

### Accessing the instance

- SSH (Amazon Linux 2 default user is `ec2-user`):

```bash
chmod 600 $(terraform output -raw ssh_private_key_file)
ssh -i $(terraform output -raw ssh_private_key_file) ec2-user@$(terraform output -raw public_ip)
```

- Web (nginx):

Open the printed `web_url` in your browser, or:

```bash
curl -I $(terraform output -raw web_url)
```

The user data enables and starts nginx and writes a simple index page. The instance is recreated automatically if user data changes (`user_data_replace_on_change = true`).

### Security considerations
- SSH is restricted to your public IP only. If your IP changes, update `admin_cidr` and run `terraform apply` again.
- A private key file (`<name_prefix>-private-key.pem`) is written to the working directory with `0600` permissions. Store and handle it securely. Do not commit it to source control.
- Inbound HTTP/HTTPS is open to the world by default. Adjust `allowed_ports` or add additional SG rules as needed.

### Clean up

```bash
terraform destroy -auto-approve
```

This will remove the instance, networking, and the AWS key pair.

### Troubleshooting
- Cannot SSH: confirm `admin_cidr` matches your current public IP and that your local network/firewall allows outbound SSH. Re-run `terraform apply` after updating `admin_cidr`.
- Nginx not reachable: ensure security group allows port 80, instance has a public IP, route table has `0.0.0.0/0` via the IGW, and nginx service is running.
- AMI/Region issues: verify `aws_region` and that the Amazon Linux 2 AMI data source matches your architecture (this config uses `x86_64` and `gp2` pattern).

