# aws-stack-tf-karpenter-demo

EKS + Karpenter demo stack, scaffolded from [`aws-stack-tf-default-template`](https://github.com/espresso20/aws-stack-tf-default-template).

`terraform/main.tf` is still empty — the VPC / EKS / Karpenter wiring goes here. The provider lock (`helm`, `kubernetes`, `kubectl`) and the Makefile examples already assume a `module.karpenter`.

## Structure

```
.
├── Makefile                          # init / plan / apply / destroy / validate / fmt
└── terraform/
    ├── main.tf                       # empty — add your resources here
    └── env/
        └── dev/
            ├── dev.backend.tfvars    # tf backend state variables
            └── dev.terraform.tfvars  # tf stack variables
        └── stage/
            ├── stage.backend.tfvars
            ├── stage.terraform.tfvars
```

## Quick start

```bash
aws sso login --profile <your-profile>
make init dev
```

## Makefile reference

```
make init     dev
make plan     dev
make plan     dev  target='module.foo'
make apply    dev
make apply    dev  auto=true
make destroy  dev  target='module.foo'  auto=true
make fmt
```

Environments: `dev` | `staging` | `prod`
Add an env by creating `terraform/env/<env>/<env>.backend.tfvars` and `terraform/env/<env>/<env>.terraform.tfvars`.
