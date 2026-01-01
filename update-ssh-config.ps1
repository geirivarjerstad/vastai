# Update SSH config with current running Vast.ai instance
# This allows you to connect via "ssh vastai" from anywhere, including VS Code Remote-SSH

Write-Host "🔍 Finding first running instance..." -ForegroundColor Cyan

$instances = c:/Slett/vastai/.venv/Scripts/vastai.exe show instances --raw | ConvertFrom-Json
$runningInstance = $instances | Where-Object { $_.actual_status -eq "running" } | Select-Object -First 1

if ($null -eq $runningInstance) {
    Write-Host "❌ No running instances found" -ForegroundColor Red
    exit 1
}

$sshHost = $runningInstance.ssh_host
$sshPort = $runningInstance.ssh_port
$instanceId = $runningInstance.id

Write-Host "✅ Found instance: ID=$instanceId" -ForegroundColor Green
Write-Host "📝 Getting SSH URL..." -ForegroundColor Cyan

# Get the direct SSH URL
$sshUrl = (vastai ssh-url $instanceId).Trim()

# Parse the SSH URL to extract hostname and port
# Format: ssh://root@hostname:port or similar
if ($sshUrl -match "ssh://root@([^:]+):(\d+)") {
    $directHost = $matches[1]
    $directPort = $matches[2]
} elseif ($sshUrl -match "root@([^:]+)\s+-p\s+(\d+)") {
    $directHost = $matches[1]
    $directPort = $matches[2]
} else {
    Write-Host "⚠️  Could not parse SSH URL: $sshUrl" -ForegroundColor Yellow
    Write-Host "Using proxy connection instead..." -ForegroundColor Gray
    $directHost = $sshHost
    $directPort = $sshPort
}

Write-Host "  Direct connection: $directHost`:$directPort" -ForegroundColor Gray
Write-Host "📝 Updating SSH config..." -ForegroundColor Cyan

# Read existing config
$configPath = "$env:USERPROFILE\.ssh\config"
$configContent = Get-Content $configPath -Raw

# Replace the vastai host section
$newVastaiConfig = @"
Host vastai
  HostName $directHost
  User root
  Port $directPort
  LocalForward 8080 localhost:8080
  LocalForward 8188 localhost:8188
  IdentityFile C:\Users\Garg\.ssh\id_ed25519
  StrictHostKeyChecking no
"@

# Use regex to replace the vastai section
if ($configContent -match "(?ms)Host vastai.*?(?=\r?\nHost\s|\z)") {
    $configContent = $configContent -replace "(?ms)Host vastai.*?(?=\r?\nHost\s|\z)", "$newVastaiConfig`r`n"
} else {
    # Append if not found
    $configContent += "`r`n$newVastaiConfig`r`n"
}

# Write back to file
$configContent | Set-Content -Path $configPath -NoNewline

Write-Host "✅ SSH config updated!" -ForegroundColor Green
Write-Host "🔗 Connect with: ssh vastai" -ForegroundColor Cyan
Write-Host "💻 Or use VS Code Remote-SSH and select 'vastai' host" -ForegroundColor Cyan
