# Microsoft Graph Application Module

This module deploys an Azure AD / Entra ID Application using the Microsoft Graph Bicep provider (`Microsoft.Graph/applications@v1.0`). It was recently recreated and the interface simplified. This README reflects the current parameters and outputs of `main.bicep`.

## 📋 Overview

Focus areas:
* Create an application registration with conditional sections for Web, SPA, Public Client and API configuration
* Support delegated scopes, app roles, required resource access and pre-authorized applications
* Manage optional claims, authentication behaviors, parental control and service principal lock configuration
* Add certificate (key credential) and password credential metadata in a controlled manner

## ✨ Feature Summary

| Area | Supported |
|------|-----------|
| Web / SPA / Public Client redirect URIs | ✅ |
| OAuth2 permission scopes & pre-authorized apps | ✅ |
| App roles | ✅ |
| Required resource access (API permissions) | ✅ |
| Optional claims (access/id/saml2) | ✅ |
| Authentication behaviors (block legacy, remove unverified email, require SP) | ✅ |
| Request signature verification settings | ✅ |
| Service principal lock configuration | ✅ |
| Token encryption key reference | ✅ |
| Certificate (keyCredentials) creation (single) | ✅ |
| Password credential metadata (single) | ✅ |
| Parental control settings | ✅ |
| Tags, notes, owners append | ✅ |

Excluded (for now): logo upload, verified publisher settings, multi-tenant branding.

## 🚀 Prerequisites

* Bicep CLI / Azure CLI with Microsoft Graph provider enabled
* Permission: `Application.ReadWrite.All` (or `Application.ReadWrite.OwnedBy` if creating owned apps) for create/update
* For reading existing apps: `Application.Read.All`

> Use least privilege; avoid granting `Directory.ReadWrite.All` unless required by broader automation.

## 📖 Parameters (Current Schema)

### Required
| Name | Type | Description |
|------|------|-------------|
| `uniqueName` | string | Immutable alternate key for idempotent deployments (stable & unique). |
| `displayName` | string | Friendly display name (<=256 chars). |

### General
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `applicationDescription` | string | `''` | Human readable description (<=1024 chars). |
| `signInAudience` | string | `'AzureADMyOrg'` | One of: `AzureADMyOrg`, `AzureADMultipleOrgs`, `AzureADandPersonalMicrosoftAccount`, `PersonalMicrosoftAccount`. |
| `defaultRedirectUri` | string | `''` | Legacy default redirect URI (prefer explicit platform arrays). |
| `groupMembershipClaims` | string | `''` | `None`, `SecurityGroup`, `All` or empty for none. |
| `tags` | array | `[]` | Custom classification tags. |
| `ownerObjectIds` | array | `[]` | Object IDs of owners to append. |
| `notes` | string | `''` | Internal management notes. |

### API Exposure & Consumption
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `identifierUris` | array | `[]` | App ID URIs when exposing an API (e.g. `api://my-app`). Must be globally unique. |
| `oauth2PermissionScopes` | array | `[]` | Delegated permission scopes exposed by this API (each requires stable GUID `id`). |
| `requestedAccessTokenVersion` | int | `2` | Access token format expected (1 or 2). |
| `appRoles` | array | `[]` | Application & delegated roles (GUID `id` required). |
| `preAuthorizedApplications` | array | `[]` | Client applications pre-authorized for specific delegated scope IDs. |
| `requiredResourceAccess` | array | `[]` | Downstream API permissions required (scopes & roles per resourceAppId). |

