$indexContent = [System.IO.File]::ReadAllText("index.html", [System.Text.Encoding]::UTF8)

# Find Header block in index.html
$startHeaderIndex = $indexContent.IndexOf("<!-- Header -->")
$mainTagIndex = $indexContent.IndexOf("<main>")

if ($startHeaderIndex -eq -1 -or $mainTagIndex -eq -1) {
    Write-Error "Could not find header or main tags in index.html"
    exit 1
}

$headerBlock = $indexContent.Substring($startHeaderIndex, $mainTagIndex - $startHeaderIndex)

$filesToUpdate = @(Get-ChildItem -Filter *.html | Where-Object { $_.Name -ne "index.html" -and $_.Name -ne "login.html" -and $_.Name -ne "register.html" -and $_.Name -ne "dashboard.html" }).Name

foreach ($file in $filesToUpdate) {
    if (Test-Path $file) {
        $content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
        
        $headerStart = $content.IndexOf("<!-- Header -->")
        if ($headerStart -eq -1) {
            $headerStart = $content.IndexOf("<header")
        }
        $mainStart = $content.IndexOf("<main>")
        
        if ($headerStart -ne -1 -and $mainStart -ne -1) {
            # Determine target href to activate
            $targetHref = $file
            if ($file -eq "service-details.html") { $targetHref = "services.html" }
            elseif ($file -eq "blog-details.html") { $targetHref = "blog.html" }

            # Modify header block to set active state for this specific file
            $localHeaderBlock = $headerBlock

            # 1. Remove active class from index.html links
            $localHeaderBlock = $localHeaderBlock -replace 'class="nav-link active"\s+href="index.html"', 'class="nav-link" href="index.html"'
            $localHeaderBlock = $localHeaderBlock -replace 'class="nav-link fs-5 py-2 active"\s+href="index.html"', 'class="nav-link fs-5 py-2" href="index.html"'

            # 2. Add active class to targetHref links
            $localHeaderBlock = $localHeaderBlock -replace "class=`"nav-link`"\s+href=`"$targetHref`"", "class=`"nav-link active`" href=`"$targetHref`""
            $localHeaderBlock = $localHeaderBlock -replace "class=`"nav-link fs-5 py-2`"\s+href=`"$targetHref`"", "class=`"nav-link fs-5 py-2 active`" href=`"$targetHref`""

            $newContent = $content.Substring(0, $headerStart) + $localHeaderBlock + $content.Substring($mainStart)
            [System.IO.File]::WriteAllText($file, $newContent, [System.Text.Encoding]::UTF8)
            Write-Host "Updated header (active link: $targetHref) in $file"
        } else {
            # Check for body tag if header doesn't exist
            $bodyStart = $content.IndexOf("<body>")
            $bodyStyleStart = $content.IndexOf("<body ")
            $targetIndex = -1
            
            if ($bodyStyleStart -ne -1) {
                $targetIndex = $content.IndexOf(">", $bodyStyleStart) + 1
            } elseif ($bodyStart -ne -1) {
                $targetIndex = $bodyStart + 6
            }
            
            if ($targetIndex -ne -1) {
                # Determine target href to activate
                $targetHref = $file
                if ($file -eq "service-details.html") { $targetHref = "services.html" }
                elseif ($file -eq "blog-details.html") { $targetHref = "blog.html" }

                # Modify header block to set active state for this specific file
                $localHeaderBlock = $headerBlock

                # 1. Remove active class from index.html links
                $localHeaderBlock = $localHeaderBlock -replace 'class="nav-link active"\s+href="index.html"', 'class="nav-link" href="index.html"'
                $localHeaderBlock = $localHeaderBlock -replace 'class="nav-link fs-5 py-2 active"\s+href="index.html"', 'class="nav-link fs-5 py-2" href="index.html"'

                # 2. Add active class to targetHref links
                $localHeaderBlock = $localHeaderBlock -replace "class=`"nav-link`"\s+href=`"$targetHref`"", "class=`"nav-link active`" href=`"$targetHref`""
                $localHeaderBlock = $localHeaderBlock -replace "class=`"nav-link fs-5 py-2`"\s+href=`"$targetHref`"", "class=`"nav-link fs-5 py-2 active`" href=`"$targetHref`""

                $newContent = $content.Substring(0, $targetIndex) + "`r`n" + $localHeaderBlock + "`r`n" + $content.Substring($targetIndex)
                [System.IO.File]::WriteAllText($file, $newContent, [System.Text.Encoding]::UTF8)
                Write-Host "Added header (active link: $targetHref) to $file"
            }
        }
    }
}
