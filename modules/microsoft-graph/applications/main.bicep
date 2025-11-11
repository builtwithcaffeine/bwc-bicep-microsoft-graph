metadata name = 'Microsoft Graph Application'
metadata description = 'Creates and configures an Azure AD application registration'
metadata owner = 'Platform Team'

extension microsoftGraphV1

// Application module for Microsoft Graph (simplified)
// Parameters (omit description decorators for compatibility with older linters)
@description('Immutable alternate key ensuring idempotent deployments; should be stable and unique.')
param uniqueName string

@description('Friendly display name for the application (<=256 chars).')
param displayName string

@description('Human-readable description (<=1024 chars).')
param applicationDescription string = ''
@allowed([
  'AzureADMyOrg'
  'AzureADMultipleOrgs'
  'AzureADandPersonalMicrosoftAccount'
  'PersonalMicrosoftAccount'
])
@description('Specifies supported account types.')
param signInAudience string = 'AzureADMyOrg'

@description('Globally unique App ID URIs when exposing an API (e.g. api://my-app).')
param identifierUris array = []

@description('Optional legacy default redirect URI; prefer explicit platform-specific arrays.')
param defaultRedirectUri string = ''

@description('Delegated permission scopes exposed by this API (each requires stable GUID id).')
param oauth2PermissionScopes array = []

@description('Access token format version expected (1 or 2). Personal account audiences require 2.')
@allowed([1, 2])

param requestedAccessTokenVersion int = 2
@description('Collection of app roles (application & delegated). Supply GUID id values.')
param appRoles array = []

@description('List of client apps pre-authorized for specified delegated permission scope IDs.')
param preAuthorizedApplications array = []

@description('Downstream API permissions required (Scopes & Roles per resourceAppId).')
param requiredResourceAccess array = []

@description('Groups claim configuration: None | SecurityGroup | All.')
@allowed(['', 'None', 'SecurityGroup', 'All'])
param groupMembershipClaims string = ''

@description('Redirect URIs for confidential web application flows.')
param webRedirectUris array = []

@description('Enable implicit flow access token issuance (avoid unless legacy SPA).')
param implicitGrantEnableAccessTokenIssuance bool = false

@description('Enable implicit flow ID token issuance (avoid unless legacy SPA).')
param implicitGrantEnableIdTokenIssuance bool = false

@description('Home page URL for the web app.')
param webHomePageUrl string = ''

@description('Front-channel logout URL.')
param webLogoutUrl string = ''

@description('Redirect URIs for SPA (authorization code + PKCE).')
param spaRedirectUris array = []

@description('Redirect URIs for public/native clients (e.g. msauth scheme).')
param publicClientRedirectUris array = []

@description('Specifies fallback public client behavior for flows without redirect URIs.')
param isFallbackPublicClient bool = false

@description('Custom classification tags.')
param tags array = []

@description('Object IDs of owners to append (non-admin users or service principals).')
param ownerObjectIds array = []

@description('Internal management notes.')
param notes string = ''

@description('GUID keyId of keyCredentials entry used to encrypt tokens (must exist).')
param tokenEncryptionKeyId string = ''

// Sensitive & advanced configuration parameters
// Certificate (key credential) settings - supply to create one key credential
@description('Display name for uploaded certificate credential.')
param certificateDisplayName string = ''

@description('Base64 of public .cer (no private key). Marked secure to prevent accidental logging.')
@secure()
param certificateKeyBase64 string = ''

@description('Certificate expiration (ISO8601 UTC).')
param certificateEndDateTime string = ''

@description('Certificate valid-from (ISO8601 UTC).')
param certificateStartDateTime string = ''

@description('GUID for certificate key credential (pre-generated).')
param certificateKeyId string = ''

@description('Usage semantics e.g. Verify or Sign. Default Verify.')
@allowed(['Verify', 'Sign', ''])
param certificateUsage string = 'Verify'

@description('Credential type, typically AsymmetricX509Cert.')
@allowed(['AsymmetricX509Cert', 'Symmetric', ''])
param certificateType string = 'AsymmetricX509Cert'

// Password credential creation (metadata only; secret value not retrievable here)
@description('Whether to add a password credential (secret value only returned once outside template).')
param addPasswordCredential bool = false

@description('Password credential display name.')
@secure()
param passwordCredentialDisplayName string = ''

