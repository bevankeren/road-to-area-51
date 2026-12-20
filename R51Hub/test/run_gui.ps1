# Runs the R51 Hub GUI against the BeverlyLIB stub with the real Luau CLI.
# The Luau CLI has no io library, so gui.luau is embedded as a long string.

$ErrorActionPreference = "Stop"
$luau = if ($env:LUAU_EXE) { $env:LUAU_EXE } else { "luau" }

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $source = Get-Content -Raw -Encoding UTF8 "src/gui.luau"
    $harness = Get-Content -Raw -Encoding UTF8 "test/gui_harness.lua"

    $escaped = $source -replace "`r`n", "`n"
    $runner = Get-Content -Raw "test/run_gui.lua"

    $embed = @"

GUI_SOURCE = [==[
$escaped
]==]

local function __harnessModule()
$harness
end

local harness = __harnessModule()

"@

    $runner = $runner -replace 'local harness = require\("\./test/gui_harness"\)', ''

    $combined = $embed + "`n" + $runner
    $tmp = Join-Path $env:TEMP "r51_gui_test.luau"
    [System.IO.File]::WriteAllText($tmp, $combined, (New-Object System.Text.UTF8Encoding($false)))

    & $luau $tmp
    $code = $LASTEXITCODE
}
finally {
    Pop-Location
}

exit $code