### Platform Redirect URIs & Web Settings
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `webRedirectUris` | array | `[]` | Redirect URIs for confidential web app flows. |
| `webHomePageUrl` | string | `''` | Web app home page URL. |
| `webLogoutUrl` | string | `''` | Front-channel logout URL. |
| `spaRedirectUris` | array | `[]` | Redirect URIs for SPA (auth code + PKCE). |
| `publicClientRedirectUris` | array | `[]` | Redirect URIs for public/native clients. |
| `isFallbackPublicClient` | bool | `false` | Fallback public client behavior when no redirect URIs specified. |
| `implicitGrantEnableAccessTokenIssuance` | bool | `false` | Enable implicit flow access token issuance (legacy). |
| `implicitGrantEnableIdTokenIssuance` | bool | `false` | Enable implicit flow ID token issuance (legacy). |

### Optional Claims
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `optionalClaimsAccessToken` | array | `[]` | Optional claim objects for access tokens. |
| `optionalClaimsIdToken` | array | `[]` | Optional claim objects for ID tokens. |
| `optionalClaimsSaml2Token` | array | `[]` | Optional claim objects for SAML tokens. |

### Authentication Behaviors
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `blockAzureADGraphAccess` | bool | `false` | Blocks legacy Azure AD Graph access. |
| `removeUnverifiedEmailClaim` | bool | `false` | Removes unverified email claim. |
| `requireClientServicePrincipal` | bool | `false` | Requires client service principal for flows. |

### Request Signature Verification
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `requestSignatureRequireSignedRequests` | bool | `false` | Require signed auth requests. |
| `requestSignatureAllowedWeakAlgorithm` | string | `''` | Allow weak algorithm (`rsaSha1` or `unknownFutureValue`). Empty for none. |

### Service Principal Lock Configuration
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `splcEnable` | bool | `false` | Enable service principal lock configuration. |
| `splcLockAllProperties` | bool | `false` | Lock all sensitive properties. |
| `splcLockCredentialsUsageSign` | bool | `false` | Lock credentials with usage `Sign`. |
| `splcLockCredentialsUsageVerify` | bool | `false` | Lock credentials with usage `Verify`. |
| `splcLockTokenEncryptionKeyId` | bool | `false` | Lock `tokenEncryptionKeyId` property. |

### Parental Control
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `parentalControlCountries` | array | `[]` | Two-letter ISO codes blocking minors. |
| `parentalControlLegalAgeGroupRule` | string | `''` | e.g. `AllowDefault`, `BlockMinors`, `RequireConsentForMinors`. |

### Certificates & Credentials (single entry creation)
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `certificateDisplayName` | string | `''` | Display name for certificate credential. |
| `certificateKeyBase64` | secure string | `''` | Base64 of public .cer (no private key). |
| `certificateEndDateTime` | string | `''` | Expiration (ISO8601 UTC). |
| `certificateStartDateTime` | string | `''` | Valid-from (ISO8601 UTC). |
| `certificateKeyId` | string | `''` | GUID for certificate key credential. |
| `certificateUsage` | string | `'Verify'` | `Verify` or `Sign`. |
| `certificateType` | string | `'AsymmetricX509Cert'` | Credential type (typically `AsymmetricX509Cert`). |
| `addPasswordCredential` | bool | `false` | Add password credential metadata. |
| `passwordCredentialDisplayName` | secure string | `''` | Display name of password credential. |
| `passwordCredentialEndDateTime` | secure string | `''` | Expiration (ISO8601 UTC). |
| `passwordCredentialStartDateTime` | secure string | `''` | Valid-from (ISO8601 UTC). |
| `passwordCredentialKeyId` | secure string | `''` | GUID for password credential. |

### Misc Advanced
| Name | Type | Default | Description |
|------|------|---------|-------------|
| `tokenEncryptionKeyId` | string | `''` | GUID keyId of existing keyCredentials entry used to encrypt tokens. |
| `samlMetadataUrl` | string | `''` | SAML metadata URL (single tenant). |
| `serviceManagementReference` | string | `''` | External service management system reference. |
| `disabledByMicrosoftStatus` | string | `''` | Disabled status set by Microsoft (rare). |
| `nativeAuthenticationApisEnabled` | string | `''` | Native authentication APIs setting (`none`, `all`). |

