package test

import (
	"strings"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/helm"
	"github.com/gruntwork-io/terratest/modules/k8s"
	"github.com/gruntwork-io/terratest/modules/logger"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/require"
)

// Provisoning the cert-manager and unit tests
func TestCertManagerProvisioning(t *testing.T) {
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir:    "terragrunt/local/cert_manager",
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
		KubectlOptions: kubectlOptions("cert-manager"),
	}

	// Checking if helm release is available and deployed
	helmRelease, helmErr := helm.RunHelmCommandAndGetOutputE(t, helmOptions, "list", "-q")
	logger.Logf(t, "Helm Release: %s\n", helmRelease)
	require.NoError(t, helmErr)
	require.Equal(t, "cert-manager", helmRelease)

	// Checking if both ClusterIssuer were deployed
	clusterIssuers := []string{"letsencrypt-staging", "self-signed-staging"}
	for _, value := range clusterIssuers {
		clusterIssuerStaging, CiErr := k8s.RunKubectlAndGetOutputE(t, kubectlOptions(""),
			"get", "clusterissuer", value, "-o", "jsonpath='{.metadata.name}'",
		)
		cleanedOutput := strings.Replace(clusterIssuerStaging, "'", "", -1)
		logger.Logf(t, "Cluster Issuer name applied: %s\n", cleanedOutput)
		require.NoError(t, CiErr)
		require.Equal(t, value, cleanedOutput)
	}

	// Creating a new self-signed certificate
	kubeResourcePath := "manifests/self-signed-certificates.yaml"
	k8s.KubectlApply(t, kubectlOptions(""), kubeResourcePath)
	certificates := []struct {
		name       string
		secretName string
		namespace  string
	}{
		{"my-selfsigned-ca", "root-secret", "cert-manager"},
		{"example-com", "example-com-tls", "sandbox"},
	}
	for _, certificate := range certificates {
		k8s.WaitUntilSecretAvailable(t, kubectlOptions(certificate.namespace), certificate.secretName, 10, 5*time.Second)
		logger.Logf(t, "Certificate %s created!\n", certificate.name)
	}
}
