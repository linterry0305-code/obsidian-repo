# pre-delete-confirm.ps1
# PreToolUse Hook：Claude 要執行刪除操作前，跳出 Windows 確認視窗

$raw = [Console]::In.ReadToEnd()
if (-not $raw -or $raw.Trim().Length -eq 0) { exit 0 }

try {
    $data = $raw | ConvertFrom-Json
} catch {
    exit 0
}

$tool_name  = $data.tool_name
$tool_input = $data.tool_input

$is_delete     = $false
$delete_target = ""

if ($tool_name -eq "Bash") {
    $cmd = $tool_input.command
    if ($cmd -match '\brm\b|\brmdir\b|\bdel\b') {
        $is_delete     = $true
        $delete_target = $cmd
    }
}
elseif ($tool_name -eq "PowerShell") {
    $cmd = $tool_input.command
    if ($cmd -match 'Remove-Item') {
        $is_delete     = $true
        $delete_target = $cmd
    }
}

if ($is_delete) {
    Add-Type -AssemblyName System.Windows.Forms
    $msg = "⚠️ Claude 要執行刪除操作：`n`n$delete_target`n`n確定要繼續嗎？"
    $result = [System.Windows.Forms.MessageBox]::Show(
        $msg,
        "刪除確認",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )

    if ($result -eq [System.Windows.Forms.DialogResult]::No) {
        Write-Output "使用者取消了刪除操作。"
        exit 2
    }
}

exit 0
