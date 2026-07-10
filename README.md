# YouTube 字幕知識庫建構指南

本指南說明如何從 YouTube 頻道批量下載字幕，並將其轉換為可用於 AI 分析的知識庫。

## 前置需求

### 安裝 yt-dlp

```bash
pip install yt-dlp
```

### 系統需求

- Windows/macOS/Linux
- Python 3.6+
- 穩定的網路連線

## 工作流程

### 第一步：建立影片清單

建立一個文字檔，每行一個 YouTube 影片網址：

```markdown
# videos.md

https://www.youtube.com/watch?v=VIDEO_ID_1
https://www.youtube.com/watch?v=VIDEO_ID_2
https://www.youtube.com/watch?v=VIDEO_ID_3
```

### 第二步：建立下載腳本

建立 PowerShell 腳本 `download_subtitles.ps1`：

```powershell
$urls = Get-Content "videos.md" | Where-Object { $_ -match "youtube.com/watch" }
$outputDir = ".\subtitles"

foreach ($url in $urls) {
    $videoId = $url -replace ".*v=", ""
    Write-Host "Downloading: $videoId"
    
    yt-dlp --all-subs --sub-format srt --skip-download `
        -o "$outputDir\$videoId" $url
}
```

### 第三步：執行下載

```powershell
.\download_subtitles.ps1
```

### 第四步：轉換為 MD 格式

建立轉換腳本 `convert_to_md.ps1`：

```powershell
$srtFiles = Get-ChildItem ".\subtitles\*.srt"

foreach ($file in $srtFiles) {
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
    Write-Host "Converted: $($file.Name)"
}
```

### 第五步：執行轉換

```powershell
.\convert_to_md.ps1
```

## 檔案結構

```
knowledge-base/
├── README.md                 # 本文件
├── videos.md                 # 影片清單
├── download_subtitles.ps1    # 下載腳本
├── convert_to_md.ps1         # 轉換腳本
└── subtitles/
    ├── VIDEO_ID_1.zh-TW.md
    ├── VIDEO_ID_2.zh-TW.md
    └── ...
```

## 字幕語言代碼

| 代碼 | 說明 |
|------|------|
| zh-TW | 繁體中文（自動翻譯） |
| zh-Hant-zh-TW | 繁體中文（原始） |
| en | 英文 |
| ja | 日文 |

## 常見問題

### Q: 下載失敗怎麼辦？

```bash
# 更新 yt-dlp
yt-dlp --update

# 嘗試不同語言代碼
yt-dlp --all-subs --sub-format srt --skip-download -o "output" URL
```

### Q: 如何只下載特定語言？

```bash
yt-dlp --write-auto-sub --sub-lang "zh-TW" --sub-format srt --skip-download -o "output" URL
```

### Q: 如何下載整個播放清單？

```bash
yt-dlp --all-subs --sub-format srt --skip-download -o "output" PLAYLIST_URL
```

## 進階用法

### 批次下載多個頻道

建立 `channels.txt`：

```
https://www.youtube.com/@channel1
https://www.youtube.com/@channel2
```

### 自動取得頻道影片清單

```bash
# 取得頻道所有影片 ID
yt-dlp --flat-playlist --print id CHANNEL_URL
```

### 使用 AI 分析字幕

下載完成後，可將 MD 檔案用於：

1. **內容分析** - 分析影片主題和關鍵字
2. **搜尋引擎** - 建立全文搜尋
3. **摘要生成** - 使用 AI 生成影片摘要
4. **知識圖譜** - 建立概念關聯

## 注意事項

1. **版權問題** - 僅供個人合理使用
2. **下載速度** - 避免過於频繁的請求
3. **儲存空間** - 大量字幕可能需要可觀的空間
4. **字幕品質** - 自動字幕可能有錯誤

## 授權

本指南采用 MIT 授權條款。
