package test

import (
	"fmt"
	"testing"
	"time"

	httphelper "github.com/gruntwork-io/terratest/modules/http-helper"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
)

func TestFullStackEndToEnd(t *testing.T) {
	t.Parallel()

	uniqueID := random.UniqueId()

	// Déploiement du VPC
	vpcOptions := &terraform.Options{
		TerraformDir: "../modules/networking/vpc",
		Vars: map[string]interface{}{
			"vpc_name": fmt.Sprintf("test-vpc-%s", uniqueID),
		},
	}
	defer terraform.Destroy(t, vpcOptions)
	terraform.InitAndApply(t, vpcOptions)

	vpcID := terraform.Output(t, vpcOptions, "vpc_id")
	subnetIDs := terraform.OutputList(t, vpcOptions, "private_subnet_ids")

	// Déploiement de l’application avec les sorties du VPC
	appOptions := &terraform.Options{
		TerraformDir: "../modules/services/webserver-cluster",
		Vars: map[string]interface{}{
			"cluster_name": fmt.Sprintf("test-app-%s", uniqueID),
			"vpc_id":       vpcID,
			"subnet_ids":   subnetIDs,
			"environment":  "dev",
		},
	}
	defer terraform.Destroy(t, appOptions)
	terraform.InitAndApply(t, appOptions)

	albDnsName := terraform.Output(t, appOptions, "alb_dns_name")
	httphelper.HttpGetWithRetry(t, fmt.Sprintf("http://%s", albDnsName), nil, 200, "Hello", 30, 10*time.Second)
}
