# Microsoft Graph Federated Identity Credential Module

> Updated: Module was recreated. It now ALWAYS creates an Azure AD / Entra ID application registration and attaches ONE federated identity credential as a child resource (`Microsoft.Graph/applications/federatedIdentityCredentials@v1.0`). Previous version accepted an existing `applicationId`; that parameter has been removed.

## � Overview

This module provisions:
1. An application registration (`Microsoft.Graph/applications@v1.0`) using `applicationDisplayName` and `applicationUniqueName`.
2. A single federated identity credential child resource with the supplied issuer, subject, audiences and optional description.

Use the module multiple times to create separate application identities for distinct CI/CD pipelines or workload identities. (If you need multiple credentials on the SAME application, create an enhancement module variant; see "Future Enhancements" below.)

## ✨ Feature Summary

| Capability | Supported |
|------------|----------|
| Create application registration | ✅ |
| Attach one federated identity credential | ✅ |
| GitHub / Azure DevOps / AKS / AWS / GCP / GitLab subject patterns | ✅ |
| Multiple audiences list | ✅ |
| Optional description | ✅ |
| Idempotent via `uniqueName` | ✅ |

Excluded (current design): Multiple federated credentials per application invocation, existing application reference parameter, automatic provider pattern validation.

## � Prerequisites

* Azure CLI (with Bicep) or Bicep CLI ≥ 0.20.
* Microsoft Graph Bicep provider enabled.
* Permission: `Application.ReadWrite.All` (or `Application.ReadWrite.OwnedBy` if sufficient) to create application + credential.
* Access to external OIDC provider (GitHub, Azure DevOps, etc.) for obtaining issuer & subject formats.

## 🔧 Parameters

### Required
| Name | Type | Description |
|------|------|-------------|
| `applicationDisplayName` | string | Display name for the application registration. |
| `applicationUniqueName` | string | Immutable unique name (alternate key) for idempotent deployments. |
| `federatedCredentialAudiences` | array | Accepted audiences (e.g. `['api://AzureADTokenExchange']`). |
| `federatedCredentialIssuer` | string | OIDC issuer URL. |
| `federatedCredentialSubject` | string | Subject claim pattern (provider specific). |
| `federatedCredentialName` | string | Logical name of the federated identity credential resource. |

### Optional
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `federatedCredentialDescription` | string | `''` | Human-readable description / purpose. |

### Common Issuers (Reference)

| Provider | Issuer URL | Use Case |
|----------|------------|----------|
| **GitHub Actions** | `https://token.actions.githubusercontent.com` | CI/CD workflows |
| **Azure DevOps** | `https://vstoken.dev.azure.com/{organization}` | Azure Pipelines |
| **Google Cloud** | `https://accounts.google.com` | GCP service accounts |
| **AWS IAM** | `arn:aws:iam::{account}:oidc-provider/token.actions.githubusercontent.com` | Cross-cloud federation |
| **GitLab** | `https://gitlab.com` | GitLab CI/CD |
| **AKS Workload Identity** | `https://oidc.prod-aks.azure.com/{tenant_id}` | Kubernetes workloads |

### Subject Pattern Examples

GitHub Actions:
```
repo:owner/repo:ref:refs/heads/main
repo:owner/repo:environment:production
repo:owner/repo:pull_request
repo:owner/repo:ref:refs/tags/v*
```
Azure DevOps:
```
sc://organization/project/serviceconnection
build://organization/project/pipeline-name
```
AKS Workload Identity:
```
system:serviceaccount:namespace:serviceaccount-name
```
GitLab:
```
project_path:group/project:ref_type:branch:ref:main
```
AWS (GitHub via IAM OIDC provider):
```
repo:owner/repo:ref:refs/heads/main
```
GCP Workload Identity (example subject forms vary):
```
serviceAccount:svc-account@project.iam.gserviceaccount.com
```

## 📤 Outputs

| Name | Type | Description |
|------|------|-------------|
| `applicationObjectId` | string | Object ID of created application registration. |
| `federatedIdentityCredentialName` | string | Name of the federated identity credential. |

## 🎯 Usage Examples

### Example 1: GitHub Actions (main branch)

