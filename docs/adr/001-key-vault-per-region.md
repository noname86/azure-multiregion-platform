# 001. One Key Vault per region, written by Terraform

- Status: Accepted
- Date: 2026-12-19

## Context
The application runs in two Azure regions, UK South and Sweden Central,
and pods in both regions need to read secrets from Azure Key Vault.

The two regions are not an Azure region pair, so Key Vault's built-in
replication (which only targets the paired region) does not cover this
setup.

Workloads must reach Key Vault privately, through a private endpoint in
each region's virtual network. Secret values must not be stored in the
repository or in the Terraform state.

## Decision
- We will deploy one Key Vault per region.
- Terraform is the single source of truth for secrets: it writes the same
  value to both vaults, using the write-only argument `value_wo` so that
  values are never stored in the Terraform state.
- Each cluster reads only the vault in its own region, through the private
  endpoint and workload identity.
- Public network access stays enabled with a firewall that denies all
  traffic by default (`default_action = Deny`), and allows only a list of
  management IP addresses, so that Terraform can reach the data plane.

## Consequences
- A regional outage does not affect secret access in the other region.
- Secrets stay consistent because Terraform writes the same value to both
  vaults; there is no automatic replication between them.
- Secret values never appear in the repository or in the Terraform state.
- Write-only arguments require Terraform 1.11 or later. To update a
  secret, `value_wo_version` must be incremented, because Terraform cannot
  detect changes to a value it does not store.
- Terraform must reach both vaults: if one is unavailable, an apply can
  update one vault and not the other until it is re-run.
- The firewall allow list must be maintained, including the IP address of
  the CI runner once the pipeline applies changes.
- Region-specific secrets are written only to the vault of that region.

## Alternatives considered
- **Single global Key Vault**: rejected because pods in both regions would
  depend on one region, so a regional outage would break secret access
  everywhere.
- **Automatic sync with Event Grid and an Azure Function**: rejected
  because it adds components to build and operate, and makes one region
  the source of truth instead of the code.
- **Self-hosted GitHub runner inside the virtual network**: rejected for
  now because self-hosted runners are risky on a public repository and add
  fixed costs (VM and NAT gateway).
- **Key Vault built-in replication**: not applicable, because it only
  replicates to the paired region (UK South to UK West).