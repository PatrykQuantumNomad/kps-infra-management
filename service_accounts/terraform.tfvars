/**
 * tfvars file for Terraform with default variables.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Google cloud project that will be updated
project_id = "tcinc-dev"

atlantis_service_account = "tc-tekstack-kps-prod-sa@tcinc-dev.iam.gserviceaccount.com"

# Google Cloud group
group_key = "devops-crew@translucentcomputing.com"

# Group memebers, not managers
group_members_roles = [
    {
        "member": "asantos@translucentcomputing.com",
        "roles": ["roles/iam.serviceAccountUser","roles/cloudaicompanion.user", "roles/serviceusage.serviceUsageViewer"]
    },
    {
        "member": "matthew@translucentcomputing.com",
        "roles": ["roles/iam.serviceAccountUser","roles/cloudaicompanion.user", "roles/serviceusage.serviceUsageViewer"]
    },
    {
        "member": "rpacheco@translucentcomputing.com",
        "roles": ["roles/iam.serviceAccountUser","roles/cloudaicompanion.user", "roles/serviceusage.serviceUsageViewer"]
    },
    {
        "member": "dmoreira@translucentcomputing.com"
        "roles": ["roles/iam.serviceAccountUser","roles/cloudaicompanion.user", "roles/serviceusage.serviceUsageViewer"]
    }
]

# Group managers
group_managers = []
