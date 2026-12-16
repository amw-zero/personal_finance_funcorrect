# Deploy on AWS

This creates a VPC and one EC2 instance. Docker on the instance runs PostgreSQL and a Rails container that serves the compiled React frontend. The instance builds the application from a public Git repository. AWS charges apply for the instance, disk, and public IPv4 address.

The application has **no login** and uses **unencrypted HTTP**. Only the specified IPv4 network can connect, but anyone on that network can read or change its data, and traffic can be observed in transit. Use a trusted network and do not enter sensitive financial information. The database is not exposed to the internet.

## Prerequisites

- Terraform 1.3 or later, AWS credentials with permission to create EC2, VPC and IAM resources, and the AWS CLI with Session Manager access.
- Commit and push the Dockerfile, application changes, and Terraform files to a public Git repository. The instance can only build code that has been pushed.
- Find your current public IPv4 address; use it as a `/32` CIDR below. If your address changes, update the CIDR and apply again.

## Create the instance

From this directory:

```sh
terraform init
terraform apply -var='allowed_cidr=203.0.113.10/32'
terraform output
```

Replace the example CIDR with your address. The default repository is `https://github.com/amw-zero/personal_finance_funcorrect.git` and the default branch is `main`. To use another public repository or branch, add `-var='repository_url=https://github.com/OWNER/REPO.git'` and `-var='repository_ref=BRANCH'` to the apply command. Set `aws_region` or `instance_type` if needed.

The application URL may take several minutes to work while the instance downloads dependencies and builds the image. To inspect the setup, connect through Systems Manager:

```sh
aws ssm start-session --target "$(terraform output -raw instance_id)" --region us-east-1
```

Use the region you selected. On the instance, inspect `sudo journalctl -u personal-finance -e`, `sudo docker logs personal-finance`, `sudo docker logs postgres`, and `/var/log/cloud-init-output.log`. The startup service retries failed builds. The Rails container runs database migrations on startup and retries while PostgreSQL is starting.

## Update and data

Push changes to the configured branch, connect through Session Manager, and run:

```sh
sudo systemctl restart personal-finance
```

This fetches the configured Git ref, rebuilds the app, and restarts its container. The same fetch and build happens after an instance reboot. To pin a version, set `repository_ref` to a tag or commit when creating the instance. Repository settings are used at first boot; changing these Terraform variables later does not rewrite the deployment script on an existing instance.

PostgreSQL's data and generated credentials are stored on the instance's encrypted root disk and survive container restarts and normal instance reboots. They are **lost if the instance or its root disk is destroyed or replaced**, including by `terraform destroy`. Back up the database separately before destroying or replacing the instance; this configuration does not create backups. The public IP may change when an instance is stopped and started; run `terraform refresh` or `terraform apply` to update the output.
