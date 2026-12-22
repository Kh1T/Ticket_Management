param(
    [string]$Container = "mysql-phpmyadmin-mysql",
    [string]$RootPassword = "root"
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$files = @("01_schema.sql", "02_seed_data.sql")

foreach ($file in $files) {
    $path = Join-Path $scriptDir $file
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing SQL file: $path"
    }

    Write-Host "Running $file against container '$Container'..."
    Get-Content -LiteralPath $path -Raw | docker exec -i -e "MYSQL_PWD=$RootPassword" $Container mysql -uroot --default-character-set=utf8mb4
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to execute $file (exit code $LASTEXITCODE)"
    }
}

Write-Host "Database initialized and seeded successfully."
