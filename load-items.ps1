# Load items from JSON and create them
$BaseUrl = "http://localhost:8080"
$jsonFile = "items.json"

Write-Host "`n>>> Loading items from $jsonFile..." -ForegroundColor Cyan

$items = Get-Content $jsonFile | ConvertFrom-Json

Write-Host "Found $($items.Count) items to create`n"

$success = 0
$failed = 0

foreach ($item in $items) {
    $url = "$BaseUrl/rest/items/$($item.name)"
    $body = $item | ConvertTo-Json
    
    Write-Host -NoNewline "Creating $($item.name)... "
    
    try {
        # Try PUT first
        $result = Invoke-RestMethod -Uri $url -Method Put `
            -ContentType "application/json" `
            -Body $body -ErrorAction Stop
        Write-Host "OK" -ForegroundColor Green
        $success++
    }
    catch {
        # Try POST if PUT fails
        try {
            $result = Invoke-RestMethod -Uri "$BaseUrl/rest/items" -Method Post `
                -ContentType "application/json" `
                -Body $body -ErrorAction Stop
            Write-Host "OK (POST)" -ForegroundColor Green
            $success++
        }
        catch {
            Write-Host "FAILED" -ForegroundColor Red
            $failed++
        }
    }
}

Write-Host "`nResult: $success OK, $failed FAILED" -ForegroundColor Yellow
Write-Host "Check items at: $BaseUrl/settings/items`n"
