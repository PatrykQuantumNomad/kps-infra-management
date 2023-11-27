# Infrastructure / Cloud Management

## Pre-task

Before you start creating the Terraform resources, you need to set up some prerequisites:

1. **Service Account**: Atlantis needs a service account to perform actions on your behalf. This service account should have the necessary permissions to create, modify, and delete resources.

2. **Google Cloud Storage (GCS) Bucket**: Terraform needs a place to store its state files, and a GCS bucket is a great option for this. The state files keep track of the resources Terraform has created, so it's important to keep them safe and up-to-date.

3. **Creating and Deleting the Service Account and GCS Bucket**: You can create both resources by running `make create-all` and delete it by running `make delete-all`. Please ensure you have the necessary permissions to create and delete service accounts in your GCP project.

## Deployment Steps

Follow these steps to deploy the :

1. Make sure you have the necessary prerequisites set up, such as a service account and a Google Cloud Storage (GCS) bucket. Refer to the "Pre-task" section in this README for more information.

2. Clone this repository to your local machine.

3. Navigate to the root directory of the cloned repository.

4. Run the following command to deploy the modules in the correct order: `terragrunt run-all apply`

5. Terragrunt will deploy the modules in the following order: VPC, Compute Instance, and Global Load Balancer. This ensures that the dependencies between the modules are properly handled.

6. Monitor the output of the deployment process for any errors or warnings.

7. Once the deployment is complete, you should have all infrastructure required to run Atlantis up and running in Google Cloud Platform (GCP).

## Logging into Google Cloud

Before performing GCP-related operations, you need to authenticate with Google Cloud.
Run the following command to start the authentication process:

```
gcloud auth login --update-adc
```