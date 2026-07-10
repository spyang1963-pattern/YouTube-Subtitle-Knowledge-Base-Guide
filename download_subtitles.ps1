# 下載字幕腳本
# 使用方式: .\download_subtitles.ps1

$urls = Get-Content "videos.md" | Where-Object { $_ -match "youtube.com/watch" }
$outputDir = ".\subtitles"

# 建立輸出目錄
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force
}

Write-Host "開始下載字幕..." -ForegroundColor Green
Write-Host "共 $($urls.Count) 個影片" -ForegroundColor Yellow

$count = 0
foreach ($url in $urls) {
    $count++
    $videoId = $url -replace ".*v=", ""
    Write-Host "[$count/$($urls.Count)] 下載: $videoId" -ForegroundColor Cyan
    
    try {
        yt-dlp --all-subs --sub-format srt --skip-download `
            -o "$outputDir\$videoId" $url 2>&1 | Out-Null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  成功" -ForegroundColor Green
        } else {
            Write-Host "  失敗或無字幕" -ForegroundColor Red
        }
    } catch {
        Write-Host "  錯誤: $_" -ForegroundColor Red
    }
}

Write-Host "下載完成！" -ForegroundColor Green
