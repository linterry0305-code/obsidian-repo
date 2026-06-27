# stop-notify.ps1
# Stop Hook：只有 Claude 這次真的有「做事」（用了工具）才跳通知

$raw = [Console]::In.ReadToEnd()
$did_work = $false

try {
    $data = $raw | ConvertFrom-Json
    $transcript_path = $data.transcript_path

    if ($transcript_path -and (Test-Path $transcript_path)) {
        $lines = Get-Content $transcript_path -Encoding UTF8 -Tail 100

        foreach ($line in $lines) {
            if (-not $line -or $line.Trim().Length -eq 0) { continue }
            try {
                $msg = $line | ConvertFrom-Json

                $content = $null
                if ($msg.type -eq "assistant" -and $msg.message) {
                    $content = $msg.message.content
                } elseif ($msg.role -eq "assistant") {
                    $content = $msg.content
                }

                if ($content -is [array]) {
                    foreach ($block in $content) {
                        if ($block.type -eq "tool_use") {
                            $did_work = $true
                            break
                        }
                    }
                }

                if ($did_work) { break }
            } catch {}
        }
    }
} catch {}

if (-not $did_work) { exit 0 }

try {
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null

    $template = @"
<toast>
    <visual>
        <binding template="ToastGeneric">
            <text>✅ Claude Code 任務完成</text>
            <text>可以回來看結果了！</text>
        </binding>
    </visual>
</toast>
"@

    $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
    $xml.LoadXml($template)
    $toast = New-Object Windows.UI.Notifications.ToastNotification $xml
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("Claude Code").Show($toast)
} catch {}

exit 0
