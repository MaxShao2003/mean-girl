#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Root = (Resolve-Path -LiteralPath $Root).Path

function Assert-PathExists {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing required path: $Path"
    }
}

function Write-Check {
    param([string]$Message)
    Write-Host "[OK] $Message"
}

$requiredPaths = @(
    "SKILL.md",
    "README.md",
    "README_ZH.md",
    "README_EN.md",
    "LICENSE",
    "CONTRIBUTING.md",
    "CHANGELOG.md",
    "CODE_OF_CONDUCT.md",
    "SECURITY.md",
    "agents/openai.yaml",
    "assets/seed_quotes.json",
    "assets/dialogue_seeds.json",
    "assets/high_cn_templates.json",
    "assets/high_cn_dialogue_templates.json",
    "assets/launcher_presets.json",
    "schemas/launcher-presets.schema.json",
    "docs/commands.md",
    "docs/commands.en.md",
    "docs/codex.md",
    "docs/codex.en.md",
    "docs/claude-code.md",
    "docs/claude-code.en.md",
    "docs/openclaw.md",
    "docs/openclaw.en.md",
    "references/source-catalog.md",
    "references/integration.md",
    "references/prompt-templates.md",
    "integrations/claude-code/README.md",
    "integrations/claude-code/CLAUDE.example.md",
    "integrations/claude-code/commands/mean-girl.md",
    "integrations/claude-code/commands/mean-help.md",
    "integrations/claude-code/commands/mean-girl-high.md",
    "integrations/claude-code/commands/mean-girl-low.md",
    "integrations/claude-code/commands/mean-girl-rewrite.md",
    "integrations/claude-code/commands/mean-girl-chat.md",
    "integrations/claude-code/agents/mean-girl.md",
    "integrations/openclaw/README.md",
    "integrations/openclaw/openclaw.example.json",
    "scripts/fetch-quote-context.ps1",
    "scripts/fetch-dialogue-context.ps1",
    "scripts/build-high-cn-template-corpus.ps1",
    ".github/workflows/validate.yml"
)

foreach ($relativePath in $requiredPaths) {
    Assert-PathExists -Path (Join-Path $Root $relativePath)
}
Write-Check "Required files and folders exist."

$skillText = Get-Content -Raw (Join-Path $Root "SKILL.md")
if ($skillText -notmatch "Mode:\s+rewrite \| chat \| auto" -or $skillText -notmatch "MeanLevel:\s+low \| medium \| high" -or $skillText -notmatch "/rewrite" -or $skillText -notmatch "/chat" -or $skillText -notmatch "/help" -or $skillText -notmatch "user-invocable:\s+true" -or $skillText -notmatch "/mean_girl" -or $skillText -notmatch "/skill mean-girl") {
    throw "SKILL.md is missing the product invocation contract."
}
Write-Check "SKILL.md contains the product invocation contract."

$launcherPresets = Get-Content -Raw (Join-Path $Root "assets/launcher_presets.json") | ConvertFrom-Json
$schema = Get-Content -Raw (Join-Path $Root "schemas/launcher-presets.schema.json") | ConvertFrom-Json
if (-not $launcherPresets.schemaVersion -or -not $launcherPresets.skill -or -not $launcherPresets.commands -or -not $launcherPresets.presets) {
    throw "launcher_presets.json is missing expected top-level fields."
}
if (-not $launcherPresets.defaults.meanLevel) {
    throw "launcher_presets.json is missing defaults.meanLevel."
}
if ($launcherPresets.defaults.meanLevel -ne "medium") {
    throw "launcher_presets.json should default meanLevel to medium."
}
if ($launcherPresets.commands.Count -lt 3) {
    throw "launcher_presets.json should expose command metadata."
}
if ($launcherPresets.presets.Count -lt 4) {
    throw "launcher_presets.json should expose at least four presets."
}
if (-not $schema.'$defs'.preset) {
    throw "launcher-presets.schema.json is missing the preset definition."
}
if (-not $schema.'$defs'.command) {
    throw "launcher-presets.schema.json is missing the command definition."
}
if (-not $schema.properties.defaults.properties.meanLevel) {
    throw "launcher-presets.schema.json is missing defaults.meanLevel."
}
Write-Check "Preset payload and schema parse successfully."

