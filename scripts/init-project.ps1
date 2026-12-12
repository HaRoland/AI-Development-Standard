<#
.SYNOPSIS
    按 AI-Development-Standard 初始化一个新项目。

.DESCRIPTION
    从标准仓库的 scaffold/ 与模板目录复制项目骨架，替换 {{...}} 占位符，生成初始化报告。
    安全约束：
      - 只创建缺失文件；已存在文件一律跳过，绝不覆盖；
      - 重复执行不会产生重复目录，也不会修改人工内容；
      - 不联网、不安装依赖、不修改任何全局配置；
      - 支持 -DryRun 预览。

.PARAMETER TargetPath
    目标项目目录（不存在则创建）。

.PARAMETER ProjectName
    项目名称（写入 AGENTS.md / constitution.md 等）。

.PARAMETER ProjectId
    项目代号，默认由 ProjectName 推导（大写字母与数字）。

.PARAMETER Profile
    minimal | standard | full。默认 standard。

.PARAMETER StandardRoot
    标准仓库根目录，默认本脚本上一级目录。

.PARAMETER DryRun
    只打印计划，不写任何文件。

.PARAMETER ReportPath
    可选：把初始化报告写入该文件（已存在时自动改用带时间戳的文件名）。

.PARAMETER WithPiAdapter
    额外生成 .pi/prompts、.pi/skills/ai-sdd 与 .pi/README.md（Pi 适配）。

.PARAMETER AllowNestedTarget
    允许目标目录位于标准仓库内部。仅供生成 examples/ 与测试使用，正常项目不要使用。

.EXAMPLE
    .\init-project.ps1 -TargetPath D:\COD\MyApp -ProjectName MyApp -DryRun

.EXAMPLE
    .\init-project.ps1 -TargetPath D:\COD\MyApp -ProjectName MyApp -Profile standard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$TargetPath,
    [Parameter(Mandatory = $true)][string]$ProjectName,
    [string]$ProjectId = '',
    [ValidateSet('minimal', 'standard', 'full')][string]$Profile = 'standard',
    [string]$StandardRoot = '',
    [switch]$DryRun,
    [string]$ReportPath = '',
    [switch]$WithPiAdapter,
    [switch]$AllowNestedTarget
)

$ErrorActionPreference = 'Stop'
$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$script:Created = New-Object System.Collections.ArrayList
$script:Skipped = New-Object System.Collections.ArrayList
$script:Errors = New-Object System.Collections.ArrayList

# ---------- 工具函数 ----------

function Resolve-FullPath {
    param([string]$Path, [string]$Base)
    if ([string]::IsNullOrWhiteSpace($Base)) { $Base = (Get-Location).ProviderPath }
    if ([System.IO.Path]::IsPathRooted($Path)) {
        return [System.IO.Path]::GetFullPath($Path)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $Base $Path))
}