@description('Password credential expiration (ISO8601 UTC).')
@secure()
param passwordCredentialEndDateTime string = ''

@description('Password credential valid-from (ISO8601 UTC).')
@secure()
param passwordCredentialStartDateTime string = ''

@description('GUID for password credential (pre-generated).')
@secure()
param passwordCredentialKeyId string = ''

// Optional claims
@description('Optional claim objects for access tokens.')
param optionalClaimsAccessToken array = []

@description('Optional claim objects for ID tokens.')
param optionalClaimsIdToken array = []

@description('Optional claim objects for SAML2 tokens.')
param optionalClaimsSaml2Token array = []

// Authentication behaviors
@description('Blocks legacy Azure AD Graph access if true.')
param blockAzureADGraphAccess bool = false

@description('Removes unverified email claim if true.')
param removeUnverifiedEmailClaim bool = false

@description('Requires client service principal for auth flows if true.')
param requireClientServicePrincipal bool = false

// Request signature verification
@description('Require signed auth requests.')
param requestSignatureRequireSignedRequests bool = false

@description('Allowed weak algorithm (string) – choose cautiously. Empty for none.')
@allowed(['', 'rsaSha1', 'unknownFutureValue'])
param requestSignatureAllowedWeakAlgorithm string = ''

// Service principal lock configuration
@description('Enable service principal lock configuration.')
param splcEnable bool = false

@description('Lock all sensitive properties (key/password credentials & tokenEncryptionKeyId).')
param splcLockAllProperties bool = false

@description('Lock credentials with usage Sign.')
param splcLockCredentialsUsageSign bool = false

@description('Lock credentials with usage Verify.')
param splcLockCredentialsUsageVerify bool = false

@description('Lock tokenEncryptionKeyId property.')
param splcLockTokenEncryptionKeyId bool = false

// Parental control
@description('Two-letter ISO codes blocking minors.')
param parentalControlCountries array = []

@description('Legal age rule (e.g. AllowDefault, BlockMinors, RequireConsentForMinors).')
param parentalControlLegalAgeGroupRule string = ''

// Misc advanced
@description('SAML metadata URL for federation (single-tenant apps).')
param samlMetadataUrl string = ''

@description('Reference to external service management system.')
param serviceManagementReference string = ''

@description('Disabled status set by Microsoft (rare).')
param disabledByMicrosoftStatus string = ''

@description('Native Authentication APIs setting (none | all).')
@allowed(['', 'none', 'all'])
param nativeAuthenticationApisEnabled string = ''

// Logo stream intentionally excluded from module default to avoid Graph null/base64 errors.
// Provide via post-deployment script if required.

// Generate GUIDs if scopes/roles entries lack IDs? For now expect caller supplies them.

