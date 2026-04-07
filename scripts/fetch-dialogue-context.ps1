#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Query,

    [ValidateRange(1, 20)]
    [int]$Limit = 5,

    [ValidateSet("low", "medium", "high")]
    [string]$MeanLevel = "medium",

    [ValidateSet("Auto", "Custom", "HuggingFace", "Wikiquote", "Local")]
    [string]$Provider = "Auto",

    [string]$Endpoint = $env:MEAN_GIRL_DIALOGUE_API_URL,

    [ValidateSet("GET", "POST")]
    [string]$Method = $(if ($env:MEAN_GIRL_DIALOGUE_API_METHOD) { $env:MEAN_GIRL_DIALOGUE_API_METHOD.ToUpperInvariant() } else { "GET" }),

    [string]$QueryParam = $(if ($env:MEAN_GIRL_DIALOGUE_QUERY_PARAM) { $env:MEAN_GIRL_DIALOGUE_QUERY_PARAM } else { "q" }),
    [string]$LimitParam = $(if ($env:MEAN_GIRL_DIALOGUE_LIMIT_PARAM) { $env:MEAN_GIRL_DIALOGUE_LIMIT_PARAM } else { "limit" }),
    [string]$ApiKey = $env:MEAN_GIRL_DIALOGUE_API_KEY,
    [string]$AuthHeader = $(if ($env:MEAN_GIRL_DIALOGUE_API_HEADER) { $env:MEAN_GIRL_DIALOGUE_API_HEADER } else { "Authorization" }),
    [string]$AuthScheme = $(if ($env:MEAN_GIRL_DIALOGUE_API_AUTH_SCHEME) { $env:MEAN_GIRL_DIALOGUE_API_AUTH_SCHEME } else { "Bearer" }),
    [string]$BodyQueryField = $(if ($env:MEAN_GIRL_DIALOGUE_BODY_QUERY_FIELD) { $env:MEAN_GIRL_DIALOGUE_BODY_QUERY_FIELD } else { "query" }),
    [string]$BodyLimitField = $(if ($env:MEAN_GIRL_DIALOGUE_BODY_LIMIT_FIELD) { $env:MEAN_GIRL_DIALOGUE_BODY_LIMIT_FIELD } else { "limit" }),
    [string]$SourceName = $(if ($env:MEAN_GIRL_DIALOGUE_SOURCE_NAME) { $env:MEAN_GIRL_DIALOGUE_SOURCE_NAME } else { "external-dialogue-corpus" }),
    [string]$HfDatasets = $(if ($env:MEAN_GIRL_DIALOGUE_HF_DATASETS) { $env:MEAN_GIRL_DIALOGUE_HF_DATASETS } else { "sedthh/tv_dialogue" }),
    [string]$HfToken = $env:HF_TOKEN,
    [int]$TimeoutSec = $(if ($env:MEAN_GIRL_REMOTE_TIMEOUT_SEC) { [int]$env:MEAN_GIRL_REMOTE_TIMEOUT_SEC } else { 12 }),
    [string]$CorpusPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "assets/dialogue_seeds.json"),
    [string]$HighCnCorpusPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "assets/high_cn_dialogue_templates.json")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Strip-Html {
    param([AllowNull()][string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return ""
    }

    $clean = [regex]::Replace($Text, "<[^>]+>", " ")
    $clean = $clean.Replace("&quot;", '"').Replace("&#39;", "'").Replace("&amp;", "&").Replace("&nbsp;", " ")
    $clean = [regex]::Replace($clean, "\s+", " ")
    return $clean.Trim()
}

function Normalize-Text {
    param([AllowNull()][string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return ""
    }

    $clean = $Text.ToLowerInvariant()
    $clean = [regex]::Replace($clean, "[^\p{L}\p{Nd}\s-]", " ")
    $clean = [regex]::Replace($clean, "\s+", " ")
    return $clean.Trim()
}

function Test-ContainsCjk {
    param([AllowNull()][string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $false
    }

    return [bool]($Text -match "[\p{IsCJKUnifiedIdeographs}]")
}

function Get-Terms {
    param([string]$Text)

    $stopWords = @(
        "a", "an", "and", "are", "as", "at", "be", "but", "by", "for", "from",
        "how", "i", "if", "in", "into", "is", "it", "just", "me", "my", "of",
        "on", "or", "our", "so", "that", "the", "their", "them", "this", "to",
        "was", "we", "with", "you", "your"
    )

    $seen = @{}
    $terms = New-Object System.Collections.Generic.List[string]
    $normalized = Normalize-Text $Text

    foreach ($term in $normalized.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries)) {
        if ($term.Length -lt 2) {
            continue
        }
        if ($stopWords -contains $term) {
            continue
        }
        if (-not $seen.ContainsKey($term)) {
            $seen[$term] = $true
            $terms.Add($term)
        }
    }

    foreach ($match in [regex]::Matches($normalized, "[\p{IsCJKUnifiedIdeographs}]{2,}")) {
        $value = $match.Value
        if (-not $seen.ContainsKey($value)) {
            $seen[$value] = $true
            $terms.Add($value)
        }

        if ($value.Length -gt 2) {
            foreach ($size in @(2, 3, 4)) {
                if ($value.Length -lt $size) {
                    continue
                }
                for ($index = 0; $index -le ($value.Length - $size); $index++) {
                    $chunk = $value.Substring($index, $size)
                    if (-not $seen.ContainsKey($chunk)) {
                        $seen[$chunk] = $true
                        $terms.Add($chunk)
                    }
                }
            }
        }
    }

    if ($terms.Count -eq 0 -and -not [string]::IsNullOrWhiteSpace($normalized)) {
        $terms.Add($normalized)
    }

    return @($terms)
}

function Get-QueryVariants {
    param(
        [string]$Text,
        [string]$RequestedMeanLevel
    )

    $variants = New-Object System.Collections.Generic.List[string]
    $seen = @{}
    $styleHints = @(Get-StyleHints -Text $Text -RequestedMeanLevel $RequestedMeanLevel)
    $hintBundle = (($styleHints | Select-Object -First 3) -join " ")

    foreach ($candidate in @($Text, (Normalize-Text $Text), ((Get-Terms -Text $Text) -join " "), $hintBundle) + $styleHints) {
        $value = Strip-Html ([string]$candidate)
        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }
        if (-not $seen.ContainsKey($value)) {
            $seen[$value] = $true
            $variants.Add($value)
        }
    }

    return @($variants | Select-Object -First 10)
}

function Get-MeanLevelRank {
    param([string]$Level)

    switch (($Level ?? "").ToLowerInvariant()) {
        "medium" { return 2 }
        "high" { return 3 }
        default { return 1 }
    }
}

function Resolve-MeanLevel {
    param(
        [AllowNull()]$Intensity,
        [string]$Reply,
        [string[]]$Tags,
        [string]$Move
    )

    $value = (($Intensity ?? "") -as [string])
    switch (($value ?? "").ToLowerInvariant()) {
        "soft" { return "low" }
        "low" { return "low" }
        "sharp" { return "medium" }
        "medium" { return "medium" }
        "lethal" { return "high" }
        "high" { return "high" }
    }

    $joined = Normalize-Text ((@($Tags) -join " ") + " " + $Reply + " " + $Move)
    if ($joined -match "(brutal|ruthless|savage|humiliation|merciless|high)") {
        return "high"
    }
    if ($joined -match "(sharp|dismiss|contempt|cold|cutting|medium)") {
        return "medium"
    }
    return "low"
}

function Get-MeanLevelBoost {
    param(
        [string]$Requested,
        [string]$Candidate
    )

    $delta = [math]::Abs((Get-MeanLevelRank $Requested) - (Get-MeanLevelRank $Candidate))
    switch ($delta) {
        0 { return 5.0 }
        1 { return 0.5 }
        default { return -2.5 }
    }
}

function Get-MoveBoost {
    param(
        [string]$RequestedMeanLevel,
        [string]$Move
    )

    $value = Normalize-Text $Move
    switch ($RequestedMeanLevel) {
        "high" {
            if ($value -match "(faux[ -]concern|social[ -]demotion|velvet[ -]knife|immaculate[ -]exit|smiling[ -]malice)") { return 2.0 }
            return 0.3
        }
        "medium" {
            if ($value -match "(velvet[ -]knife|social[ -]demotion|bored[ -]superiority|immaculate[ -]exit|smiling[ -]malice)") { return 1.3 }
            return 0.2
        }
        default {
            if ($value -match "(faux[ -]concern|velvet[ -]knife|immaculate[ -]exit)") { return 0.8 }
            return 0.1
        }
    }
}

function Get-StyleHints {
    param(
        [string]$Text,
        [string]$RequestedMeanLevel
    )

    $pool = Normalize-Text $Text
    $hints = New-Object System.Collections.Generic.List[string]
    $seen = @{}

    $maps = @(
        @{ Pattern = "(fake friend|two faced|betray|假朋友|塑料|两面|背刺)"; Hints = @("fake friend", "performative sincerity", "social betrayal") },
        @{ Pattern = "(innocent|装无辜|白莲|装可怜|无辜)"; Hints = @("performative innocence", "innocent act", "faux concern") },
        @{ Pattern = "(passive aggressive|shade|阴阳|内涵|阴阳怪气)"; Hints = @("passive aggressive", "catty shade", "social downgrade") },
        @{ Pattern = "(ex|前任|旧情)"; Hints = @("ex text", "boundary", "dismissive comeback") },
        @{ Pattern = "(credit|coworker|office|boss|抢功劳|职场|老板)"; Hints = @("stealing credit", "office politics", "competence versus confidence") },
        @{ Pattern = "(apology|sorry|道歉|假道歉)"; Hints = @("fake apology", "rehearsed apology", "accountability") },
        @{ Pattern = "(post|caption|social media|instagram|tiktok|朋友圈|发帖)"; Hints = @("social media shade", "caption energy", "public embarrassment") },
        @{ Pattern = "(attention|perform|装|做作|表演型)"; Hints = @("trying too hard", "performative", "attention seeking") }
    )

    foreach ($entry in $maps) {
        if ($pool -match $entry.Pattern) {
            foreach ($hint in $entry.Hints) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
    }

    switch ($RequestedMeanLevel) {
        "high" {
            foreach ($hint in @("social humiliation", "faux concern", "cold read", "smiling malice")) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
        "medium" {
            foreach ($hint in @("pointed comeback", "cold social downgrade", "clean shade")) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
        default {
            foreach ($hint in @("polished shade", "lightly catty")) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
    }

    return @($hints)
}

function Get-CorpusPaths {
    param(
        [string]$PrimaryPath,
        [string]$AdditionalHighCnPath,
        [string]$RequestedMeanLevel,
        [string]$LookupQuery
    )

    $paths = New-Object System.Collections.Generic.List[string]
    foreach ($candidate in @($PrimaryPath)) {
        if (-not [string]::IsNullOrWhiteSpace($candidate)) {
            $paths.Add($candidate)
        }
    }

    if (($RequestedMeanLevel -eq "high" -or (Test-ContainsCjk $LookupQuery)) -and -not [string]::IsNullOrWhiteSpace($AdditionalHighCnPath)) {
        $paths.Add($AdditionalHighCnPath)
    }

    return @($paths | Select-Object -Unique)
}

function Get-RecordLevelValue {
    param($Record)

    if ($Record.PSObject.Properties.Name -contains "meanLevel" -and $null -ne $Record.meanLevel) {
        return $Record.meanLevel
    }
    if ($Record.PSObject.Properties.Name -contains "intensity") {
        return $Record.intensity
    }
    return $null
}

function Score-Dialogue {
    param(
        [string]$User,
        [string]$Reply,
        [string[]]$Tags,
        [string]$Move,
        [string]$RequestedMeanLevel,
        [string]$CandidateMeanLevel,
        [string[]]$Terms
    )

    $pool = Normalize-Text ((@($Tags) -join " ") + " " + $User + " " + $Reply + " " + $Move)
    $score = 0.0

    foreach ($term in $Terms) {
        $exactToken = "(^| )" + [regex]::Escape($term) + "( |$)"
        if ($pool -match $exactToken) {
            $score += 4
        } elseif ($pool.Contains($term)) {
            $score += 2
        }
    }

    $score += Get-MeanLevelBoost -Requested $RequestedMeanLevel -Candidate $CandidateMeanLevel
    $score += Get-MoveBoost -RequestedMeanLevel $RequestedMeanLevel -Move $Move
    if ((Normalize-Text $Reply).Length -gt 18) {
        $score += 0.5
    }

    return $score
}

function Get-Excerpt {
    param(
        [AllowNull()][string]$Text,
        [int]$MaxLength = 320
    )

    $clean = Strip-Html $Text
    if ([string]::IsNullOrWhiteSpace($clean)) {
        return ""
    }

    if ($clean.Length -gt $MaxLength) {
        return ($clean.Substring(0, $MaxLength).Trim() + "...")
    }

    return $clean.Trim()
}

function New-DialogueRecord {
    param(
        [string]$User,
        [string]$Reply,
        [string[]]$Tags,
        [string]$Move,
        [string]$Intensity,
        [string]$Source,
        [double]$Score
    )

    return [pscustomobject][ordered]@{
        user = $User.Trim()
        reply = $Reply.Trim()
        tags = @($Tags | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique)
        move = $Move
        intensity = $Intensity
        source = $Source
        score = [math]::Round($Score, 2)
    }
}

function Invoke-JsonRequest {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri,
        [hashtable]$Headers = @{},
        [ValidateSet("GET", "POST")]
        [string]$RequestMethod = "GET",
        [AllowNull()]$Body = $null
    )

    $request = @{
        Uri = $Uri
        Method = $RequestMethod
        Headers = $Headers
        TimeoutSec = $TimeoutSec
        ErrorAction = "Stop"
    }

    if ($RequestMethod -eq "POST" -and $null -ne $Body) {
        $request["ContentType"] = "application/json"
        $request["Body"] = ($Body | ConvertTo-Json -Depth 6)
    }

    return Invoke-RestMethod @request
}

function Convert-ToDialoguePair {
    param(
        [string]$Snippet,
        [string]$FallbackUser
    )

    $clean = $Snippet -replace "\r", ""
    $clean = $clean -replace "(?<=[.!?。！？])\s+(?=[A-Z\[])", "`n"
    $lines = @($clean -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })

    if ($lines.Count -ge 2) {
        return @{
            user = (Get-Excerpt -Text $lines[0] -MaxLength 140)
            reply = (Get-Excerpt -Text $lines[1] -MaxLength 200)
        }
    }

    return @{
        user = $FallbackUser
        reply = (Get-Excerpt -Text $Snippet -MaxLength 220)
    }
}

function Get-StringFields {
    param($Value)

    $results = New-Object System.Collections.Generic.List[string]

    if ($null -eq $Value) {
        return @()
    }

    if ($Value -is [string]) {
        if (-not [string]::IsNullOrWhiteSpace($Value)) {
            $results.Add($Value)
        }
        return @($results)
    }

    if ($Value -is [System.Collections.IEnumerable] -and -not ($Value -is [string])) {
        foreach ($entry in $Value) {
            foreach ($child in @(Get-StringFields -Value $entry)) {
                $results.Add($child)
            }
        }
        return @($results)
    }

    foreach ($property in $Value.PSObject.Properties) {
        foreach ($child in @(Get-StringFields -Value $property.Value)) {
            $results.Add($child)
        }
    }

    return @($results)
}

function Extract-DialogueSnippet {
    param(
        [string]$Text,
        [string[]]$Terms
    )

    $clean = Get-Excerpt -Text $Text -MaxLength 1200
    if ([string]::IsNullOrWhiteSpace($clean)) {
        return ""
    }

    $normalized = Normalize-Text $clean
    $matchIndex = -1
    foreach ($term in $Terms) {
        $termIndex = $normalized.IndexOf($term)
        if ($termIndex -ge 0) {
            $matchIndex = $termIndex
            break
        }
    }

    if ($matchIndex -ge 0 -and $clean.Length -gt 320) {
        $start = [Math]::Max(0, $matchIndex - 120)
        $length = [Math]::Min(360, $clean.Length - $start)
        return (Get-Excerpt -Text $clean.Substring($start, $length) -MaxLength 320)
    }

    return (Get-Excerpt -Text $clean -MaxLength 320)
}

function Expand-DialoguePayload {
    param(
        $Payload,
        [string]$DefaultSource,
        [string]$FallbackUser,
        [int]$Depth = 0
    )

    if ($null -eq $Payload -or $Depth -gt 5) {
        return @()
    }

    $results = @()

    if ($Payload -is [string]) {
        if (-not [string]::IsNullOrWhiteSpace($Payload)) {
            $pair = Convert-ToDialoguePair -Snippet $Payload -FallbackUser $FallbackUser
            $results += [pscustomobject]@{
                user = $pair.user
                reply = $pair.reply
                tags = @()
                move = "remote-dialogue"
                intensity = $null
                source = $DefaultSource
            }
        }
        return @($results)
    }

    if ($Payload -is [System.Collections.IEnumerable] -and -not ($Payload -is [string])) {
        foreach ($item in $Payload) {
            $results += @(Expand-DialoguePayload -Payload $item -DefaultSource $DefaultSource -FallbackUser $FallbackUser -Depth ($Depth + 1))
        }
        return @($results)
    }

    $user = $null
    foreach ($field in @("user", "prompt", "input", "question", "human", "message")) {
        if ($Payload.PSObject.Properties.Name -contains $field) {
            $candidate = Strip-Html ([string]$Payload.$field)
            if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                $user = $candidate
                break
            }
        }
    }

    $reply = $null
    foreach ($field in @("reply", "response", "assistant", "text", "content", "body", "line", "snippet")) {
        if ($Payload.PSObject.Properties.Name -contains $field) {
            $candidate = Strip-Html ([string]$Payload.$field)
            if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                $reply = $candidate
                break
            }
        }
    }

    if ($reply) {
        $tags = @()
        foreach ($field in @("tags", "keywords", "topic", "category", "categories")) {
            if (-not ($Payload.PSObject.Properties.Name -contains $field)) {
                continue
            }

            $value = $Payload.$field
            if ($value -is [System.Collections.IEnumerable] -and -not ($value -is [string])) {
                foreach ($entry in $value) {
                    if (-not [string]::IsNullOrWhiteSpace([string]$entry)) {
                        $tags += [string]$entry
                    }
                }
            } elseif (-not [string]::IsNullOrWhiteSpace([string]$value)) {
                $tags += [string]$value
            }
        }

        $intensity = $null
        foreach ($field in @("intensity", "meanLevel", "level")) {
            if ($Payload.PSObject.Properties.Name -contains $field) {
                $intensity = $Payload.$field
                break
            }
        }

        $source = $DefaultSource
        foreach ($field in @("source", "speaker", "author", "title")) {
            if ($Payload.PSObject.Properties.Name -contains $field) {
                $candidate = [string]$Payload.$field
                if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                    $source = $candidate
                    break
                }
            }
        }

        $results += [pscustomobject]@{
            user = $(if ($user) { $user } else { $FallbackUser })
            reply = $reply
            tags = @($tags)
            move = "remote-dialogue"
            intensity = $intensity
            source = $source
        }
    }

    foreach ($field in @("results", "data", "items", "rows", "matches", "documents")) {
        if ($Payload.PSObject.Properties.Name -contains $field) {
            $results += @(Expand-DialoguePayload -Payload $Payload.$field -DefaultSource $DefaultSource -FallbackUser $FallbackUser -Depth ($Depth + 1))
        }
    }

    return @($results)
}

