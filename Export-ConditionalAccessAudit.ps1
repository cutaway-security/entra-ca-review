<#
.SYNOPSIS
    Export Conditional Access policy JSON files to an audit-friendly CSV.

.DESCRIPTION
    Processes Conditional Access policy JSON exports and creates a flattened
    CSV suitable for audit, review, and comparative analysis.

.PARAMETER JsonFolder
    Folder containing exported Conditional Access policy JSON files.

.PARAMETER OutputCsv
    Output CSV file.

.EXAMPLE
    .\Export-ConditionalAccessAudit.ps1 `
        -JsonFolder "C:\CAPolicies" `
        -OutputCsv "C:\CAPolicies\ConditionalAccess-Audit.csv"
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$JsonFolder,

    [Parameter(Mandatory=$true)]
    [string]$OutputCsv
)

$Results = @()

Get-ChildItem -Path $JsonFolder -Filter *.json | ForEach-Object {

    Write-Host "Processing $($_.Name)..."

    try {
        $Policy = Get-Content $_.FullName -Raw | ConvertFrom-Json

        # Authentication Strength
        $AuthStrengthName = $null
        $AllowedCombinations = $null

        if ($Policy.grantControls.authenticationStrength) {
            $AuthStrengthName = $Policy.grantControls.authenticationStrength.displayName
            $AllowedCombinations = ($Policy.grantControls.authenticationStrength.allowedCombinations -join ";")
        }

        # Session Controls
        $SignInFrequencyEnabled = $null
        $SignInFrequencyValue = $null
        $SignInFrequencyType = $null

        if ($Policy.sessionControls.signInFrequency) {
            $SignInFrequencyEnabled = $Policy.sessionControls.signInFrequency.isEnabled
            $SignInFrequencyValue = $Policy.sessionControls.signInFrequency.value
            $SignInFrequencyType = $Policy.sessionControls.signInFrequency.type
        }

        # Risk Levels
        $UserRiskLevels = $null
        $SignInRiskLevels = $null

        if ($Policy.conditions.userRiskLevels) {
            $UserRiskLevels = ($Policy.conditions.userRiskLevels -join ";")
        }

        if ($Policy.conditions.signInRiskLevels) {
            $SignInRiskLevels = ($Policy.conditions.signInRiskLevels -join ";")
        }

        $Result = [PSCustomObject]@{

            PolicyName = $Policy.displayName
            PolicyId = $Policy.id
            State = $Policy.state

            CreatedDate = $Policy.createdDateTime
            ModifiedDate = $Policy.modifiedDateTime

            IncludeUsers = ($Policy.conditions.users.includeUsers -join ";")
            ExcludeUsers = ($Policy.conditions.users.excludeUsers -join ";")

            IncludeGroups = ($Policy.conditions.users.includeGroups -join ";")
            ExcludeGroups = ($Policy.conditions.users.excludeGroups -join ";")

            IncludeRoles = ($Policy.conditions.users.includeRoles -join ";")
            ExcludeRoles = ($Policy.conditions.users.excludeRoles -join ";")

            IncludeApplications = ($Policy.conditions.applications.includeApplications -join ";")
            ExcludeApplications = ($Policy.conditions.applications.excludeApplications -join ";")

            IncludeUserActions = ($Policy.conditions.applications.includeUserActions -join ";")

            AuthenticationContexts = ($Policy.conditions.applications.includeAuthenticationContextClassReferences -join ";")

            IncludeLocations = ($Policy.conditions.locations.includeLocations -join ";")
            ExcludeLocations = ($Policy.conditions.locations.excludeLocations -join ";")

            ClientAppTypes = ($Policy.conditions.clientAppTypes -join ";")

            UserRiskLevels = $UserRiskLevels
            SignInRiskLevels = $SignInRiskLevels

            GrantOperator = $Policy.grantControls.operator

            BuiltInControls = ($Policy.grantControls.builtInControls -join ";")
            CustomControls = ($Policy.grantControls.customAuthenticationFactors -join ";")

            AuthStrengthName = $AuthStrengthName
            AllowedCombinations = $AllowedCombinations

            AllowsSMS = if ($AllowedCombinations -match "sms") { "Yes" } else { "No" }
            AllowsVoice = if ($AllowedCombinations -match "voice") { "Yes" } else { "No" }
            AllowsFIDO2 = if ($AllowedCombinations -match "fido2") { "Yes" } else { "No" }
            AllowsWHFB = if ($AllowedCombinations -match "windowsHelloForBusiness") { "Yes" } else { "No" }

            SignInFrequencyEnabled = $SignInFrequencyEnabled
            SignInFrequencyValue = $SignInFrequencyValue
            SignInFrequencyType = $SignInFrequencyType

            TargetsAllUsers = if ($Policy.conditions.users.includeUsers -contains "All") { "Yes" } else { "No" }

            TargetsAllApps = if ($Policy.conditions.applications.includeApplications -contains "All") { "Yes" } else { "No" }

            HasUserExclusions = if (($Policy.conditions.users.excludeUsers).Count -gt 0) { "Yes" } else { "No" }

            HasAppExclusions = if (($Policy.conditions.applications.excludeApplications).Count -gt 0) { "Yes" } else { "No" }

            HasLocationExclusions = if (($Policy.conditions.locations.excludeLocations).Count -gt 0) { "Yes" } else { "No" }

            SourceFile = $_.Name
        }

        $Results += $Result
    }
    catch {
        Write-Warning "Failed: $($_.Name)"
        Write-Warning $_.Exception.Message
    }
}

$Results |
    Sort-Object PolicyName |
    Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8

Write-Host ""
Write-Host "Completed successfully."
Write-Host "Policies exported: $($Results.Count)"
Write-Host "CSV: $OutputCsv"
