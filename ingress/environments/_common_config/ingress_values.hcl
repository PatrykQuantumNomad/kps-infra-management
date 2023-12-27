# --------------------------------------------------------------------------------------------------
# Local variables
# --------------------------------------------------------------------------------------------------

locals {
  namespace      = "kube-tools"
  ingress_values = <<EOF
controller:
  maxmindLicenseKey: "8dHhmVcP7kOEzeGF"
  replicaCount: 3
  minAvailable: 2
  # https://github.com/kubernetes/ingress-nginx/issues/5401#issuecomment-617006161
  admissionWebhooks:
    failurePolicy: Ignore
  service:
    # annotations:
    #   external-dns.alpha.kubernetes.io/hostname: tekstack-ingress.tekstackapps.com
    ## Set external traffic policy to: "Local" to preserve source IP on
    ## providers supporting it
    ## Ref: https://kubernetes.io/docs/tutorials/services/source-ip/#source-ip-for-services-with-typeloadbalancer
    externalTrafficPolicy: "Local"
  # stats:
  #   enabled: true
  ## If controller.stats.enabled = true and controller.metrics.enabled = true, Prometheus metrics will be exported
  ##
  # metrics:
  #   enabled: true
  #   serviceMonitor:
  #     enabled: true
  #     additionalLabels:
  #       release: dev-tekstack-monitoring-kube-prom-stack
  config:
    ## Ref: https://kubernetes.github.io/ingress-nginx/user-guide/nginx-configuration/log-format/
    use-geoip2: "true"
    use-geoip: "false"
    log-format-upstream: >-
      { "remote_addr": "$remote_addr", "remote_user": "$remote_user", "time_local": "$time_local", "request": "$request", "status": "$status", "body_bytes_sent": "$body_bytes_sent", "http_referer": "$http_referer", "http_user_agent": "$http_user_agent", "request_length": "$request_length", "request_time": "$request_time", "proxy_upstream_name": "$proxy_upstream_name", "namespace": "$namespace", "ingress_name": "$ingress_name", "service_name": "$service_name", "service_port": "$service_port", "upstream_addr": "$upstream_addr", "upstream_response_length": "$upstream_response_length", "upstream_response_time": "$upstream_response_time", "upstream_status": "$upstream_status", "req_id": "$req_id", "city_country_name": "$geoip2_city_country_name", "city_country_code": "$geoip2_city_country_code", "region_code": "$geoip2_region_code", "latitude": "$geoip2_latitude", "longitude": "$geoip2_longitude" }
EOF
}

inputs = {
  repository      = "https://kubernetes.github.io/ingress-nginx"
  chart           = "ingress-nginx"
  release_version = "4.8.3"
  namespace       = local.namespace
  values          = [local.ingress_values]
}