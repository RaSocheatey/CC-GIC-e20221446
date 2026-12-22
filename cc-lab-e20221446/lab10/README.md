# Cloud Lab 10 Submission — Infrastructure as Code

- **Student name:** Ra Socheatey
- **Student ID:** e20221446
- **Learner Lab user name:** user5717372=RA_SOCHEATEY_2
- **Where I ran Terraform** (Windows/WSL/macOS/Linux, Terraform version): Windows 11 with Git Bash, Terraform v1.17.3
- **Date completed:** 22 December 2026

---

## Part 10.1 — AWS CloudFormation

### Stack created

![Stack resources](images/01-cf-resources.png)

![Stack outputs](images/02-cf-outputs.png)

![First instance in the browser](images/03-cf-browser.png)

### Stack updated

![Resources after the update](images/04-cf-updated-resources.png)

![Outputs after the update](images/05-cf-updated-outputs.png)

![Second instance in the browser](images/06-cf-second-browser.png)

Templates: [original](cloudformation/CloudFormation_Lab_Template.yaml) · [updated](cloudformation/CloudFormation_Lab_Updated_Template.yaml)

---

## Part 10.2 — Terraform

### S3 bucket, object and policy

![terraform apply: bucket](images/07-tf-s3-apply.png)

![terraform apply: index.html](images/08-tf-object-apply.png)

![index.html in the bucket](images/09-tf-s3-ls.png)

![Bucket policy](images/10-tf-bucket-policy.png)

### Lambda function and function URL

![terraform apply: Lambda](images/11-tf-lambda-apply.png)

![function_url output](images/12-tf-function-url.png)

![Function URL in the browser](images/13-tf-function-url-browser.png)

### EC2 instance

![Security group port 3000](images/14-tf-security-group.png)

![public_ip output](images/15-tf-public-ip.png)

![React app](images/16-tf-react-app.png)

My Terraform code: [main.tf](terraform/main.tf) · [lambda.py](terraform/lambda.py) · [index.html](terraform/index.html)

---

## Questions

1. In the CloudFormation **Changeset preview** of the update, which resources were added, and was the first instance changed or replaced? How can you tell?

   `SecondSecurityGroup` and `SecondInstance` were added. The first instance was changed, not replaced: after the update its status was `UPDATE_COMPLETE` and its ID was still `i-081d07fba3662b0d3`. Its public address did change, from `ec2-3-92-175-247` to `ec2-54-89-215-53`, which fits a stop and start of the same instance.

2. To remove everything in Part 10.1 you deleted one stack. What is the advantage compared with deleting each resource in the console?

   One action deleted both instances and both security groups. CloudFormation knows what belongs to the stack and deletes it in the right order, so I cannot forget a resource that keeps costing money.

3. Why did you run `terraform init` again before creating the Lambda function?

   The Lambda code uses `archive_file`, which comes from the `hashicorp/archive` provider. That provider was not installed yet, and `terraform init` downloads it.

4. What is stored in `terraform.tfstate`, and why must it **not** be committed to Git?

   It records the resources Terraform manages, with their IDs and settings, so Terraform can compare them with my code. It can contain sensitive values in plain text, and an old copy in Git could make Terraform work from wrong information.

5. The `aws_s3_bucket_acl` block has a `depends_on`. What would go wrong without it?

   Terraform could try to set the `public-read` ACL before the other two blocks are ready. New buckets have ACLs disabled and public access blocked by default, so AWS would refuse the ACL and the apply would fail.

6. Compare CloudFormation and Terraform: name one thing they have in common and one difference you noticed in this lab.

   In common: both describe the infrastructure in text files and work out what to create, change or delete. Difference: CloudFormation runs inside AWS and AWS keeps track of the stack, while Terraform ran on my computer, kept its state in a local file, and also works with other cloud providers.


## Problems and how I solved them (optional)

`terraform apply` created the S3 bucket but then failed with `AccessDenied` on `s3:GetBucketObjectLockConfiguration`. A Learner Lab service control policy blocks this action, and the AWS provider uses it when it reads a bucket. I solved it in three steps:

1. `terraform untaint aws_s3_bucket.my_bucket`, so Terraform kept the bucket instead of recreating it.
2. `lifecycle { ignore_changes = all }` in the bucket block, so Terraform did not try to update it.
3. `-refresh=false` with `plan`, `apply` and `destroy`, to skip the blocked read.

Because of this, screenshot 07 shows 3 resources added: the bucket itself was created in the earlier run.


## Clean up

- [ ] Stack `cf-lab-stack` deleted.
- [x] `terraform destroy` finished with *Destroy complete*.