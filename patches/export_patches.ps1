# export_patches.ps1
Add-Type -AssemblyName System.Windows.Forms

$browser = New-Object System.Windows.Forms.FolderBrowserDialog
$browser.Description = "Select a folder to SAVE the patches"
$result = $browser.ShowDialog()

if ($result -ne "OK") { exit }
$targetPath = $browser.SelectedPath

$startCommit = "8d74f0fab854eaeeaa648693b7fb08fd8da8448a"
$commits = git log --reverse --format="%H" "$($startCommit)..HEAD" 2>$null

if ($null -eq $commits) {
    Write-Host "No commits found in range." -ForegroundColor Red
    exit
}

$count = 0
foreach ($hash in $commits) {
    $filename = Join-Path $targetPath ("{0:D4}.patch" -f $count)
    Write-Host "Exporting $hash to $filename"
    
    # We use --stdout and redirection to ensure specific numbering
    git format-patch -1 $hash --stdout > $filename
    $count++
}

Write-Host "`nSuccessfully exported $count patches to $targetPath" -ForegroundColor Green