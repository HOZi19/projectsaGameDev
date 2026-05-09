# Verify Cleanup Script
# Checks if all problematic files have been removed

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  Cleanup Verification Script" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

$projectPath = "c:\Users\kenfr\OneDrive\Documents\gamedev-update-5-2-26"

# Check for ._* files
Write-Host "Checking for macOS metadata files (._*)..." -ForegroundColor Yellow
$metadataFiles = Get-ChildItem -Path $projectPath -Recurse -Filter "._*" -File -ErrorAction SilentlyContinue
if ($metadataFiles.Count -eq 0) {
    Write-Host "✓ No metadata files found - CLEAN!" -ForegroundColor Green
} else {
    Write-Host "✗ Found $($metadataFiles.Count) metadata files still present" -ForegroundColor Red
    $metadataFiles | Select-Object -First 5 | ForEach-Object { Write-Host "  - $($_.FullName)" -ForegroundColor Red }
}

Write-Host ""

# Check for __MACOSX folder
Write-Host "Checking for __MACOSX folder..." -ForegroundColor Yellow
$macosxFolder = Get-ChildItem -Path $projectPath -Recurse -Filter "__MACOSX" -Directory -ErrorAction SilentlyContinue
if ($macosxFolder.Count -eq 0) {
    Write-Host "✓ No __MACOSX folder found - CLEAN!" -ForegroundColor Green
} else {
    Write-Host "✗ Found __MACOSX folder(s)" -ForegroundColor Red
    $macosxFolder | ForEach-Object { Write-Host "  - $($_.FullName)" -ForegroundColor Red }
}

Write-Host ""

# Check for Game-Development-Final-Project-main folder
Write-Host "Checking for duplicate project folder..." -ForegroundColor Yellow
$duplicateFolder = Test-Path "$projectPath\Game-Development-Final-Project-main"
if (-not $duplicateFolder) {
    Write-Host "✓ No duplicate folder found - CLEAN!" -ForegroundColor Green
} else {
    Write-Host "✗ Duplicate folder still exists" -ForegroundColor Red
}

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  Verification Complete" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next step: Restart Godot to clear error cache" -ForegroundColor Yellow
Write-Host ""
