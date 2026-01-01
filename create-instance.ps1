# Create a new Vast.ai instance with ComfyUI template
# Automatically finds the cheapest RTX 5090 under $0.5/hr

Write-Host "🔍 Searching for cheapest RTX 5090 in Europe under `$0.5/hr..." -ForegroundColor Cyan

# Search for RTX 5090 offers in Europe, filter by price, and sort by cheapest first
$searchResults = vastai search offers 'gpu_name=RTX_5090 dph_total<0.5 geolocation in [DE,FR,NL,BE,PL,CZ,AT,CH,IT,ES,SE,NO,DK,FI,UK,IE,PT]' -o 'dph_total+' --raw | ConvertFrom-Json

if ($searchResults.Count -eq 0) {
    Write-Host "❌ No RTX 5090 offers found in Europe under `$0.5/hr" -ForegroundColor Red
    exit 1
}

$OFFER_ID = $searchResults[0].id
$PRICE = $searchResults[0].dph_total
$GPU_COUNT = $searchResults[0].num_gpus

Write-Host "✅ Found offer: ID=$OFFER_ID, Price=`$$PRICE/hr, GPUs=$GPU_COUNT" -ForegroundColor Green
Write-Host "🚀 Creating instance..." -ForegroundColor Cyan

$createResult = vastai create instance $OFFER_ID `
  --image vastai/comfy:@vastai-automatic-tag `
  --env '-p 1111:1111 -p 8080:8080 -p 8384:8384 -p 72299:72299 -p 8188:8188 -p 8288:8288 -e COMFYUI_VERSION=latest -e COMFYUI_ARGS="--disable-auto-launch --port 18188 --enable-cors-header --disable-xformers" -e COMFYUI_API_BASE=http://localhost:18188 -e PROVISIONING_SCRIPT=https://raw.githubusercontent.com/vast-ai/base-image/refs/heads/main/derivatives/pytorch/derivatives/comfyui/provisioning_scripts/default.sh -e PORTAL_CONFIG="localhost:1111:11111:/:Instance Portal|localhost:8188:18188:/:ComfyUI|localhost:8288:18288:/docs:API Wrapper|localhost:8188:18188:/:ComfyUI|localhost:8080:18080:/:Jupyter|localhost:8080:8080:/terminals/1:Jupyter Terminal|localhost:8384:18384:/:Syncthing" -e OPEN_BUTTON_PORT=1111 -e JUPYTER_DIR=/ -e DATA_DIRECTORY=/workspace/ -e OPEN_BUTTON_TOKEN=1' `
  --onstart-cmd 'entrypoint.sh' `
  --disk 100 `
  --jupyter `
  --ssh `
  --direct `
  --raw

$result = $createResult | ConvertFrom-Json
$INSTANCE_ID = $result.new_contract

Write-Host "✅ Instance created: ID=$INSTANCE_ID" -ForegroundColor Green
Write-Host "⏳ Waiting for instance to become ready..." -ForegroundColor Yellow

# Wait for instance to be running and ready
$maxAttempts = 60
$attempt = 0
$isReady = $false

while ($attempt -lt $maxAttempts -and -not $isReady) {
    Start-Sleep -Seconds 10
    $attempt++
    
    $instance = vastai show instances --raw | ConvertFrom-Json | Where-Object { $_.id -eq $INSTANCE_ID }
    
    if ($instance.actual_status -eq "running") {
        Write-Host "✅ Instance is running!" -ForegroundColor Green
        $isReady = $true
    } else {
        Write-Host "  Status: $($instance.actual_status) (attempt $attempt/$maxAttempts)" -ForegroundColor Gray
    }
}

if (-not $isReady) {
    Write-Host "❌ Instance did not become ready within 10 minutes" -ForegroundColor Red
    exit 1
}

# Wait a bit more for SSH to be fully ready
Write-Host "⏳ Waiting for SSH to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Clone the repository using SSH
Write-Host "📦 Cloning repository..." -ForegroundColor Cyan
$sshUrl = (vastai ssh-url $INSTANCE_ID).Trim()
Write-Host "  SSH URL: $sshUrl" -ForegroundColor Gray

# Try to clone the repository (using ssh-agent)
$cloneResult = & ssh -o StrictHostKeyChecking=no -o BatchMode=yes $sshUrl "cd /workspace && git clone https://github.com/jerstadgeirivar-gmail/download-models/" 2>&1



if ($LASTEXITCODE -eq 0) {
    Write-Host "🎉 Instance ready! Repository cloned to /workspace/download-models" -ForegroundColor Green
} else {
    Write-Host "⚠️  Git clone may have failed. You can try manually: ssh $sshUrl" -ForegroundColor Yellow
    Write-Host "  Error: $cloneResult" -ForegroundColor Gray
}

Write-Host "🔗 SSH connection: ssh $sshUrl" -ForegroundColor Cyan
