# Cross-device bootstrap script for e:\Reels (Windows PowerShell 5.1+)
# Run from anywhere inside the repo:
#   powershell -ExecutionPolicy Bypass -File tools\setup.ps1
# Optional:
#   powershell -ExecutionPolicy Bypass -File tools\setup.ps1 -RunDoctor

param(
    [switch]$RunDoctor,
    [switch]$SkipNpm
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$Results = @()

function Add-Result($Name, $Ok, $Detail) {
    $script:Results += [PSCustomObject]@{
        Tool   = $Name
        Status = if ($Ok) { "OK" } else { "MISSING" }
        Detail = $Detail
    }
}

Write-Host "=== Reels Workspace Setup ($RepoRoot) ===" -ForegroundColor Cyan

# 1. Check required machine tools
$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
if ($nodeCmd) {
    $nodeVer = (node --version).Trim()
    $nodeMajor = [int]($nodeVer -replace '^v(\d+).*', '$1')
    Add-Result "Node.js (22+)" ($nodeMajor -ge 22) "$nodeVer ($($nodeCmd.Source))"
} else {
    Add-Result "Node.js (22+)" $false "Install Node.js LTS from https://nodejs.org/"
}

foreach ($bin in @("ffmpeg", "ffprobe", "zig", "blender")) {
    $c = Get-Command $bin -ErrorAction SilentlyContinue
    if ($c) {
        $ver = switch ($bin) {
            "ffmpeg"  { (ffmpeg -version 2>$null | Select-Object -First 1) }
            "ffprobe" { (ffprobe -version 2>$null | Select-Object -First 1) }
            "zig"     { "zig $(zig version 2>$null)" }
            "blender" { (blender --version 2>$null | Select-Object -First 1) }
        }
        Add-Result $bin $true "$ver"
    } else {
        $hint = switch ($bin) {
            "ffmpeg"  { "https://ffmpeg.org/download.html (full build with ffmpeg + ffprobe)" }
            "ffprobe" { "Included with full FFmpeg build" }
            "zig"     { "winget install --id zig.zig --exact (official: https://ziglang.org/download/)" }
            "blender" { "https://www.blender.org/download/ (5.0+ for studio/pass_through.py)" }
        }
        Add-Result $bin $false $hint
    }
}

# Python + numpy + opencv-python
$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if ($pyCmd) {
    try {
        $pyOut = python -c "import sys, numpy, cv2; print(f'Python {sys.version.split()[0]}, numpy {numpy.__version__}, cv2 {cv2.__version__}')" 2>&1
        if ($LASTEXITCODE -eq 0) {
            Add-Result "Python + QA libs" $true "$pyOut"
        } else {
            Add-Result "Python + QA libs" $false "Run: pip install numpy opencv-python ($pyOut)"
        }
    } catch {
        Add-Result "Python + QA libs" $false "Run: pip install numpy opencv-python"
    }
} else {
    Add-Result "Python + QA libs" $false "Install Python 3.12+ and run: pip install numpy opencv-python"
}

# Chrome or Edge
$browsers = @(
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
)
$foundBrowser = $browsers | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($foundBrowser) {
    Add-Result "Chrome / Edge" $true $foundBrowser
} else {
    Add-Result "Chrome / Edge" $false "Install Google Chrome or Microsoft Edge"
}

# 2. Install local Node dependencies (if node/npm available and not skipped)
if (-not $SkipNpm -and $nodeCmd) {
    # 2a. Root package.json (Remotion + Three.js + React Three Fiber)
    if (Test-Path (Join-Path $RepoRoot "package-lock.json")) {
        Write-Host "`n[1/3] Installing root dependencies (npm ci)..." -ForegroundColor Yellow
        Push-Location $RepoRoot
        npm ci --no-audit --no-fund
        $rootOk = ($LASTEXITCODE -eq 0)
        Pop-Location
        Add-Result "Root node_modules" $rootOk $(if ($rootOk) { "Installed from package-lock.json" } else { "npm ci failed" })
    }

    # 2b. Vertical 9:16 puppet studio (esbuild)
    $studioDir = Join-Path $RepoRoot "tools\puppets\studio"
    if (Test-Path (Join-Path $studioDir "package.json")) {
        Write-Host "`n[2/3] Installing studio puppet dependency (esbuild)..." -ForegroundColor Yellow
        Push-Location $studioDir
        if (Test-Path "package-lock.json") {
            npm ci --no-audit --no-fund
        } else {
            npm install --no-audit --no-fund
        }
        $studioOk = ($LASTEXITCODE -eq 0)
        Pop-Location
        Add-Result "Studio esbuild" $studioOk $(if ($studioOk) { "tools/puppets/studio/node_modules ready" } else { "npm install failed" })
    }

    # 2c. Tideframe isolated runtime (three@0.186.0 with SHA-256 verification)
    $tfDir = Join-Path $RepoRoot ".agents\skills\tideframe"
    if (Test-Path $tfDir) {
        Write-Host "`n[3/3] Verifying Tideframe runtime (three@0.186.0)..." -ForegroundColor Yellow
        $core = Join-Path $tfDir ".runtime\node_modules\three\build\three.core.js"
        $mod  = Join-Path $tfDir ".runtime\node_modules\three\build\three.module.js"
        $expCore = "9edde002b066a9a05676a6127f67735b62baf399bdea529f2f7e31657da769e6"
        $expMod  = "9052042d676cb0fdc1ddfefe193053f34b7ac0513a616fdac4535d49987812ea"

        $needTf = $true
        if ((Test-Path $core) -and (Test-Path $mod)) {
            $hCore = (Get-FileHash $core -Algorithm SHA256).Hash.ToLower()
            $hMod  = (Get-FileHash $mod  -Algorithm SHA256).Hash.ToLower()
            if (($hCore -eq $expCore) -and ($hMod -eq $expMod)) {
                $needTf = $false
            }
        }
        if ($needTf) {
            Push-Location $tfDir
            npm install --prefix .runtime --no-save --ignore-scripts --no-audit --no-fund three@0.186.0
            Pop-Location
        }
        if ((Test-Path $core) -and (Test-Path $mod)) {
            $hCore = (Get-FileHash $core -Algorithm SHA256).Hash.ToLower()
            $hMod  = (Get-FileHash $mod  -Algorithm SHA256).Hash.ToLower()
            $tfOk = (($hCore -eq $expCore) -and ($hMod -eq $expMod))
            Add-Result "Tideframe .runtime" $tfOk $(if ($tfOk) { "three@0.186.0 SHA-256 verified" } else { "SHA-256 mismatch!" })
        } else {
            Add-Result "Tideframe .runtime" $false "Failed to install three@0.186.0"
        }
    }
}

# Run Tideframe doctor whenever requested (works with or without -SkipNpm)
if ($RunDoctor -and $nodeCmd) {
    $tfDir = Join-Path $RepoRoot ".agents\skills\tideframe"
    if (Test-Path $tfDir) {
        Write-Host "`nRunning Tideframe doctor..." -ForegroundColor Yellow
        Push-Location $tfDir
        node scripts/make.mjs doctor
        $docOk = ($LASTEXITCODE -eq 0)
        Pop-Location
        Add-Result "Tideframe doctor" $docOk $(if ($docOk) { "WebGL 2 + first frame passed" } else { "doctor failed" })
    }
}

# 3. Check optional .env presence (never reads or prints secret values)
$envPath = Join-Path $RepoRoot ".env"
if (Test-Path $envPath) {
    $keys = (Get-Content $envPath | Where-Object { $_ -match '^[A-Za-z_][A-Za-z0-9_]*=' } | ForEach-Object { ($_ -split '=')[0] }) -join ', '
    Add-Result ".env (optional)" $true "Present (keys: $keys)"
} else {
    Add-Result ".env (optional)" $true "Absent (only needed for paid providers like Kie AI / ElevenLabs)"
}

Write-Host "`n=== Summary ===" -ForegroundColor Cyan
$Results | Format-Table -AutoSize

$missing = @($Results | Where-Object { $_.Status -ne "OK" })
if ($missing.Count -gt 0) {
    Write-Host "`n$($missing.Count) item(s) need attention above." -ForegroundColor Red
    exit 1
} else {
    Write-Host "`nAll tools and dependencies are ready!" -ForegroundColor Green
    exit 0
}