```bicep
module githubMainCredential '../main.bicep' = {
  name: 'github-main-credential'
  params: {
    applicationDisplayName: 'MyApp-GitHub-Main'
    applicationUniqueName: 'myapp-github-main'
    federatedCredentialName: 'github-main-branch'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorg/myrepo:ref:refs/heads/main'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'GitHub Actions OIDC for main branch'
  }
}

module githubDevCredential '../main.bicep' = {
  name: 'github-develop-credential'
  params: {
    applicationDisplayName: 'MyApp-GitHub-Develop'
    applicationUniqueName: 'myapp-github-develop'
    federatedCredentialName: 'github-develop-branch'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorg/myrepo:ref:refs/heads/develop'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'GitHub Actions OIDC for develop branch'
  }
}
```

### Example 2: Azure DevOps Service Connections

```bicep
// Production environment credential
module azdoProdCredential '../main.bicep' = {
  name: 'azdo-production-credential'
  params: {
    applicationDisplayName: 'MyApp-AzDO-Prod'
    applicationUniqueName: 'myapp-azdo-prod'
    federatedCredentialName: 'azdo-production-deployment'
    federatedCredentialIssuer: 'https://vstoken.dev.azure.com/myorganization'
    federatedCredentialSubject: 'sc://myorganization/myproject/production-serviceconnection'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Azure DevOps production service connection'
  }
}

module azdoStagingCredential '../main.bicep' = {
  name: 'azdo-staging-credential'
  params: {
    applicationDisplayName: 'MyApp-AzDO-Staging'
    applicationUniqueName: 'myapp-azdo-staging'
    federatedCredentialName: 'azdo-staging-deployment'
    federatedCredentialIssuer: 'https://vstoken.dev.azure.com/myorganization'
    federatedCredentialSubject: 'sc://myorganization/myproject/staging-serviceconnection'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Azure DevOps staging service connection'
  }
}
```

### Example 3: AKS Workload Identity

```bicep
// AKS workload identity for production namespace
module aksWorkloadCredential '../main.bicep' = {
  name: 'aks-workload-identity'
  params: {
    applicationDisplayName: 'MyApp-AKS-Prod'
    applicationUniqueName: 'myapp-aks-prod'
    federatedCredentialName: 'aks-production-workload'
    federatedCredentialIssuer: 'https://oidc.prod-aks.azure.com/${tenant().tenantId}'
    federatedCredentialSubject: 'system:serviceaccount:production:backend-service'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'AKS workload identity for backend service (prod)'
  }
}
```

### Example 4: AWS Federation

```bicep
// AWS cross-cloud federation
module awsFederationCredential '../main.bicep' = {
  name: 'aws-federation-credential'
  params: {
    applicationDisplayName: 'MyApp-AWS'
    applicationUniqueName: 'myapp-aws'
    federatedCredentialName: 'aws-github-federation'
    federatedCredentialIssuer: 'arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorganization/aws-integration:ref:refs/heads/main'
    federatedCredentialAudiences: [ 'sts.amazonaws.com', 'api://AzureADTokenExchange' ]
    federatedCredentialDescription: 'Cross-cloud federation Azure ↔ AWS'
  }
}
```

### Example 5: Environment-Specific GitHub

```bicep
// Array of environments for dynamic deployment
var environments = [
  {
    name: 'development'
    branch: 'develop'
    description: 'Development environment for feature testing'
  }
  {
    name: 'staging'
    branch: 'staging'
    description: 'Staging environment for pre-production validation'
  }
  {
    name: 'production'
    branch: 'main'
    description: 'Production environment for live services'
  }
]

// Deploy credentials for each environment
module environmentCredentials '../main.bicep' = [for env in environments: {
  name: 'github-${env.name}-credential'
  params: {
    applicationDisplayName: 'MyApp-GitHub-${env.name}'
    applicationUniqueName: 'myapp-github-${env.name}'
    federatedCredentialName: 'github-${env.name}-${env.branch}'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorganization/myrepository:ref:refs/heads/${env.branch}'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: '${env.description} - GitHub Actions auth'
  }
}]
```

### Example 6: GitLab CI/CD

