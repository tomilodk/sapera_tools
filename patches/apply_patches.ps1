# force_apply.ps1
Add-Type -AssemblyName System.Windows.Forms
$browser = New-Object System.Windows.Forms.FolderBrowserDialog
$browser.Description = "Select the folder containing your .patch files"
if ($browser.ShowDialog() -ne "OK") { exit }
$sourcePath = $browser.SelectedPath

$patches = Get-ChildItem (Join-Path $sourcePath "*.patch") | Sort-Object Name

foreach ($patch in $patches) {
    Write-Host "`n>>> Processing: $($patch.Name)" -ForegroundColor Cyan
    
    # 1. Try to apply the patch ignoring whitespace and using 3-way fallback
    # We redirect 2>&1 to catch the "Checking patch" messages
    $output = git apply --ignore-whitespace --whitespace=fix --3way --verbose $patch.FullName 2>&1
    
    # 2. Check if the files actually changed on disk
    $status = git status --porcelain
    if ($null -ne $status) {
        Write-Host "Patch applied changes. Creating commit..." -ForegroundColor Green
        
        # Extract subject for the commit message
        $subjectLine = Get-Content $patch.FullName | Select-String -Pattern "^Subject: \[PATCH\] (.*)" | Select-Object -First 1
        $msg = if ($subjectLine) { $subjectLine.Matches.Groups[1].Value } else { "Applied $($patch.Name)" }
        
        git add -A
        git commit -m $msg --no-verify --quiet
    } 
    else {
        Write-Host "No changes detected. Patch might be empty or already applied." -ForegroundColor Yellow
        # If git apply failed silently, let's see the output
        $output | Out-String
    }
}