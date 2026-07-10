# 轉換字幕為 MD 格式
# 使用方式: .\convert_to_md.ps1

$srtFiles = Get-ChildItem ".\subtitles\*.srt" -ErrorAction SilentlyContinue

if ($srtFiles.Count -eq 0) {
    Write-Host "找不到 SRT 檔案，請先執行 download_subtitles.ps1" -ForegroundColor Red
    exit 1
}

Write-Host "開始轉換..." -ForegroundColor Green
Write-Host "共 $($srtFiles.Count) 個檔案" -ForegroundColor Yellow

$count = 0
foreach ($file in $srtFiles) {
    $count++
    Write-Host "[$count/$($srtFiles.Count)] 轉換: $($file.Name)" -ForegroundColor Cyan
    
    try {
        $content = Get-Content $file.FullName -Raw -Encoding UTF8
        $lines = $content -split "`n"
        
        $mdContent = "# $($file.BaseName)`n`n"
        
        foreach ($line in $lines) {
            if ($line -match "^\d+$") {
                $mdContent += "`n## 片段 $line`n`n"
            } elseif ($line -match "-->") {
                $mdContent += "**$line**`n`n"
            } elseif ($line.Trim() -ne "") {
                $mdContent += "$line`n`n"
            }
        }
        
        $mdPath = $file.FullName -replace "\.srt$", ".md"
        $mdContent | Out-File $mdPath -Encoding UTF8
        
        Write-Host "  完成" -ForegroundColor Green
    } catch {
        Write-Host "  錯誤: $_" -ForegroundColor Red
    }
}

Write-Host "轉換完成！" -ForegroundColor Green
