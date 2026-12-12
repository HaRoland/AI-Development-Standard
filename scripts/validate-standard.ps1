<#
.SYNOPSIS
    校验 AI-Development-Standard 仓库的完整性与一致性。

.DESCRIPTION
    检查内容：
      1. 必需文件与目录是否齐全；
      2. Markdown 中的 {{...}} 占位符是否都在允许集合内；
      3. 相对链接是否指向存在的文件；
      4. VERSION 与 CHANGELOG 是否一致；
      5. 模板/提示词/工作流/门禁的结构性要求；
      6. PowerShell 脚本语法与编码（UTF-8 BOM，兼容 PowerShell 5.1）；
      7. 初始化脚本的行为测试：DryRun、实际初始化、重复执行幂等、不覆盖、
         档位裁剪、Pi 适配产物。

.PARAMETER SkipScriptTests
    跳过第 7 项行为测试（只做静态检查）。

.EXAMPLE
    .\validate-standard.ps1

.EXAMPLE
    .\validate-standard.ps1 -SkipScriptTests
#>
[CmdletBinding()]
param(
    [switch]$SkipScriptTests
)

$ErrorActionPreference = 'Stop'
$script:Root = Split-Path -Parent $PSScriptRoot
$script:Pass = New-Object System.Collections.ArrayList
$script:Fail = New-Object System.Collections.ArrayList
$script:Warn = New-Object System.Collections.ArrayList

function Add-Pass { param([string]$Message) $null = $script:Pass.Add($Message) }
function Add-Fail { param([string]$Message) $null = $script:Fail.Add($Message) }
function Add-Warn { param([string]$Message) $null = $script:Warn.Add($Message) }