function Read-TextFile {
    param([string]$Path)
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Write-TextFile {
    param([string]$Path, [string]$Content)
    $dir = [System.IO.Path]::GetDirectoryName($Path)
    if (-not [string]::IsNullOrEmpty($dir) -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $script:Utf8NoBom)
}

function Apply-Placeholders {
    param([string]$Text, [hashtable]$Map)
    $result = $Text
    foreach ($key in $Map.Keys) {
        $result = $result.Replace('{{' + $key + '}}', [string]$Map[$key])
    }
    return $result
}

function Add-PlanItem {
    param(
        [string]$SourcePath,
        [string]$TargetRelative,
        [string]$Category,
        [string]$Content = $null
    )
    $null = $script:Plan.Add([pscustomobject]@{
        Source   = $SourcePath
        Target   = $TargetRelative
        Category = $Category
        Content  = $Content
    })
}

function Add-DirectoryPlan {
    param([string]$SourceDir, [string]$TargetDir, [string]$Filter, [string]$Category)
    if (-not (Test-Path -LiteralPath $SourceDir)) {
        $null = $script:Errors.Add("标准仓库缺少目录: $SourceDir")
        return
    }
    $files = Get-ChildItem -LiteralPath $SourceDir -Filter $Filter -File |
        Sort-Object Name
    foreach ($file in $files) {
        $relative = $file.Name
        if (-not [string]::IsNullOrEmpty($TargetDir)) {
            $relative = $TargetDir.TrimEnd('/') + '/' + $file.Name
        }
        Add-PlanItem -SourcePath $file.FullName -TargetRelative $relative -Category $Category
    }
}

# ---------- 参数校验 ----------

function Assert-Parameters {
    if ([string]::IsNullOrWhiteSpace($ProjectName)) {
        throw 'ProjectName 不能为空。'
    }
    if ($ProjectName -match '[\\/:*?"<>|]') {
        throw "ProjectName 不能包含路径字符: $ProjectName"
    }
    if ($ProjectName.Trim().Length -gt 80) {
        throw 'ProjectName 过长（> 80 字符）。'
    }
    if ([string]::IsNullOrWhiteSpace($StandardRoot)) {
        $StandardRoot = Split-Path -Parent $PSScriptRoot
    }
    $script:StandardRoot = Resolve-FullPath -Path $StandardRoot
    $script:TargetRoot = Resolve-FullPath -Path $TargetPath

    $required = @(
        'VERSION',
        'scaffold/AGENTS.md',
        'scaffold/constitution.md',
        'constitution/constitution-template.md',
        'specs/requirements-template.md',
        'scripts/init-project.ps1'
    )
    foreach ($item in $required) {
        $candidate = Join-Path $script:StandardRoot $item
        if (-not (Test-Path -LiteralPath $candidate)) {
            throw "不是有效的标准仓库（缺少 $item）: $script:StandardRoot"
        }
    }

    $stdFull = [System.IO.Path]::GetFullPath($script:StandardRoot).TrimEnd('\', '/')
    $tgtFull = [System.IO.Path]::GetFullPath($script:TargetRoot).TrimEnd('\', '/')
    if ($stdFull -ieq $tgtFull) {
        throw '目标目录不能是标准仓库本身。'
    }
    if ($tgtFull.StartsWith($stdFull + '\', [System.StringComparison]::OrdinalIgnoreCase) -and (-not $AllowNestedTarget)) {
        throw '目标目录不能位于标准仓库内部（如需生成示例，请显式加 -AllowNestedTarget）。'
    }
    if ($tgtFull.StartsWith($stdFull + '\', [System.StringComparison]::OrdinalIgnoreCase) -and $AllowNestedTarget) {
        Write-Host '警告: 目标位于标准仓库内部（-AllowNestedTarget），仅应用于示例/测试。' -ForegroundColor Yellow
    }
    if ($tgtFull -match '^[A-Za-z]:$') {
        throw '目标目录不能是盘符根目录。'
    }
    if ((Test-Path -LiteralPath $script:TargetRoot) -and
        -not (Test-Path -LiteralPath $script:TargetRoot -PathType Container)) {
        throw "目标路径已存在且不是目录: $script:TargetRoot"
    }

    if ([string]::IsNullOrWhiteSpace($ProjectId)) {
        $derived = ($ProjectName.ToUpperInvariant() -replace '[^A-Z0-9]', '')
        if ([string]::IsNullOrEmpty($derived)) { $derived = 'PROJECT' }
        if ($derived.Length -gt 8) { $derived = $derived.Substring(0, 8) }
        $script:ProjectId = $derived
    }
    else {
        if ($ProjectId -notmatch '^[A-Z][A-Z0-9]{1,7}$') {
            throw 'ProjectId 必须是 2–8 位大写字母/数字，且以字母开头。'
        }
        $script:ProjectId = $ProjectId
    }
}

# ---------- 计划构建 ----------

function Build-Plan {
    $script:Plan = New-Object System.Collections.ArrayList
    $std = $script:StandardRoot
    $version = (Read-TextFile -Path (Join-Path $std 'VERSION')).Trim()
    $script:StandardVersion = $version
    $initDate = (Get-Date).ToString('yyyy-MM-dd')

    $script:PlaceholderMap = @{
        PROJECT_NAME     = $ProjectName
        PROJECT_ID       = $script:ProjectId
        PROJECT_ROOT     = $script:TargetRoot
        INIT_DATE        = $initDate
        STANDARD_VERSION = $version
        STANDARD_ROOT    = $std
    }

    # 1) 项目骨架（所有档位）
    $coreScaffold = @(
        'AGENTS.md',
        'constitution.md',
        'VERSION',
        'CHANGELOG.md',
        '.gitignore',
        'knowledge/project-overview.md',
        'specs/index.md',
        'changes/README.md',
        'decisions/index.md'
    )
    foreach ($item in $coreScaffold) {
        Add-PlanItem -SourcePath (Join-Path $std ('scaffold/' + $item)) -TargetRelative $item -Category 'scaffold'
    }

    # 2) 扩展骨架
    $extendedScaffold = @(
        'knowledge/architecture.md',
        'knowledge/dependencies.md',
        'knowledge/technical-debt.md',
        'knowledge/modules/README.md',
        'knowledge/interfaces/README.md',
        'specs/baseline/README.md',
        'changes/archive/README.md',
        'quality/gates/README.md',
        'quality/reports/README.md'
    )
    if ($Profile -ne 'minimal') {
        foreach ($item in $extendedScaffold) {
            Add-PlanItem -SourcePath (Join-Path $std ('scaffold/' + $item)) -TargetRelative $item -Category 'scaffold'
        }
    }

    # 3) 模板副本
    if ($Profile -ne 'minimal') {
        Add-DirectoryPlan -SourceDir (Join-Path $std 'specs') -TargetDir 'templates' -Filter '*-template.md' -Category 'template'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'changes') -TargetDir 'templates' -Filter '*-template.md' -Category 'template'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'changes') -TargetDir 'templates' -Filter 'archive-guide.md' -Category 'template'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'decisions') -TargetDir 'templates' -Filter 'adr-template.md' -Category 'template'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'knowledge') -TargetDir 'templates' -Filter 'module-template.md' -Category 'template'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'knowledge') -TargetDir 'templates' -Filter 'interface-template.md' -Category 'template'

        # 4) 规则与门禁
        Add-DirectoryPlan -SourceDir (Join-Path $std 'agent-rules') -TargetDir 'agent-rules' -Filter '*.md' -Category 'rules'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'quality-gates') -TargetDir 'quality/gates' -Filter '*.md' -Category 'gate'
    }
    else {
        # minimal：只保留两道最常使用的门禁
        Add-PlanItem -SourcePath (Join-Path $std 'quality-gates/pre-implementation.md') -TargetRelative 'quality/gates/pre-implementation.md' -Category 'gate'
        Add-PlanItem -SourcePath (Join-Path $std 'quality-gates/task-completion.md') -TargetRelative 'quality/gates/task-completion.md' -Category 'gate'
    }

    # 5) full：完整规范副本
    if ($Profile -eq 'full') {
        Add-DirectoryPlan -SourceDir (Join-Path $std 'workflows') -TargetDir 'workflows' -Filter '*.md' -Category 'guidance'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'prompts') -TargetDir 'prompts' -Filter '*.md' -Category 'guidance'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'profiles') -TargetDir 'profiles' -Filter '*.md' -Category 'guidance'
        Add-DirectoryPlan -SourceDir (Join-Path $std 'integrations') -TargetDir 'integrations' -Filter '*.md' -Category 'guidance'
    }

    # 6) Pi 适配
    if ($WithPiAdapter) {
        Add-DirectoryPlan -SourceDir (Join-Path $std 'prompts') -TargetDir '.pi/prompts' -Filter '*.md' -Category 'pi'
        Add-PlanItem -SourcePath (Join-Path $std 'scaffold/pi-skill/SKILL.md') -TargetRelative '.pi/skills/ai-sdd/SKILL.md' -Category 'pi'
        Add-PlanItem -SourcePath (Join-Path $std 'scaffold/pi/README.md') -TargetRelative '.pi/README.md' -Category 'pi'
    }
}

