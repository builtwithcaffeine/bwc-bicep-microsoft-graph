extension microsoftGraphV1

@description('Display name for the Azure AD application registration.')
param applicationDisplayName string

@description('Unique name (identifier URI / internal tag) for the application registration.')
param applicationUniqueName string

@description('Audiences accepted by the federated identity credential (e.g. sts.windows.net).')
param federatedCredentialAudiences array

@description('Issuer for the federated identity credential (e.g. https://token.actions.githubusercontent.com).')
param federatedCredentialIssuer string

@description('Subject for the federated identity credential (e.g. repo:org/repo-name:ref:refs/heads/main).')
param federatedCredentialSubject string

@description('Logical name of the federated identity credential resource.')
param federatedCredentialName string

@description('Optional description for the federated identity credential.')
param federatedCredentialDescription string = ''

// Contract:
// Creates an Azure AD application registration via Microsoft Graph RP and attaches a federated identity credential.
// Inputs: app display/unique name + federated credential properties.
// Outputs: application object id and federated credential name.

resource application 'Microsoft.Graph/applications@v1.0' = {
  displayName: applicationDisplayName
  uniqueName: applicationUniqueName

  // Child resource: Federated Identity Credential
  resource federatedIdentityCredential 'federatedIdentityCredentials@v1.0' = {
    name: federatedCredentialName
    audiences: federatedCredentialAudiences
    description: federatedCredentialDescription
    issuer: federatedCredentialIssuer
    subject: federatedCredentialSubject
  }
}

// Outputs for consumers of this module
output applicationObjectId string = application.id
output federatedIdentityCredentialName string = federatedCredentialName
