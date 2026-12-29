# example-tfvars-azure

[shipmate](https://github.com/ship-iac/shipmate) on Azure with the tfvars layout: each component is written once and runs once per environment. [OpenTofu](https://opentofu.org/) builds it, [Terramate](https://terramate.io/) orders it, and shipmate plans and applies it from pull requests.

| Component | Applies after | Creates in `dev` and in `prod` |
| --- | --- | --- |
| [`network`](network) | | one blob that stands for a network |
| [`app`](app) | `network` | one blob that stands for an application |

```
.github/shipmate-config.yml   environments, applications, order
.github/workflows/first-state.yml   creates a new component's empty state
root.tm.hcl                   generates backend.tf and provider.tf in each component
network/  app/                main.tf, variables.tf, outputs.tf and names.tftest.hcl, written by hand
policy/                       the file-name rule that lint checks
```

## One configuration, separate state

[`.github/shipmate-config.yml`](.github/shipmate-config.yml) sets `TF_VAR_env` for each environment. Everything else follows from it:

| | `dev` | `prod` |
| --- | --- | --- |
| State container | `dev-state` | `prod-state` |
| Resource container | `dev` | `prod` |
| Application that plans | `shipmate-example-dev-plan` | `shipmate-example-prod-plan` |
| Application that applies | `shipmate-example-dev-apply` | `shipmate-example-prod-apply` |

- `backend.tf` names the container as `${var.env}-state`. OpenTofu reads the variable before it opens the backend, so one file serves both environments.
- Each application has a role on the two containers of its own environment and on no other. The container name alone separates nothing.
- An application that plans only reads: it changes no state, no lock and no resource. It does read every state of its environment, secrets in it included.
- Values that differ per environment, such as `cidr`, are in `main.tf`. A pull request that changes one shows its plan. A value in `shipmate-config.yml` is read from the default branch, so the pull request that changes it plans nothing.

This separates the applications, not people. A component's tags choose its environments, so whoever can push a branch can run code with the plan application of either one.

The setup of the storage account, applications and logins is described in shipmate's [`docs/azure.md`](https://github.com/ship-iac/shipmate/blob/main/docs/azure.md).

## GitHub variables

[`.github/shipmate-config.yml`](.github/shipmate-config.yml) reads every id from a repository variable, and passes the subscription to the components too. When one is missing, every run stops.

| Variable | Value |
| --- | --- |
| `AZ_TENANT_ID` | the id of the Microsoft Entra tenant |
| `AZ_SUBSCRIPTION_ID` | the id of the subscription that holds the storage account |
| `AZ_DEV_PLAN`, `AZ_DEV_APPLY`, `AZ_PROD_PLAN`, `AZ_PROD_APPLY` | the application (client) id of that application |

- A change to a variable takes effect on the next run, without a pull request.
- Set the first two once. The subscription is part of every resource id, so with another one a plan no longer matches what exists.
- The ids are not secret: Actions logs and plan comments can show them.
- shipmate reserves names that start with `AZURE_` or `ARM_`, so these start with `AZ_`.

## Do not copy

- **`@main` in the workflows.** This sample runs shipmate's newest code to test it on Azure. Pin the full commit SHA of a release, as [`docs/getting-started.md`](https://github.com/ship-iac/shipmate/blob/main/docs/getting-started.md) shows, in `first-state.yml` too.
- **No required review.** One person maintains this sample. Require an approval in the branch rules: `shipmate apply` then refuses until the pull request has one.

## Change a component

1. Edit `main.tf`, `variables.tf` or `outputs.tf`. For `backend.tf` and `provider.tf`, edit `root.tm.hcl` and run `terramate generate`.
2. Open a pull request. shipmate comments the plan of each environment.
3. When the plans look right and `lint` is green, comment `shipmate apply`. `dev` finishes before `prod` starts.
4. Merge when `shipmate / gate` is green too.

## Add a component

Its first plan fails with `AuthorizationPermissionMismatch`: `tofu init` writes a state that does not exist yet, and the application that plans may not write. Create the state once per environment, then plan again:

```bash
gh workflow run first-state.yml -f environment=dev -f component=<directory>
gh workflow run first-state.yml -f environment=prod -f component=<directory>
```

When both runs are green, comment `shipmate plan` on the pull request. An existing state is left as it is.

A component declares `env` and `subscription_id`, and needs a `names.tftest.hcl` and a committed `.terraform.lock.hcl`. To write the lock file, run `terramate generate`, then `tofu init -backend=false` and `tofu providers lock -platform=linux_amd64` in its directory. For a new environment:

1. Create its containers, applications and GitHub Environments, and set the variables of its applications.
2. Merge its entries under `identities` and `environments` in `.github/shipmate-config.yml`, and its option in `first-state.yml`, on their own, because both are read from the default branch. Give the environment the same `TF_VAR_subscription_id` as `dev`.
3. In one pull request, add its `env/` tag and values to each component and a `run` block to each `names.tftest.hcl`.
4. Create the first state of each component in it, as above, and comment `shipmate plan`.

## Lint

The `lint` check runs on every pull request and needs no cloud login:

| Tool | Refuses |
| --- | --- |
| `tofu fmt` | unformatted files |
| [tflint](https://github.com/terraform-linters/tflint) | a missing `main.tf`, `variables.tf` or `outputs.tf`, a variable or output declared in another file, and a name that is not snake case |
| [OPA](https://www.openpolicyagent.org/) | a `.tf` or `.tofu` file, or its `.json` form, not named `main.tf`, `variables.tf`, `outputs.tf`, `backend.tf` or `provider.tf` |
| `tofu test` | a blob whose name or container differs from the component's `names.tftest.hcl` in either environment |

`tofu test` plans against a mocked provider, because `azurerm` logs in to Azure before a real plan. It does not notice an extra resource: read the plan comment for that.

[`.github/workflows/lint.yml`](.github/workflows/lint.yml) holds the commands, and [`policy/`](policy) the file-name rule with its tests.

## License

Apache License 2.0. See [LICENSE](LICENSE).