function Build-StandardMetadata {
    $piFlag = 'false'
    if ($WithPiAdapter) { $piFlag = 'true' }
    $generated = @()
    foreach ($item in $script:Plan) { $generated += ($item.Target -replace '\\', '/') }
    $generatedJson = ($generated | ForEach-Object { '    "' + ($_ -replace '"', '\"') + '"' }) -join ",`r`n"

    $template = @'
{
  "project_name": "{{PROJECT_NAME}}",
  "project_id": "{{PROJECT_ID}}",
  "project_root": "{{PROJECT_ROOT}}",
  "standard": "AI-Development-Standard",
  "standard_version": "{{STANDARD_VERSION}}",
  "standard_root": "{{STANDARD_ROOT}}",
  "profile": "{{PROFILE}}",
  "pi_adapter": {{PI_ADAPTER}},
  "initialized_at": "{{INIT_DATE}}",
  "notes": [
    "本文件由 init-project.ps1 生成，记录初始化来源与生成清单。",
    "templates/、agent-rules/、quality/gates/ 为标准副本；升级标准后按 CHANGELOG 迁移说明处理。",
    "已存在文件在重复初始化时会被跳过，不会被覆盖。"
  ],
  "generated_files": [
{{GENERATED_FILES}}
  ]
}
'@
    $map = @{
        PROJECT_NAME     = $script:PlaceholderMap.PROJECT_NAME
        PROJECT_ID       = $script:PlaceholderMap.PROJECT_ID
        PROJECT_ROOT     = ($script:PlaceholderMap.PROJECT_ROOT -replace '\\', '/')
        STANDARD_VERSION = $script:PlaceholderMap.STANDARD_VERSION
        STANDARD_ROOT    = ($script:PlaceholderMap.STANDARD_ROOT -replace '\\', '/')
        PROFILE          = $Profile
        PI_ADAPTER       = $piFlag
        INIT_DATE        = $script:PlaceholderMap.INIT_DATE
        GENERATED_FILES  = $generatedJson
    }
    return Apply-Placeholders -Text $template -Map $map
}