> Parameters removed in the recreation (previous docs referenced them): `acceptMappedClaims`, `isDeviceOnlyAuthSupported`, combined `optionalClaims` object, `applicationInfo` object. Replace with granular parameters above.

### Object Schemas

**App Role Object:**
```bicep
{
  id: 'guid'
  displayName: 'string'
  description: 'string'
  value: 'string'
  allowedMemberTypes: ['User', 'Application']
  isEnabled: bool
}
```

**Required Resource Access Object:**
```bicep
{
  resourceAppId: 'string'
  resourceAccess: [
    {
      id: 'guid'
      type: 'Scope' | 'Role'
    }
  ]
}
```

### Optional Claim Object
```bicep
{
  name: 'string'
  essential: bool
  additionalProperties: [ 'string' ] // optional
}
```

### Service Principal Lock Configuration Object
```bicep
{
  allProperties: bool
  credentialsWithUsageSign: bool
  credentialsWithUsageVerify: bool
  isEnabled: bool
  tokenEncryptionKeyId: bool
}
```

## 📤 Outputs

| Name | Type | Description |
|------|------|-------------|
| `clientId` | string | Application (client) ID. |
| `objectId` | string | Object ID of the application. |
| `displayName` | string | Display name (echo). |
| `uniqueName` | string | Alternate key value (echo). |

## 💡 Usage Examples (Updated)

### Basic Web Application

```bicep
module webApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myWebApp'
  params: {
    uniqueName: 'my-web-app-001'
    displayName: 'My Web Application'
    applicationDescription: 'Sample web application'
    signInAudience: 'AzureADMyOrg'
    webRedirectUris: [
      'https://myapp.azurewebsites.net/signin-oidc'
      'https://localhost:5001/signin-oidc'
    ]
    webHomePageUrl: 'https://myapp.azurewebsites.net'
    webLogoutUrl: 'https://myapp.azurewebsites.net/signout-oidc'
    implicitGrantEnableIdTokenIssuance: true
    requestedAccessTokenVersion: 2
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000'
        resourceAccess: [
          {
            id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d'
            type: 'Scope'
          }
        ]
      }
    ]
    tags: ['web-app', 'production']
    notes: 'Main customer-facing web application'
  }
}
```

### Single-Page Application (SPA)

```bicep
module spaApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'mySpaApp'
  params: {
    uniqueName: 'my-react-spa-001'
    displayName: 'My React SPA'
    applicationDescription: 'React single-page application'
    signInAudience: 'AzureADMyOrg'
    spaRedirectUris: [
      'https://myspa.azurewebsites.net/auth/callback'
      'http://localhost:3000/auth/callback'
    ]
    requestedAccessTokenVersion: 2
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000'
        resourceAccess: [
          { id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d', type: 'Scope' }
          { id: '37f7f235-527c-4136-accd-4a02d197296e', type: 'Scope' }
        ]
      }
    ]
    tags: ['spa', 'react', 'frontend']
  }
}
```

### API Application with Custom Scopes

```bicep
module apiApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myApiApp'
  params: {
    uniqueName: 'my-web-api-001'
    displayName: 'My Web API'
    applicationDescription: 'Backend API for business operations'
    signInAudience: 'AzureADMyOrg'
    identifierUris: ['api://my-web-api-001']
    oauth2PermissionScopes: [
      {
        id: '12345678-1234-1234-1234-123456789012'
        adminConsentDescription: 'Allow the application to read user data'
        adminConsentDisplayName: 'Read user data'
        userConsentDescription: 'Allow the application to read your data'
        userConsentDisplayName: 'Read your data'
        value: 'user.read'
        type: 'User'
        isEnabled: true
      }
      {
        id: '87654321-4321-4321-4321-210987654321'
        adminConsentDescription: 'Allow the application to write user data'
        adminConsentDisplayName: 'Write user data'
        userConsentDescription: 'Allow the application to write your data'
        userConsentDisplayName: 'Write your data'
        value: 'user.write'
        type: 'User'
        isEnabled: true
      }
    ]
    appRoles: [
      {
        id: 'abcdef12-3456-7890-abcd-ef1234567890'
        displayName: 'Admin'
        description: 'Administrator role with full access'
        value: 'Admin'
        allowedMemberTypes: ['User']
        isEnabled: true
      }
      {
        id: 'fedcba98-7654-3210-fedc-ba9876543210'
        displayName: 'Reader'
        description: 'Read-only access to the API'
        value: 'Reader'
        allowedMemberTypes: ['User', 'Application']
        isEnabled: true
      }
    ]
    requestedAccessTokenVersion: 2
    tags: ['api', 'backend', 'business-logic']
  }
}
```

