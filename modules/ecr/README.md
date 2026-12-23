# ECR module

Private container registries with production defaults: immutable tags,
scan on push, encryption, and a lifecycle policy that keeps storage bounded.

```hcl
module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = "zn-dev"
  repositories = ["ticketing-server", "ticketing-client"]
}

# module.ecr.repository_urls["ticketing-server"]
# => 123456789012.dkr.ecr.ap-south-1.amazonaws.com/zn-dev/ticketing-server
```

| Input | Default | Notes |
| --- | --- | --- |
| `repositories` | – | Set of short names |
| `name_prefix` | `""` | Namespace, e.g. `zn-dev/ticketing-server` |
| `image_tag_mutability` | `IMMUTABLE` | A pushed tag can never point to different content |
| `keep_tagged_images` | `20` | Recent releases kept for rollback |
| `untagged_expiry_days` | `7` | Cleans up dangling layers |
| `kms_key_arn` | `null` | `null` = AES256. Set it to use a customer-managed key |
| `force_delete` | `false` | Block destroying repos that still hold images |
| `tags` | `{}` | Merged into every repository |

Outputs: `repository_urls`, `repository_arns` (maps keyed by short name).

## Why these defaults

- **Immutable tags.** Without them, `v1.4.0` could be overwritten, and two
  servers running "the same version" could run different code. Deploy by an
  immutable tag (a release or git SHA), not `latest`.
- **Scan on push.** Every image is checked for known CVEs as soon as it
  lands. Together with the Trivy scan in
  [cicd-pipelines](https://github.com/zaidnilawfer/cicd-pipelines), that's
  defence in depth: scan before push and again in the registry.
- **Lifecycle policy.** Rule 1 expires untagged images after 7 days. Rule 2
  keeps only the newest 20 tagged images. ECR charges for storage, and
  without a policy it grows forever.
