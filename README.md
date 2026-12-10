# IAM Cloud Security Project for ABOS Inc

Terraform code that replaces a shared root login with individual IAM users, department groups and least-privilege permissions.

Companion to my Medium post: https://medium.com/@horlanrewaju06/when-security-is-an-afterthought-securing-a-startups-aws-account-with-iam-a1ef674916dc

## The scenario

Abos Inc is a startup whose whole team shared the AWS root login, with no MFA and no separation between teams. This project locks that down: each team gets its own group, each person gets their own user, and every group gets only the permissions it needs.

## What this code creates

| Resource | Details |
|---|---|
| Password policy | 14+ characters, upper/lower/number/symbol, no expiry (per NIST SP 800-63B-4), last 24 passwords blocked, users can change their own |
| Groups | `developers`, `operations`, `finance`, `data-analysts` |
| Users | One sample user per group: `dev-jon`, `ops-rob`, `fin-nic`, `analyst-sam` |
| Memberships | Each user added to their department's group |
| Permissions | AWS managed and custom policies attached to each group (below) |

### Permissions by group

| Group | Policies |
|---|---|
| Developers | AmazonEC2FullAccess, CloudWatchLogsReadOnlyAccess, custom S3 policy scoped to `abos-app-assets` |
| Operations | AmazonEC2FullAccess, CloudWatchFullAccessV2, AmazonSSMFullAccess, AmazonRDSFullAccess |
| Finance | AWSBillingReadOnlyAccess, ViewOnlyAccess |
| Data analysts | Custom S3 read-only policy scoped to `user-data-assets` |

## Design decisions

- **Groups, not per-user permissions.** Users inherit permissions from their group, so onboarding means adding someone to the right group.
- **Custom S3 policies.** AWS managed S3 policies cover every bucket in the account. The custom policies limit each team to the bucket it needs.
- **ViewOnlyAccess for Finance**, not ReadOnlyAccess, which can read the contents of S3 objects, including user data.
- **No Deny statements for analysts.** IAM denies anything not explicitly allowed, so leaving out write actions is enough.
- **`aws_iam_user_group_membership` and `aws_iam_group_policy_attachment`** rather than their exclusive versions (`aws_iam_group_membership`, `aws_iam_policy_attachment`), which can silently remove access managed elsewhere.

## Prerequisites

- Terraform installed
- AWS CLI configured as an **admin IAM user, not the root user**. Check with `aws sts get-caller-identity`.
- Root user has already turned on **IAM user and role access to Billing information** (Account settings). Without it, Finance can't open the billing pages.

## Usage

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```
