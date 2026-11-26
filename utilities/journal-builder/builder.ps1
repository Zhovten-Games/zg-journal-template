param(
    [string]$InputMd = "test.md",
    [string]$OutputName,
    [string]$IssueDir,
    [string]$TemplateRoot,
    [string]$BrandProfileDir,
    [string]$BrandConfig,
    [string]$BrandAssetsDir,
    [string]$AuthorsConfig,
    [switch]$NormalizeDoubleDates,
    [string]$ConfigJson,
    [ValidateSet("none", "all", "keys")]
    [string]$NormalizeMode = "none",
    [string]$NormalizeKeys,
    [string]$LogFileName,
    [switch]$AppendLog,
    [switch]$KeepXeLaTeXLog
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Pandoc emits UTF-8. Pin native text decoding on Windows.
if ($env:OS -eq "Windows_NT") {
    $nativeUtf8 = [System.Text.UTF8Encoding]::new($false)
    [Console]::InputEncoding = $nativeUtf8
    [Console]::OutputEncoding = $nativeUtf8
    $OutputEncoding = $nativeUtf8
}

class BuildLogger {
    [string]$LogPath

    BuildLogger([string]$baseDirectory, [string]$fileName, [bool]$appendMode) {
        if ([string]::IsNullOrWhiteSpace($fileName)) {
            $fileName = "build.log"
        }

        $this.LogPath = Join-Path $baseDirectory $fileName
        $header = "Build utility log started at $(Get-Date -Format "u")"

        if ($appendMode -and (Test-Path $this.LogPath)) {
            Add-Content -Path $this.LogPath -Value "`n----`n$header" -Encoding utf8
        }
        else {
            $header | Set-Content -Path $this.LogPath -Encoding utf8
        }
    }

    [void]Info([string]$message) {
        $line = "[$(Get-Date -Format "u")] [INFO] $message"
        Write-Host $line
        Add-Content -Path $this.LogPath -Value $line -Encoding utf8
    }

    [void]Warning([string]$message) {
        $line = "[$(Get-Date -Format "u")] [WARNING] $message"
        Write-Host $line -ForegroundColor Yellow
        Add-Content -Path $this.LogPath -Value $line -Encoding utf8
    }

    [void]Error([string]$message) {
        $line = "[$(Get-Date -Format "u")] [ERROR] $message"
        Write-Host $line -ForegroundColor Red
        Add-Content -Path $this.LogPath -Value $line -Encoding utf8
    }

    [void]CommandOutput([string]$line, [System.IO.StreamWriter]$writer) {
        if ($null -eq $line) {
            return
        }

        Write-Host $line
        $writer.WriteLine($line)
    }
}

class ExternalCommandRunner {
    [BuildLogger]$Logger

    ExternalCommandRunner([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [string]RunAndCapture([string]$commandName, [string[]]$arguments) {
        return $this.RunInternal($commandName, $arguments, $true)
    }

    [void]Run([string]$commandName, [string[]]$arguments) {
        [void]$this.RunInternal($commandName, $arguments, $false)
    }

    hidden [string]RunInternal([string]$commandName, [string[]]$arguments, [bool]$captureOutput) {
        $this.Logger.Info("Running command: $commandName $($arguments -join ' ')")
        $capturedLines = New-Object System.Collections.Generic.List[string]
        # Open once per native command, buffer writes, close before status logging.
        $writer = [System.IO.StreamWriter]::new(
            $this.Logger.LogPath,
            $true,
            [System.Text.UTF8Encoding]::new($false),
            65536
        )
        [int]$exitCode = -1
        try {
            & $commandName @arguments 2>&1 | ForEach-Object {
                $line = [string]$_
                $this.Logger.CommandOutput($line, $writer)
                if ($captureOutput) {
                    [void]$capturedLines.Add($line)
                }
            }
            $exitCode = $LASTEXITCODE
        }
        finally {
            $writer.Dispose()
        }
        $output = ($capturedLines -join [Environment]::NewLine)

        if ($exitCode -ne 0) {
            $this.Logger.Error("Command '$commandName' failed with exit code $exitCode.")
            throw "Command '$commandName' failed with exit code $exitCode."
        }

        $this.Logger.Info("Command '$commandName' completed successfully.")
        return $output
    }
}

class XeLatexLogValidator {
    [BuildLogger]$Logger

    XeLatexLogValidator([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]FailOnMissingCharacters([string]$logPath) {
        if (-not (Test-Path $logPath -PathType Leaf)) {
            throw "XeLaTeX engine log was not found: $logPath"
        }

        $matches = @(
            Select-String `
                -Path $logPath `
                -Pattern "^Missing character:" `
                -Encoding utf8
        )

        if ($matches.Count -eq 0) {
            $this.Logger.Info(
                "XeLaTeX glyph validation passed: no missing characters found."
            )
            return
        }

        $sample = (
            $matches |
                Select-Object -First 10 |
                ForEach-Object { $_.Line }
        ) -join [Environment]::NewLine

        throw "XeLaTeX reported $($matches.Count) missing glyph(s). Build rejected.`n$sample"
    }
}

class ToolchainPreflightChecker {
    [BuildLogger]$Logger

    ToolchainPreflightChecker([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]ValidateRequiredCommands([string[]]$commandNames) {
        foreach ($commandName in $commandNames) {
            $resolved = Get-Command -Name $commandName -ErrorAction SilentlyContinue
            if ($null -eq $resolved) {
                throw "Required tool is missing in PATH: $commandName"
            }

            $this.Logger.Info("Preflight tool check passed: $commandName -> $($resolved.Source)")
        }
    }
}

class FilesystemPathNamingPolicyValidator {
    [void]ValidatePathNamingPolicy([string]$value, [string]$label) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            return
        }

        $invalidDashChars = @(
            [char]0x2010, # hyphen
            [char]0x2011, # non-breaking hyphen
            [char]0x2012, # figure dash
            [char]0x2013, # en dash
            [char]0x2014, # em dash
            [char]0x2212  # minus sign
        )

        if ($value.Contains("--")) {
            throw "$label violates filesystem naming policy: double hyphen '--' is not allowed. Use a single ASCII hyphen '-' and update the path/name. Value: $value"
        }

        foreach ($dash in $invalidDashChars) {
            if ($value.Contains([string]$dash)) {
                throw "$label violates filesystem naming policy: typographic dash characters are not allowed. Use a single ASCII hyphen '-' and update the path/name. Value: $value"
            }
        }

        if ($value -ne $value.Trim()) {
            throw "$label violates filesystem naming policy: leading/trailing spaces are not allowed. Trim the value and retry. Value: '$value'"
        }

        if ($value -match '\s{2,}') {
            throw "$label violates filesystem naming policy: consecutive spaces are not allowed. Replace them with a single space and retry. Value: '$value'"
        }
    }
}

class XeLatexRuntimeConfigurator {
    [BuildLogger]$Logger
    [string]$PreviousOsFontDir
    [string]$PreviousFontConfigFile
    [string]$PreviousFontConfigPath
    [string]$TempFontConfigDir

    XeLatexRuntimeConfigurator([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]Prepare([string]$templateRoot) {
        $this.PreviousOsFontDir = $env:OSFONTDIR
        $this.PreviousFontConfigFile = $env:FONTCONFIG_FILE
        $this.PreviousFontConfigPath = $env:FONTCONFIG_PATH

        $projectFontsDir = Join-Path $templateRoot "template\Fonts"
        if (-not (Test-Path $projectFontsDir)) {
            $this.Logger.Info("Project fonts directory not found, skipping isolated font runtime setup: $projectFontsDir")
            return
        }

        $env:OSFONTDIR = $projectFontsDir
        $this.Logger.Info("OSFONTDIR set to project fonts directory: $projectFontsDir")

        $this.CreateIsolatedFontConfig($projectFontsDir)
    }

    [void]Restore() {
        $env:OSFONTDIR = $this.PreviousOsFontDir
        $env:FONTCONFIG_FILE = $this.PreviousFontConfigFile
        $env:FONTCONFIG_PATH = $this.PreviousFontConfigPath

        if (-not [string]::IsNullOrWhiteSpace($this.TempFontConfigDir) -and (Test-Path $this.TempFontConfigDir)) {
            Remove-Item -Path $this.TempFontConfigDir -Recurse -Force
            $this.Logger.Info("Removed temporary isolated fontconfig directory: $($this.TempFontConfigDir)")
        }
    }

    hidden [void]CreateIsolatedFontConfig([string]$projectFontsDir) {
        $this.TempFontConfigDir = Join-Path ([System.IO.Path]::GetTempPath()) ("zg-fontconfig-" + [System.Guid]::NewGuid().ToString("N"))
        $cacheDir = Join-Path $this.TempFontConfigDir "cache"
        $fontConfigFile = Join-Path $this.TempFontConfigDir "fonts.conf"

        [void](New-Item -Path $this.TempFontConfigDir -ItemType Directory -Force)
        [void](New-Item -Path $cacheDir -ItemType Directory -Force)

        $escapedFontsDir = [System.Security.SecurityElement]::Escape(($projectFontsDir -replace "\\", "/"))
        $escapedCacheDir = [System.Security.SecurityElement]::Escape(($cacheDir -replace "\\", "/"))
        $fontConfigContent = @"
<?xml version="1.0"?>
<fontconfig>
  <dir>$escapedFontsDir</dir>
  <cachedir>$escapedCacheDir</cachedir>
</fontconfig>
"@
        Set-Content -Path $fontConfigFile -Value $fontConfigContent -Encoding utf8

        $env:FONTCONFIG_FILE = $fontConfigFile
        $env:FONTCONFIG_PATH = $this.TempFontConfigDir
        $this.Logger.Info("FONTCONFIG_FILE set to isolated config: $fontConfigFile")
        $this.Logger.Info("FONTCONFIG_PATH set to isolated config dir: $($this.TempFontConfigDir)")
    }
}

class BibliographyDateNormalizer {
    [BuildLogger]$Logger

    BibliographyDateNormalizer([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [int]NormalizeFile([string]$configPath, [string]$mode, [string[]]$keys) {
        $this.Logger.Info("Loading bibliography config: $configPath")
        $jsonContent = $this.ReadUtf8Text($configPath)
        $data = $jsonContent | ConvertFrom-Json

        $candidates = $this.FindNormalizationCandidates($data)
        if ($candidates.Count -eq 0) {
            $this.Logger.Info("Double-date normalization: no season-based candidates found in $configPath.")
            $this.WriteJsonWithoutBom($configPath, $data)
            return 0
        }

        $candidateKeys = @($candidates | ForEach-Object { $_.Key })
        $this.Logger.Info("Double-date normalization: found $($candidateKeys.Count) season-based candidate entries in $configPath.")
        $this.Logger.Info("Candidates (by key): $($candidateKeys -join ', ').")

        $selectedCandidates = $this.SelectCandidates($candidates, $mode, $keys)
        if ($selectedCandidates.Count -eq 0) {
            $this.Logger.Info("Double-date normalization completed. No entries selected for update.")
            $this.WriteJsonWithoutBom($configPath, $data)
            return 0
        }

        $changes = 0
        $changedKeys = New-Object System.Collections.Generic.List[string]
        foreach ($candidate in $selectedCandidates) {
            $changes += $this.NormalizeCandidate($candidate)
            if ($changes -gt $changedKeys.Count) {
                [void]$changedKeys.Add($candidate.Key)
            }
        }

        if ($changes -gt 0) {
            $this.Logger.Info("Date normalization completed. Updated entries: $changes")
            $this.Logger.Info("Updated keys: $($changedKeys -join ', ').")
        }
        else {
            $selectedKeys = @($selectedCandidates | ForEach-Object { $_.Key })
            $this.Logger.Info("Date normalization completed. Selected keys required no changes: $($selectedKeys -join ', ').")
        }

        $this.WriteJsonWithoutBom($configPath, $data)
        return $changes
    }

    hidden [object[]]SelectCandidates([object[]]$candidates, [string]$mode, [string[]]$keys) {
        if ($mode -eq "none") {
            return @()
        }

        if ($mode -eq "all") {
            return $candidates
        }

        $keySet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($key in $keys) {
            if (-not [string]::IsNullOrWhiteSpace($key)) {
                [void]$keySet.Add($key.Trim())
            }
        }

        return @($candidates | Where-Object { $keySet.Contains($_.Key) })
    }

    hidden [string]ReadUtf8Text([string]$configPath) {
        return [System.IO.File]::ReadAllText(
            $configPath,
            (New-Object System.Text.UTF8Encoding($false))
        )
    }

    hidden [void]WriteJsonWithoutBom([string]$configPath, [object]$data) {
        $jsonOut = $data | ConvertTo-Json -Depth 100
        [System.IO.File]::WriteAllText(
            $configPath,
            $jsonOut,
            (New-Object System.Text.UTF8Encoding($false))
        )
    }

    hidden [object[]]FindNormalizationCandidates([object]$data) {
        $candidates = New-Object System.Collections.Generic.List[object]
        if ($data -is [System.Collections.IEnumerable] -and -not ($data -is [string])) {
            foreach ($entry in $data) {
                $candidate = $this.GetNormalizationCandidate($entry)
                if ($null -ne $candidate) {
                    [void]$candidates.Add($candidate)
                }
            }
        }
        else {
            $candidate = $this.GetNormalizationCandidate($data)
            if ($null -ne $candidate) {
                [void]$candidates.Add($candidate)
            }
        }

        return $candidates.ToArray()
    }

    hidden [pscustomobject]GetNormalizationCandidate([object]$entry) {
        if ($null -eq $entry) {
            return $null
        }

        $entryProps = $entry.PSObject.Properties
        if (-not $entryProps.Match("issued").Count) {
            return $null
        }

        $issued = $entry.issued
        if ($null -eq $issued -or -not $issued.PSObject.Properties.Match("date-parts").Count) {
            return $null
        }

        $dateParts = $issued."date-parts"
        if ($null -eq $dateParts -or $dateParts.Count -ne 1) {
            return $null
        }

        $firstPart = $dateParts[0]
        if ($null -eq $firstPart -or $firstPart.Count -ne 1) {
            return $null
        }

        if (-not $issued.PSObject.Properties.Match("season").Count) {
            return $null
        }

        $seasonValue = ([string]$issued.season).Trim()
        if ([string]::IsNullOrWhiteSpace($seasonValue)) {
            return $null
        }

        return [pscustomobject]@{
            Key = $this.GetEntryName($entry)
            Entry = $entry
        }
    }

    hidden [int]NormalizeCandidate([pscustomobject]$candidate) {
        if ($null -eq $candidate -or $null -eq $candidate.Entry) {
            return 0
        }

        $entry = $candidate.Entry
        $issued = $entry.issued
        $firstPart = $issued."date-parts"[0]

        $year = ([string]$firstPart[0]).Trim()
        $seasonValue = ([string]$issued.season).Trim()
        if ([string]::IsNullOrWhiteSpace($year) -or [string]::IsNullOrWhiteSpace($seasonValue)) {
            return 0
        }

        $issued."date-parts" = @(
            @($year),
            @($seasonValue)
        )
        [void]$issued.PSObject.Properties.Remove('season')
        $this.Logger.Info("Converted a season-based issued date for entry '$($candidate.Key)'.")
        return 1
    }

    hidden [string]GetEntryName([object]$entry) {
        $entryProps = $entry.PSObject.Properties
        if ($entryProps.Match("id").Count -and -not [string]::IsNullOrWhiteSpace([string]$entry.id)) {
            return [string]$entry.id
        }

        if ($entryProps.Match("citation-key").Count -and -not [string]::IsNullOrWhiteSpace([string]$entry."citation-key")) {
            return [string]$entry."citation-key"
        }

        return "unknown"
    }
}

class PandocMetadataReader {
    [ExternalCommandRunner]$Runner
    [BuildLogger]$Logger

    PandocMetadataReader([ExternalCommandRunner]$runner, [BuildLogger]$logger) {
        $this.Runner = $runner
        $this.Logger = $logger
    }

    [pscustomobject]Read([string]$inputMdPath, [string]$issueDir, [string[]]$metadataFiles) {
        $pandocArgs = New-Object System.Collections.Generic.List[string]
        $pandocArgs.Add("-f")
        $pandocArgs.Add("markdown")
        $pandocArgs.Add("-t")
        $pandocArgs.Add("json")

        foreach ($metadataFile in $metadataFiles) {
            if (-not [string]::IsNullOrWhiteSpace($metadataFile)) {
                $pandocArgs.Add("--metadata-file=$metadataFile")
            }
        }

        $pandocArgs.Add($inputMdPath)
        $jsonText = $this.Runner.RunAndCapture("pandoc", $pandocArgs.ToArray())

        $doc = $jsonText | ConvertFrom-Json -Depth 100
        if ($null -eq $doc -or -not $doc.PSObject.Properties.Match("meta").Count) {
            return [pscustomobject]@{
                BibliographyPaths = @()
                BibliographySections = @()
                DisableGlobalReferences = $false
                LinkCitations = $true
                UnicodeFontGroups = @()
                UnicodeFallbackTemplate = $null
                HasAnyAuthor = $false
                HasAbstract = $false
            }
        }

        $meta = $doc.meta

        $bibliographyEntries = $this.ReadMetaStringList($meta, "bibliography")
        $resolvedBibliography = @()
        foreach ($entry in $bibliographyEntries) {
            if ([string]::IsNullOrWhiteSpace($entry)) {
                continue
            }

            if ([System.IO.Path]::IsPathRooted($entry)) {
                $resolvedBibliography += $entry
            }
            else {
                $resolvedBibliography += (Join-Path $issueDir $entry)
            }
        }

        return [pscustomobject]@{
            BibliographyPaths = @($resolvedBibliography)
            BibliographySections = @($this.ReadBibliographySections($meta, $issueDir))
            DisableGlobalReferences = $this.ReadMetaBoolean($meta, "zg_disable_global_references", $false)
            LinkCitations = $this.ReadMetaBoolean($meta, "link-citations", $true)
            UnicodeFontGroups = @($this.ReadMetaStringList($meta, "zg_unicode_font_groups"))
            UnicodeFallbackTemplate = $this.ReadMetaString($meta, "zg_unicode_fallback_template")
            HasAnyAuthor = $this.ReadHasAnyAuthor($meta)
            HasAbstract = $this.ReadHasAnyAbstract($meta)
        }
    }

    hidden [bool]ReadHasAnyAuthor([object]$meta) {
        if ($null -eq $meta) {
            return $false
        }

        $authorCandidates = @(
            "zg_authors",
            "zg_author0_name",
            "author",
            "author1",
            "author2",
            "author3",
            "author4"
        )

        foreach ($candidateKey in $authorCandidates) {
            if (-not $meta.PSObject.Properties.Match($candidateKey).Count) {
                continue
            }

            if ($this.MetaValueHasNonEmptyContent($meta.$candidateKey)) {
                return $true
            }
        }

        return $false
    }

    hidden [bool]ReadHasAnyAbstract([object]$meta) {
        if ($null -eq $meta) {
            return $false
        }

        $abstractCandidates = @(
            "zg_abstract",
            "abstract"
        )

        foreach ($candidateKey in $abstractCandidates) {
            if (-not $meta.PSObject.Properties.Match($candidateKey).Count) {
                continue
            }

            if ($this.MetaValueHasNonEmptyContent($meta.$candidateKey)) {
                return $true
            }
        }

        return $false
    }

    hidden [bool]MetaValueHasNonEmptyContent([object]$metaValue) {
        # Generic Pandoc metadata presence helper for required-field validation.
        if ($null -eq $metaValue -or -not $metaValue.PSObject.Properties.Match("t").Count) {
            return $false
        }

        switch ($metaValue.t) {
            "MetaString" {
                return -not [string]::IsNullOrWhiteSpace([string]$metaValue.c)
            }
            "MetaInlines" {
                $inlineText = $this.ReadInlinesAsString($metaValue.c)
                return -not [string]::IsNullOrWhiteSpace($inlineText)
            }
            "MetaBlocks" {
                $blockText = $this.ReadBlocksAsString($metaValue.c)
                return -not [string]::IsNullOrWhiteSpace($blockText)
            }
            "MetaList" {
                foreach ($entry in $metaValue.c) {
                    if ($this.MetaValueHasNonEmptyContent($entry)) {
                        return $true
                    }
                }

                return $false
            }
            "MetaMap" {
                if ($null -eq $metaValue.c) {
                    return $false
                }

                foreach ($property in $metaValue.c.PSObject.Properties) {
                    if ($this.MetaValueHasNonEmptyContent($property.Value)) {
                        return $true
                    }
                }

                return $false
            }
            default {
                return $false
            }
        }

        return $false
    }

    hidden [object[]]ReadBibliographySections([object]$meta, [string]$issueDir) {
        if ($null -eq $meta -or -not $meta.PSObject.Properties.Match("zg_bibliography_sections").Count) {
            return @()
        }

        $metaValue = $meta.zg_bibliography_sections
        if ($null -eq $metaValue -or -not $metaValue.PSObject.Properties.Match("t").Count -or $metaValue.t -ne "MetaList") {
            return @()
        }

        $sections = New-Object System.Collections.Generic.List[object]
        $sectionIndex = 0
        foreach ($entry in $metaValue.c) {
            $sectionIndex += 1
            if ($null -eq $entry -or -not $entry.PSObject.Properties.Match("t").Count -or $entry.t -ne "MetaMap") {
                $this.Logger.Warning("Skipping zg_bibliography_sections[$sectionIndex] because it is not a metadata map object.")
                continue
            }

            $title = $this.ReadMetaMapString($entry.c, "title")
            $bibliography = $this.ReadMetaMapString($entry.c, "bibliography")
            if ([string]::IsNullOrWhiteSpace($title) -or [string]::IsNullOrWhiteSpace($bibliography)) {
                $this.Logger.Warning("Skipping zg_bibliography_sections[$sectionIndex] because required fields are missing ('title' and/or 'bibliography').")
                continue
            }

            $headerLevel = $this.ReadMetaMapString($entry.c, "level")
            $resolvedPath = $bibliography
            if (-not [System.IO.Path]::IsPathRooted($bibliography)) {
                $resolvedPath = Join-Path $issueDir $bibliography
            }

            $sections.Add([pscustomobject]@{
                    Title = $title.Trim()
                    BibliographyPath = $resolvedPath
                    Level = $headerLevel
                })
        }

        return $sections.ToArray()
    }

    hidden [string[]]ReadMetaStringList([object]$meta, [string]$key) {
        if ($null -eq $meta -or -not $meta.PSObject.Properties.Match($key).Count) {
            return @()
        }

        $metaValue = $meta.$key
        if ($null -eq $metaValue -or -not $metaValue.PSObject.Properties.Match("t").Count) {
            return @()
        }

        if ($metaValue.t -eq "MetaList") {
            $items = New-Object System.Collections.Generic.List[string]
            foreach ($entry in $metaValue.c) {
                $value = $this.ReadMetaValueAsString($entry)
                if (-not [string]::IsNullOrWhiteSpace($value)) {
                    [void]$items.Add($value.Trim())
                }
            }

            return $items.ToArray()
        }

        $scalar = $this.ReadMetaValueAsString($metaValue)
        if ([string]::IsNullOrWhiteSpace($scalar)) {
            return @()
        }

        return @($scalar.Trim())
    }

    hidden [string]ReadMetaString([object]$meta, [string]$key) {
        $values = $this.ReadMetaStringList($meta, $key)
        if ($values.Count -eq 0) {
            return $null
        }

        return $values[0]
    }

    hidden [string]ReadMetaMapString([object]$metaMap, [string]$key) {
        if ($null -eq $metaMap -or -not $metaMap.PSObject.Properties.Match($key).Count) {
            return $null
        }

        return $this.ReadMetaValueAsString($metaMap.$key)
    }

    hidden [bool]ReadMetaBoolean([object]$meta, [string]$key, [bool]$defaultValue) {
        if ($null -eq $meta -or -not $meta.PSObject.Properties.Match($key).Count) {
            return $defaultValue
        }

        $metaValue = $meta.$key
        if ($null -eq $metaValue -or -not $metaValue.PSObject.Properties.Match("t").Count) {
            return $defaultValue
        }

        switch ($metaValue.t) {
            "MetaBool" {
                return [bool]$metaValue.c
            }
            "MetaString" {
                $raw = [string]$metaValue.c
                if ([string]::IsNullOrWhiteSpace($raw)) {
                    return $defaultValue
                }

                return $raw.Trim().ToLowerInvariant() -eq "true"
            }
            "MetaInlines" {
                $raw = $this.ReadInlinesAsString($metaValue.c)
                if ([string]::IsNullOrWhiteSpace($raw)) {
                    return $defaultValue
                }

                return $raw.Trim().ToLowerInvariant() -eq "true"
            }
            default {
                return $defaultValue
            }
        }
        return $defaultValue
    }

    hidden [string]ReadMetaValueAsString([object]$metaValue) {
        if ($null -eq $metaValue -or -not $metaValue.PSObject.Properties.Match("t").Count) {
            return $null
        }

        switch ($metaValue.t) {
            "MetaString" {
                return [string]$metaValue.c
            }
            "MetaInlines" {
                return $this.ReadInlinesAsString($metaValue.c)
            }
            "MetaBlocks" {
                return $this.ReadBlocksAsString($metaValue.c)
            }
            default {
                return $null
            }
        }

        return $null
    }

    hidden [string]ReadInlinesAsString([object[]]$inlines) {
        if ($null -eq $inlines) {
            return ""
        }

        $buffer = New-Object System.Text.StringBuilder
        foreach ($inline in $inlines) {
            if ($null -eq $inline -or -not $inline.PSObject.Properties.Match("t").Count) {
                continue
            }

            switch ($inline.t) {
                "Str" { [void]$buffer.Append([string]$inline.c) }
                "Space" { [void]$buffer.Append(" ") }
                "SoftBreak" { [void]$buffer.Append(" ") }
                "LineBreak" { [void]$buffer.Append(" ") }
                "Code" {
                    if ($inline.PSObject.Properties.Match("c").Count -and $inline.c.Count -ge 2) {
                        [void]$buffer.Append([string]$inline.c[1])
                    }
                }
            }
        }

        return $buffer.ToString().Trim()
    }

    hidden [string]ReadBlocksAsString([object[]]$blocks) {
        if ($null -eq $blocks) {
            return ""
        }

        $buffer = New-Object System.Text.StringBuilder
        foreach ($block in $blocks) {
            if ($null -eq $block -or -not $block.PSObject.Properties.Match("t").Count) {
                continue
            }

            if ($block.t -eq "Para" -or $block.t -eq "Plain") {
                [void]$buffer.Append($this.ReadInlinesAsString($block.c))
                [void]$buffer.Append(" ")
            }
        }

        return $buffer.ToString().Trim()
    }
}

class SectionedBibliographyRenderer {
    [ExternalCommandRunner]$Runner
    [BuildLogger]$Logger

    SectionedBibliographyRenderer([ExternalCommandRunner]$runner, [BuildLogger]$logger) {
        $this.Runner = $runner
        $this.Logger = $logger
    }

    [string]RenderSectionedBibliographyLatex(
        [string]$issueDir,
        [string]$cslPath,
        [object[]]$sections,
        [bool]$linkCitations,
        [System.Collections.Generic.List[string]]$tempFiles
    ) {
        if ($null -eq $sections -or $sections.Count -eq 0) {
            return $null
        }

        $this.ValidateSections($sections)
        $sectionBlocks = New-Object System.Collections.Generic.List[string]

        foreach ($section in $sections) {
            $bibliographyLatex = $this.RenderSectionBibliography(
                $issueDir,
                $cslPath,
                [string]$section.BibliographyPath,
                $linkCitations,
                $tempFiles
            )
            $headerCommand = $this.GetLatexSectionCommand([string]$section.Level)
            $sectionBlocks.Add("$headerCommand{$([string]$section.Title)}")
            $sectionBlocks.Add($bibliographyLatex.Trim())
            $sectionBlocks.Add("")
        }

        return ($sectionBlocks -join [Environment]::NewLine).Trim()
    }

    [void]CleanupTemporaryFiles([string[]]$paths) {
        foreach ($path in $paths) {
            if ([string]::IsNullOrWhiteSpace($path)) {
                continue
            }

            if (Test-Path -LiteralPath $path) {
                Remove-Item -LiteralPath $path -Force
                $this.Logger.Info("Removed temporary bibliography rendering file: $path")
            }
        }
    }

    hidden [void]ValidateSections([object[]]$sections) {
        $index = 0
        foreach ($section in $sections) {
            $index += 1
            if ([string]::IsNullOrWhiteSpace([string]$section.Title)) {
                throw "zg_bibliography_sections[$index] is missing required field 'title'."
            }

            if ([string]::IsNullOrWhiteSpace([string]$section.BibliographyPath)) {
                throw "zg_bibliography_sections[$index] is missing required field 'bibliography'."
            }

            $resolvedBibliographyPath = $this.ResolveExistingBibliographyPath([string]$section.BibliographyPath)
            if ([string]::IsNullOrWhiteSpace($resolvedBibliographyPath)) {
                throw "zg_bibliography_sections[$index] points to a missing bibliography file: $([string]$section.BibliographyPath)"
            }

            $section.BibliographyPath = $resolvedBibliographyPath
        }
    }

    hidden [string]ResolveExistingBibliographyPath([string]$rawPath) {
        if ([string]::IsNullOrWhiteSpace($rawPath)) {
            return $null
        }

        $candidatePath = $rawPath.Trim().Normalize([System.Text.NormalizationForm]::FormC)
        if (Test-Path -LiteralPath $candidatePath) {
            return $candidatePath
        }

        $resolvedPath = $this.ResolveExistingPathByNormalizedSegments($candidatePath)
        if (-not [string]::IsNullOrWhiteSpace($resolvedPath)) {
            return $resolvedPath
        }

        return $null
    }

    hidden [string]ResolveExistingPathByNormalizedSegments([string]$candidatePath) {
        if ([string]::IsNullOrWhiteSpace($candidatePath)) {
            return $null
        }

        $root = [System.IO.Path]::GetPathRoot($candidatePath)
        if ([string]::IsNullOrWhiteSpace($root) -or -not (Test-Path -LiteralPath $root)) {
            return $null
        }

        $relativePath = $candidatePath.Substring($root.Length).TrimStart('\', '/')
        if ([string]::IsNullOrWhiteSpace($relativePath)) {
            return $null
        }

        $segments = $relativePath -split '[\\/]'
        $currentPath = $root
        for ($index = 0; $index -lt $segments.Length; $index += 1) {
            $segment = $segments[$index]
            if ([string]::IsNullOrWhiteSpace($segment)) {
                continue
            }

            $isLastSegment = $index -eq ($segments.Length - 1)
            $resolvedSegment = $this.ResolvePathSegment($currentPath, $segment, $isLastSegment)
            if ([string]::IsNullOrWhiteSpace($resolvedSegment)) {
                return $null
            }

            $currentPath = Join-Path $currentPath $resolvedSegment
        }

        if (Test-Path -LiteralPath $currentPath) {
            return $currentPath
        }

        return $null
    }

    hidden [string]ResolvePathSegment([string]$parentPath, [string]$targetSegment, [bool]$isFileSegment) {
        if ([string]::IsNullOrWhiteSpace($parentPath) -or [string]::IsNullOrWhiteSpace($targetSegment)) {
            return $null
        }

        if (-not (Test-Path -LiteralPath $parentPath)) {
            return $null
        }

        $targetSegmentNormalized = $this.NormalizePathText($targetSegment)
        $entries = Get-ChildItem -LiteralPath $parentPath -ErrorAction SilentlyContinue
        foreach ($entry in $entries) {
            if ($isFileSegment -and -not $entry.PSIsContainer) {
                $entryNameNormalized = $this.NormalizePathText($entry.Name)
                if ($entryNameNormalized.Equals($targetSegmentNormalized, [System.StringComparison]::OrdinalIgnoreCase)) {
                    return $entry.Name
                }
            }

            if (-not $isFileSegment -and $entry.PSIsContainer) {
                $entryNameNormalized = $this.NormalizePathText($entry.Name)
                if ($entryNameNormalized.Equals($targetSegmentNormalized, [System.StringComparison]::OrdinalIgnoreCase)) {
                    return $entry.Name
                }
            }
        }

        return $null
    }

    hidden [string]NormalizePathText([string]$value) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            return $value
        }

        $normalized = $value.Trim().Normalize([System.Text.NormalizationForm]::FormC)
        $dashLikeChars = @(
            [char]0x2010,
            [char]0x2011,
            [char]0x2012,
            [char]0x2013,
            [char]0x2014,
            [char]0x2212
        )

        foreach ($dash in $dashLikeChars) {
            $normalized = $normalized.Replace([string]$dash, "-")
        }

        return $normalized
    }

    hidden [string]RenderSectionBibliography(
        [string]$issueDir,
        [string]$cslPath,
        [string]$bibliographyPath,
        [bool]$linkCitations,
        [System.Collections.Generic.List[string]]$tempFiles
    ) {
        $stubPath = Join-Path $issueDir ("__zg_bib_stub_" + [System.Guid]::NewGuid().ToString("N") + ".md")
        $this.Logger.Info("Resolved bibliography path for stub: >$bibliographyPath<")
        $this.Logger.Info("Section bibliography citeproc link-citations mode: " + ($(if ($linkCitations) { "true" } else { "false" })))
        $this.Logger.Info(
            "Bibliography path codepoints: " + (
                ($bibliographyPath.ToCharArray() | ForEach-Object { "U+{0:X4}" -f [int][char]$_ }) -join " "
            )
        )
        $normalizedBibliographyPath = $bibliographyPath.Replace('\', '/')
        $stubContent = @"
---
nocite: '@*'
bibliography:
  - "$normalizedBibliographyPath"
---
"@
        Set-Content -Path $stubPath -Value $stubContent -Encoding utf8
        if ($null -ne $tempFiles) {
            $tempFiles.Add($stubPath)
        }

        $rendered = $this.Runner.RunAndCapture(
            "pandoc",
            @(
                "-f", "markdown",
                "-t", "latex",
                "--citeproc",
                "--csl=$cslPath",
                "-M", ("link-citations=" + ($(if ($linkCitations) { "true" } else { "false" }))),
                $stubPath
            )
        )

        $referencesBlock = $this.ExtractCslReferencesBlock([string]$rendered)
        $sanitizedBlock = $this.RemoveSectionLevelReferencesAnchor($referencesBlock)
        $anchoredBlock = $this.InjectPerEntryHypertargets($sanitizedBlock)
        return $anchoredBlock.Trim()
    }

    hidden [string]ExtractCslReferencesBlock([string]$latexText) {
        if ([string]::IsNullOrWhiteSpace($latexText)) {
            return ""
        }

        $pattern = [regex]"(?s)(\\begin\{CSLReferences\}.*?\\end\{CSLReferences\})"
        $match = $pattern.Match($latexText)
        if ($match.Success) {
            return [string]$match.Groups[1].Value
        }

        $this.Logger.Warning("CSLReferences block not found in section bibliography stub output; falling back to full rendered output.")
        return $latexText
    }

    hidden [string]RemoveSectionLevelReferencesAnchor([string]$text) {
        if ([string]::IsNullOrWhiteSpace($text)) {
            return ""
        }

        $normalized = $text
        $normalized = [regex]::Replace($normalized, "(?m)^\s*\\hypertarget\{refs\}\{\}\s*$", "")
        $normalized = [regex]::Replace($normalized, "(?m)^\s*\\label\{refs\}\s*$", "")
        $normalized = [regex]::Replace($normalized, "(?m)^\s*\\phantomsection\s*$", "")
        return $normalized.Trim()
    }

    [void]ReplaceGlobalBibliographyBlockInTex(
        [string]$texPath,
        [string]$replacementLatex
    ) {
        if ([string]::IsNullOrWhiteSpace($texPath) -or -not (Test-Path -LiteralPath $texPath)) {
            throw "TeX file for bibliography replacement not found: $texPath"
        }

        if ([string]::IsNullOrWhiteSpace($replacementLatex)) {
            throw "Replacement sectioned bibliography LaTeX is empty."
        }

        $texContent = Get-Content -Path $texPath -Raw -Encoding utf8
        $pattern = [regex]'(?s)\\begin\{CSLReferences\}.*?\\end\{CSLReferences\}'
        $matches = $pattern.Matches($texContent)

        if ($null -eq $matches -or $matches.Count -eq 0) {
            throw "Global CSLReferences block was not found in final TeX output. Cannot replace bibliography with sectioned version."
        }

        $targetMatch = $matches[$matches.Count - 1]

        $updatedContent =
            $texContent.Substring(0, $targetMatch.Index) +
            $replacementLatex +
            $texContent.Substring($targetMatch.Index + $targetMatch.Length)

        Set-Content -Path $texPath -Value $updatedContent -Encoding utf8
        $this.Logger.Info("Replaced final CSLReferences block with sectioned bibliography LaTeX in: $texPath")
    }

    hidden [string]InjectPerEntryHypertargets([string]$text) {
        if ([string]::IsNullOrWhiteSpace($text)) {
            return ""
        }

        return [regex]::Replace(
            $text,
            '(?m)^(\s*)\\bibitem\[(.*?)\]\{(ref-[^}]+)\}',
            {
                param($match)

                $indent = $match.Groups[1].Value
                $fullBibItem = $match.Value
                $targetId = $match.Groups[3].Value

                return "$indent\hypertarget{$targetId}{}" + [Environment]::NewLine + $fullBibItem
            }
        )
    }

    hidden [string]GetLatexSectionCommand([string]$rawLevel) {
        $level = $this.NormalizeHeaderLevel($rawLevel)
        $command = "\subsection*"

        switch ($level) {
            2 { $command = "\section*"; break }
            3 { $command = "\subsection*"; break }
            4 { $command = "\subsubsection*"; break }
            5 { $command = "\paragraph*"; break }
            6 { $command = "\subparagraph*"; break }
            default { $command = "\subsection*"; break }
        }

        return $command
    }

    hidden [int]NormalizeHeaderLevel([string]$rawLevel) {
        if ([string]::IsNullOrWhiteSpace($rawLevel)) {
            return 3
        }

        $parsed = 0
        if ([int]::TryParse($rawLevel, [ref]$parsed)) {
            if ($parsed -lt 2) {
                return 2
            }

            if ($parsed -gt 6) {
                return 6
            }

            return $parsed
        }

        return 3
    }
}

class MetadataPreflightValidator {
    [BuildLogger]$Logger

    MetadataPreflightValidator([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]ValidateUnicodeFontGroups([string[]]$fontGroups) {
        foreach ($fontGroup in $fontGroups) {
            $entry = [string]$fontGroup
            if ([string]::IsNullOrWhiteSpace($entry)) {
                continue
            }

            if ($entry -notmatch '^\s*\\newfontfamily\b') {
                throw "Invalid zg_unicode_font_groups entry '$entry'. Allowed command prefix: \\newfontfamily"
            }
        }

        if ($fontGroups.Count -gt 0) {
            $this.Logger.Info("Validated $($fontGroups.Count) zg_unicode_font_groups entries.")
        }
    }

    [void]ValidateRequiredAuthor([bool]$hasAnyAuthor) {
        if ($hasAnyAuthor) {
            $this.Logger.Info("Validated required metadata: at least one author is specified.")
            return
        }

        throw "Missing required metadata field: at least one author must be specified (e.g. 'zg_author0_name' or 'author')."
    }

    [void]ValidateRequiredAbstract([bool]$hasAbstract) {
        if ($hasAbstract) {
            $this.Logger.Info("Validated required metadata: abstract is specified.")
            return
        }

        throw "Missing required metadata field: abstract. Add a non-empty 'abstract' block to the article YAML front matter."
    }

    [void]ValidateFallbackTemplate([string]$templateRoot, [string]$fallbackTemplateName) {
        if ([string]::IsNullOrWhiteSpace($fallbackTemplateName)) {
            return
        }

        if ($fallbackTemplateName.Contains("/") -or $fallbackTemplateName.Contains("\")) {
            throw "zg_unicode_fallback_template must be a file name inside template/fallback, without path separators."
        }

        $fallbackPath = Join-Path $templateRoot (Join-Path "template\fallback" $fallbackTemplateName)
        if (-not (Test-Path $fallbackPath)) {
            throw "zg_unicode_fallback_template points to a missing file: $fallbackPath"
        }

        $this.Logger.Info("Validated Unicode fallback template: $fallbackPath")
    }

    [void]ValidateBibliographySectionsAgainstBibliographyList([string[]]$bibliographyPaths, [object[]]$sections) {
        if ($null -eq $sections -or $sections.Count -eq 0) {
            return
        }

        $normalizedBibliographyPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($path in $bibliographyPaths) {
            if ([string]::IsNullOrWhiteSpace($path)) {
                continue
            }

            [void]$normalizedBibliographyPaths.Add($this.NormalizePathForComparison($path))
        }

        foreach ($section in $sections) {
            $sectionPath = [string]$section.BibliographyPath
            if ([string]::IsNullOrWhiteSpace($sectionPath)) {
                continue
            }

            $normalizedSectionPath = $this.NormalizePathForComparison($sectionPath)
            if (-not $normalizedBibliographyPaths.Contains($normalizedSectionPath)) {
                throw "zg_bibliography_sections bibliography path must also be listed in top-level bibliography:. Missing path: $sectionPath"
            }
        }

        $this.Logger.Info("Validated bibliography section references against top-level bibliography metadata.")
    }

    hidden [string]NormalizePathForComparison([string]$path) {
        if ([string]::IsNullOrWhiteSpace($path)) {
            return ""
        }

        $trimmed = $path.Trim()
        try {
            $trimmed = [System.IO.Path]::GetFullPath($trimmed)
        }
        catch {
            # Keep the original path when canonicalization is not possible.
        }

        $normalized = $trimmed.Replace('\', '/').Trim()
        return $normalized
    }
}

class BibliographyConfigResolver {
    [BuildLogger]$Logger

    BibliographyConfigResolver([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [string]Resolve([string]$issueDir, [string]$explicitPath, [string[]]$yamlBibliographyPaths) {
        if (-not [string]::IsNullOrWhiteSpace($explicitPath)) {
            if ([System.IO.Path]::IsPathRooted($explicitPath)) {
                return $explicitPath
            }

            return Join-Path $issueDir $explicitPath
        }

        if ($yamlBibliographyPaths.Count -gt 1) {
            throw "Multiple bibliography files are defined in YAML metadata. Use -ConfigJson to choose exactly one file for -NormalizeDoubleDates."
        }

        foreach ($path in $yamlBibliographyPaths) {
            if ([string]::IsNullOrWhiteSpace($path)) {
                continue
            }

            if (Test-Path $path) {
                return $path
            }
        }

        $jsonFiles = Get-ChildItem -Path $issueDir -Filter "*.json" -File
        if ($jsonFiles.Count -eq 1) {
            return $jsonFiles[0].FullName
        }

        if ($jsonFiles.Count -eq 0) {
            throw "Date normalization was requested, but no JSON config file was found in $issueDir. Use -ConfigJson to provide the file path."
        }

        throw "Date normalization was requested, but multiple JSON files were found in $issueDir. Use -ConfigJson to choose one explicitly."
    }
}

class TemplateLayoutChecker {
    [BuildLogger]$Logger

    TemplateLayoutChecker([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]Validate([string]$templateRoot, [string]$templateFilePath) {
        $requiredPaths = @(
            "ZGJournalArticle_2026.cls",
            "ZGCoreArticle_2026.cls",
            "ZGBrandLayer.sty",
            "template/zg_nocontextualvolume_rev2026.csl"
        )

        $requiredPaths += @(
            "template/Figures/cc-by-sa.pdf",
            "template/Figures/ORCIDiD.pdf",
            "template/branding/default/brand.default.yml"
        )

        $requiredPaths += @(
            "template/Fonts/IBMPlex/IBMPlexSans-Regular.otf",
            "template/Fonts/IBMPlex/IBMPlexSans-Bold.otf",
            "template/Fonts/IBMPlex/IBMPlexSans-Italic.otf",
            "template/Fonts/IBMPlex/IBMPlexSans-BoldItalic.otf",

            "template/Fonts/IBMPlex/IBMPlexMono-Regular.otf",
            "template/Fonts/IBMPlex/IBMPlexMono-Bold.otf",
            "template/Fonts/IBMPlex/IBMPlexMono-Italic.otf",
            "template/Fonts/IBMPlex/IBMPlexMono-BoldItalic.otf",

            "template/Fonts/Gentium/Gentium-Regular.ttf",
            "template/Fonts/Gentium/Gentium-Italic.ttf"
        )

        if ([string]::IsNullOrWhiteSpace($templateFilePath) -or -not (Test-Path $templateFilePath)) {
            throw "Template file path is invalid or missing: $templateFilePath"
        }

        foreach ($item in $requiredPaths) {
            $path = Join-Path $templateRoot $item
            if (-not (Test-Path $path)) {
                throw "Template dependency is missing: $path."
            }
        }

        $optionalMainSerifBoldPaths = @(
            "template/Fonts/Gentium/Gentium-Bold.ttf",
            "template/Fonts/Gentium/Gentium-BoldItalic.ttf"
        )
        $missingMainSerifBold = @()
        foreach ($item in $optionalMainSerifBoldPaths) {
            $path = Join-Path $templateRoot $item
            if (-not (Test-Path $path)) {
                $missingMainSerifBold += $item
            }
        }
        if ($missingMainSerifBold.Count -gt 0) {
            $joinedPaths = ($missingMainSerifBold -join ", ")
            $this.Logger.Warning("Main serif bold fallback mode is active. Missing files: $joinedPaths")
        }

        $this.Logger.Info("Using Pandoc template file: $templateFilePath")
        $this.Logger.Info("Template layout validation passed.")
    }
}

class TemplateFileResolver {
    [BuildLogger]$Logger

    TemplateFileResolver([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [string]ResolvePandocTemplate([string]$templateRoot) {
        $preferredPath = Join-Path $templateRoot "template\ZGtemplate_pandoc.tex"
        if (Test-Path $preferredPath) {
            return $preferredPath
        }

        $legacyPath = Join-Path $templateRoot "template\ZGtemplate_pandoc321.tex"
        if (Test-Path $legacyPath) {
            $this.Logger.Info("Deprecated fallback template in use: $legacyPath. Please migrate to template/ZGtemplate_pandoc.tex.")
            return $legacyPath
        }

        throw "Pandoc template not found. Expected 'template/ZGtemplate_pandoc.tex' (preferred) or 'template/ZGtemplate_pandoc321.tex' (legacy)."
    }
}

class BrandConfigurationResolver {
    [BuildLogger]$Logger

    BrandConfigurationResolver([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [pscustomobject]Resolve([string]$issueDir, [string]$templateRoot, [string]$profileDir, [string]$explicitConfig, [string]$explicitAssetsDir) {
        $resolvedProfileDir = $this.ResolveOptionalDirectoryPath($issueDir, $profileDir)
        $resolvedConfig = $this.ResolveConfigPath($issueDir, $templateRoot, $resolvedProfileDir, $explicitConfig)
        $resolvedAssetsDir = $this.ResolveAssetsDirectoryPath($issueDir, $resolvedProfileDir, $resolvedConfig.Path, $resolvedConfig.Source, $explicitAssetsDir)

        return [pscustomobject]@{
            ProfileDir = $resolvedProfileDir
            ConfigPath = $resolvedConfig.Path
            ConfigSource = $resolvedConfig.Source
            AssetsDir = $resolvedAssetsDir.Path
            AssetsSource = $resolvedAssetsDir.Source
        }
    }

    hidden [string]ResolveOptionalDirectoryPath([string]$issueDir, [string]$directoryPath) {
        if ([string]::IsNullOrWhiteSpace($directoryPath)) {
            return $null
        }

        return $this.ResolveDirectoryPath($issueDir, $directoryPath, "Brand profile directory")
    }

    hidden [pscustomobject]ResolveConfigPath([string]$issueDir, [string]$templateRoot, [string]$profileDir, [string]$explicitConfig) {
        if (-not [string]::IsNullOrWhiteSpace($explicitConfig)) {
            return [pscustomobject]@{
                Path = $this.ResolveFilePath($issueDir, $explicitConfig, "Brand config file")
                Source = "explicit"
            }
        }

        $issueCandidates = @(
            (Join-Path $issueDir "brand.yaml"),
            (Join-Path $issueDir "brand.yml")
        )
        foreach ($candidate in $issueCandidates) {
            if (Test-Path $candidate -PathType Leaf) {
                $this.Logger.Info("Using article-local brand config file: $candidate")
                return [pscustomobject]@{
                    Path = (Resolve-Path $candidate).Path
                    Source = "issue-local"
                }
            }
        }

        if (-not [string]::IsNullOrWhiteSpace($profileDir)) {
            $profileCandidates = @("brand.yaml", "brand.yml")
            foreach ($candidate in $profileCandidates) {
                $path = Join-Path $profileDir $candidate
                if (Test-Path $path -PathType Leaf) {
                    $this.Logger.Info("Using brand profile config file: $path")
                    return [pscustomobject]@{
                        Path = (Resolve-Path $path).Path
                        Source = "profile"
                    }
                }
            }
        }

        $fallbackConfig = Join-Path $templateRoot "template\branding\default\brand.default.yml"
        if (-not (Test-Path $fallbackConfig -PathType Leaf)) {
            throw "Default brand config file is missing: $fallbackConfig"
        }

        $this.Logger.Info("Article-local brand config was not found. Falling back to default brand config: $fallbackConfig")
        return [pscustomobject]@{
            Path = (Resolve-Path $fallbackConfig).Path
            Source = "default"
        }
    }

    hidden [pscustomobject]ResolveAssetsDirectoryPath([string]$issueDir, [string]$profileDir, [string]$resolvedConfigPath, [string]$configSource, [string]$explicitAssetsDir) {
        if (-not [string]::IsNullOrWhiteSpace($explicitAssetsDir)) {
            return [pscustomobject]@{
                Path = $this.ResolveDirectoryPath($issueDir, $explicitAssetsDir, "Brand assets directory")
                Source = "explicit"
            }
        }

        $articleAssetsDir = Join-Path $issueDir "brand\assets"
        if (Test-Path $articleAssetsDir -PathType Container) {
            $this.Logger.Info("Using article-local brand assets directory: $articleAssetsDir")
            return [pscustomobject]@{
                Path = (Resolve-Path $articleAssetsDir).Path
                Source = "issue-local"
            }
        }

        if (-not [string]::IsNullOrWhiteSpace($profileDir)) {
            $profileAssetsDir = Join-Path $profileDir "assets"
            if (Test-Path $profileAssetsDir -PathType Container) {
                $this.Logger.Info("Using brand profile assets directory: $profileAssetsDir")
                return [pscustomobject]@{
                    Path = (Resolve-Path $profileAssetsDir).Path
                    Source = "profile"
                }
            }
        }

        if (-not [string]::IsNullOrWhiteSpace($resolvedConfigPath)) {
            $configDirectory = Split-Path -Parent $resolvedConfigPath
            $siblingAssetsDir = Join-Path $configDirectory "assets"
            if (Test-Path $siblingAssetsDir -PathType Container) {
                $this.Logger.Info("Using brand assets directory next to config file: $siblingAssetsDir")
                return [pscustomobject]@{
                    Path = (Resolve-Path $siblingAssetsDir).Path
                    Source = "config-sibling"
                }
            }

            if ($configSource -eq "default") {
                $this.Logger.Info("Using default brand config directory as assets directory: $configDirectory")
                return [pscustomobject]@{
                    Path = (Resolve-Path $configDirectory).Path
                    Source = "default"
                }
            }
        }

        $this.Logger.Info("No custom brand assets directory was found. Default template assets will be used.")
        return [pscustomobject]@{
            Path = $null
            Source = "template-default"
        }
    }

    hidden [string]ResolveDirectoryPath([string]$issueDir, [string]$directoryPath, [string]$label) {
        $resolved = $directoryPath
        if (-not [System.IO.Path]::IsPathRooted($resolved)) {
            $resolved = Join-Path $issueDir $resolved
        }

        if (-not (Test-Path $resolved -PathType Container)) {
            throw "$label is missing or invalid: $resolved"
        }

        return (Resolve-Path $resolved).Path
    }

    hidden [string]ResolveFilePath([string]$issueDir, [string]$filePath, [string]$label) {
        $resolved = $filePath
        if (-not [System.IO.Path]::IsPathRooted($resolved)) {
            $resolved = Join-Path $issueDir $resolved
        }

        if (-not (Test-Path $resolved -PathType Leaf)) {
            throw "$label is missing or invalid: $resolved"
        }

        return (Resolve-Path $resolved).Path
    }
}

class AuthorsConfigurationResolver {
    [BuildLogger]$Logger

    AuthorsConfigurationResolver([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [string]Resolve([string]$issueDir, [string]$explicitConfig) {
        if (-not [string]::IsNullOrWhiteSpace($explicitConfig)) {
            return $this.ResolveFilePath($issueDir, $explicitConfig, "Authors config file")
        }

        $issueCandidates = @(
            (Join-Path $issueDir "authors.yaml"),
            (Join-Path $issueDir "authors.yml")
        )
        foreach ($candidate in $issueCandidates) {
            if (Test-Path $candidate -PathType Leaf) {
                $this.Logger.Info("Using article-local authors config file: $candidate")
                return (Resolve-Path $candidate).Path
            }
        }

        $this.Logger.Info("Authors config file was not found. The builder will use inline Markdown author metadata.")
        return $null
    }

    hidden [string]ResolveFilePath([string]$issueDir, [string]$filePath, [string]$label) {
        $resolved = $filePath
        if (-not [System.IO.Path]::IsPathRooted($resolved)) {
            $resolved = Join-Path $issueDir $resolved
        }

        if (-not (Test-Path $resolved -PathType Leaf)) {
            throw "$label is missing or invalid: $resolved"
        }

        return (Resolve-Path $resolved).Path
    }
}

class BrandContractValidator {
    [BuildLogger]$Logger

    BrandContractValidator([BuildLogger]$logger) {
        $this.Logger = $logger
    }

    [void]Validate([string]$brandConfigPath, [string]$brandAssetsDir) {
        if ([string]::IsNullOrWhiteSpace($brandConfigPath) -or -not (Test-Path $brandConfigPath -PathType Leaf)) {
            throw "Brand contract validator received an invalid config file path: $brandConfigPath"
        }

        $requiredAssetFiles = $this.ReadYamlList($brandConfigPath, "zg_brand_required_asset_files")
        if ($requiredAssetFiles.Count -eq 0) {
            $this.Logger.Info("Brand contract validation skipped: no 'zg_brand_required_asset_files' were declared in $brandConfigPath")
            return
        }

        if ([string]::IsNullOrWhiteSpace($brandAssetsDir)) {
            throw "Brand contract validation failed: required brand assets are declared, but no assets directory was resolved."
        }

        foreach ($assetFile in $requiredAssetFiles) {
            $candidatePath = Join-Path $brandAssetsDir $assetFile
            if (-not (Test-Path $candidatePath -PathType Leaf)) {
                throw "Brand contract validation failed: required brand asset is missing '$assetFile' in $brandAssetsDir"
            }

            $this.Logger.Info("Brand contract validation passed for asset: $candidatePath")
        }
    }

    hidden [string[]]ReadYamlList([string]$yamlPath, [string]$key) {
        # Narrow parser by design: supports only YAML block-list format:
        # key:
        #   - "value1"
        #   - "value2"
        # Inline arrays (key: ["value1","value2"]) are intentionally not supported.
        $yamlLines = Get-Content -Path $yamlPath -Encoding utf8
        $results = New-Object System.Collections.Generic.List[string]
        $insideList = $false
        $baseIndent = 0

        foreach ($line in $yamlLines) {
            if ($line -match "^\s*#") {
                continue
            }

            if (-not $insideList) {
                if ($line -match "^(?<indent>\s*)$([Regex]::Escape($key))\s*:\s*$") {
                    $insideList = $true
                    $baseIndent = $matches["indent"].Length
                }
                continue
            }

            if ([string]::IsNullOrWhiteSpace($line)) {
                continue
            }

            if ($line -match "^(?<indent>\s*)-(?<value>.+)$") {
                if ($matches["indent"].Length -le $baseIndent) {
                    break
                }

                $value = $matches["value"].Trim()
                $value = $value.Trim("'").Trim('"')
                if (-not [string]::IsNullOrWhiteSpace($value)) {
                    [void]$results.Add($value)
                }

                continue
            }

            if ($line -match "^\s*\w[\w-]*\s*:") {
                break
            }
        }

        return $results.ToArray()
    }
}

function Find-TemplateRoot([string]$start) {
    $dir = (Resolve-Path $start).Path
    while ($true) {
        $tplDir = Join-Path $dir "template"
        $clsPath = Join-Path $dir "ZGJournalArticle_2026.cls"
        if ((Test-Path $tplDir) -and (Test-Path $clsPath)) {
            return $dir
        }

        $parent = Split-Path $dir -Parent
        if ([string]::IsNullOrWhiteSpace($parent) -or $parent -eq $dir) {
            throw "Template root not found (missing 'template' and 'ZGJournalArticle_2026.cls') starting from: $start"
        }

        $dir = (Resolve-Path $parent).Path
    }
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($IssueDir)) {
    $IssueDir = $scriptDir
}

$pathNamingPolicyValidator = [FilesystemPathNamingPolicyValidator]::new()
$pathNamingPolicyValidator.ValidatePathNamingPolicy($IssueDir, "Issue directory")
$pathNamingPolicyValidator.ValidatePathNamingPolicy($InputMd, "Input Markdown")

$IssueDir = (Resolve-Path $IssueDir).Path
Set-Location $IssueDir

$logger = [BuildLogger]::new($IssueDir, $LogFileName, $AppendLog.IsPresent)
$temporaryBibliographyRenderFiles = New-Object System.Collections.Generic.List[string]
$runner = $null

try {
    if ([string]::IsNullOrWhiteSpace($TemplateRoot)) {
        $TemplateRoot = Find-TemplateRoot $scriptDir
    }
    $TemplateRoot = (Resolve-Path $TemplateRoot).Path

    if (-not (Test-Path $InputMd)) {
        throw "Input Markdown file not found: '$InputMd' in $IssueDir"
    }

    if (-not $OutputName -or [string]::IsNullOrWhiteSpace($OutputName)) {
        $OutputName = [System.IO.Path]::GetFileNameWithoutExtension($InputMd)
    }
    $pathNamingPolicyValidator.ValidatePathNamingPolicy($OutputName, "Output name")

    $runner = [ExternalCommandRunner]::new($logger)
    $toolchainChecker = [ToolchainPreflightChecker]::new($logger)
    $toolchainChecker.ValidateRequiredCommands(@("pandoc", "xelatex", "pandoc-crossref"))

    $logger.Info("Script directory: $scriptDir")
    $logger.Info("Issue directory: $IssueDir")
    $logger.Info("Template root: $TemplateRoot")
    $logger.Info("Input Markdown: $InputMd")
    $logger.Info("Output name: $OutputName")
    if ($AppendLog) {
        $logger.Info("Log mode: append to existing log file.")
    }
    else {
        $logger.Info("Log mode: overwrite existing log file.")
    }

    $inputMdPath = Join-Path $IssueDir $InputMd
    $brandResolver = [BrandConfigurationResolver]::new($logger)
    $brandSettings = $brandResolver.Resolve($IssueDir, $TemplateRoot, $BrandProfileDir, $BrandConfig, $BrandAssetsDir)
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.ProfileDir)) {
        $logger.Info("Brand profile directory: $($brandSettings.ProfileDir)")
    }
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.ConfigPath)) {
        $logger.Info("Brand config metadata file: $($brandSettings.ConfigPath)")
    }
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.AssetsDir)) {
        $logger.Info("Brand assets directory: $($brandSettings.AssetsDir)")
    }
    $logger.Info("Brand resolution source (config): $($brandSettings.ConfigSource)")
    $logger.Info("Brand resolution source (assets): $($brandSettings.AssetsSource)")
    if (
        $brandSettings.ConfigSource -ne $brandSettings.AssetsSource -and
        $brandSettings.AssetsSource -ne "template-default"
    ) {
        $logger.Info("Brand sources are mixed by design (config source '$($brandSettings.ConfigSource)' + assets source '$($brandSettings.AssetsSource)'). This is valid, but verify expected logo/colors before publishing.")
    }

    $authorsResolver = [AuthorsConfigurationResolver]::new($logger)
    $authorsConfigPath = $authorsResolver.Resolve($IssueDir, $AuthorsConfig)
    if (-not [string]::IsNullOrWhiteSpace($authorsConfigPath)) {
        $logger.Info("Authors config metadata file: $authorsConfigPath")
    }

    $metadataFiles = New-Object System.Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($authorsConfigPath)) {
        $metadataFiles.Add($authorsConfigPath)
    }
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.ConfigPath)) {
        $metadataFiles.Add($brandSettings.ConfigPath)
    }

    $metadataReader = [PandocMetadataReader]::new($runner, $logger)
    $metadata = $metadataReader.Read($inputMdPath, $IssueDir, $metadataFiles.ToArray())

    $templateResolver = [TemplateFileResolver]::new($logger)
    $tplTex = $templateResolver.ResolvePandocTemplate($TemplateRoot)

    $inlinePathFilterPath = Join-Path $scriptDir "filters\zg-breakable-inline-paths.lua"
    if (-not (Test-Path -LiteralPath $inlinePathFilterPath)) {
        throw "Required Pandoc Lua filter is missing: $inlinePathFilterPath"
    }
    $logger.Info("Using Pandoc Lua filter for breakable inline paths: $inlinePathFilterPath")

    $layoutChecker = [TemplateLayoutChecker]::new($logger)
    $layoutChecker.Validate($TemplateRoot, $tplTex)

    $brandContractValidator = [BrandContractValidator]::new($logger)
    $brandContractValidator.Validate($brandSettings.ConfigPath, $brandSettings.AssetsDir)

    $preflightValidator = [MetadataPreflightValidator]::new($logger)
    $preflightValidator.ValidateRequiredAuthor([bool]$metadata.HasAnyAuthor)
    $preflightValidator.ValidateRequiredAbstract([bool]$metadata.HasAbstract)
    $preflightValidator.ValidateUnicodeFontGroups($metadata.UnicodeFontGroups)
    $preflightValidator.ValidateFallbackTemplate($TemplateRoot, $metadata.UnicodeFallbackTemplate)
    $preflightValidator.ValidateBibliographySectionsAgainstBibliographyList($metadata.BibliographyPaths, $metadata.BibliographySections)

    if ($NormalizeDoubleDates) {
        if ($NormalizeMode -eq "none") {
            throw "-NormalizeDoubleDates requires -NormalizeMode all or -NormalizeMode keys."
        }

        $parsedKeys = @()
        if ($NormalizeMode -eq "keys") {
            if ([string]::IsNullOrWhiteSpace($NormalizeKeys)) {
                throw "-NormalizeMode keys requires -NormalizeKeys with a comma-separated list of bibliography keys."
            }

            $parsedKeys = @($NormalizeKeys -split ',' | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        }

        $configResolver = [BibliographyConfigResolver]::new($logger)
        $configPath = $configResolver.Resolve($IssueDir, $ConfigJson, $metadata.BibliographyPaths)

        if (-not [string]::IsNullOrWhiteSpace($ConfigJson)) {
            $logger.Info("Using explicit bibliography config path: $configPath")
        }
        elseif ($metadata.BibliographyPaths.Count -gt 0) {
            $logger.Info("Using bibliography config path from Markdown YAML metadata: $configPath")
        }
        else {
            $logger.Info("Using auto-detected bibliography config path in issue directory: $configPath")
        }

        if (-not (Test-Path $configPath)) {
            throw "Config JSON file not found: $configPath"
        }

        $normalizer = [BibliographyDateNormalizer]::new($logger)
        [void]$normalizer.NormalizeFile($configPath, $NormalizeMode, $parsedKeys)
    }

    $cslPath = Join-Path $TemplateRoot "template\zg_nocontextualvolume_rev2026.csl"
    $effectiveInputPath = $inputMdPath
    $sectionedBibliographyRenderer = $null
    $sectionedBibliographyLatex = $null
    if ($metadata.BibliographySections.Count -gt 0) {
        $sectionedBibliographyRenderer = [SectionedBibliographyRenderer]::new($runner, $logger)
        $sectionedBibliographyLatex = $sectionedBibliographyRenderer.RenderSectionedBibliographyLatex(
            $IssueDir,
            $cslPath,
            $metadata.BibliographySections,
            [bool]$metadata.LinkCitations,
            $temporaryBibliographyRenderFiles
        )
        $logger.Info("Sectioned bibliography renderer prepared LaTeX replacement block for post-processing.")
    }

    $pandocArgs = @(
        "--filter=pandoc-crossref",
        "--lua-filter=$inlinePathFilterPath",
        "--citeproc",
        "-C",
        "-s",
        "-t", "latex",
        "-f", "markdown",
        $effectiveInputPath,
        "-o", "$OutputName.tex",
        "--csl=$cslPath",
        "--template=$tplTex"
    )
    $pandocArgs += "-M"
    $pandocArgs += ("link-citations=" + ($(if ($metadata.LinkCitations) { "true" } else { "false" })))
    $logger.Info("Citation-to-bibliography hyperlinks are " + ($(if ($metadata.LinkCitations) { "enabled" } else { "disabled" })) + " (link-citations metadata).")
    if (-not [string]::IsNullOrWhiteSpace($authorsConfigPath)) {
        $pandocArgs += "--metadata-file=$authorsConfigPath"
    }
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.ConfigPath)) {
        $pandocArgs += "--metadata-file=$($brandSettings.ConfigPath)"
    }
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.AssetsDir)) {
        $normalizedAssetsDir = $brandSettings.AssetsDir.Replace('\', '/')
        $pandocArgs += "-M"
        $pandocArgs += "zg_brand_assets_dir=$normalizedAssetsDir"
    }
    if ($metadata.DisableGlobalReferences -and $metadata.BibliographySections.Count -eq 0) {
        $pandocArgs += "-M"
        $pandocArgs += "suppress-bibliography=true"
        $logger.Info("Global citeproc bibliography block is disabled (suppress-bibliography=true).")
    }
    elseif ($metadata.BibliographySections.Count -gt 0) {
        $logger.Info("Global citeproc bibliography block will be generated first and then replaced with sectioned bibliography LaTeX.")
    }

    $logger.Info("Running pandoc in $IssueDir")
    $runner.Run("pandoc", $pandocArgs)

    $texInputPath = Join-Path $IssueDir "$OutputName.tex"
    if (-not (Test-Path $texInputPath)) {
        throw "Expected TeX file not found: $texInputPath"
    }
    if ($metadata.BibliographySections.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace($sectionedBibliographyLatex)) {
        $sectionedBibliographyRenderer.ReplaceGlobalBibliographyBlockInTex(
            $texInputPath,
            $sectionedBibliographyLatex
        )
    }

    $oldTexInputs = $env:TEXINPUTS
    $texInputRootParts = @(
        $IssueDir,
        $TemplateRoot,
        (Join-Path $TemplateRoot "template")
    )
    if (-not [string]::IsNullOrWhiteSpace($brandSettings.AssetsDir)) {
        $texInputRootParts += $brandSettings.AssetsDir
    }

    $texInputRoot = ($texInputRootParts | ForEach-Object { "$_;" }) -join ""
    if ([string]::IsNullOrWhiteSpace($oldTexInputs)) {
        $env:TEXINPUTS = $texInputRoot
    }
    else {
        $env:TEXINPUTS = "$texInputRoot$oldTexInputs"
    }

    $xeLatexRuntimeConfigurator = [XeLatexRuntimeConfigurator]::new($logger)
    $xeLatexRuntimeConfigurator.Prepare($TemplateRoot)

    $logger.Info("Running XeLaTeX from template root: $TemplateRoot")
    Push-Location $TemplateRoot
    try {
        $logger.Info("Running XeLaTeX (1/2)")
        $runner.Run(
            "xelatex",
            @(
                "-interaction=nonstopmode",
                "-halt-on-error",
                "-output-directory=$IssueDir",
                "$texInputPath"
            )
        )

        $logger.Info("Running XeLaTeX (2/2)")
        $runner.Run(
            "xelatex",
            @(
                "-interaction=nonstopmode",
                "-halt-on-error",
                "-output-directory=$IssueDir",
                "$texInputPath"
            )
        )
    }
    finally {
        $env:TEXINPUTS = $oldTexInputs
        $xeLatexRuntimeConfigurator.Restore()
        Pop-Location
    }

    $xeLatexLogPath = Join-Path $IssueDir "$OutputName.log"

    $xeLatexLogValidator = [XeLatexLogValidator]::new($logger)
    $xeLatexLogValidator.FailOnMissingCharacters($xeLatexLogPath)

    if (-not $KeepXeLaTeXLog) {
        if (Test-Path $xeLatexLogPath) {
            Remove-Item -Path $xeLatexLogPath -Force
            $logger.Info(
                "Removed XeLaTeX engine log to keep a single consolidated build log: $xeLatexLogPath"
            )
        }
    }

    $logger.Info("Build completed. Generated $OutputName.tex / $OutputName.pdf in $IssueDir")
}
catch {
    $logger.Error("Build failed: $($_.Exception.Message)")
    throw
}
finally {
    if ($null -ne $runner -and $temporaryBibliographyRenderFiles.Count -gt 0) {
        try {
            $cleanupRenderer = [SectionedBibliographyRenderer]::new($runner, $logger)
            $cleanupRenderer.CleanupTemporaryFiles($temporaryBibliographyRenderFiles.ToArray())
        }
        catch {
            $logger.Warning("Temporary bibliography cleanup failed: $($_.Exception.Message)")
        }
    }
}