<#
  MVu 预览站 · 一键发布新版

  作用：把主项目里最新的两个预览页复制到本站 -> 生成版本记录 -> 提交 -> 推送到 GitHub。
  用法：双击「发布新版.bat」；
        或在 PowerShell 里运行：pwsh -ExecutionPolicy Bypass -File .\publish.ps1
#>

$ErrorActionPreference = 'Stop'

# ===== 配置：主项目文件夹（换了位置就改这一行）=====
$projectRoot = 'F:\WorkSpace\角色卡MVu项目 - 主项目'

$siteRoot = $PSScriptRoot
Set-Location -LiteralPath $siteRoot

function Stop-WithError([string]$message) {
    Write-Host ''
    Write-Host "[失败] $message" -ForegroundColor Red
    exit 1
}

Write-Host ''
Write-Host '== 发布 MVu 预览站 ==' -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath $projectRoot)) {
    Stop-WithError "找不到主项目文件夹：$projectRoot"
}

$pages = @(
    [pscustomobject]@{
        Title  = '战斗与检定控制台'
        Source = Join-Path $projectRoot 'preview_dice_console.html'
        Target = Join-Path $siteRoot 'dice-console.html'
    },
    [pscustomobject]@{
        Title  = '法表速查悬浮球'
        Source = Join-Path $projectRoot 'preview_spellbook.html'
        Target = Join-Path $siteRoot 'spellbook.html'
    }
)

foreach ($page in $pages) {
    if (-not (Test-Path -LiteralPath $page.Source)) {
        Stop-WithError "找不到源文件：$($page.Source)"
    }
}

$now = Get-Date
foreach ($page in $pages) {
    Copy-Item -LiteralPath $page.Source -Destination $page.Target -Force
    Write-Host ("  已复制：{0}" -f $page.Title) -ForegroundColor Green
}

# 首页「最后更新」读取的就是这个文件
$version = [ordered]@{
    publishedAt = $now.ToString('yyyy-MM-dd HH:mm')
    summary     = '两个预览页已同步'
}
$json = $version | ConvertTo-Json
[System.IO.File]::WriteAllText((Join-Path $siteRoot 'version.json'), $json, (New-Object System.Text.UTF8Encoding($false)))

# ---- 提交到本地仓库 ----
git add -A
if ($LASTEXITCODE -ne 0) {
    Stop-WithError 'git add 失败：仓库可能被其他窗口占用（例如另一个提交正在进行），关掉后重试。'
}
$pending = @(git status --porcelain)
if ($pending.Count -eq 0) {
    Write-Host ''
    Write-Host '页面内容没有变化，本次不需要发布。' -ForegroundColor Yellow
    exit 0
}

git commit -q -m ("publish: " + $now.ToString('yyyy-MM-dd HH:mm'))
if ($LASTEXITCODE -ne 0) {
    Stop-WithError 'git commit 失败，可在 PowerShell 里手动运行本脚本查看完整报错。'
}

# ---- 推送到 GitHub ----
$remote = $null
try { $remote = (git remote get-url origin 2>$null) } catch { $remote = $null }
if (-not $remote) {
    Write-Host ''
    Write-Host '[提醒] 还没设置远程仓库 origin，改动只提交到了本地。' -ForegroundColor Yellow
    Write-Host '       先按 README.md 的「第一次上传」执行 git remote add，再运行本脚本。' -ForegroundColor Yellow
    exit 1
}

Write-Host ''
Write-Host '正在上传到 GitHub（首次会弹出浏览器登录，按提示授权一次即可）...' -ForegroundColor Cyan
git push origin HEAD:main
if ($LASTEXITCODE -ne 0) {
    Stop-WithError '上传失败：多半是没登录 GitHub，或网络/代理问题（详细原因见上方 Git 输出）。'
}

Write-Host ''
Write-Host '发布完成！等 1 分钟左右 GitHub Pages 构建好，对方刷新页面就能看到新版。' -ForegroundColor Green
