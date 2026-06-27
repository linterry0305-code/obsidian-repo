# 第二大腦 × Claude Code 設定包

用 Claude Code 打造個人第二大腦（Obsidian Vault）的完整設定範本。

## 包含什麼

```
├── CLAUDE.md              ← Obsidian Vault 專案層級指令（放到 Vault 根目錄）
├── global-CLAUDE.md       ← 全域 Claude 行為規則（放到 ~/.claude/CLAUDE.md）
├── settings.json          ← Claude Code 權限 + Hooks 設定（放到 ~/.claude/settings.json）
└── hooks/
    ├── pre-delete-confirm.ps1   ← 刪除操作跳出確認視窗
    ├── post-test-run.ps1        ← 修改程式碼後自動執行測試
    └── stop-notify.ps1          ← 任務完成時跳出 Windows 通知
```

## 安裝步驟

### 1. 安裝 Claude Code
```
npm install -g @anthropic-ai/claude-code
```

### 2. 部署全域設定
```powershell
# 複製全域 CLAUDE.md
Copy-Item global-CLAUDE.md "$env:USERPROFILE\.claude\CLAUDE.md"

# 複製 settings.json
Copy-Item settings.json "$env:USERPROFILE\.claude\settings.json"

# 複製 hooks
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\hooks"
Copy-Item hooks\*.ps1 "$env:USERPROFILE\.claude\hooks\"
```

### 3. 部署 Obsidian Vault 設定
```powershell
# 將 CLAUDE.md 放到你的 Obsidian Vault 根目錄
Copy-Item CLAUDE.md "G:\你的Vault路徑\CLAUDE.md"
```

### 4. 修改個人設定
打開 `CLAUDE.md`，將以下內容改成你自己的：
- 個人背景（職業、教學對象等）
- Vault 路徑

## 功能說明

### Hooks 自動化
| Hook | 觸發時機 | 功能 |
|------|----------|------|
| `pre-delete-confirm.ps1` | Claude 要執行刪除前 | 跳出視窗讓你確認 |
| `post-test-run.ps1` | Claude 修改 .py/.js/.ts 後 | 自動偵測並執行專案測試 |
| `stop-notify.ps1` | 對話結束時 | Windows Toast 通知「任務完成」 |

### CLAUDE.md 第二大腦規則
- **資料夾規則**：各類內容自動存到對應資料夾（wiki/、raw/cases/、每日筆記/ 等）
- **救護案例紀錄流程**：說「幫我記錄這次勤務」就能結構化記錄案例
- **Inbox 整理流程**：說「整理 inbox」就能批次整理未分類素材

> 這套設定以院前救護教師的使用情境為範本，你可以依照自己的需求修改 CLAUDE.md 的角色設定與資料夾結構。

## 需求
- Windows 11（hooks 使用 PowerShell + Windows.Forms/WinRT）
- Claude Code CLI
- Obsidian（選用，但強烈建議）