# ---------- 执行 ----------

function Execute-Plan {
    $total = $script:Plan.Count
    $index = 0
    foreach ($item in $script:Plan) {
        $index++
        $targetFull = Resolve-FullPath -Path $item.Target -Base $script:TargetRoot
        $display = $item.Target

        if (Test-Path -LiteralPath $targetFull) {
            $null = $script:Skipped.Add($display)
            if ($DryRun) { Write-Host ("  [skip]   " + $display) -ForegroundColor DarkGray }
            continue
        }

        if ($DryRun) {
            Write-Host ("  [create] " + $display) -ForegroundColor Cyan
            $null = $script:Created.Add($display)
            continue
        }

        $content = $item.Content
        if ([string]::IsNullOrEmpty($content)) {
            $content = Read-TextFile -Path $item.Source
        }
        $content = Apply-Placeholders -Text $content -Map $script:PlaceholderMap
        Write-TextFile -Path $targetFull -Content $content
        $null = $script:Created.Add($display)
        Write-Host ("  [create] " + $display) -ForegroundColor Green
    }
    return $total
}

function Write-Report {
    param([int]$Total, [string]$ReportText)
    Write-Host ''
    Write-Host '================ 初始化报告 ================' -ForegroundColor White
    Write-Host ("项目      : " + $ProjectName + " (" + $script:ProjectId + ")")
    Write-Host ("目标目录  : " + $script:TargetRoot)
    Write-Host ("标准仓库  : " + $script:StandardRoot + " (v" + $script:StandardVersion + ")")
    Write-Host ("档位      : " + $Profile + "    Pi 适配: " + [bool]$WithPiAdapter)
    Write-Host ("计划条目  : " + $Total)
    Write-Host ("已创建    : " + $script:Created.Count) -ForegroundColor Green
    Write-Host ("已跳过    : " + $script:Skipped.Count + "（已存在，未覆盖）") -ForegroundColor Yellow
    if ($script:Errors.Count -gt 0) {
        Write-Host ("错误      : " + $script:Errors.Count) -ForegroundColor Red
        foreach ($e in $script:Errors) { Write-Host ("  - " + $e) -ForegroundColor Red }
    }
    if ($DryRun) {
        Write-Host ''
        Write-Host '[DryRun] 未写入任何文件。移除 -DryRun 以实际创建。' -ForegroundColor Magenta
    }

    if (-not $DryRun) {
        Write-Host ''
        Write-Host '下一步：' -ForegroundColor White
        Write-Host '  1) 读 AGENTS.md，按"读取顺序"加载上下文'
        Write-Host '  2) 填写 constitution.md 第 1–3 章与 knowledge/project-overview.md'
        Write-Host '  3) 确定构建/测试命令并写入 AGENTS.md 第 7 节'
        Write-Host '  4) 创建第一个变更 changes/CHG-YYYYMMDD-001-<slug>/'
        if ($WithPiAdapter) {
            Write-Host '  5) Pi 中执行 /trust 与 /reload 以加载 .pi/prompts'
        }
    }

    if ((-not $DryRun) -and (-not [string]::IsNullOrWhiteSpace($ReportPath))) {
        $finalReportPath = Resolve-FullPath -Path $ReportPath
        if (Test-Path -LiteralPath $finalReportPath) {
            $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
            $dir = [System.IO.Path]::GetDirectoryName($finalReportPath)
            $name = [System.IO.Path]::GetFileNameWithoutExtension($finalReportPath)
            $ext = [System.IO.Path]::GetExtension($finalReportPath)
            $finalReportPath = Join-Path $dir ($name + '.' + $stamp + $ext)
            Write-Host ('报告文件已存在，改用: ' + $finalReportPath) -ForegroundColor Yellow
        }
        Write-TextFile -Path $finalReportPath -Content $ReportText
        Write-Host ('报告已写入: ' + $finalReportPath)
    }
}

