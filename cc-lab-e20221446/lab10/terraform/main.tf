provider "aws" {
  region = "us-east-1"
}

# Create the bucket
resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-bucket-e20221446"

  lifecycle {
    ignore_changes = all
  }
}

# The bucket owner owns uploaded objects
resource "aws_s3_bucket_ownership_controls" "my_bucket" {
  bucket = aws_s3_bucket.my_bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Turn off Block Public Access
resource "aws_s3_bucket_public_access_block" "my_bucket" {
  bucket = aws_s3_bucket.my_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Allow public read, after the two blocks above are done
resource "aws_s3_bucket_acl" "my_bucket" {
  depends_on = [
    aws_s3_bucket_ownership_controls.my_bucket,
    aws_s3_bucket_public_access_block.my_bucket,
  ]

  bucket = aws_s3_bucket.my_bucket.id
  acl    = "public-read"
}

# Upload index.html
resource "aws_s3_object" "my_object" {
  bucket       = aws_s3_bucket.my_bucket.bucket
  key          = "index.html"
  source       = "index.html"
  content_type = "text/html"
}

# Build a policy: everyone may read objects
data "aws_iam_policy_document" "allow_access" {
  statement {
    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:GetObject"]

    resources = [
      aws_s3_bucket.my_bucket.arn,
      "${aws_s3_bucket.my_bucket.arn}/*",
    ]
  }
}

# Attach the policy to the bucket
resource "aws_s3_bucket_policy" "allow_access" {
  bucket = aws_s3_bucket.my_bucket.id
  policy = data.aws_iam_policy_document.allow_access.json
}

# Use the existing LabRole
data "aws_iam_role" "LambdaRole" {
  name = "LabRole"
}

# Zip lambda.py
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "lambda.py"
  output_path = "lambda_function_payload.zip"
}

# Create the function
resource "aws_lambda_function" "LambdaFunction" {
  filename         = "lambda_function_payload.zip"
  function_name    = "LambdaFunction"
  role             = data.aws_iam_role.LambdaRole.arn
  handler          = "lambda.lambda_handler"
  source_code_hash = data.archive_file.lambda.output_base64sha256
  runtime          = "python3.11"
}

# Create a public URL for the function
resource "aws_lambda_function_url" "LambdaFunction" {
  function_name      = aws_lambda_function.LambdaFunction.function_name
  authorization_type = "NONE"
}

# Allow anyone to call the function URL
resource "aws_lambda_permission" "allow_function_url" {
  statement_id           = "AllowPublicFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.LambdaFunction.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# Second permission, needed to avoid 403 Forbidden
resource "aws_lambda_permission" "allow_public_invoke" {
  statement_id  = "AllowPublicInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.LambdaFunction.function_name
  principal     = "*"
}

# Print the URL
output "function_url" {
  value = aws_lambda_function_url.LambdaFunction.function_url
}

# Firewall: allow only port 3000 in
resource "aws_security_group" "instance_sg" {
  name        = "allow-port-3000"
  description = "Allow incoming traffic on port 3000"

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Latest Amazon Linux 2023 image
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Server that installs and starts the React app
resource "aws_instance" "my_app" {
  ami             = data.aws_ssm_parameter.al2023.value
  instance_type   = "t2.micro"
  key_name        = null
  security_groups = [aws_security_group.instance_sg.name]
  user_data       = <<-EOF
    #!/bin/bash
    sudo yum -y update &&\
    sudo yum -y install git &&\
    sudo yum install https://rpm.nodesource.com/pub_16.x/nodistro/repo/nodesource-release-nodistro-1.noarch.rpm -y &&\
    sudo yum install nodejs -y --setopt=nodesource-nodejs.module_hotfixes=1 &&\
    git clone https://github.com/Educative-Content/my-reactapp.git &&\
    cd my-reactapp &&\
    npm install &&\
    npm start
  EOF

  tags = {
    Name = "clab-app"
  }
}

output "public_ip" {
  value = aws_instance.my_app.public_ip
}
