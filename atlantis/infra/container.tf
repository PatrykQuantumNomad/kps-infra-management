/**
 * Container resources for Atlantis Compute VM deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Create a service to chown the mount path to the Atlantis uid.
data "cloudinit_config" "config" {
  gzip          = false
  base64_encode = false

  part {
    filename     = "atlantis-chown-disk.service"
    content_type = "text/cloud-config"
    content = yamlencode({
      write_files = [
        {
          path        = "/etc/systemd/system/atlantis-chown-disk.service"
          permissions = "0644"
          owner       = "root"
          content     = <<EOF
          [Unit]
          Description=Change ownership of the mount path to the Atlantis uid
          Wants=konlet-startup.service
          After=konlet-startup.service
          [Service]
          ExecStart=/bin/chown ${local.atlantis_uid} /mnt/disks/gce-containers-mounts/gce-persistent-disks/${var.disk_name}
          Restart=on-failure
          RestartSec=30
          StandardOutput=journal+console
          [Install]
          WantedBy=multi-user.target
          EOF
        }
      ]
    })
  }

  part {
    filename     = "runcmda"
    content_type = "text/cloud-config"
    merge_type   = "list(append)+dict(no_replace, recurse_list)+str()"
    content = yamlencode({
      runcmd = [
        "systemctl daemon-reload",
        "systemctl start --no-block atlantis-chown-disk.service"
      ]
    })
  }
}

# Create container for Atlantis server.
module "container" {
  source  = "terraform-google-modules/container-vm/google"
  version = "3.1.0"

  container = {
    image = var.atlantis_image
    securityContext = {
      privileged = false
    }
    tty = true

    env = [for key, value in local.env_vars : {
      name  = key
      value = value
    }]

    # Declare volumes to be mounted.
    volumeMounts = [
      {
        mountPath = var.atlantis_data_dir
        name      = var.disk_name
        readOnly  = false
      },
    ]
  }

  # Declare the Volumes which will be used for mounting.
  volumes = [
    {
      name = var.disk_name

      gcePersistentDisk = {
        pdName = var.disk_name
        fsType = "ext4"
      }
    },
  ]

  restart_policy = "Always"
}
