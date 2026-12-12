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

# 校验主项目预览页是否为最新构建产物
Push-Location -LiteralPath $projectRoot
try {
    python build_preview.py --check
    if ($LASTEXITCODE -ne 0) {
        Stop-WithError '主项目 preview_dice_console.html 不是最新构建产物，请先运行 python build_preview.py（或 python tools/check_all.py --build）。'
    }
} finally {
    Pop-Location
}

$now = Get-Date
foreach ($page in $pages) {
    Copy-Item -LiteralPath $page.Source -Destination $page.Target -Force
    Write-Host ("  已复制：{0}" -f $page.Title) -ForegroundColor Green
}

# 仅当页面确实有变化时才更新 version.json，避免每次无改动也生成空提交
$pageChanges = @(git status --porcelain -- dice-console.html spellbook.html index.html)
if ($pageChanges.Count -gt 0) {
    $version = [ordered]@{
        publishedAt = $now.ToString('yyyy-MM-dd HH:mm')
        summary     = '两个预览页已同步'
    }
    $json = $version | ConvertTo-Json
    [System.IO.File]::WriteAllText((Join-Path $siteRoot 'version.json'), $json, (New-Object System.Text.UTF8Encoding($false)))
}

# ---- 提交到本地仓库 ----
git add -- dice-console.html spellbook.html index.html version.json
if ($LASTEXITCODE -ne 0) {
    Stop-WithError 'git add 失败：仓库可能被其他窗口占用（例如另一个提交正在进行），关掉后重试。'
}
$pending = @(git status --porcelain -- dice-console.html spellbook.html index.html version.json)
if ($pending.Count -gt 0) {
    git commit -q -m ("publish: " + $now.ToString('yyyy-MM-dd HH:mm'))
    if ($LASTEXITCODE -ne 0) {
        Stop-WithError 'git commit 失败，可在 PowerShell 里手动运行本脚本查看完整报错。'
    }
} else {
    Write-Host ''
    Write-Host '页面内容没有变化，继续检查是否有上次没传成功的提交...' -ForegroundColor Yellow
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
Write-Host '检查远端有没有新提交...' -ForegroundColor Cyan
git fetch origin 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Stop-WithError '连不上 GitHub（网络或代理问题）。改动已提交到本地，恢复网络后重跑本脚本即可补传。'
}

$behindText = @(git rev-list --count 'HEAD..origin/main')
if ($behindText.Count -gt 0 -and [int]$behindText[0] -gt 0) {
    Write-Host ("远端有 {0} 个新提交，先自动合并（例如有人在网页上改过 README 之类）..." -f $behindText[0]) -ForegroundColor Yellow
    git pull --rebase origin main
    if ($LASTEXITCODE -ne 0) {
        git rebase --abort 2>$null
        Stop-WithError '远端改动和本次发布撞车了，已自动撤销合并。请把这段报错发给维护者处理。'
    }
}

Write-Host ''
Write-Host '正在上传到 GitHub（首次会弹出浏览器登录，按提示授权一次即可）...' -ForegroundColor Cyan
git push origin HEAD:main
if ($LASTEXITCODE -ne 0) {
    Stop-WithError '上传失败：多半是没登录 GitHub，或网络/代理问题（详细原因见上方 Git 输出）。'
}

Write-Host ''
Write-Host '发布完成！等 1 分钟左右 GitHub Pages 构建好，对方刷新页面就能看到新版。' -ForegroundColor Green
