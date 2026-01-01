# Vast.ai Instance Setup Guide

## Quick Start

### 1. Create a New Instance
Run the PowerShell script to automatically find and create an RTX 5090 instance in Europe:

```powershell
.\create-instance.ps1
```

This will:
- Search for the cheapest RTX 5090 under $0.5/hr in Europe
- Create the instance with ComfyUI
- Wait for it to be ready
- Clone your repository to `/workspace/download-models`

### 2. SSH into Your Instance

#### Option A: Using Vast.ai CLI (Recommended)
```powershell
# Get your instance ID
vastai show instances

# Get the SSH connection string
vastai ssh-url <INSTANCE_ID>

# Connect using the SSH URL
ssh $(vastai ssh-url <INSTANCE_ID>)
```

#### Option B: Direct SSH Connection
The script output will show you the SSH connection string, for example:
```powershell
ssh ssh://root@79.117.121.69:10216
```

Or in standard format:
```powershell
ssh -p 10216 root@79.117.121.69
```

#### Option C: Using SSH Config (Easiest)
Your SSH config already has a Vast.ai entry. To connect:
```powershell
ssh vastai
```

**Note:** This connects to the first instance. Update `~/.ssh/config` if you have multiple instances.

### 3. Working on the Instance

Once connected, your repository is located at:
```bash
cd /workspace/download-models
ls -la
```

## Managing Instances

### List All Instances
```powershell
vastai show instances
```

### Stop an Instance
```powershell
vastai stop instance <INSTANCE_ID>
```

### Start a Stopped Instance
```powershell
vastai start instance <INSTANCE_ID>
```

### Destroy an Instance (Deletes Data!)
```powershell
vastai destroy instance <INSTANCE_ID>
```

### Check Instance Logs
```powershell
vastai logs <INSTANCE_ID>
```

## SSH Key Setup

Your SSH key is located at:
- Private key: `C:\Users\Garg\.ssh\id_ed25519`
- Public key: `C:\Users\Garg\.ssh\id_ed25519.pub`

The public key has been added to your Vast.ai account for automatic authentication.

## Ports & Services

The instances are created with the following ports mapped:
- **1111**: Instance Portal
- **8080**: Jupyter Notebook
- **8188**: ComfyUI
- **8288**: API Wrapper
- **8384**: Syncthing

To access these services, you'll need to set up port forwarding when connecting via SSH:
```powershell
ssh -L 8080:localhost:8080 -L 8188:localhost:8188 $(vastai ssh-url <INSTANCE_ID>)
```

Then access in your browser:
- Jupyter: http://localhost:8080
- ComfyUI: http://localhost:8188

## Tips

### Always Check Your Balance
```powershell
vastai show user
```

### Search for Available Offers
```powershell
# Search for RTX 5090 in Europe under $0.5/hr
vastai search offers 'gpu_name=RTX_5090 dph_total<0.5 geolocation in [DE,FR,NL,BE,PL,CZ,AT,CH,IT,ES,SE,NO,DK,FI,UK,IE,PT]' -o 'dph_total+'
```

### Copy Files to/from Instance
```powershell
# Get the instance details for scp
vastai show instances

# Copy TO instance
scp -P <PORT> localfile.txt root@<HOST>:/workspace/

# Copy FROM instance
scp -P <PORT> root@<HOST>:/workspace/file.txt ./
```

## Troubleshooting

### SSH Connection Refused
The instance may still be loading. Wait a few minutes and try again.

### SSH Asks for Passphrase
Make sure you're using the correct SSH key:
```powershell
ssh -i C:\Users\Garg\.ssh\id_ed25519 $(vastai ssh-url <INSTANCE_ID>)
```

### Instance Not Ready
Check the status:
```powershell
vastai show instances
```

Wait for `actual_status` to show "running".
