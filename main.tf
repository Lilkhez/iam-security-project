provider "aws" {
  region = "ap-southeast-2"
}


# Password Policy
resource "aws_iam_account_password_policy" "org_wide_policy" {
  minimum_password_length        = 12
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  password_reuse_prevention      = 20
}

# Groups / Departments
resource "aws_iam_group" "developers" {
  name = "developers"
}

resource "aws_iam_group" "operations" {
  name = "operations"
}

resource "aws_iam_group" "finance" {
  name = "finance"
}

resource "aws_iam_group" "data_analysts" {
  name = "data-analysts"
}

# Add users
resource "aws_iam_user" "dev_jon" {
  name          = "dev-jon"
  force_destroy = true

  tags = {
    Department = "Developers"
  }
}

resource "aws_iam_user" "ops_rob" {
  name          = "ops-rob"
  force_destroy = true

  tags = {
    Department = "Operations"
  }
}

resource "aws_iam_user" "fin_nic" {
  name          = "fin-nic"
  force_destroy = true

  tags = {
    Department = "Finance"
  }
}

resource "aws_iam_user" "analyst_sam" {
  name          = "analyst-sam"
  force_destroy = true

  tags = {
    Department = "Data"
  }
}


# Put each user in their groups
resource "aws_iam_user_group_membership" "dev_jon" {
  user = aws_iam_user.dev_jon.name

  groups = [aws_iam_group.developers.name]
}

resource "aws_iam_user_group_membership" "ops_rob" {
  user = aws_iam_user.ops_rob.name

  groups = [aws_iam_group.operations.name]
}

resource "aws_iam_user_group_membership" "fin_nic" {
  user = aws_iam_user.fin_nic.name

  groups = [aws_iam_group.finance.name]
}

resource "aws_iam_user_group_membership" "analyst_sam" {
  user = aws_iam_user.analyst_sam.name

  groups = [aws_iam_group.data_analysts.name]
}

# Attach the AWS Managed policy to the groups
resource "aws_iam_group_policy_attachment" "developers_ec2_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

resource "aws_iam_group_policy_attachment" "developers_cloudwatch_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "operations_ec2_policy" {
  group      = aws_iam_group.operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

resource "aws_iam_group_policy_attachment" "operations_cloudwatch_policy" {
  group      = aws_iam_group.operations.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchFullAccessV2"
}

resource "aws_iam_group_policy_attachment" "operations_ssm_policy" {
  group      = aws_iam_group.operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMFullAccess"
}

resource "aws_iam_group_policy_attachment" "operations_rds_policy" {
  group      = aws_iam_group.operations.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}

resource "aws_iam_group_policy_attachment" "finance_billing_policy" {
  group      = aws_iam_group.finance.name
  policy_arn = "arn:aws:iam::aws:policy/AWSBillingReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "finance_all_resource_policy" {
  group      = aws_iam_group.finance.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

# Custom policy for developers and data analysts
resource "aws_iam_policy" "developers_s3_policy" {
  name        = "DeveloperS3AppBucketPolicy"
  description = "S3 policy scoped to the app asset bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListAllMyBuckets"
        Resource = "*"
      },

      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::abos-app-assets"
      },

      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::abos-app-assets/*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "developers_s3_policy" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.developers_s3_policy.arn
}

resource "aws_iam_policy" "analysts_s3_policy" {
  name        = "AnalystsS3UserDataReadOnly"
  description = "S3 policy scoped to the user data asset bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListAllMyBuckets"
        Resource = "*"
      },

      {
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::user-data-assets"
      },

      {
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::user-data-assets/*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "analysts_s3_policy" {
  group      = aws_iam_group.data_analysts.name
  policy_arn = aws_iam_policy.analysts_s3_policy.arn
}

