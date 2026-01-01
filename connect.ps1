# Connect to the first running Vast.ai instance
# This script automatically finds your first running instance and connects via SSH

Write-Host "🔍 Finding first running instance..." -ForegroundColor Cyan

$instances = vastai show instances --raw | ConvertFrom-Json
$runningInstance = $instances | Where-Object { $_.actual_status -eq "running" } | Select-Object -First 1

if ($null -eq $runningInstance) {
    Write-Host "❌ No running instances found" -ForegroundColor Red
    Write-Host "💡 Create one with: .\create-instance.ps1" -ForegroundColor Yellow
    exit 1
}

$instanceId = $runningInstance.id
$gpuName = $runningInstance.gpu_name
$price = $runningInstance.dph_total

Write-Host "✅ Found instance: ID=$instanceId, GPU=$gpuName, Price=`$$price/hr" -ForegroundColor Green
Write-Host "🔗 Connecting via SSH..." -ForegroundColor Cyan

# Get SSH URL and connect
$sshUrl = (vastai ssh-url $instanceId).Trim()

# Disable auto tmux on the remote instance
ssh -o StrictHostKeyChecking=no -o BatchMode=yes $sshUrl "touch ~/.no_auto_tmux"

# Connect using ssh-agent (no need to specify key)
ssh -o StrictHostKeyChecking=no $sshUrl
