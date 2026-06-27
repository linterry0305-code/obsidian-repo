# post-test-run.ps1
# PostToolUse Hook：Claude 修改程式碼後，自動偵測並執行測試

$raw = [Console]::In.ReadToEnd()
if (-not $raw -or $raw.Trim().Length -eq 0) { exit 0 }

try {
    $data = $raw | ConvertFrom-Json
} catch {
    exit 0
}

$tool_name  = $data.tool_name
$tool_input = $data.tool_input

if ($tool_name -notin @("Edit", "Write")) { exit 0 }

$file_path = $tool_input.file_path
if (-not $file_path) { exit 0 }

$ext = [System.IO.Path]::GetExtension($file_path).ToLower()
$code_exts = @(".py", ".js", ".ts", ".jsx", ".tsx", ".mjs", ".cjs")
if ($ext -notin $code_exts) { exit 0 }

$dir = [System.IO.Path]::GetDirectoryName($file_path)
$test_cmd = $null
$test_dir = $null

while ($dir -and $dir.Length -gt 3) {
    $pkg_path = Join-Path $dir "package.json"
    if (Test-Path $pkg_path) {
        try {
            $pkg = Get-Content $pkg_path -Raw | ConvertFrom-Json
            if ($pkg.scripts -and $pkg.scripts.test) {
                $test_cmd = "npm test"
                $test_dir  = $dir
                break
            }
        } catch {}
    }

    $py_configs = @("pytest.ini", "pyproject.toml", "setup.py", "setup.cfg")
    foreach ($cfg in $py_configs) {
        if (Test-Path (Join-Path $dir $cfg)) {
            $test_cmd = "pytest --tb=short"
            $test_dir  = $dir
            break
        }
    }
    if ($test_cmd) { break }

    $parent = [System.IO.Path]::GetDirectoryName($dir)
    if ($parent -eq $dir) { break }
    $dir = $parent
}

if (-not $test_cmd) { exit 0 }

Write-Output ""
Write-Output "=============================="
Write-Output "🧪 自動測試（修改後觸發）"
Write-Output "📁 $test_dir"
Write-Output "⚡ $test_cmd"
Write-Output "=============================="

Push-Location $test_dir
Invoke-Expression $test_cmd
$exit_code = $LASTEXITCODE
Pop-Location

Write-Output "=============================="
if ($exit_code -eq 0) {
    Write-Output "✅ 測試全部通過"
} else {
    Write-Output "❌ 有測試失敗，請查看上方錯誤訊息"
}
Write-Output "=============================="

exit 0