$openClawExample = Get-Content -Raw (Join-Path $Root "integrations/openclaw/openclaw.example.json") | ConvertFrom-Json
if (-not $openClawExample.skills.load.extraDirs -or $openClawExample.skills.load.extraDirs.Count -lt 1) {
    throw "openclaw.example.json is missing skills.load.extraDirs."
}
Write-Check "OpenClaw integration example parses successfully."

$highCnQuotes = @(Get-Content -Raw (Join-Path $Root "assets/high_cn_templates.json") | ConvertFrom-Json)
$highCnDialogues = @(Get-Content -Raw (Join-Path $Root "assets/high_cn_dialogue_templates.json") | ConvertFrom-Json)
if ($highCnQuotes.Count -lt 1000) {
    throw "high_cn_templates.json should contain at least 1000 records."
}
if ($highCnDialogues.Count -lt 200) {
    throw "high_cn_dialogue_templates.json should contain at least 200 records."
}
Write-Check "High-mean Chinese corpora are present at expected scale."

$rewriteOutput = & (Join-Path $Root "scripts/fetch-quote-context.ps1") -Query "fake friend polished dismissal" -MeanLevel high -Limit 3 -Provider Local | ConvertFrom-Json
if (-not $rewriteOutput.suggestions -or $rewriteOutput.suggestions.Count -lt 1) {
    throw "Rewrite retrieval script returned no suggestions."
}
if ($rewriteOutput.meanLevel -ne "high") {
    throw "Rewrite retrieval script did not preserve the requested mean level."
}
Write-Check "Rewrite retrieval script returned local suggestions."

$chatOutput = & (Join-Path $Root "scripts/fetch-dialogue-context.ps1") -Query "my ex texted me again" -MeanLevel high -Limit 3 -Provider Local | ConvertFrom-Json
if (-not $chatOutput.suggestions -or $chatOutput.suggestions.Count -lt 1) {
    throw "Chat retrieval script returned no suggestions."
}
if ($chatOutput.meanLevel -ne "high") {
    throw "Chat retrieval script did not preserve the requested mean level."
}
Write-Check "Chat retrieval script returned local suggestions."

$cnRewriteOutput = & (Join-Path $Root "scripts/fetch-quote-context.ps1") -Query "她又开始假关心了 假朋友" -MeanLevel high -Limit 3 -Provider Local | ConvertFrom-Json
if (-not $cnRewriteOutput.corpusPaths -or ($cnRewriteOutput.corpusPaths -notcontains (Join-Path $Root "assets/high_cn_templates.json"))) {
    throw "Chinese high-mean rewrite retrieval did not include the high_cn_templates.json corpus."
}

$cnChatOutput = & (Join-Path $Root "scripts/fetch-dialogue-context.ps1") -Query "她讲话总轻飘飘地压人" -MeanLevel high -Limit 3 -Provider Local | ConvertFrom-Json
if (-not $cnChatOutput.corpusPaths -or ($cnChatOutput.corpusPaths -notcontains (Join-Path $Root "assets/high_cn_dialogue_templates.json"))) {
    throw "Chinese high-mean chat retrieval did not include the high_cn_dialogue_templates.json corpus."
}
Write-Check "Chinese high-mean corpora are wired into retrieval."

$readmeText = Get-Content -Raw (Join-Path $Root "README.md")
if ($readmeText -notmatch "Codex" -or $readmeText -notmatch "Claude Code" -or $readmeText -notmatch "OpenClaw") {
    throw "README.md should document Codex, Claude Code, and OpenClaw."
}

$readmeZhText = Get-Content -Raw (Join-Path $Root "README_ZH.md")
if ($readmeZhText -notmatch "支持的平台" -or $readmeZhText -notmatch "安装方式" -or $readmeZhText -notmatch "怎么使用") {
    throw "README_ZH.md should contain the Chinese product readme sections."
}

$readmeEnText = Get-Content -Raw (Join-Path $Root "README_EN.md")
if ($readmeEnText -notmatch "Supported Hosts" -or $readmeEnText -notmatch "Installation" -or $readmeEnText -notmatch "How To Use It") {
    throw "README_EN.md should contain the English product readme sections."
}

$installHub = Get-Content -Raw (Join-Path $Root "docs/install.md")
if ($installHub -notmatch "Codex 教程" -or $installHub -notmatch "Claude Code 教程" -or $installHub -notmatch "OpenClaw 教程") {
    throw "docs/install.md should link to all three platform guides."
}
Write-Check "Platform documentation covers all supported hosts."

Write-Host ""
Write-Host "Validation completed successfully."