resource app 'Microsoft.Graph/applications@v1.0' = {
  uniqueName: uniqueName
  displayName: displayName
  description: empty(applicationDescription) ? null : applicationDescription
  signInAudience: signInAudience
  identifierUris: identifierUris
  tags: tags
  groupMembershipClaims: empty(groupMembershipClaims) ? null : groupMembershipClaims
  defaultRedirectUri: empty(defaultRedirectUri) ? null : defaultRedirectUri
  notes: empty(notes) ? null : notes
  tokenEncryptionKeyId: empty(tokenEncryptionKeyId) ? null : tokenEncryptionKeyId
  isFallbackPublicClient: isFallbackPublicClient ? true : null
  disabledByMicrosoftStatus: empty(disabledByMicrosoftStatus) ? null : disabledByMicrosoftStatus
  nativeAuthenticationApisEnabled: empty(nativeAuthenticationApisEnabled) ? null : nativeAuthenticationApisEnabled
  samlMetadataUrl: empty(samlMetadataUrl) ? null : samlMetadataUrl
  serviceManagementReference: empty(serviceManagementReference) ? null : serviceManagementReference
  api: (length(oauth2PermissionScopes) > 0 || length(preAuthorizedApplications) > 0)
    ? {
        oauth2PermissionScopes: oauth2PermissionScopes
        preAuthorizedApplications: preAuthorizedApplications
        requestedAccessTokenVersion: requestedAccessTokenVersion
      }
    : null
  appRoles: appRoles
  requiredResourceAccess: requiredResourceAccess
  authenticationBehaviors: (blockAzureADGraphAccess || removeUnverifiedEmailClaim || requireClientServicePrincipal)
    ? {
        blockAzureADGraphAccess: blockAzureADGraphAccess ? true : null
        removeUnverifiedEmailClaim: removeUnverifiedEmailClaim ? true : null
        requireClientServicePrincipal: requireClientServicePrincipal ? true : null
      }
    : null
  web: length(webRedirectUris) > 0 || !empty(webHomePageUrl) || !empty(webLogoutUrl)
    ? {
        redirectUris: webRedirectUris
        homePageUrl: empty(webHomePageUrl) ? null : webHomePageUrl
        logoutUrl: empty(webLogoutUrl) ? null : webLogoutUrl
        implicitGrantSettings: (implicitGrantEnableAccessTokenIssuance || implicitGrantEnableIdTokenIssuance)
          ? {
              enableAccessTokenIssuance: implicitGrantEnableAccessTokenIssuance
              enableIdTokenIssuance: implicitGrantEnableIdTokenIssuance
            }
          : null
      }
    : null
  spa: length(spaRedirectUris) > 0
    ? {
        redirectUris: spaRedirectUris
      }
    : null
  publicClient: length(publicClientRedirectUris) > 0
    ? {
        redirectUris: publicClientRedirectUris
      }
    : null
  owners: length(ownerObjectIds) > 0
    ? {
        relationships: ownerObjectIds
        relationshipSemantics: 'append'
      }
    : null
  optionalClaims: (length(optionalClaimsAccessToken) > 0 || length(optionalClaimsIdToken) > 0 || length(optionalClaimsSaml2Token) > 0)
    ? {
        accessToken: length(optionalClaimsAccessToken) > 0 ? optionalClaimsAccessToken : null
        idToken: length(optionalClaimsIdToken) > 0 ? optionalClaimsIdToken : null
        saml2Token: length(optionalClaimsSaml2Token) > 0 ? optionalClaimsSaml2Token : null
      }
    : null
  requestSignatureVerification: (requestSignatureRequireSignedRequests || !empty(requestSignatureAllowedWeakAlgorithm))
    ? {
        isSignedRequestRequired: requestSignatureRequireSignedRequests ? true : null
        allowedWeakAlgorithms: empty(requestSignatureAllowedWeakAlgorithm) ? null : requestSignatureAllowedWeakAlgorithm
      }
    : null
  parentalControlSettings: (length(parentalControlCountries) > 0 || !empty(parentalControlLegalAgeGroupRule))
    ? {
        countriesBlockedForMinors: parentalControlCountries
        legalAgeGroupRule: empty(parentalControlLegalAgeGroupRule) ? null : parentalControlLegalAgeGroupRule
      }
    : null
  servicePrincipalLockConfiguration: splcEnable
    ? {
        allProperties: splcLockAllProperties ? true : null
        credentialsWithUsageSign: splcLockCredentialsUsageSign ? true : null
        credentialsWithUsageVerify: splcLockCredentialsUsageVerify ? true : null
        isEnabled: true
        tokenEncryptionKeyId: splcLockTokenEncryptionKeyId ? true : null
      }
    : null
  keyCredentials: !empty(certificateKeyBase64) && !empty(certificateKeyId)
    ? [
        {
          displayName: empty(certificateDisplayName) ? null : certificateDisplayName
          endDateTime: empty(certificateEndDateTime) ? null : certificateEndDateTime
          startDateTime: empty(certificateStartDateTime) ? null : certificateStartDateTime
          key: certificateKeyBase64
          keyId: certificateKeyId
          usage: empty(certificateUsage) ? null : certificateUsage
          type: empty(certificateType) ? null : certificateType
        }
      ]
    : []
  passwordCredentials: addPasswordCredential && !empty(passwordCredentialKeyId)
    ? [
        {
          displayName: empty(passwordCredentialDisplayName) ? null : passwordCredentialDisplayName
          endDateTime: empty(passwordCredentialEndDateTime) ? null : passwordCredentialEndDateTime
          startDateTime: empty(passwordCredentialStartDateTime) ? null : passwordCredentialStartDateTime
          keyId: passwordCredentialKeyId
        }
      ]
    : []
}

// Ownership assignment requires separate Graph relationship operations; placeholder for future enhancement.

output clientId string = app.appId
output objectId string = app.id

output displayName string = app.displayName
output uniqueName string = app.uniqueName