function Join-RepoPath {
    param([string]$Relative)
    return (Join-Path $script:Root ($Relative -replace '/', '\'))
}

function Get-RepoMarkdownFiles {
    return Get-ChildItem -LiteralPath $script:Root -Recurse -File -Filter '*.md' |
        Where-Object {
            $_.FullName -notmatch '\\\.git\\' -and
            $_.FullName -notmatch '\\\.research\\' -and
            $_.FullName -notmatch '\\\.validate-tmp\\'
        }
}

function Get-RelativePathSafe {
    param([string]$BasePath, [string]$FullPath)
    $base = [System.IO.Path]::GetFullPath($BasePath).TrimEnd('\')
    $full = [System.IO.Path]::GetFullPath($FullPath)
    if ($full.StartsWith($base + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        return $full.Substring($base.Length + 1)
    }
    return $full
}

# ---------- 1. 必需文件 ----------
function Test-RequiredFiles {
    Write-Host '[1/7] 必需文件与目录' -ForegroundColor Cyan
    $required = @(
        'README.md', 'AGENTS.md', 'VERSION', 'CHANGELOG.md', 'SOURCES.md', '.gitignore',
        'constitution/constitution-template.md',
        'knowledge/README.md',
        'knowledge/project-overview-template.md',
        'knowledge/architecture-template.md',
        'knowledge/module-template.md',
        'knowledge/interface-template.md',
        'knowledge/dependency-template.md',
        'knowledge/technical-debt-template.md',
        'specs/README.md',
        'specs/requirements-template.md',
        'specs/clarification-template.md',
        'specs/checklist-template.md',
        'specs/design-template.md',
        'specs/data-model-template.md',
        'specs/task-template.md',
        'specs/verification-template.md',
        'decisions/README.md',
        'decisions/adr-template.md',
        'changes/README.md',
        'changes/proposal-template.md',
        'changes/delta-spec-template.md',
        'changes/archive-guide.md',
        'prompts/new-project.md',
        'prompts/existing-project-analysis.md',
        'prompts/requirements-analysis.md',
        'prompts/technical-design.md',
        'prompts/task-planning.md',
        'prompts/implementation.md',
        'prompts/code-review.md',
        'prompts/verification.md',
        'prompts/bug-fixing.md',
        'prompts/release.md',
        'workflows/new-project.md',
        'workflows/existing-project.md',
        'workflows/feature-development.md',
        'workflows/bug-fixing.md',
        'workflows/refactoring.md',
        'workflows/release.md',
        'agent-rules/global-rules.md',
        'agent-rules/decision-boundaries.md',
        'agent-rules/coding-rules.md',
        'agent-rules/testing-rules.md',
        'agent-rules/documentation-rules.md',
        'agent-rules/review-rules.md',
        'quality-gates/project-initialization.md',
        'quality-gates/pre-implementation.md',
        'quality-gates/task-completion.md',
        'quality-gates/spec-conformance.md',
        'quality-gates/integration-testing.md',
        'quality-gates/release-acceptance.md',
        'profiles/cpp-project.md',
        'profiles/numerical-algorithm.md',
        'profiles/qt-desktop.md',
        'profiles/python-project.md',
        'integrations/spec-kit.md',
        'integrations/piagent.md',
        'integrations/codex.md',
        'integrations/claude-code.md',
        'scripts/init-project.ps1',
        'scripts/validate-standard.ps1',
        'scaffold/AGENTS.md',
        'scaffold/constitution.md',
        'scaffold/VERSION',
        'scaffold/CHANGELOG.md',
        'scaffold/.gitignore',
        'scaffold/knowledge/project-overview.md',
        'scaffold/knowledge/architecture.md',
        'scaffold/knowledge/dependencies.md',
        'scaffold/knowledge/technical-debt.md',
        'scaffold/knowledge/modules/README.md',
        'scaffold/knowledge/interfaces/README.md',
        'scaffold/specs/index.md',
        'scaffold/specs/baseline/README.md',
        'scaffold/changes/README.md',
        'scaffold/changes/archive/README.md',
        'scaffold/decisions/index.md',
        'scaffold/quality/gates/README.md',
        'scaffold/quality/reports/README.md',
        'scaffold/pi-skill/SKILL.md',
        'scaffold/pi/README.md',
        'examples/sample-project/README.md'
    )
    $missing = @()
    foreach ($item in $required) {
        $path = Join-RepoPath $item
        if (-not (Test-Path -LiteralPath $path)) { $missing += $item }
    }
    if ($missing.Count -eq 0) {
        Add-Pass "必需文件齐全（$($required.Count) 项）"
        Write-Host "  OK  必需文件 $($required.Count) 项" -ForegroundColor Green
    }
    else {
        foreach ($m in $missing) {
            Add-Fail "缺少文件: $m"
            Write-Host "  FAIL 缺少 $m" -ForegroundColor Red
        }
    }

    $dirs = @('constitution', 'knowledge', 'specs', 'decisions', 'changes', 'prompts',
        'workflows', 'agent-rules', 'quality-gates', 'profiles', 'integrations', 'scripts', 'scaffold', 'examples')
    foreach ($d in $dirs) {
        if (-not (Test-Path -LiteralPath (Join-RepoPath $d) -PathType Container)) {
            Add-Fail "缺少目录: $d"
        }
    }
}

# ---------- 2. 占位符 ----------
function Test-Placeholders {
    Write-Host '[2/7] 占位符规范' -ForegroundColor Cyan
    $allowed = @('PROJECT_NAME', 'PROJECT_ID', 'PROJECT_ROOT', 'INIT_DATE', 'STANDARD_VERSION', 'STANDARD_ROOT')
    $files = Get-RepoMarkdownFiles
    $bad = @()
    $unknown = @{}
    $found = @{}
    foreach ($file in $files) {
        $text = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $tokenMatches = [regex]::Matches($text, '\{\{([^{}]*)\}\}')
        foreach ($m in $tokenMatches) {
            $token = $m.Groups[1].Value.Trim()
            $found[$token] = $true
            if ($allowed -notcontains $token) {
                $rel = Get-RelativePathSafe -BasePath $script:Root -FullPath $file.FullName
                $bad += "$rel -> {{$token}}"
                $unknown[$token] = $true
            }
        }
        # 未闭合的占位符
        if ($text -match '\{\{[^{}]*$') {
            $rel = Get-RelativePathSafe -BasePath $script:Root -FullPath $file.FullName
            $bad += "$rel -> 未闭合的 {{ 占位符"
        }
    }
    if ($bad.Count -eq 0) {
        Add-Pass "占位符检查通过（使用了 $($found.Keys.Count) 种允许占位符）"
        Write-Host "  OK  占位符均为允许集合（$($found.Keys -join ', ')）" -ForegroundColor Green
    }
    else {
        foreach ($b in $bad) { Add-Fail "占位符不合规: $b"; Write-Host "  FAIL $b" -ForegroundColor Red }
    }
    if ($found.Keys.Count -eq 0) {
        Add-Warn '仓库中未发现任何 {{...}} 占位符（scaffold 可能已写死）'
    }
}

# ---------- 3. 内部链接 ----------
function Test-Links {
    Write-Host '[3/7] 内部链接' -ForegroundColor Cyan
    $files = Get-RepoMarkdownFiles
    $bad = @()
    $checked = 0
    foreach ($file in $files) {
        $dir = $file.DirectoryName
        $text = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        foreach ($m in [regex]::Matches($text, '\]\(([^)\s]+)\)')) {
            $link = $m.Groups[1].Value.Trim()
            if ($link -match '^(https?:|mailto:|#)') { continue }
            if ($link -match '\{\{|\$|<>') { continue }
            $target = $link.Split('#')[0]
            if ([string]::IsNullOrWhiteSpace($target)) { continue }
            $checked++
            $combined = Join-Path $dir ($target -replace '/', '\')
            if (-not (Test-Path -LiteralPath $combined)) {
                $rel = Get-RelativePathSafe -BasePath $script:Root -FullPath $file.FullName
                $bad += "$rel -> $link"
            }
        }
    }
    if ($bad.Count -eq 0) {
        Add-Pass "内部链接有效（检查 $checked 个）"
        Write-Host "  OK  链接 $checked 个全部有效" -ForegroundColor Green
    }
    else {
        foreach ($b in $bad) { Add-Fail "失效链接: $b"; Write-Host "  FAIL $b" -ForegroundColor Red }
    }
}

# ---------- 4. 版本一致性 ----------
function Test-VersionConsistency {
    Write-Host '[4/7] 版本与变更日志' -ForegroundColor Cyan
    $versionPath = Join-RepoPath 'VERSION'
    if (-not (Test-Path -LiteralPath $versionPath)) { return }
    $version = ([System.IO.File]::ReadAllText($versionPath)).Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') {
        Add-Fail "VERSION 格式不合规: '$version'（应为 X.Y.Z）"
    }
    else {
        Add-Pass "VERSION = $version"
        Write-Host "  OK  VERSION = $version" -ForegroundColor Green
    }

    $changelog = [System.IO.File]::ReadAllText((Join-RepoPath 'CHANGELOG.md'), [System.Text.Encoding]::UTF8)
    if ($changelog -match [regex]::Escape('## [' + $version + ']')) {
        Add-Pass 'CHANGELOG 含当前版本条目'
        Write-Host '  OK  CHANGELOG 含当前版本条目' -ForegroundColor Green
    }
    else {
        Add-Fail "CHANGELOG 缺少 '## [$version]' 条目"
        Write-Host '  FAIL CHANGELOG 缺少当前版本条目' -ForegroundColor Red
    }

    $scaffoldVersion = ([System.IO.File]::ReadAllText((Join-RepoPath 'scaffold/VERSION'))).Trim()
    if ($scaffoldVersion -notmatch '^\d+\.\d+\.\d+$') {
        Add-Fail "scaffold/VERSION 格式不合规: '$scaffoldVersion'（应为项目初始版本，如 0.1.0）"
    }
    else {
        Add-Pass "scaffold/VERSION = $scaffoldVersion"
        Write-Host "  OK  scaffold/VERSION = $scaffoldVersion" -ForegroundColor Green
    }
}

# ---------- 5. 结构要求 ----------
function Test-Structures {
    Write-Host '[5/7] 模板与文档结构' -ForegroundColor Cyan

    $prompts = Get-ChildItem -LiteralPath (Join-RepoPath 'prompts') -Filter '*.md' -File
    if ($prompts.Count -ne 10) { Add-Fail "prompts 数量应为 10，实际 $($prompts.Count)" }
    foreach ($p in $prompts) {
        $head = (Get-Content -LiteralPath $p.FullName -TotalCount 6) -join "`n"
        if ($head -notmatch 'description:') {
            Add-Fail "提示词缺少 frontmatter description: $($p.Name)"
        }
        $body = [System.IO.File]::ReadAllText($p.FullName, [System.Text.Encoding]::UTF8)
        if ($body -notmatch '\$ARGUMENTS') {
            Add-Warn "提示词未使用 `$ARGUMENTS: $($p.Name)"
        }
    }

    $workflows = Get-ChildItem -LiteralPath (Join-RepoPath 'workflows') -Filter '*.md' -File
    if ($workflows.Count -ne 6) { Add-Fail "workflows 数量应为 6，实际 $($workflows.Count)" }
    foreach ($w in $workflows) {
        $text = [System.IO.File]::ReadAllText($w.FullName, [System.Text.Encoding]::UTF8)
        foreach ($keyword in @('输入资料', '执行角色', '审批', '退出条件')) {
            if ($text -notmatch [regex]::Escape($keyword)) {
                Add-Fail "工作流缺少必需章节关键词 '$keyword': $($w.Name)"
            }
        }
    }

    $gates = Get-ChildItem -LiteralPath (Join-RepoPath 'quality-gates') -Filter '*.md' -File
    if ($gates.Count -ne 6) { Add-Fail "quality-gates 数量应为 6，实际 $($gates.Count)" }
    foreach ($g in $gates) {
        $text = [System.IO.File]::ReadAllText($g.FullName, [System.Text.Encoding]::UTF8)
        if ($text -notmatch '^# G\d') { Add-Fail "门禁文件标题应为 '# G<n> ...': $($g.Name)" }
        if ($text -notmatch '通过标准') { Add-Fail "门禁缺少'通过标准'章节: $($g.Name)" }
    }

    $rules = Get-ChildItem -LiteralPath (Join-RepoPath 'agent-rules') -Filter '*.md' -File
    if ($rules.Count -ne 6) { Add-Fail "agent-rules 数量应为 6，实际 $($rules.Count)" }

    $specs = Get-ChildItem -LiteralPath (Join-RepoPath 'specs') -Filter '*-template.md' -File
    if ($specs.Count -ne 7) { Add-Fail "specs 模板数量应为 7，实际 $($specs.Count)" }

    $kn = Get-ChildItem -LiteralPath (Join-RepoPath 'knowledge') -Filter '*-template.md' -File
    if ($kn.Count -ne 6) { Add-Fail "knowledge 模板数量应为 6，实际 $($kn.Count)" }

    $design = [System.IO.File]::ReadAllText((Join-RepoPath 'specs/design-template.md'), [System.Text.Encoding]::UTF8)
    foreach ($kw in @('数学附录', '稳定性', '参考算例', '精度')) {
        if ($design -notmatch [regex]::Escape($kw)) { Add-Fail "design-template 缺少数学附录要素: $kw" }
    }

    $req = [System.IO.File]::ReadAllText((Join-RepoPath 'specs/requirements-template.md'), [System.Text.Encoding]::UTF8)
    foreach ($kw in @('FR-[CAP]', 'NFR-[CAP]', 'AC-', 'EDGE-', 'GIVEN')) {
        if ($req -notmatch [regex]::Escape($kw)) { Add-Fail "requirements-template 缺少要素: $kw" }
    }

    $task = [System.IO.File]::ReadAllText((Join-RepoPath 'specs/task-template.md'), [System.Text.Encoding]::UTF8)
    foreach ($kw in @('Task ID', '修改范围', '验收条件', '测试方法', '前置依赖', '交付物')) {
        if ($task -notmatch [regex]::Escape($kw)) { Add-Fail "task-template 缺少必需字段: $kw" }
    }

    $delta = [System.IO.File]::ReadAllText((Join-RepoPath 'changes/delta-spec-template.md'), [System.Text.Encoding]::UTF8)
    foreach ($kw in @('ADDED Requirements', 'MODIFIED Requirements', 'REMOVED Requirements')) {
        if ($delta -notmatch [regex]::Escape($kw)) { Add-Fail "delta-spec-template 缺少段落: $kw" }
    }

    if ($script:Fail.Count -eq 0) {
        Write-Host '  OK  结构检查通过' -ForegroundColor Green
    }
}

# ---------- 6. 脚本语法与编码 ----------
function Test-Scripts {
    Write-Host '[6/7] 脚本语法与编码' -ForegroundColor Cyan
    $scripts = Get-ChildItem -LiteralPath (Join-RepoPath 'scripts') -Filter '*.ps1' -File
    foreach ($s in $scripts) {
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($s.FullName, [ref]$tokens, [ref]$errors)
        if ($errors -and $errors.Count -gt 0) {
            foreach ($e in $errors) {
                Add-Fail "脚本语法错误 $($s.Name):$($e.Extent.StartLineNumber) $($e.Message)"
            }
        }
        else {
            Add-Pass "语法通过: $($s.Name)"
            Write-Host "  OK  语法 $($s.Name)" -ForegroundColor Green
        }

        $bytes = [System.IO.File]::ReadAllBytes($s.FullName)
        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        $text = [System.IO.File]::ReadAllText($s.FullName, [System.Text.Encoding]::UTF8)
        $hasNonAscii = ($text -match '[^\x00-\x7F]')
        if ($hasNonAscii -and -not $hasBom) {
            Add-Fail "脚本含中文但缺少 UTF-8 BOM（PowerShell 5.1 会解析错误）: $($s.Name)"
            Write-Host "  FAIL $($s.Name) 缺少 BOM" -ForegroundColor Red
        }
        elseif ($hasBom) {
            Write-Host "  OK  $($s.Name) 含 UTF-8 BOM" -ForegroundColor Green
        }
    }
    if ($scripts.Count -eq 0) { Add-Fail 'scripts/ 下没有 .ps1 文件' }
}

# ---------- 7. 初始化脚本行为测试 ----------
function Invoke-InitScript {
    param([string[]]$Arguments)
    $init = Join-RepoPath 'scripts/init-project.ps1'
    $stdoutFile = Join-Path $script:TempRoot ('init-' + [guid]::NewGuid().ToString('N').Substring(0, 8) + '.log')
    $errFile = $stdoutFile + '.err'
    $quotedInit = '"' + $init + '"'
    $quotedArgs = @()
    foreach ($a in $Arguments) {
        if ($a -match '[\s"]') {
            $quotedArgs += ('"' + ($a -replace '"', '\"') + '"')
        }
        else {
            $quotedArgs += $a
        }
    }
    $argString = (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $quotedInit) + $quotedArgs) -join ' '
    $proc = Start-Process -FilePath 'powershell.exe' -ArgumentList $argString -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $stdoutFile -RedirectStandardError $errFile
    $out = ''
    if (Test-Path -LiteralPath $stdoutFile) { $out = [System.IO.File]::ReadAllText($stdoutFile, [System.Text.Encoding]::UTF8) }
    $err = ''
    if (Test-Path -LiteralPath $errFile) { $err = [System.IO.File]::ReadAllText($errFile, [System.Text.Encoding]::UTF8) }
    return [pscustomobject]@{ ExitCode = $proc.ExitCode; Output = $out; Error = $err }
}

function Test-InitBehavior {
    Write-Host '[7/7] 初始化脚本行为' -ForegroundColor Cyan
    $stdRoot = $script:Root
    $script:TempRoot = Join-Path $env:TEMP ('ai-standard-validate-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $script:TempRoot -Force | Out-Null
    $testTarget = Join-Path $script:TempRoot 'proj-standard'
    $minTarget = Join-Path $script:TempRoot 'proj-minimal'
    $piTarget = Join-Path $script:TempRoot 'proj-pi'

    try {
        # 7.1 DryRun 不写盘
        $dryTarget = Join-Path $script:TempRoot 'proj-dry'
        $r = Invoke-InitScript @('-TargetPath', $dryTarget, '-ProjectName', 'DryRunProbe', '-StandardRoot', $stdRoot, '-DryRun')
        if ($r.ExitCode -ne 0) {
            Add-Fail "DryRun 退出码非 0（$($r.ExitCode)）: $($r.Error)"
        }
        elseif (Test-Path -LiteralPath $dryTarget) {
            Add-Fail 'DryRun 不应创建目标目录'
        }
        elseif ($r.Output -notmatch '\[DryRun\]') {
            Add-Fail 'DryRun 输出缺少 [DryRun] 提示'
        }
        else {
            Add-Pass 'DryRun 通过（未写盘，输出提示正确）'
            Write-Host '  OK  DryRun 不写盘' -ForegroundColor Green
        }

        # 7.2 实际初始化
        $report1 = Join-Path $script:TempRoot 'report-standard.md'
        $r = Invoke-InitScript @('-TargetPath', $testTarget, '-ProjectName', 'Probe Project', '-ProjectId', 'PROBE', '-StandardRoot', $stdRoot, '-ReportPath', $report1)
        if ($r.ExitCode -ne 0) {
            Add-Fail "标准初始化失败（$($r.ExitCode)）: $($r.Error)"
        }
        else {
            $checks = @(
                'AGENTS.md', 'constitution.md', '.ai-standard.json', 'templates/requirements-template.md',
                'templates/delta-spec-template.md', 'templates/adr-template.md',
                'agent-rules/decision-boundaries.md', 'quality/gates/pre-implementation.md',
                'quality/gates/release-acceptance.md', 'knowledge/architecture.md',
                'specs/baseline/README.md', 'changes/archive/README.md', 'decisions/index.md'
            )
            $missing = @()
            foreach ($c in $checks) {
                if (-not (Test-Path -LiteralPath (Join-Path $testTarget ($c -replace '/', '\')))) { $missing += $c }
            }
            if ($missing.Count -eq 0) {
                Add-Pass '标准初始化产物齐全'
                Write-Host '  OK  standard 档产物齐全' -ForegroundColor Green
            }
            else {
                foreach ($m in $missing) { Add-Fail "标准初始化缺少: $m" }
            }

            # 占位符替换
            $agents = [System.IO.File]::ReadAllText((Join-Path $testTarget 'AGENTS.md'), [System.Text.Encoding]::UTF8)
            if ($agents -notmatch 'Probe Project') { Add-Fail 'AGENTS.md 未替换 {{PROJECT_NAME}}' }
            if ($agents -match '\{\{[A-Z_]+\}\}') { Add-Fail 'AGENTS.md 仍含未替换占位符' }
            $json = [System.IO.File]::ReadAllText((Join-Path $testTarget '.ai-standard.json'), [System.Text.Encoding]::UTF8)
            try {
                $obj = $json | ConvertFrom-Json
                if ($obj.project_name -ne 'Probe Project') { Add-Fail '.ai-standard.json 的 project_name 不正确' }
                if ($obj.standard_version -ne ([System.IO.File]::ReadAllText((Join-RepoPath 'VERSION'))).Trim()) {
                    Add-Fail '.ai-standard.json 的 standard_version 与 VERSION 不一致'
                }
                Add-Pass '.ai-standard.json 内容正确'
                Write-Host '  OK  .ai-standard.json 正确' -ForegroundColor Green
            }
            catch {
                Add-Fail ('.ai-standard.json 不是合法 JSON: ' + $_.Exception.Message)
            }

            # 7.3 幂等 & 不覆盖
            $marker = "`n<!-- user-edit-marker -->`n"
            [System.IO.File]::AppendAllText((Join-Path $testTarget 'AGENTS.md'), $marker, (New-Object System.Text.UTF8Encoding($false)))
            $dirCountBefore = (Get-ChildItem -LiteralPath $testTarget -Recurse -Directory).Count
            $fileCountBefore = (Get-ChildItem -LiteralPath $testTarget -Recurse -File).Count

            $report2 = Join-Path $script:TempRoot 'report-standard-rerun.md'
            $r2 = Invoke-InitScript @('-TargetPath', $testTarget, '-ProjectName', 'Probe Project', '-ProjectId', 'PROBE', '-StandardRoot', $stdRoot, '-ReportPath', $report2)
            $agentsAfter = [System.IO.File]::ReadAllText((Join-Path $testTarget 'AGENTS.md'), [System.Text.Encoding]::UTF8)
            $dirCountAfter = (Get-ChildItem -LiteralPath $testTarget -Recurse -Directory).Count
            $fileCountAfter = (Get-ChildItem -LiteralPath $testTarget -Recurse -File).Count

            $skippedReported = -1
            if (Test-Path -LiteralPath $report2) {
                $reportText = [System.IO.File]::ReadAllText($report2, [System.Text.Encoding]::UTF8)
                if ($reportText -match '已跳过（已存在） \| (\d+)') { $skippedReported = [int]$Matches[1] }
            }

            if ($r2.ExitCode -ne 0) { Add-Fail "重复初始化失败（$($r2.ExitCode)）: $($r2.Error)" }
            elseif ($agentsAfter -notmatch 'user-edit-marker') { Add-Fail '重复初始化覆盖了用户修改的 AGENTS.md' }
            elseif ($dirCountAfter -ne $dirCountBefore) { Add-Fail "重复初始化重复创建目录 ($dirCountBefore -> $dirCountAfter)" }
            elseif ($fileCountAfter -ne $fileCountBefore) { Add-Fail "重复初始化重复创建文件 ($fileCountBefore -> $fileCountAfter)" }
            elseif ($skippedReported -lt 1) { Add-Fail '重复初始化报告未显示任何跳过项' }
            else {
                Add-Pass "幂等性通过（不覆盖、不重复，跳过 $skippedReported 项）"
                Write-Host '  OK  重复执行幂等且不覆盖' -ForegroundColor Green
            }
        }

        # 7.4 minimal 档裁剪
        $r = Invoke-InitScript @('-TargetPath', $minTarget, '-ProjectName', 'Min Probe', '-StandardRoot', $stdRoot, '-Profile', 'minimal')
        if ($r.ExitCode -ne 0) {
            Add-Fail "minimal 档初始化失败: $($r.Error)"
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $minTarget 'AGENTS.md'))) {
            Add-Fail 'minimal 档缺少 AGENTS.md'
        }
        elseif (Test-Path -LiteralPath (Join-Path $minTarget 'templates')) {
            Add-Fail 'minimal 档不应生成 templates/'
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $minTarget 'quality\gates\pre-implementation.md'))) {
            Add-Fail 'minimal 档应包含 G1 门禁'
        }
        else {
            Add-Pass 'minimal 档裁剪正确'
            Write-Host '  OK  minimal 档裁剪正确' -ForegroundColor Green
        }

        # 7.5 Pi 适配产物
        $r = Invoke-InitScript @('-TargetPath', $piTarget, '-ProjectName', 'Pi Probe', '-StandardRoot', $stdRoot, '-WithPiAdapter', '-Profile', 'minimal')
        if ($r.ExitCode -ne 0) {
            Add-Fail "Pi 适配初始化失败: $($r.Error)"
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $piTarget '.pi\prompts\implementation.md'))) {
            Add-Fail 'Pi 适配缺少 .pi/prompts/implementation.md'
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $piTarget '.pi\skills\ai-sdd\SKILL.md'))) {
            Add-Fail 'Pi 适配缺少 .pi/skills/ai-sdd/SKILL.md'
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $piTarget '.pi\README.md'))) {
            Add-Fail 'Pi 适配缺少 .pi/README.md'
        }
        else {
            Add-Pass 'Pi 适配产物齐全'
            Write-Host '  OK  Pi 适配产物齐全' -ForegroundColor Green
        }
    }
    finally {
        if (Test-Path -LiteralPath $script:TempRoot) {
            Remove-Item -LiteralPath $script:TempRoot -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# ---------- 主流程 ----------
Write-Host ''
Write-Host 'AI-Development-Standard 校验' -ForegroundColor White
Write-Host ("仓库: " + $script:Root)
Write-Host ("PowerShell: " + $PSVersionTable.PSVersion.ToString())
Write-Host ''

Test-RequiredFiles
Test-Placeholders
Test-Links
Test-VersionConsistency
Test-Structures
Test-Scripts
if (-not $SkipScriptTests) {
    Test-InitBehavior
}
else {
    Write-Host '[7/7] 初始化脚本行为 — 已跳过（-SkipScriptTests）' -ForegroundColor DarkGray
}

Write-Host ''
Write-Host '================ 校验结果 ================' -ForegroundColor White
Write-Host ("通过: " + $script:Pass.Count) -ForegroundColor Green
Write-Host ("警告: " + $script:Warn.Count) -ForegroundColor Yellow
Write-Host ("失败: " + $script:Fail.Count) -ForegroundColor Red
if ($script:Warn.Count -gt 0) {
    Write-Host ''
    Write-Host '警告：' -ForegroundColor Yellow
    foreach ($w in $script:Warn) { Write-Host ('  - ' + $w) -ForegroundColor Yellow }
}
if ($script:Fail.Count -gt 0) {
    Write-Host ''
    Write-Host '失败项：' -ForegroundColor Red
    foreach ($f in $script:Fail) { Write-Host ('  - ' + $f) -ForegroundColor Red }
    Write-Host ''
    Write-Host '校验未通过' -ForegroundColor Red
    exit 1
}

Write-Host ''
Write-Host '校验通过' -ForegroundColor Green
exit 0
