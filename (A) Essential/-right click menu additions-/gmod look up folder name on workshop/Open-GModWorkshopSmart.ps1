param(
    [string]$ItemPath
)

if ([string]::IsNullOrWhiteSpace($ItemPath)) {
    exit
}

if (-not (Test-Path -LiteralPath $ItemPath)) {
    exit
}

$QueueFile = Join-Path $env:TEMP "GModWorkshopItems_Queue.txt"
$LockFile  = Join-Path $env:TEMP "GModWorkshopItems_Queue.lock"

Add-Content -LiteralPath $QueueFile -Value $ItemPath -Encoding UTF8

Start-Sleep -Milliseconds 900

try {
    New-Item -Path $LockFile -ItemType File -ErrorAction Stop | Out-Null
}
catch {
    exit
}

try {
    Start-Sleep -Milliseconds 500

    if (-not (Test-Path -LiteralPath $QueueFile)) {
        exit
    }

    $ItemPaths = Get-Content -LiteralPath $QueueFile -Encoding UTF8 | Where-Object {
        -not [string]::IsNullOrWhiteSpace($_)
    } | Select-Object -Unique

    Remove-Item -LiteralPath $QueueFile -Force -ErrorAction SilentlyContinue

    foreach ($Path in $ItemPaths) {
        if (-not (Test-Path -LiteralPath $Path)) {
            continue
        }

        $Name = Split-Path -Path $Path -Leaf

        # Remove your marker prefixes
        $CleanName = $Name
        $CleanName = $CleanName -replace '^\[empty\]', ''
        $CleanName = $CleanName -replace '^\[extracted gma-folder now empty\]', ''
        $CleanName = $CleanName -replace '^\[has gma-but also other files\]', ''
        $CleanName = $CleanName -replace '^\[copied loose addon-folder\]', ''

        # Works on:
        # 104605841
        # 104605841_More Post Processing Effects.gma
        # [empty]104605841
        # [has gma-but also other files]104605841
        if ($CleanName -match '\d+') {
            $ID = $Matches[0]
            Start-Process "https://steamcommunity.com/sharedfiles/filedetails/?id=$ID"
            Start-Sleep -Milliseconds 300
        }
    }
}
finally {
    Remove-Item -LiteralPath $LockFile -Force -ErrorAction SilentlyContinue
}