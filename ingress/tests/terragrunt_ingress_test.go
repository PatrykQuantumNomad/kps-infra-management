package test

import (
	"crypto/tls"
	"fmt"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/helm"
	http_helper "github.com/gruntwork-io/terratest/modules/http-helper"
	"github.com/gruntwork-io/terratest/modules/k8s"
	"github.com/gruntwork-io/terratest/modules/logger"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/require"
)

// Provisoning the cert-manager and unit tests
func TestCertManagerProvisioning(t *testing.T) {
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir:    "terragrunt/local/ingress",
		TerraformBinary: "terragrunt",
	})

	// Some situations needs to declare namespace, others don't
	kubectlOptions := func(namespace string) *k8s.KubectlOptions {
		options := k8s.NewKubectlOptions("kind-test", "", namespace)
		return options
	}

	// Destroy everything after tests
	defer terraform.Destroy(t, terraformOptions)
	// Initialize and apply everything from terraform
	terraform.InitAndApply(t, terraformOptions)

	// Helm Options
	helmOptions := &helm.Options{
		KubectlOptions: kubectlOptions("kube-tools"),
	}

	// Checking if helm release is available and deployed
	helmRelease, helmErr := helm.RunHelmCommandAndGetOutputE(t, helmOptions, "list", "-q")
	logger.Logf(t, "Helm Release: %s\n", helmRelease)
	require.NoError(t, helmErr)
	require.Equal(t, "ingress-nginx-local", helmRelease)

	// Apply ingress_test.yaml manifest
	kubeResourcePath := "manifests/ingress_test.yaml"
	k8s.KubectlApply(t, kubectlOptions(""), kubeResourcePath)

	// Check if foo and bar apps are accessible by ingress
	endpoints := []string{"foo", "bar"}
	for _, endpoint := range endpoints {
		serviceName := fmt.Sprintf("%s-service", endpoint)
		maxRetries := 30
		timeBetweenRetries := 5 * time.Second
		expectedText := fmt.Sprintf("%s-app", endpoint)
		URL := fmt.Sprintf("http://localhost/%s/hostname", endpoint)
		tlsConfig := tls.Config{}
		// Wait for services spinning up
		k8s.WaitUntilServiceAvailable(t, kubectlOptions("default"), serviceName, maxRetries, timeBetweenRetries)
		logger.Logf(t, "Service %s available!\n", serviceName)
		// Check if apps are accessible by ingress
		http_helper.HttpGetWithRetry(t, URL, &tlsConfig, 200, expectedText, maxRetries, timeBetweenRetries)
	}
}
