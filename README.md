# Project-03: AWS Infrastructure with Terraform and GitHub Actions

## What it builds
VPC, 2 public subnets, internet gateway, route table, security group (HTTP only),
EC2 (Nginx installed by User Data), Elastic IP, encrypted and versioned private
S3 bucket, IAM role and instance profile.

## Flow
push to main → fmt → init → validate → plan → plan artifact → manual approval →
apply → outputs → validation

## Structure
    backend.tf, providers.tf, main.tf, variables.tf, outputs.tf
    modules/networking   VPC, subnets, gateway, routes
    modules/compute      security group, IAM, EC2, Elastic IP
    .github/workflows    terraform.yml, destroy.yml
    docs/                IAM policy for the pipeline user

## Setup (all in region ap-south-1, Mumbai)

### 1. Create the state bucket (AWS CloudShell)
    BUCKET=tfstate-project03-$(aws sts get-caller-identity --query Account --output text)
    aws s3api create-bucket --bucket $BUCKET --region ap-south-1 --create-bucket-configuration LocationConstraint=ap-south-1
    aws s3api put-bucket-versioning --bucket $BUCKET --versioning-configuration Status=Enabled
    echo $BUCKET

New buckets are encrypted and block public access by default.

### 2. Create the pipeline user (IAM console)
1. Policies → Create policy → JSON → paste docs/deployer-policy.json → name it project03-deployer.
2. Users → Create user `github-terraform` → Attach policies directly → project03-deployer.
3. Open the user → Security credentials → Create access key (CLI). Copy both values.

Never put these keys in a file or a chat.

### 3. GitHub
1. Create a PUBLIC repository (required reviewers need this on the free plan).
2. Settings → Secrets and variables → Actions
   - Secrets: AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY
   - Variables: TF_STATE_BUCKET (the name printed in step 1)
3. Settings → Environments → New environment `production` → tick Required reviewers →
   add yourself → Save. Leave "Prevent self-review" unticked.

### 4. Push the code
Use GitHub Desktop so the hidden .github folder and .gitignore are included.
Clone the empty repo, copy all project files into it, Commit to main, Push.

### 5. Approve
Actions tab → open the run → wait for Plan → Review deployments → production → Approve.

## Screenshot checklist
- [ ] Actions run showing Plan and Apply green, triggered by your commit
- [ ] "Waiting for review" screen and the production environment settings
- [ ] Logs: format, init, validate, plan, apply, outputs, validation
- [ ] tfplan artifact on the run summary page
- [ ] AWS: VPC, subnets, internet gateway, route table, security group rules
- [ ] AWS: EC2 instance, Elastic IP, IAM role with its policy
- [ ] S3 app bucket: versioning, encryption, block public access
- [ ] S3 state bucket: project03/terraform.tfstate
- [ ] State lock: state bucket → Show versions → terraform.tfstate.tflock
- [ ] Browser showing the landing page at http://ELASTIC_IP (use http, not https)

## Clean up (avoids charges)
1. Actions → Terraform Destroy → Run workflow → approve.
2. Delete the access key and the user, then empty and delete the state bucket.

## Viva notes
- **Terraform**: you describe infrastructure in code and it creates it.
- **State**: Terraform's record of what it created. Stored in S3, not in Git.
- **State locking**: a .tflock file stops two runs changing things at once.
- **Module**: a reusable folder of Terraform code.
- **Plan / Apply**: preview the changes / make them.
- **User Data**: a script EC2 runs on first boot.
- **Least privilege**: the EC2 role can only access one bucket.
