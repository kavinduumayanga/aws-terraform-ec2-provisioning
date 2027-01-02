# TerraOps · AWS EC2 provisioning with Terraform

TerraOps deploys an Apache website on Amazon Linux 2023. Terraform discovers the AMI and default network, provisions the EC2 instance and its access rules, and passes a Bash script to the instance at launch. The server installs Apache and publishes the page on first boot.

![TerraOps architecture showing the EC2 deployment and S3 state backend](docs/architecture/TerraOps-Architecture.png)

## Deployment result

The demo served the page over HTTP. I verified the response with `curl`, connected over SSH and checked that Apache was running. I then migrated Terraform state to S3 and destroyed all seven Terraform-managed resources. The screenshot records the demo while it was live.

![The deployed TerraOps website in a browser](docs/screenshots/07-terraops-website.png)

## What Terraform manages

| Component | Configuration |
| --- | --- |
| Compute | One `t3.micro` instance using the latest matching Amazon Linux 2023 x86_64 AMI |
| Network | An existing default VPC and default subnet in `us-east-1a` |
| Access | One EC2 key pair, one security group, two inbound rules and two outbound rules |
| Web server | [scripts/web.sh](scripts/web.sh) installs Apache, writes the page and enables the service on boot |
| State | An existing S3 bucket with encryption and native S3 locking configured in [backend.tf](backend.tf) |

The security group allows public HTTP on port 80 and restricts SSH on port 22 to one IPv4 address. It allows outbound IPv4 and IPv6 traffic. The IAM user and S3 bucket were created manually.

## Troubleshooting the first deployment

The first plan listed seven resources. Terraform created the key pair, security group and four rules, but AWS rejected the EC2 launch. The selected subnet was in `us-east-1e`, where `t3.micro` was unavailable for this deployment.

I added an Availability Zone filter to the default subnet lookup in [data.tf](data.tf). The new query selected a subnet in `us-east-1a`. Terraform already tracked the six successful resources, so the next apply created only the missing instance.

[Launch error](docs/screenshots/03-availability-zone-error.png) · [Subnet filter](docs/screenshots/04-subnet-filter-fix.png) · [Successful retry](docs/screenshots/05-apply-complete.png)

## Run the demo

### 1. Prepare your account

Use Terraform 1.10 or later in the 1.x series, the AWS CLI, and an AWS profile named `terraops`. The configuration uses AWS provider 6.x. Choose an account with a default VPC and a public default subnet that supports the instance type.

```bash
git clone https://github.com/kavinduumayanga/aws-terraform-ec2-provisioning.git
cd aws-terraform-ec2-provisioning
cp terraform.tfvars.example terraform.tfvars
aws sts get-caller-identity --profile terraops
```

Before initializing Terraform, make these settings your own.

| File | What to check |
| --- | --- |
| [backend.tf](backend.tf) | Create a private, versioned S3 bucket. Set your bucket name, region, profile and a dedicated state key. |
| [terraform.tfvars.example](terraform.tfvars.example) | In your local `terraform.tfvars`, set the AWS region and profile. Replace the example `ssh_cidr` with your public IPv4 address followed by `/32`. Git ignores this file. |
| [data.tf](data.tf) | Check the Availability Zone against your account's default subnets and instance type. |
| [security-group.tf](security-group.tf) | The SSH rule reads `var.ssh_cidr` from your local configuration. Leave the rule unchanged. |
| [key-pair.tf](key-pair.tf) | Provide your SSH public key at `~/.ssh/terraops.pub`. Keep the private key on your machine. |

If you need a new key pair and neither key file exists, run `ssh-keygen -t ed25519 -f ~/.ssh/terraops`.

### 2. Review and deploy

```bash
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

Review the proposed resources before approving the apply. This demo uses a public IPv4 address and AWS resources that may incur charges.

[Validation](docs/screenshots/01-terraform-validation.png) · [Initial plan](docs/screenshots/02-plan-summary.png) · [Running EC2 instance](docs/screenshots/06-ec2-running.png)

### 3. Verify the website

Allow the first-boot script to finish. Check for an HTTP 200 response, then print the SSH command for the instance.

```bash
curl -I "$(terraform output -raw website_url)"
terraform output -raw ssh_command
```

Run the printed SSH command. On the instance, check first-boot completion and Apache status.

```bash
sudo cloud-init status
systemctl is-active httpd
```

[Apache service and deployed HTML](docs/screenshots/08-apache-status.png)

### 4. Check state and clean up

The original deployment started with local state. After creating the bucket and configuring the backend, I ran `terraform init -migrate-state` and verified [the state object in S3](docs/screenshots/09-s3-remote-state.png). A fresh clone uses the configured S3 backend from the first `terraform init`.

Back in the project directory on your own computer, review the resources before approving destruction.

```bash
terraform state list
terraform plan -destroy
terraform destroy
```

[Cleanup result](docs/screenshots/10-destroy-complete.png) · The manually created S3 bucket and IAM user remain outside this Terraform configuration.

## License

[MIT](LICENSE) · Kavindu Umayanga
