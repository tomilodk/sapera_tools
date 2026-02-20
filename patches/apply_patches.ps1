# smart_apply.ps1
Add-Type -AssemblyName System.Windows.Forms
$browser = New-Object System.Windows.Forms.FolderBrowserDialog
$browser.Description = "Select the folder containing your .patch files"
if ($browser.ShowDialog() -ne "OK") { exit }
$sourcePath = $browser.SelectedPath

$patches = Get-ChildItem (Join-Path $sourcePath "*.patch") | Sort-Object Name

foreach ($patch in $patches) {
    $applied = $false
    Write-Host "--- Processing: $($patch.Name) ---" -ForegroundColor Cyan

    # Phase 1: Standard 3-way merge (Smartest)
    if (git am --3way --quiet $patch.FullName 2>$null) {
        Write-Host "Success: applied via git am (3-way)" -ForegroundColor Green
        $applied = $true
    } 
    else {
        git am --abort 2>$null
        
        # Phase 2: Reduced Context (Ignore 1 line of context)
        if (git apply -C1 --whitespace=fix $patch.FullName 2>$null) {
            Write-Host "Success: applied with -C1 (reduced context)" -ForegroundColor Yellow
            $applied = $true
        }
        # Phase 3: Zero Context (Just find the lines and change them)
        elseif (git apply -C0 --whitespace=fix $patch.FullName 2>$null) {
            Write-Host "Success: applied with -C0 (brute force lines)" -ForegroundColor Yellow
            $applied = $true
        }
        # Phase 4: Ignore Whitespace
        elseif (git apply --ignore-whitespace $patch.FullName 2>$null) {
            Write-Host "Success: applied with --ignore-whitespace" -ForegroundColor Yellow
            $applied = $true
        }

        # If Phases 2, 3, or 4 worked, we need to commit manually 
        # because 'git apply' (unlike 'git am') doesn't create a commit.
        if ($applied -and $null -eq (git status --porcelain)) {
             Write-Host "Patch applied but resulted in no changes (already applied?)." -ForegroundColor Gray
        }
        elseif ($applied) {
            # Extract the original commit message from the patch file
            $msg = Get-Content $patch.FullName | Select-String -Pattern "^Subject: \[PATCH\] (.*)" | Select-Object -First 1
            $commitMsg = if ($msg) { $msg.Matches.Groups[1].Value } else { "Applied patch $($patch.Name)" }
            
            git add -A
            git commit -m $commitMsg --no-verify --quiet
        }
    }

    if (-not $applied) {
        Write-Host "FAILURE: Could not apply $($patch.Name) using any fallback method." -ForegroundColor Red
        Write-Host "Resolve manually and run 'git am --continue' or skip this patch."
        break
    }
}