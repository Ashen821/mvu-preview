# MVu 预览站

《安姆大陆》角色卡两套机制界面的**静态预览站**，供远程查看最新效果。

页面全部是单文件、纯前端 HTML，不依赖任何外部资源或账号系统。

| 页面 | 地址（部署后） | 说明 |
| :--- | :--- | :--- |
| 首页 | `https://ashen821.github.io/mvu-preview/` | 入口，显示最后更新时间 |
| 战斗与检定控制台 | `.../dice-console.html` | 由主项目 `preview_dice_console.html` 复制而来 |
| 法表速查悬浮球 | `.../spellbook.html` | 由主项目 `preview_spellbook.html` 复制而来 |

---

## 日常更新（作者自己用）

1. 在主项目里改好预览页（或重新生成 `preview_dice_console.html` / `preview_spellbook.html`）。
2. 双击本文件夹里的 **`发布新版.bat`**。
   - 它会自动把两个页面复制过来、写一份 `version.json`（首页显示“最后更新”用）、提交并推送到 GitHub。
3. 等 1~2 分钟让 GitHub Pages 构建完成，让对方直接按 F5 刷新即可，不用再发文件。

> 首次推送会弹出 GitHub 登录窗口，用浏览器授权一次就行，之后会记住，不用重复登录。
> 如果提示“还没有设置远程仓库 origin”，说明第一次上传（见下一节）还没做完。

## 第一次上传（只需做一次）

> 已于 2026-12-02 完成（仓库 Ashen821/mvu-preview），本节保留作换电脑时的参考。

1. 浏览器登录 GitHub → 右上角 **+** → **New repository**：
   - Repository name 填 `mvu-preview`
   - 可见性选 **Public**（GitHub Pages 免费版必须公开）
   - **不要**勾选 Add a README / .gitignore / license，直接 **Create repository**
2. 打开 PowerShell，依次执行（把 `<用户名>` 换成你的 GitHub 用户名）：

   ```powershell
   cd "F:\WorkSpace\MVu预览站"
   git remote add origin https://github.com/Ashen821/mvu-preview.git
   git push -u origin main
   ```

   - 首次推送会 pop 出登录窗口（Git Credential Manager），点 “Sign in with your browser” 按提示授权；**不会在这里让你输密码**。
3. 回到 GitHub 仓库页面 → **Settings** → 左侧 **Pages**：
   - Source 选 **Deploy from a branch**
   - Branch 选 **main**，目录选 **/(root)**  然后 **Save**
4. 等 1 分钟左右刷新该页面，顶部会出现站点地址：
   `https://ashen821.github.io/mvu-preview/`
5. 把首页链接发给朋友即可。

## 注意

- 这个仓库是**公开**的，只放两个演示页。**不要**把卡片工程、世界书、设定稿、存档拷进来。
- 页面里如果含有不想外传的设定，先自己评估再公开。
- 改主项目路径后，记得同步修改 `publish.ps1` 顶部的 `$projectRoot`。