# ---------- 主流程 ----------

try {
    Assert-Parameters
    Build-Plan

    Write-Host ''
    Write-Host ('初始化项目: ' + $ProjectName + '  ->  ' + $script:TargetRoot) -ForegroundColor White
    Write-Host ('标准仓库: ' + $script:StandardRoot + ' (v' + $script:StandardVersion + ')  档位: ' + $Profile)
    if ($DryRun) { Write-Host '[DryRun] 仅预览，不写盘' -ForegroundColor Magenta }
    Write-Host ''

    if ($script:Errors.Count -gt 0) {
        foreach ($e in $script:Errors) { Write-Host ('错误: ' + $e) -ForegroundColor Red }
        throw '计划构建失败（标准仓库不完整）。'
    }

    if (-not $DryRun) {
        if (-not (Test-Path -LiteralPath $script:TargetRoot)) {
            New-Item -ItemType Directory -Path $script:TargetRoot -Force | Out-Null
        }
    }

    $total = Execute-Plan

    # 元数据文件
    $metaPath = Resolve-FullPath -Path '.ai-standard.json' -Base $script:TargetRoot
    if (Test-Path -LiteralPath $metaPath) {
        $null = $script:Skipped.Add('.ai-standard.json')
        if ($DryRun) { Write-Host '  [skip]   .ai-standard.json' -ForegroundColor DarkGray }
    }
    else {
        if ($DryRun) {
            Write-Host '  [create] .ai-standard.json' -ForegroundColor Cyan
            $null = $script:Created.Add('.ai-standard.json')
        }
        else {
            Write-TextFile -Path $metaPath -Content (Build-StandardMetadata)
            $null = $script:Created.Add('.ai-standard.json')
            Write-Host '  [create] .ai-standard.json' -ForegroundColor Green
        }
    }

    $createdList = ($script:Created | ForEach-Object { '- ' + $_ }) -join "`r`n"
    $skippedList = ($script:Skipped | ForEach-Object { '- ' + $_ }) -join "`r`n"
    if ([string]::IsNullOrEmpty($createdList)) { $createdList = '- （无）' }
    if ([string]::IsNullOrEmpty($skippedList)) { $skippedList = '- （无）' }

    $report = @"
# 初始化报告

| 项 | 值 |
| --- | --- |
| 项目名称 | $ProjectName |
| 项目代号 | $($script:ProjectId) |
| 目标目录 | $($script:TargetRoot) |
| 标准仓库 | $($script:StandardRoot) |
| 标准版本 | $($script:StandardVersion) |
| 档位 | $Profile |
| Pi 适配 | $([bool]$WithPiAdapter) |
| 初始化时间 | $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) |
| DryRun | $([bool]$DryRun) |
| 计划条目 | $total |
| 元数据文件 | .ai-standard.json |
| 已创建 | $($script:Created.Count) |
| 已跳过（已存在） | $($script:Skipped.Count) |

## 已创建文件

$createdList

## 已跳过文件（未覆盖）

$skippedList

## 后续步骤

1. 读 ``AGENTS.md``，按读取顺序加载上下文。
2. 填写 ``constitution.md`` 第 1–3 章与 ``knowledge/project-overview.md``。
3. 确定构建与测试命令，写入 ``AGENTS.md`` 第 7 节。
4. 创建第一个变更目录 ``changes/CHG-YYYYMMDD-001-<slug>/``，按 ``templates/`` 中的模板产出文档。
5. 完成 G0 检查并在 ``quality/reports/`` 记录。
"@

    Write-Report -Total $total -ReportText $report
    exit 0
}
catch {
    Write-Host ''
    Write-Host ('初始化失败: ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
