# apply_patches.ps1
Add-Type -AssemblyName System.Windows.Forms

$browser = New-Object System.Windows.Forms.FolderBrowserDialog
$browser.Description = "Select the folder containing your .patch files"
$result = $browser.ShowDialog()

if ($result -ne "OK") { exit }
$sourcePath = $browser.SelectedPath

# Find and sort patches by name (0000 -> 0001 etc)
$patches = Get-ChildItem (Join-Path $sourcePath "*.patch") | Sort-Object Name

if ($null -eq $patches) {
    Write-Host "No .patch files found in $sourcePath" -ForegroundColor Yellow
    exit
}

foreach ($patch in $patches) {
    Write-Host "Applying: $($patch.Name)" -ForegroundColor Cyan
    
    # Apply using git am
    git am $patch.FullName
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Conflict or Error in $($patch.Name). Script halted." -ForegroundColor Red
        Write-Host "Resolve the issue and use 'git am --continue' or 'git am --abort'."
        break
    }
}

Write-Host "`nFinished applying patches from $sourcePath" -ForegroundColor Green