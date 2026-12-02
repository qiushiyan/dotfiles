# My personal AWS account

The AWS CLI on the laptop has one profile outside planlab: `personal-root`,
the root user of my own AWS account. It is not `planlab-personal`, which is
a planlab account in the company's IAM Identity Center despite its name;
every other profile in `~/.aws/config` is planlab's (`docs/planlab.md`).

## Signing in

```bash
aws login --profile personal-root               # on the laptop
aws sts get-caller-identity --profile personal-root   # Arn ends in :root
```

`aws login` turns the browser's console session into short-lived CLI
credentials and refreshes them until that sign-in expires; then run it again.
The account has no access keys, and none are made for root, because they
never expire. `aws-login` (`~/dev/aws-login`) signs in only to planlab's
Identity Center and cannot sign in to this profile.

## Where it lives

- **Signed in on the laptop only.** The office minis are company machines,
  so the profile is not used there. The credentials stay in
  `~/.aws/login/cache/`, which nothing carries between machines.
- **The profile's lines reach the minis anyway.** `twin` carries
  `~/.aws/config` (`docs/twin.md` § Carried files), so its
  `[profile personal-root]` block, the account id and root ARN, sits in the
  minis' copies too. It is left there for now: the block holds no
  credentials, and using it on a mini would need a root sign-in in a browser
  there.
- **Nothing selects it by default.** No shell sets `AWS_PROFILE` to it, so a
  command reaches this account only with `--profile personal-root`.

## What the account holds

Nothing that bills. Its old project buckets, CDK bootstrap stack and ECR
repositories were deleted after a backup to `~/aws-personal-backup-2026-12-02`
on the laptop: one folder per bucket, old object versions under
`_old-versions/`, and the one container image's manifest and layers under
`_ecr/`. The account-wide S3 Block Public Access is on and overrides every
bucket's own settings, so nothing added later becomes public by a bucket
policy or ACL until that account setting is turned off.
