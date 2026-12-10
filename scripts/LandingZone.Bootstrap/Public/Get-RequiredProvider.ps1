function Get-RequiredProvider {
    # Single source of truth for resource providers every landing-zone subscription must have registered.
    [CmdletBinding()]
    [OutputType([string[]])]
    param()
    'Microsoft.Resources', 'Microsoft.ManagedIdentity', 'Microsoft.Web'
}