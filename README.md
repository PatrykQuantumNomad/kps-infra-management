# Infrastructure / Cloud Management

Each folder in this repo represents a TerraGrunt/Terraform project.

## Developer Tools

Use developer tools, start the container with:

```zsh
make docker_run
```

With in the container log into GCP.

```zsh
gcloud auth application-default login --no-launch-browser --project tcinc-dev
```

Execute TerraGrunt plan and apply.
