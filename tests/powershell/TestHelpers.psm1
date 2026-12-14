Set-StrictMode -Version Latest

$script:SyntheticScenarioIds = @(
    'SYN-SC001-01','SYN-SC001-02','SYN-SC001-03',
    'SYN-SC002-01','SYN-SC002-02','SYN-SC002-03',
    'SYN-SC003-01','SYN-SC003-02','SYN-SC003-03','SYN-SC003-04',
    'SYN-SC004-01','SYN-SC004-02','SYN-SC004-03',
    'SYN-SC005-01','SYN-SC005-02',
    'SYN-SC006-01','SYN-SC006-02','SYN-SC006-03','SYN-SC006-04','SYN-SC006-05',
    'SYN-SC007-01','SYN-SC007-02','SYN-SC007-03','SYN-SC007-04',
    'SYN-SC010-01','SYN-SC010-02','SYN-SC010-03','SYN-SC010-04','SYN-SC010-05','SYN-SC010-06','SYN-SC010-07',
    'SYN-SC011-01','SYN-SC011-02','SYN-SC011-03'
)

$script:FixtureRevision = 'synthesized-fixed-007-v1'

function Get-DmSyntheticScenarioInventory {
    <#
    .SYNOPSIS
    Returns the frozen 34-scenario synthetic acceptance inventory.
    #>
    [CmdletBinding()]
    param()
    [pscustomobject][ordered]@{
        revision = $script:FixtureRevision
        scenarios = [string[]]$script:SyntheticScenarioIds
    }
}

function New-DmSyntheticRunId {
    <#
    .SYNOPSIS
    Creates a unique synthetic run identity for a test invocation.
    #>
    [CmdletBinding()]
    param()
    'syn-run-' + [guid]::NewGuid().ToString('D')
}

function New-DmSyntheticContextFixture {
    <#
    .SYNOPSIS
    Creates a minimal disposable synthetic workflow context.
    .PARAMETER Vault
    Synthetic vault root.
    .PARAMETER Campaign
    Synthetic campaign identity.
    .PARAMETER Group
    Synthetic group identity.
    #>
    [CmdletBinding()]
    param(
        [string]$Vault = 'C:\synthetic-vault',
        [string]$Campaign = 'Synthetic Campaign',
        [string]$Group = 'Synthetic Group'
    )
    [pscustomobject][ordered]@{
        runId = New-DmSyntheticRunId
        vault = $Vault
        campaign = $Campaign
        group = $Group
        authorization = [pscustomobject][ordered]@{
            exactVault = $true
            dependenciesReady = $true
        }
    }
}

Export-ModuleMember -Function Get-DmSyntheticScenarioInventory, New-DmSyntheticRunId, New-DmSyntheticContextFixture