### Mobile Application (Public Client)

```bicep
module mobileApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myMobileApp'
  params: {
    uniqueName: 'my-mobile-app-001'
    displayName: 'My Mobile App'
    applicationDescription: 'iOS and Android mobile application'
    signInAudience: 'AzureADMyOrg'
    isFallbackPublicClient: true
    publicClientRedirectUris: [
      'msauth.com.mycompany.mymobileapp://auth'
      'msauth://com.mycompany.mymobileapp/signature'
    ]
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000'
        resourceAccess: [
          { id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d', type: 'Scope' }
          { id: '37f7f235-527c-4136-accd-4a02d197296e', type: 'Scope' }
        ]
      }
    ]
    tags: ['mobile', 'ios', 'android', 'public-client']
  }
}
```

### Enterprise Application with Advanced Security

```bicep
module enterpriseApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myEnterpriseApp'
  params: {
    uniqueName: 'enterprise-business-app-001'
    displayName: 'Enterprise Business App'
    applicationDescription: 'Critical business application with enhanced security'
    signInAudience: 'AzureADMyOrg'

    // Web configuration
    webRedirectUris: [
      'https://enterprise.contoso.com/signin-oidc'
    ]
    homePageUrl: 'https://enterprise.contoso.com'
    logoutUrl: 'https://enterprise.contoso.com/signout-oidc'

    // Enhanced security settings
    blockAzureADGraphAccess: true
    removeUnverifiedEmailClaim: true
    requireClientServicePrincipal: true
    isSignedRequestRequired: true

    // Group membership claims
    groupMembershipClaims: 'SecurityGroup'

    // Required permissions with application permissions
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000' // Microsoft Graph
        resourceAccess: [
          {
            id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d' // User.Read
            type: 'Scope'
          }
          {
            id: '19dbc75e-c2e2-444c-a770-ec69d8559fc7' // Directory.ReadWrite.All
            type: 'Role'
          }
        ]
      }
    ]

    // Optional claims
    optionalClaims: {
      accessToken: [
        {
          name: 'groups'
          essential: false
        }
        {
          name: 'preferred_username'
          essential: false
        }
      ]
      idToken: [
        {
          name: 'groups'
          essential: false
        }
      ]
    }

    // Application information
    marketingUrl: 'https://contoso.com/products/enterprise-app'
    privacyStatementUrl: 'https://contoso.com/privacy'
    supportUrl: 'https://support.contoso.com/enterprise-app'
    termsOfServiceUrl: 'https://contoso.com/terms'

    // Enterprise metadata
    tags: ['enterprise', 'critical', 'security-enhanced', 'line-of-business']
    notes: 'Critical enterprise application requiring enhanced security measures'
    serviceManagementReference: 'ITSM-12345'
  }
}
```

### Multi-Platform Application