```bicep
// GitLab CI/CD federated identity
module gitlabCredential '../main.bicep' = {
  name: 'gitlab-main-credential'
  params: {
    applicationDisplayName: 'MyApp-GitLab'
    applicationUniqueName: 'myapp-gitlab-main'
    federatedCredentialName: 'gitlab-main-branch'
    federatedCredentialIssuer: 'https://gitlab.com'
    federatedCredentialSubject: 'project_path:mygroup/myproject:ref_type:branch:ref:main'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'GitLab CI/CD main branch'
  }
}
```

### Example 7: Pull Request Validation (GitHub)

```bicep
// GitHub Actions pull request validation
module githubPRCredential '../main.bicep' = {
  name: 'github-pr-credential'
  params: {
    applicationDisplayName: 'MyApp-GitHub-PR'
    applicationUniqueName: 'myapp-github-pr'
    federatedCredentialName: 'github-pull-request'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorganization/myrepository:pull_request'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'GitHub Actions pull request validation'
  }
}
```

### Example 8: Conditional Production Credential

```bicep
@allowed(['development', 'staging', 'production'])
param environmentType string

// Conditional credential creation based on environment
module conditionalCredential '../main.bicep' = if (environmentType == 'production') {
  name: 'production-only-credential'
  params: {
    applicationDisplayName: 'MyApp-GitHub-Prod'
    applicationUniqueName: 'myapp-github-prod-secure'
    federatedCredentialName: 'github-production-env'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:myorganization/myrepository:environment:production'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Production-only environment credential'
  }
}
```

## 🏢 Enterprise Patterns (Revised)

### Pattern 1: Team-Based Access Control

```bicep
// Development team access
module devTeamCredential '../main.bicep' = {
  name: 'dev-team-access'
  params: {
    applicationDisplayName: 'Enterprise-Dev-Team'
    applicationUniqueName: 'enterprise-dev-team'
    federatedCredentialName: 'dev-team-github'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:enterprise/dev-services:ref:refs/heads/develop'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Development team feature deployments'
  }
}

// Operations team access
module opsTeamCredential '../main.bicep' = {
  name: 'ops-team-access'
  params: {
    applicationDisplayName: 'Enterprise-Ops-Team'
    applicationUniqueName: 'enterprise-ops-team'
    federatedCredentialName: 'ops-team-deployment'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:enterprise/ops-infrastructure:ref:refs/heads/main'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Operations team infrastructure deployments'
  }
}
```

### Pattern 2: Microservices (One App per Service)

```bicep
// Individual service credentials
var services = [
  'user-service'
  'order-service'
  'payment-service'
  'notification-service'
]

module serviceCredentials '../main.bicep' = [for service in services: {
  name: '${service}-credential'
  params: {
    applicationDisplayName: 'Enterprise-${service}'
    applicationUniqueName: 'enterprise-${service}'
    federatedCredentialName: '${service}-github-deployment'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:enterprise/${service}:ref:refs/heads/main'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Federated identity for ${service} microservice'
  }
}]
```

### Pattern 3: Multi-Tenant SaaS (Per Tenant Application)

```bicep
// Tenant-specific credentials
var tenants = [
  {
    name: 'tenant-alpha'
    repository: 'saas-tenant-alpha'
    environment: 'production'
  }
  {
    name: 'tenant-beta'
    repository: 'saas-tenant-beta'
    environment: 'production'
  }
]

module tenantCredentials '../main.bicep' = [for tenant in tenants: {
  name: '${tenant.name}-credential'
  params: {
    applicationDisplayName: 'SaaS-${tenant.name}'
    applicationUniqueName: 'saas-${tenant.name}'
    federatedCredentialName: '${tenant.name}-deployment'
    federatedCredentialIssuer: 'https://token.actions.githubusercontent.com'
    federatedCredentialSubject: 'repo:enterprise/${tenant.repository}:environment:${tenant.environment}'
    federatedCredentialAudiences: ['api://AzureADTokenExchange']
    federatedCredentialDescription: 'Tenant-specific federated identity for ${tenant.name}'
  }
}]
```

## 🔒 Security Best Practices

