# Atlantis Compute VM Management

This Terraform/Terragrunt configuration is designed for deploying a managed instance group (MIG) of Atlantis Terraform CI/CD VMs in Google Cloud Platform (GCP). It integrates various GCP services to create a robust and scalable infrastructure setup.

- Retrieves VPC configuration from Terraform remote state.
- Dynamically creates and manages a service account for the compute instance.
- Sets up an instance template with custom machine type, network configurations, and firewall rules.
- Provisions a managed instance group (MIG) for high availability and scalability.
- Configures an external load balancer with health checks and SSL certificates.
- Implements time-based scaling and security features like Shielded VMs.

## Security Policy

The project includes a specific security policy for the Atlantis Compute VM, defined in `security_policy.tf`. This policy is crucial for protecting the infrastructure against unauthorized access and potential attacks.

- **Cloud Armor Security Policy**: The security policy is managed using Google Cloud Armor.
- **DDoS Protection**: Includes an adaptive protection configuration to defend against Layer 7 DDoS attacks.
- **Rate Limiting**: Implements rate-based banning to protect against excessive requests. The policy allows up to 600 requests in 5 minutes before triggering a ban.
- **Default Allow Rule**: A default allow rule is set with the lowest priority to ensure legitimate traffic is not blocked.

## Outputs

The `atlantis_vm_details` output is structured as a JSON object with the following keys (when available):

- `name`: The name of the running instance.
- `ip_address`: The IP address of the running instance.

## Terragrunt Configuration

The main Terragrunt configuration file is designed to provide a global setup for all environments in the project. It manages state storage, provider configuration, and versioning, ensuring a consistent and standardized approach across different deployment stages.

### Version Requirement

This project requires Terragrunt version `0.53.4` or later. The configuration utilizes the `get_working_dir()` function, which was introduced in Terragrunt version `0.53.4`. This function is used to determine the working directory of the Terragrunt configuration file, which is essential for various path-related operations in the project.

Install new version with:

```bash
cd scripts
./install_terragrunt.sh 0.53.4 [ARCH]
```

### Local Values

- **Environment Variables**: Loads environment-specific settings from `env.hcl` located in parent folders. This design allows for a hierarchical configuration structure where environment-level settings can be centrally managed.
- **Project and Region Configuration**: Defines critical variables like `project_id`, `region`, `zone1`, and service account details.

### Remote State Configuration

- **GCS Backend**: Configures Terragrunt to store Terraform state files in a Google Cloud Storage (GCS) bucket.
- **Remote State Settings**: Includes project, location, bucket name, and path prefix. It also configures service account impersonation for state access.

### Provider Versions

- **Version Management**: Generates `versions.tf` to pin specific versions of Terraform and providers (`google`, `google-beta`, `external`, `time`, `random`), ensuring consistent behavior across different Terraform runs.

### Provider Configuration

- **Google Providers**: Sets up both `google` and `google-beta` providers with project, region, and zone information. Also, it configures service account impersonation for provider operations.

## Prod / Stage Environment Configuration

The `prod|stage` environment Terragrunt configuration, located under `environments/[prod|stage]`, This configuration extends the global settings and applies environment-specific customizations.

### Environment Setup

- **Inheritance**: Inherits common configurations from the root directory using the `include` block, ensuring consistency across environments.
- **Source Path**: Points to the Terraform source code located in the `infra` directory.
- **Environment Variables**: Loads and unpacks variables specific to the `prod|stage` environment from `env.hcl`.

### Local Variables

- Defines important local variables such as `project_id`, `region`, `zone1`, and `service_account`.
- Specifies paths for startup and instance detail scripts.

### Inputs for Modules

- Project and networking settings.
- Compute instance specifications and service account roles.
- Disk configurations and backup policies.
- Load balancer and health check settings.
- Security policy enforcement.