function Get-HfDatasetDescriptors {
    param([string]$DescriptorText)

    $descriptors = New-Object System.Collections.Generic.List[object]
    foreach ($rawEntry in ($DescriptorText -split "[;,]" | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        $parts = $rawEntry -split "\|"
        $descriptors.Add([pscustomobject]@{
            dataset = [string]$parts[0]
            config = $(if ($parts.Count -gt 1) { [string]$parts[1] } else { "" })
            split = $(if ($parts.Count -gt 2) { [string]$parts[2] } else { "" })
        })
    }
    return @($descriptors)
}

function Resolve-HfDescriptor {
    param(
        [pscustomobject]$Descriptor,
        [hashtable]$Headers
    )

    if (-not [string]::IsNullOrWhiteSpace($Descriptor.config) -and -not [string]::IsNullOrWhiteSpace($Descriptor.split)) {
        return $Descriptor
    }

    $uri = "https://datasets-server.huggingface.co/splits?dataset={0}" -f [System.Uri]::EscapeDataString($Descriptor.dataset)
    $payload = Invoke-JsonRequest -Uri $uri -Headers $Headers
    $splitInfo = @($payload.splits | Select-Object -First 1)
    if ($splitInfo.Count -eq 0) {
        throw "No splits available for $($Descriptor.dataset)."
    }

    return [pscustomobject]@{
        dataset = $Descriptor.dataset
        config = [string]$splitInfo[0].config
        split = [string]$splitInfo[0].split
    }
}

function Invoke-HuggingFaceLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit,
        [string[]]$Terms
    )

    $headers = @{ Accept = "application/json" }
    if (-not [string]::IsNullOrWhiteSpace($HfToken)) {
        $headers["Authorization"] = "Bearer $HfToken"
    }

    try {
        $items = New-Object System.Collections.Generic.List[object]
        $descriptors = @(Get-HfDatasetDescriptors -DescriptorText $HfDatasets)
        foreach ($descriptor in $descriptors) {
            $resolved = Resolve-HfDescriptor -Descriptor $descriptor -Headers $headers
            $uri = "https://datasets-server.huggingface.co/search?dataset={0}&config={1}&split={2}&query={3}&offset=0&length={4}" -f `
                [System.Uri]::EscapeDataString($resolved.dataset), `
                [System.Uri]::EscapeDataString($resolved.config), `
                [System.Uri]::EscapeDataString($resolved.split), `
                [System.Uri]::EscapeDataString($LookupQuery), `
                [Math]::Min([Math]::Max($LookupLimit, 4), 8)
            $payload = Invoke-JsonRequest -Uri $uri -Headers $headers

            foreach ($rowEntry in @($payload.rows)) {
                $row = if ($rowEntry.PSObject.Properties.Name -contains "row") { $rowEntry.row } else { $rowEntry }
                $textCandidates = @(Get-StringFields -Value $row) | Sort-Object Length -Descending
                $bestText = $null
                foreach ($candidate in $textCandidates) {
                    if ((Strip-Html $candidate).Length -ge 40) {
                        $bestText = [string]$candidate
                        break
                    }
                }
                if ([string]::IsNullOrWhiteSpace($bestText)) {
                    continue
                }

                $snippet = Extract-DialogueSnippet -Text $bestText -Terms $Terms
                if ([string]::IsNullOrWhiteSpace($snippet)) {
                    continue
                }

                $pair = Convert-ToDialoguePair -Snippet $snippet -FallbackUser $Query
                $sourceParts = @($resolved.dataset)
                if ($row.PSObject.Properties.Name -contains "SOURCE" -and -not [string]::IsNullOrWhiteSpace([string]$row.SOURCE)) {
                    $sourceParts += [string]$row.SOURCE
                }

                $tags = @("huggingface", $resolved.dataset)
                foreach ($propertyName in @("SOURCE", "genre", "show", "title")) {
                    if ($row.PSObject.Properties.Name -contains $propertyName -and -not [string]::IsNullOrWhiteSpace([string]$row.$propertyName)) {
                        $tags += [string]$row.$propertyName
                    }
                }

                $items.Add([pscustomobject]@{
                    user = $pair.user
                    reply = $pair.reply
                    tags = @($tags)
                    move = "remote-dialogue"
                    intensity = $null
                    source = ($sourceParts -join " / ")
                })
            }
        }

        return @{
            used = $true
            error = $null
            items = @($items)
            source = "HuggingFace"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "HuggingFace"
        }
    }
}

function Invoke-WikiquoteLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit
    )

    try {
        $headers = @{ Accept = "application/json" }
        $searchUri = "https://en.wikiquote.org/w/api.php?action=query&list=search&srsearch={0}&srlimit={1}&format=json&origin=*" -f [System.Uri]::EscapeDataString($LookupQuery), [Math]::Min($LookupLimit, 8)
        $searchPayload = Invoke-JsonRequest -Uri $searchUri -Headers $headers
        $items = foreach ($item in @($searchPayload.query.search)) {
            $snippet = Get-Excerpt -Text ([string]$item.snippet) -MaxLength 220
            if (-not [string]::IsNullOrWhiteSpace($snippet)) {
                $pair = Convert-ToDialoguePair -Snippet $snippet -FallbackUser $Query
                [pscustomobject]@{
                    user = $pair.user
                    reply = $pair.reply
                    tags = @("wikiquote", [string]$item.title)
                    move = "remote-dialogue"
                    intensity = $null
                    source = [string]$item.title
                }
            }
        }

        return @{
            used = $true
            error = $null
            items = @($items)
            source = "Wikiquote"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "Wikiquote"
        }
    }
}

function Invoke-CustomLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit
    )

    if ([string]::IsNullOrWhiteSpace($Endpoint)) {
        return @{
            used = $false
            error = "Custom dialogue endpoint is not configured."
            items = @()
            source = "Custom"
        }
    }

    $headers = @{
        Accept = "application/json"
    }
    if (-not [string]::IsNullOrWhiteSpace($ApiKey)) {
        $headers[$AuthHeader] = ($AuthScheme + " " + $ApiKey).Trim()
    }

    try {
        if ($Method -eq "POST") {
            $payload = Invoke-JsonRequest -Uri $Endpoint -Headers $headers -RequestMethod "POST" -Body @{
                $BodyQueryField = $LookupQuery
                $BodyLimitField = $LookupLimit
            }
        } else {
            $separator = if ($Endpoint.Contains("?")) { "&" } else { "?" }
            $uri = "{0}{1}{2}={3}&{4}={5}" -f $Endpoint, $separator, $QueryParam, [System.Uri]::EscapeDataString($LookupQuery), $LimitParam, $LookupLimit
            $payload = Invoke-JsonRequest -Uri $uri -Headers $headers
        }

        return @{
            used = $true
            error = $null
            items = @(Expand-DialoguePayload -Payload $payload -DefaultSource $SourceName -FallbackUser $Query)
            source = "Custom"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "Custom"
        }
    }
}

function Invoke-ProviderLookup {
    param(
        [string]$ProviderName,
        [string]$LookupQuery,
        [int]$LookupLimit,
        [string[]]$Terms
    )

    switch ($ProviderName) {
        "Custom" { return Invoke-CustomLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        "HuggingFace" { return Invoke-HuggingFaceLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit -Terms $Terms }
        "Wikiquote" { return Invoke-WikiquoteLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        default {
            return @{
                used = $false
                error = "Unsupported provider: $ProviderName"
                items = @()
                source = $ProviderName
            }
        }
    }
}

function Get-ProvidersToQuery {
    param([string]$SelectedProvider)

    switch ($SelectedProvider) {
        "Local" { return @() }
        "Auto" {
            $providers = New-Object System.Collections.Generic.List[string]
            if (-not [string]::IsNullOrWhiteSpace($Endpoint)) {
                $providers.Add("Custom")
            }
            $providers.Add("HuggingFace")
            $providers.Add("Wikiquote")
            return @($providers)
        }
        default { return @($SelectedProvider) }
    }
}

$terms = @(Get-Terms -Text $Query)
$queryVariants = @(Get-QueryVariants -Text $Query -RequestedMeanLevel $MeanLevel)
$providers = @(Get-ProvidersToQuery -SelectedProvider $Provider)

$remoteItems = New-Object System.Collections.Generic.List[object]
$remoteSourcesAttempted = New-Object System.Collections.Generic.List[string]
$remoteSourcesUsed = New-Object System.Collections.Generic.List[string]
$remoteErrorMap = [ordered]@{}

foreach ($providerName in $providers) {
    $remoteSourcesAttempted.Add($providerName)
    $lookupResult = $null
    foreach ($variant in $queryVariants) {
        $lookupResult = Invoke-ProviderLookup -ProviderName $providerName -LookupQuery $variant -LookupLimit $Limit -Terms $terms
        if ($lookupResult.items.Count -gt 0 -or $lookupResult.used) {
            break
        }
    }
    if ($lookupResult -and $lookupResult.items.Count -gt 0) {
        $remoteSourcesUsed.Add($providerName)
        foreach ($item in @($lookupResult.items)) {
            $remoteItems.Add($item)
        }
    } elseif ($lookupResult -and $lookupResult.error) {
        $remoteErrorMap[$providerName] = $lookupResult.error
    }
}

$remoteMatches = New-Object System.Collections.Generic.List[object]
foreach ($item in $remoteItems.ToArray()) {
    if ([string]::IsNullOrWhiteSpace([string]$item.reply)) {
        continue
    }

    $candidateMeanLevel = Resolve-MeanLevel -Intensity $item.intensity -Reply ([string]$item.reply) -Tags @($item.tags) -Move ([string]$item.move)
    $score = Score-Dialogue -User ([string]$item.user) -Reply ([string]$item.reply) -Tags @($item.tags) -Move ([string]$item.move) -RequestedMeanLevel $MeanLevel -CandidateMeanLevel $candidateMeanLevel -Terms $terms
    if ($score -le 0 -and $terms.Count -gt 0) {
        continue
    }

    $remoteMatches.Add((New-DialogueRecord -User ([string]$item.user) -Reply ([string]$item.reply) -Tags @($item.tags) -Move ([string]$item.move) -Intensity $candidateMeanLevel -Source ([string]$item.source) -Score $score))
}

$corpusPaths = @(Get-CorpusPaths -PrimaryPath $CorpusPath -AdditionalHighCnPath $HighCnCorpusPath -RequestedMeanLevel $MeanLevel -LookupQuery $Query)
$corpus = @()
foreach ($path in $corpusPaths) {
    if (Test-Path -LiteralPath $path) {
        $corpus += @(Get-Content -LiteralPath $path -Raw | ConvertFrom-Json)
    }
}

$localMatches = New-Object System.Collections.Generic.List[object]
foreach ($record in $corpus) {
    $rawLevel = Get-RecordLevelValue -Record $record
    $candidateMeanLevel = Resolve-MeanLevel -Intensity $rawLevel -Reply ([string]$record.reply) -Tags @($record.tags) -Move ([string]$record.move)
    $score = Score-Dialogue -User ([string]$record.user) -Reply ([string]$record.reply) -Tags @($record.tags) -Move ([string]$record.move) -RequestedMeanLevel $MeanLevel -CandidateMeanLevel $candidateMeanLevel -Terms $terms
    if ($score -gt 0) {
        $localSource = if ($record.PSObject.Properties.Name -contains "source" -and -not [string]::IsNullOrWhiteSpace([string]$record.source)) { [string]$record.source } else { "local-seed" }
        $localMatches.Add((New-DialogueRecord -User ([string]$record.user) -Reply ([string]$record.reply) -Tags @($record.tags) -Move ([string]$record.move) -Intensity $candidateMeanLevel -Source $localSource -Score ($score + 0.1)))
    }
}

if ($localMatches.Count -eq 0 -and $corpus.Count -gt 0) {
    $fallbackRecords = $corpus |
        Sort-Object @{ Expression = {
                $rawLevel = Get-RecordLevelValue -Record $_
                $level = Resolve-MeanLevel -Intensity $rawLevel -Reply ([string]$_.reply) -Tags @($_.tags) -Move ([string]$_.move)
                [math]::Abs((Get-MeanLevelRank $MeanLevel) - (Get-MeanLevelRank $level))
            } } |
        Select-Object -First $Limit

    foreach ($record in $fallbackRecords) {
        $rawLevel = Get-RecordLevelValue -Record $record
        $candidateMeanLevel = Resolve-MeanLevel -Intensity $rawLevel -Reply ([string]$record.reply) -Tags @($record.tags) -Move ([string]$record.move)
        $localSource = if ($record.PSObject.Properties.Name -contains "source" -and -not [string]::IsNullOrWhiteSpace([string]$record.source)) { [string]$record.source } else { "local-seed" }
        $localMatches.Add((New-DialogueRecord -User ([string]$record.user) -Reply ([string]$record.reply) -Tags @($record.tags) -Move ([string]$record.move) -Intensity $candidateMeanLevel -Source $localSource -Score 0.1))
    }
}

$orderedCandidates = @($remoteMatches | Sort-Object score -Descending) + @($localMatches | Sort-Object score -Descending)
$seen = @{}
$merged = New-Object System.Collections.Generic.List[object]
foreach ($candidate in $orderedCandidates) {
    $key = Normalize-Text (([string]$candidate.user) + " " + ([string]$candidate.reply))
    if ([string]::IsNullOrWhiteSpace($key)) {
        continue
    }
    if ($seen.ContainsKey($key)) {
        continue
    }

    $seen[$key] = $true
    $merged.Add($candidate)
    if ($merged.Count -ge $Limit) {
        break
    }
}

$resolvedCorpusPath = $null
$resolvedCorpusPaths = @()
foreach ($path in $corpusPaths) {
    $resolvedPath = Resolve-Path -LiteralPath $path -ErrorAction SilentlyContinue
    if ($resolvedPath) {
        if (-not $resolvedCorpusPath) {
            $resolvedCorpusPath = $resolvedPath.Path
        }
        $resolvedCorpusPaths += $resolvedPath.Path
    }
}

$result = [pscustomobject][ordered]@{
    query = $Query
    meanLevel = $MeanLevel
    keywords = @($terms)
    remoteConfigured = ($providers.Count -gt 0)
    remoteUsed = ($remoteSourcesUsed.Count -gt 0)
    remoteSourcesAttempted = @($remoteSourcesAttempted | Select-Object -Unique)
    remoteSourcesUsed = @($remoteSourcesUsed | Select-Object -Unique)
    remoteError = (($remoteErrorMap.GetEnumerator() | ForEach-Object { "{0}: {1}" -f $_.Key, $_.Value }) -join "; ")
    remoteErrors = [pscustomobject]$remoteErrorMap
    corpusPath = $resolvedCorpusPath
    corpusPaths = @($resolvedCorpusPaths | Select-Object -Unique)
    suggestions = @($merged.ToArray())
    usageNote = "Use these dialogue beats to infer posture, pacing, and social dominance. Reply in fresh wording rather than copying."
}

$result | ConvertTo-Json -Depth 8