```bicep
module multiPlatformApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myMultiPlatformApp'
  params: {
    displayName: 'Multi-Platform Application'
    uniqueName: 'multi-platform-app-001'
    description: 'Application supporting web, SPA, and mobile platforms'
    signInAudience: 'AzureADMultipleOrgs'

    // Web platform
    webRedirectUris: [
      'https://multiapp.azurewebsites.net/signin-oidc'
    ]
    homePageUrl: 'https://multiapp.azurewebsites.net'
    logoutUrl: 'https://multiapp.azurewebsites.net/signout-oidc'
    enableIdTokenIssuance: true

    // SPA platform
    spaRedirectUris: [
      'https://multiapp.azurewebsites.net/spa/auth/callback'
    ]

    // Mobile platform
    publicClientRedirectUris: [
      'msauth.com.contoso.multiapp://auth'
    ]
    isFallbackPublicClient: true

    // Token configuration
    requestedAccessTokenVersion: 2

    // Comprehensive permissions
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000' // Microsoft Graph
        resourceAccess: [
          {
            id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d' // User.Read
            type: 'Scope'
          }
          {
            id: '37f7f235-527c-4136-accd-4a02d197296e' // User.ReadBasic.All
            type: 'Scope'
          }
        ]
      }
    ]

    tags: ['multi-platform', 'web', 'spa', 'mobile']
  }
}
```

## 🔗 Integration Examples

### Use with Service Principal

```bicep
// Create application
module app 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myApplication'
  params: {
    displayName: 'My Application'
    uniqueName: 'my-application-001'
    signInAudience: 'AzureADMyOrg'
    webRedirectUris: ['https://myapp.contoso.com/signin-oidc']
  }
}

// Create service principal for the application
module servicePrincipal 'modules/microsoft-graph/servicePrincipals/main.bicep' = {
  name: 'myServicePrincipal'
  params: {
    appId: app.outputs.applicationId
    displayName: app.outputs.displayName
    appRoleAssignmentRequired: true
  }
}
```

### Use with Federated Identity Credentials

```bicep
// Create application
module githubApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'githubActionsApp'
  params: {
    displayName: 'GitHub Actions App'
    uniqueName: 'github-actions-app-001'
    signInAudience: 'AzureADMyOrg'
  }
}

// Add federated identity credential for GitHub Actions
module federatedCredential 'modules/microsoft-graph/applications/federatedIdentityCredentials/main.bicep' = {
  name: 'githubFederatedCredential'
  params: {
    parentApplicationId: githubApp.outputs.objectId
    name: 'github-actions-main'
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:myorg/myrepo:ref:refs/heads/main'
    audiences: ['api://AzureADTokenExchange']
    description: 'Federated credential for GitHub Actions main branch'
  }
}
```

## 🔒 Security Best Practices

1. **Least Privilege**: Only request the minimum required permissions
2. **Secure Redirect URIs**: Use HTTPS for all production redirect URIs
3. **Token Validation**: Implement proper token validation in your applications
4. **Regular Reviews**: Periodically review and update API permissions
5. **Certificate Auth**: Prefer certificate-based authentication over client secrets
6. **Audience Restrictions**: Use `AzureADMyOrg` for internal applications
7. **Sign-in Security**: Enable `requireClientServicePrincipal` for enhanced security
8. **Claims Validation**: Remove unverified claims using `removeUnverifiedEmailClaim`

## 🐛 Troubleshooting

### Common Issues

1. **Invalid Redirect URI**: Ensure redirect URIs use HTTPS and match exactly
2. **Permission Scope Errors**: Verify permission IDs are correct UUIDs
3. **Duplicate uniqueName**: Each application must have a unique `uniqueName`
4. **Invalid signInAudience**: Must be one of the four supported values
5. **App Role ID Conflicts**: Ensure app role IDs are unique UUIDs

### Validation Tips

- Use `az deployment group what-if` to validate before deployment
- Check that all GUIDs are properly formatted (36 characters with hyphens)
- Verify redirect URIs don't contain query parameters or fragments
- Ensure app role values don't exceed 120 characters

## 📚 References