### 1. Subject Claim Specificity
- Use specific subject patterns (avoid `*` unless necessary for tags)
- Isolate environments via separate credentials (branch vs environment subject forms)
- Prefer one application per trust boundary to minimize blast radius
- Keep audience list minimal (add only required values)
- Review issuer correctness (typos cause silent auth failures)
- Monitor credential usage with Azure AD sign-in logs

## 🔄 Future Enhancements

Planned improvements (accepting contributions):
* Support supplying an existing application object id instead of creating a new one.
* Array parameter to create multiple federated credentials in one deployment.
* Optional verification / linting of subject pattern against known provider formats.

## 🧪 Test File

See `test/main.test.bicep` for scenario coverage; ensure parameters use new names (`applicationDisplayName`, `federatedCredentialIssuer`, etc.).

---

**Module Recreation Alignment Complete** – documentation now matches current `main.bicep` contract.
- **Environment-based subjects** for production deployments
- **Branch protection** with specific branch references

### 2. Audience Validation
- **Always specify audiences** - never rely on defaults in production
- **Use standard audience** `api://AzureADTokenExchange` for Azure
- **Multi-cloud audiences** only when necessary

### 3. Credential Lifecycle Management
- **Regular rotation** of federated credentials
- **Monitoring and auditing** of credential usage
- **Principle of least privilege** in subject patterns

### 4. Environment Isolation
- **Separate applications** for different environments
- **Environment-specific credentials** to prevent cross-contamination
- **Conditional deployment** based on environment type

## 🔍 Troubleshooting

### Common Issues

#### Issue 1: Authentication Failures
**Symptoms**: `AADSTS70021: No matching federated identity record found`

**Solutions**:
- Verify subject claim matches exactly (case-sensitive)
- Check issuer URL is correct and accessible
- Ensure audiences include required values
- Confirm credential name is unique within the application

#### Issue 2: Subject Pattern Mismatches
**Symptoms**: Token validation failures in CI/CD

**Solutions**:
```bicep
// ❌ Incorrect - missing organization
subject: 'repo:myrepository:ref:refs/heads/main'

// ✅ Correct - includes organization
subject: 'repo:myorganization/myrepository:ref:refs/heads/main'
```

#### Issue 3: Audience Configuration
**Symptoms**: `AADSTS50013: Assertion audience is invalid`

**Solutions**:
```bicep
// ❌ Incorrect - missing required audience
audiences: ['custom://audience']

// ✅ Correct - includes standard token exchange audience
audiences: ['api://AzureADTokenExchange']
```

### Debugging Commands

```bash
# Verify application exists
az ad app list --display-name "MyApplication" --query "[].{id:id,displayName:displayName}"

# List federated credentials for application
az ad app federated-credential list --id <application-id>

# Test token acquisition (GitHub Actions)
curl -H "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
     "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=api://AzureADTokenExchange"
```

### Validation Scripts

```bash
#!/bin/bash
# validate-federation.sh

APPLICATION_ID="$1"
CREDENTIAL_NAME="$2"

if [ -z "$APPLICATION_ID" ] || [ -z "$CREDENTIAL_NAME" ]; then
    echo "Usage: $0 <application-id> <credential-name>"
    exit 1
fi

echo "Validating federated identity credential..."
az ad app federated-credential show \
    --id "$APPLICATION_ID" \
    --federated-credential-id "$CREDENTIAL_NAME" \
    --query "{name:name,issuer:issuer,subject:subject,audiences:audiences}"
```

## 📚 Related Documentation

- [Microsoft Graph Applications Module](../README.md)
- [Azure AD Workload Identity Documentation](https://docs.microsoft.com/en-us/azure/active-directory/develop/workload-identity-federation)
- [GitHub Actions OIDC Integration](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)
- [Azure DevOps Service Connections](https://docs.microsoft.com/en-us/azure/devops/pipelines/library/connect-to-azure)
- [AKS Workload Identity](https://docs.microsoft.com/en-us/azure/aks/workload-identity-overview)

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](../../../../../CONTRIBUTING.md) for details.

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](../../../../../LICENSE) file for details.

---

**Built with ❤️ by the Platform Engineering Team**

> 💡 **Need Help?** Check our [Troubleshooting Guide](#troubleshooting) or open an issue in our repository.