- [Microsoft Graph applications resource type](https://learn.microsoft.com/en-us/graph/templates/bicep/reference/applications?view=graph-bicep-1.0)
- [Azure AD Application Registration](https://docs.microsoft.com/en-us/azure/active-directory/develop/quickstart-register-app)
- [Microsoft Graph permissions reference](https://docs.microsoft.com/en-us/graph/permissions-reference)
- [OAuth 2.0 and OpenID Connect protocols](https://docs.microsoft.com/en-us/azure/active-directory/develop/active-directory-v2-protocols)
    ]
    homePageUrl: 'https://myapp.azurewebsites.net'
    logoutUrl: 'https://myapp.azurewebsites.net/signout-oidc'
  }
}
```

### Single Page Application (SPA)

```bicep
module spaApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'mySpaApp'
  params: {
    displayName: 'My SPA Application'
    appDescription: 'A React single page application'
    signInAudience: 'AzureADMyOrg'
    spaRedirectUris: [
      'http://localhost:3000'
      'https://myspa.azurewebsites.net'
    ]
    enableIdTokenIssuance: true
  }
}
```

### API with App Roles

```bicep
module apiApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myApiApp'
  params: {
    displayName: 'My API Application'
    appDescription: 'Backend API with custom roles'
    signInAudience: 'AzureADMyOrg'
    identifierUris: [
      'api://myapi'
    ]
    appRoles: [
      {
        allowedMemberTypes: ['Application']
        description: 'Access to read data'
        displayName: 'Data.Read'
        id: '00000000-0000-0000-0000-000000000001'
        isEnabled: true
        value: 'Data.Read'
      }
      {
        allowedMemberTypes: ['Application']
        description: 'Access to write data'
        displayName: 'Data.Write'
        id: '00000000-0000-0000-0000-000000000002'
        isEnabled: true
        value: 'Data.Write'
      }
    ]
  }
}
```

### Application with API Permissions

```bicep
module clientApp 'modules/microsoft-graph/applications/main.bicep' = {
  name: 'myClientApp'
  params: {
    displayName: 'My Client Application'
    appDescription: 'Client app that calls Microsoft Graph'
    signInAudience: 'AzureADMyOrg'
    webRedirectUris: [
      'https://myclient.azurewebsites.net/signin-oidc'
    ]
    requiredResourceAccess: [
      {
        resourceAppId: '00000003-0000-0000-c000-000000000000' // Microsoft Graph
        resourceAccess: [
          {
            id: 'e1fe6dd8-ba31-4d61-89e7-88639da4683d' // User.Read
            type: 'Scope'
          }
          {
            id: '06da0dbc-49e2-44d2-8312-53f166ab848a' // Directory.Read.All
            type: 'Role'
          }
        ]
      }
    ]
  }
}
```

## Best Practices

1. **Use descriptive names**: Choose clear, meaningful names for your applications
2. **Minimal permissions**: Only request the permissions your application actually needs
3. **Environment-specific configuration**: Use different redirect URIs for different environments
4. **Secure configuration**: Avoid storing sensitive information in parameters
5. **Documentation**: Always provide descriptions for your applications

## Prerequisites

- Microsoft Graph Bicep provider must be configured
- Appropriate permissions to create applications in Azure AD
- Understanding of OAuth 2.0 and OpenID Connect flows

## Security Considerations

- Review and validate all redirect URIs
- Use HTTPS for all production redirect URIs
- Implement proper token validation in your applications
- Regularly review and update API permissions
- Consider using managed identities where possible

## Troubleshooting

### Common Issues

1. **Permission errors**: Ensure you have Application Administrator or Global Administrator role
2. **Invalid redirect URIs**: Verify URIs are properly formatted and use HTTPS in production
3. **Duplicate identifiers**: Ensure identifier URIs are unique across your tenant

### Debugging

Check the deployment logs for detailed error messages. Common validation errors include:
- Invalid URI formats
- Duplicate application names
- Missing required permissions
