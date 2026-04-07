#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Query,

    [ValidateRange(1, 50)]
    [int]$Limit = 6,

    [ValidateSet("low", "medium", "high")]
    [string]$MeanLevel = "medium",

    [ValidateSet("Auto", "Custom", "QuoteGarden", "Quotable", "Wikiquote", "ZenQuotes", "ApiNinjas", "Local")]
    [string]$Provider = "Auto",

    [string]$Endpoint = $env:MEAN_GIRL_QUOTE_API_URL,

    [ValidateSet("GET", "POST")]
    [string]$Method = $(if ($env:MEAN_GIRL_QUOTE_API_METHOD) { $env:MEAN_GIRL_QUOTE_API_METHOD.ToUpperInvariant() } else { "GET" }),

    [string]$QueryParam = $(if ($env:MEAN_GIRL_QUOTE_QUERY_PARAM) { $env:MEAN_GIRL_QUOTE_QUERY_PARAM } else { "q" }),
    [string]$LimitParam = $(if ($env:MEAN_GIRL_QUOTE_LIMIT_PARAM) { $env:MEAN_GIRL_QUOTE_LIMIT_PARAM } else { "limit" }),
    [string]$ApiKey = $env:MEAN_GIRL_QUOTE_API_KEY,
    [string]$AuthHeader = $(if ($env:MEAN_GIRL_QUOTE_API_HEADER) { $env:MEAN_GIRL_QUOTE_API_HEADER } else { "Authorization" }),
    [string]$AuthScheme = $(if ($env:MEAN_GIRL_QUOTE_API_AUTH_SCHEME) { $env:MEAN_GIRL_QUOTE_API_AUTH_SCHEME } else { "Bearer" }),
    [string]$BodyQueryField = $(if ($env:MEAN_GIRL_QUOTE_BODY_QUERY_FIELD) { $env:MEAN_GIRL_QUOTE_BODY_QUERY_FIELD } else { "query" }),
    [string]$BodyLimitField = $(if ($env:MEAN_GIRL_QUOTE_BODY_LIMIT_FIELD) { $env:MEAN_GIRL_QUOTE_BODY_LIMIT_FIELD } else { "limit" }),
    [string]$SourceName = $(if ($env:MEAN_GIRL_QUOTE_SOURCE_NAME) { $env:MEAN_GIRL_QUOTE_SOURCE_NAME } else { "external-corpus" }),
    [string]$ZenQuotesApiKey = $env:MEAN_GIRL_ZENQUOTES_API_KEY,
    [string]$ApiNinjasApiKey = $env:MEAN_GIRL_API_NINJAS_KEY,
    [int]$TimeoutSec = $(if ($env:MEAN_GIRL_REMOTE_TIMEOUT_SEC) { [int]$env:MEAN_GIRL_REMOTE_TIMEOUT_SEC } else { 12 }),
    [string]$CorpusPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "assets/seed_quotes.json"),
    [string]$HighCnCorpusPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "assets/high_cn_templates.json"),
    [switch]$SkipRemote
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

    return @($variants | Select-Object -First 12)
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
        [string]$Text,
        [string[]]$Tags,
        [string]$Pattern
    )

    if ($Intensity -is [int] -or $Intensity -is [double]) {
        if ([double]$Intensity -ge 5) { return "high" }
        if ([double]$Intensity -ge 3) { return "medium" }
        return "low"
    }

    $joined = Normalize-Text (((@($Tags) -join " ") + " " + [string]$Pattern + " " + [string]$Text + " " + [string]$Intensity))
    if ($joined -match "(lethal|ruthless|brutal|savage|obliterate|embarrass|humiliation|merciless|high)") {
        return "high"
    }
    if ($joined -match "(sharp|pointed|cold|cutting|cruel|medium|harsh|contempt|dismiss)") {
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

function Get-PatternBoost {
    param(
        [string]$RequestedMeanLevel,
        [string]$Pattern
    )

    $value = Normalize-Text $Pattern
    switch ($RequestedMeanLevel) {
        "high" {
            if ($value -match "(faux[ -]concern|backhanded|social[ -]demotion|smiling[ -]malice)") { return 2.5 }
            if ($value -match "(velvet[ -]knife|immaculate[ -]exit)") { return 1.2 }
            return 0.3
        }
        "medium" {
            if ($value -match "(velvet[ -]knife|social[ -]demotion|bored[ -]superiority|smiling[ -]malice)") { return 1.6 }
            if ($value -match "(faux[ -]concern|backhanded)") { return 1.0 }
            return 0.2
        }
        default {
            if ($value -match "(faux[ -]concern|backhanded|velvet[ -]knife)") { return 1.0 }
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
        @{ Pattern = "(ex|前任|旧情)"; Hints = @("ex text", "ex apology", "boundary") },
        @{ Pattern = "(credit|coworker|office|boss|抢功劳|职场|老板)"; Hints = @("stealing credit", "office politics", "competence versus confidence") },
        @{ Pattern = "(apology|sorry|道歉|假道歉)"; Hints = @("fake apology", "rehearsed apology", "accountability") },
        @{ Pattern = "(victory|won|赢了|炫耀|得意)"; Hints = @("victory lap", "performative confidence", "public brag") },
        @{ Pattern = "(post|caption|social media|instagram|tiktok|朋友圈|发帖)"; Hints = @("social media shade", "caption energy", "public embarrassment") },
        @{ Pattern = "(average|basic|普通|平平无奇)"; Hints = @("painfully average", "basic confidence", "main character delusion") },
        @{ Pattern = "(jealous|copy|envy|嫉妒|模仿|学我)"; Hints = @("copying your energy", "envy in heels", "imitation") },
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

    foreach ($hint in @("mean girl shade", "social status", "polished contempt")) {
        if (-not $seen.ContainsKey($hint)) {
            $seen[$hint] = $true
            $hints.Add($hint)
        }
    }

    switch ($RequestedMeanLevel) {
        "high" {
            foreach ($hint in @("faux concern", "backhanded compliment", "social demotion", "smiling malice", "elegant humiliation")) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
        "medium" {
            foreach ($hint in @("pointed social downgrade", "cutting but clean", "cold read")) {
                if (-not $seen.ContainsKey($hint)) {
                    $seen[$hint] = $true
                    $hints.Add($hint)
                }
            }
        }
        default {
            foreach ($hint in @("polished shade", "deniable caption")) {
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

function Estimate-Pattern {
    param(
        [string]$Text,
        [string[]]$Tags
    )

    $pool = Normalize-Text ((@($Tags) -join " ") + " " + $Text)
    if ($pool -match "(sorry|apology|concern|care|worry)") { return "faux-concern" }
    if ($pool -match "(fashion|outfit|beautiful|admire|impressive|love)") { return "backhanded-praise" }
    if ($pool -match "(silence|leave|outside|private|guest|supporting|background)") { return "social-demotion" }
    if ($pool -match "(logic|fact|timing|clarity|reason|substance)") { return "velvet-knife" }
    if ($pool -match "(drama|volume|mess|chaos|attention)") { return "bored-superiority" }
    return "remote"
}

function Get-Excerpt {
    param(
        [AllowNull()][string]$Text,
        [int]$MaxLength = 220
    )

    $clean = Strip-Html $Text
    if ([string]::IsNullOrWhiteSpace($clean)) {
        return ""
    }

    $sentences = [regex]::Split($clean, "(?<=[.!?。！？])\s+")
    $selected = ($sentences | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -First 2) -join " "
    if ([string]::IsNullOrWhiteSpace($selected)) {
        $selected = $clean
    }

    if ($selected.Length -gt $MaxLength) {
        return ($selected.Substring(0, $MaxLength).Trim() + "...")
    }

    return $selected.Trim()
}

function New-QuoteRecord {
    param(
        [string]$Text,
        [string[]]$Tags,
        [string]$Pattern,
        [string]$Source,
        [string]$MeanLevel,
        [double]$Score
    )

    return [pscustomobject]@{
        text = (Get-Excerpt -Text $Text)
        tags = @($Tags | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique)
        pattern = $Pattern
        source = $Source
        meanLevel = $MeanLevel
        score = [math]::Round($Score, 2)
    }
}

function Score-Record {
    param(
        [string]$Text,
        [string[]]$Tags,
        [string]$Pattern,
        [string]$RequestedMeanLevel,
        [string]$CandidateMeanLevel,
        [string[]]$Terms
    )

    $textValue = Normalize-Text $Text
    $patternValue = Normalize-Text $Pattern
    $tagValue = Normalize-Text (($Tags | Where-Object { $_ }) -join " ")
    $score = 0.0

    foreach ($term in $Terms) {
        $exactToken = "(^| )" + [regex]::Escape($term) + "( |$)"
        if ($textValue -match $exactToken) {
            $score += 4
        } elseif ($textValue.Contains($term)) {
            $score += 2
        }

        if ($tagValue -match $exactToken) {
            $score += 3
        } elseif ($tagValue.Contains($term)) {
            $score += 1
        }

        if ($patternValue.Contains($term)) {
            $score += 1
        }
    }

    $score += Get-MeanLevelBoost -Requested $RequestedMeanLevel -Candidate $CandidateMeanLevel
    $score += Get-PatternBoost -RequestedMeanLevel $RequestedMeanLevel -Pattern $Pattern
    if ($textValue.Length -gt 30 -and $textValue.Length -lt 240) {
        $score += 0.5
    }

    return $score
}

function Get-TopicCategories {
    param([string[]]$Terms)

    $categories = New-Object System.Collections.Generic.List[string]
    foreach ($term in $Terms) {
        switch -Regex ($term) {
            "work|office|boss|career|credit" {
                $categories.Add("success")
                $categories.Add("leadership")
            }
            "love|ex|relationship|dating|betray|friend" {
                $categories.Add("love")
                $categories.Add("relationships")
            }
            "time|late|waiting" {
                $categories.Add("time")
            }
            "money|luxury|rich|expensive" {
                $categories.Add("money")
                $categories.Add("success")
            }
            "confidence|ego|attitude|power|status" {
                $categories.Add("success")
                $categories.Add("attitude")
            }
            "funny|caption|shade|petty|drama" {
                $categories.Add("humor")
            }
            "life|truth|fake|apology|logic|mistake" {
                $categories.Add("life")
                $categories.Add("truth")
            }
        }
    }

    if ($categories.Count -eq 0) {
        $categories.Add("life")
    }

    return @($categories | Select-Object -Unique)
}

function Expand-RemotePayload {
    param(
        $Payload,
        [string]$DefaultSource,
        [int]$Depth = 0
    )

    if ($null -eq $Payload -or $Depth -gt 5) {
        return @()
    }

    $results = @()

    if ($Payload -is [string]) {
        if (-not [string]::IsNullOrWhiteSpace($Payload)) {
            $results += [pscustomobject][ordered]@{
                text = $Payload
                tags = @()
                pattern = "remote"
                source = $DefaultSource
                intensity = $null
            }
        }
        return @($results)
    }

    if ($Payload -is [System.Collections.IEnumerable] -and -not ($Payload -is [string])) {
        foreach ($item in $Payload) {
            $results += @(Expand-RemotePayload -Payload $item -DefaultSource $DefaultSource -Depth ($Depth + 1))
        }
        return @($results)
    }

    $text = $null
    foreach ($field in @("text", "quote", "content", "body", "line", "message", "snippet", "quoteText", "extract")) {
        if ($Payload.PSObject.Properties.Name -contains $field) {
            $candidate = Strip-Html ([string]$Payload.$field)
            if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                $text = $candidate
                break
            }
        }
    }

    if ($text) {
        $tags = @()
        foreach ($field in @("tags", "keywords", "category", "categories", "topic", "quoteGenre")) {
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

        $source = $DefaultSource
        foreach ($field in @("source", "author", "origin", "speaker", "quoteAuthor", "title")) {
            if ($Payload.PSObject.Properties.Name -contains $field) {
                $candidate = [string]$Payload.$field
                if (-not [string]::IsNullOrWhiteSpace($candidate)) {
                    $source = $candidate
                    break
                }
            }
        }

        $intensity = $null
        foreach ($field in @("intensity", "meanLevel", "level")) {
            if ($Payload.PSObject.Properties.Name -contains $field) {
                $intensity = $Payload.$field
                break
            }
        }

        $results += [pscustomobject][ordered]@{
            text = $text
            tags = @($tags)
            pattern = (Estimate-Pattern -Text $text -Tags @($tags))
            source = $source
            intensity = $intensity
        }
    }

    foreach ($field in @("quotes", "results", "data", "items", "matches", "documents")) {
        if (-not ($Payload.PSObject.Properties.Name -contains $field)) {
            continue
        }

        $results += @(Expand-RemotePayload -Payload $Payload.$field -DefaultSource $DefaultSource -Depth ($Depth + 1))
    }

    return @($results)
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

function Invoke-CustomLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit
    )

    if ([string]::IsNullOrWhiteSpace($Endpoint)) {
        return @{
            used = $false
            error = "Custom endpoint is not configured."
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
            items = @(Expand-RemotePayload -Payload $payload -DefaultSource $SourceName)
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

function Invoke-QuoteGardenLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit
    )

    try {
        $uri = "https://quote-garden.onrender.com/api/v3/quotes?query={0}&limit={1}" -f [System.Uri]::EscapeDataString($LookupQuery), $LookupLimit
        $payload = Invoke-JsonRequest -Uri $uri
        return @{
            used = $true
            error = $null
            items = @(Expand-RemotePayload -Payload $payload -DefaultSource "QuoteGarden")
            source = "QuoteGarden"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "QuoteGarden"
        }
    }
}

function Invoke-QuotableLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit
    )

    try {
        $uri = "https://api.quotable.io/search/quotes?query={0}&limit={1}" -f [System.Uri]::EscapeDataString($LookupQuery), $LookupLimit
        $payload = Invoke-JsonRequest -Uri $uri
        return @{
            used = $true
            error = $null
            items = @(Expand-RemotePayload -Payload $payload -DefaultSource "Quotable")
            source = "Quotable"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "Quotable"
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
        $searchItems = @($searchPayload.query.search)
        if ($searchItems.Count -eq 0) {
            return @{
                used = $true
                error = $null
                items = @()
                source = "Wikiquote"
            }
        }

        $titles = @($searchItems | ForEach-Object { [string]$_.title } | Select-Object -Unique)
        $extractItems = @()
        if ($titles.Count -gt 0) {
            $extractUri = "https://en.wikiquote.org/w/api.php?action=query&prop=extracts&explaintext=1&exintro=1&redirects=1&titles={0}&format=json&origin=*" -f [System.Uri]::EscapeDataString(($titles -join "|"))
            $extractPayload = Invoke-JsonRequest -Uri $extractUri -Headers $headers
            foreach ($pageProperty in $extractPayload.query.pages.PSObject.Properties) {
                $page = $pageProperty.Value
                if (-not [string]::IsNullOrWhiteSpace([string]$page.extract)) {
                    $extractItems += [pscustomobject]@{
                        text = (Get-Excerpt -Text ([string]$page.extract))
                        tags = @("wikiquote", [string]$page.title)
                        pattern = "remote"
                        source = [string]$page.title
                        intensity = $null
                    }
                }
            }
        }

        $snippetItems = foreach ($item in $searchItems) {
            $snippet = Get-Excerpt -Text ([string]$item.snippet)
            if (-not [string]::IsNullOrWhiteSpace($snippet)) {
                [pscustomobject]@{
                    text = $snippet
                    tags = @("wikiquote", [string]$item.title)
                    pattern = "remote"
                    source = [string]$item.title
                    intensity = $null
                }
            }
        }

        return @{
            used = $true
            error = $null
            items = @($snippetItems + $extractItems)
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

function Invoke-ZenQuotesLookup {
    param(
        [string]$LookupQuery,
        [int]$LookupLimit,
        [string[]]$Categories
    )

    if ([string]::IsNullOrWhiteSpace($ZenQuotesApiKey)) {
        return @{
            used = $false
            error = "ZenQuotes API key is not configured."
            items = @()
            source = "ZenQuotes"
        }
    }

    try {
        $keyword = [System.Uri]::EscapeDataString(($Categories | Select-Object -First 1))
        $uri = "https://zenquotes.io/api/quotes/{0}&keyword={1}" -f $ZenQuotesApiKey.Trim(), $keyword
        $payload = Invoke-JsonRequest -Uri $uri
        $items = @(Expand-RemotePayload -Payload $payload -DefaultSource "ZenQuotes") | Select-Object -First $LookupLimit
        foreach ($item in $items) {
            $item.tags += @($Categories)
        }
        return @{
            used = $true
            error = $null
            items = $items
            source = "ZenQuotes"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "ZenQuotes"
        }
    }
}

function Invoke-ApiNinjasLookup {
    param(
        [int]$LookupLimit,
        [string[]]$Categories
    )

    if ([string]::IsNullOrWhiteSpace($ApiNinjasApiKey)) {
        return @{
            used = $false
            error = "API Ninjas key is not configured."
            items = @()
            source = "ApiNinjas"
        }
    }

    try {
        $headers = @{
            Accept = "application/json"
            "X-Api-Key" = $ApiNinjasApiKey
        }
        $categoriesArg = [System.Uri]::EscapeDataString((($Categories | Select-Object -First 3) -join ","))
        $uri = "https://api.api-ninjas.com/v1/quotes?category={0}" -f $categoriesArg
        $payload = Invoke-JsonRequest -Uri $uri -Headers $headers
        $items = @(Expand-RemotePayload -Payload $payload -DefaultSource "API Ninjas") | Select-Object -First $LookupLimit
        foreach ($item in $items) {
            $item.tags += @($Categories)
        }
        return @{
            used = $true
            error = $null
            items = $items
            source = "ApiNinjas"
        }
    } catch {
        return @{
            used = $false
            error = $_.Exception.Message
            items = @()
            source = "ApiNinjas"
        }
    }
}

function Invoke-ProviderLookup {
    param(
        [string]$ProviderName,
        [string]$LookupQuery,
        [int]$LookupLimit,
        [string[]]$Categories
    )

    switch ($ProviderName) {
        "Custom" { return Invoke-CustomLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        "QuoteGarden" { return Invoke-QuoteGardenLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        "Quotable" { return Invoke-QuotableLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        "Wikiquote" { return Invoke-WikiquoteLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit }
        "ZenQuotes" { return Invoke-ZenQuotesLookup -LookupQuery $LookupQuery -LookupLimit $LookupLimit -Categories $Categories }
        "ApiNinjas" { return Invoke-ApiNinjasLookup -LookupLimit $LookupLimit -Categories $Categories }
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
            foreach ($name in @("QuoteGarden", "Quotable", "Wikiquote")) {
                $providers.Add($name)
            }
            if (-not [string]::IsNullOrWhiteSpace($ZenQuotesApiKey)) {
                $providers.Add("ZenQuotes")
            }
            if (-not [string]::IsNullOrWhiteSpace($ApiNinjasApiKey)) {
                $providers.Add("ApiNinjas")
            }
            return @($providers)
        }
        default { return @($SelectedProvider) }
    }
}

$terms = @(Get-Terms -Text $Query)
$categories = @(Get-TopicCategories -Terms $terms)
$providers = @()
if (-not $SkipRemote) {
    $providers = @(Get-ProvidersToQuery -SelectedProvider $Provider)
}

$remoteItems = New-Object System.Collections.Generic.List[object]
$remoteSourcesAttempted = New-Object System.Collections.Generic.List[string]
$remoteSourcesUsed = New-Object System.Collections.Generic.List[string]
$remoteErrorMap = [ordered]@{}

if ($providers.Count -gt 0) {
    $queryVariants = @(Get-QueryVariants -Text $Query -RequestedMeanLevel $MeanLevel)
    $perSourceLimit = [Math]::Min([Math]::Max($Limit, 3), 8)

    foreach ($providerName in $providers) {
        $remoteSourcesAttempted.Add($providerName)
        $lookupResult = $null

        foreach ($variant in $queryVariants) {
            $lookupResult = Invoke-ProviderLookup -ProviderName $providerName -LookupQuery $variant -LookupLimit $perSourceLimit -Categories $categories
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
}

$remoteMatches = New-Object System.Collections.Generic.List[object]
foreach ($item in $remoteItems.ToArray()) {
    $text = Get-Excerpt -Text ([string]$item.text)
    if ([string]::IsNullOrWhiteSpace($text)) {
        continue
    }

    $candidateMeanLevel = Resolve-MeanLevel -Intensity $item.intensity -Text $text -Tags @($item.tags) -Pattern ([string]$item.pattern)
    $score = Score-Record -Text $text -Tags @($item.tags) -Pattern ([string]$item.pattern) -RequestedMeanLevel $MeanLevel -CandidateMeanLevel $candidateMeanLevel -Terms $terms
    if ($score -le 0 -and $terms.Count -gt 0) {
        continue
    }

    $remoteMatches.Add((New-QuoteRecord -Text $text -Tags @($item.tags) -Pattern ([string]$item.pattern) -Source ([string]$item.source) -MeanLevel $candidateMeanLevel -Score $score))
}

$corpusPaths = @(Get-CorpusPaths -PrimaryPath $CorpusPath -AdditionalHighCnPath $HighCnCorpusPath -RequestedMeanLevel $MeanLevel -LookupQuery $Query)
$localCorpus = @()
foreach ($path in $corpusPaths) {
    if (Test-Path -LiteralPath $path) {
        $localCorpus += @(Get-Content -LiteralPath $path -Raw | ConvertFrom-Json)
    }
}

$localMatches = New-Object System.Collections.Generic.List[object]
foreach ($record in $localCorpus) {
    $rawLevel = Get-RecordLevelValue -Record $record
    $candidateMeanLevel = Resolve-MeanLevel -Intensity $rawLevel -Text ([string]$record.text) -Tags @($record.tags) -Pattern ([string]$record.pattern)
    $score = Score-Record -Text ([string]$record.text) -Tags @($record.tags) -Pattern ([string]$record.pattern) -RequestedMeanLevel $MeanLevel -CandidateMeanLevel $candidateMeanLevel -Terms $terms
    if ($score -gt 0) {
        $localSource = if ($record.PSObject.Properties.Name -contains "source" -and -not [string]::IsNullOrWhiteSpace([string]$record.source)) { [string]$record.source } else { "local-seed" }
        $localMatches.Add((New-QuoteRecord -Text ([string]$record.text) -Tags @($record.tags) -Pattern ([string]$record.pattern) -Source $localSource -MeanLevel $candidateMeanLevel -Score ($score + 0.1)))
    }
}

if ($localMatches.Count -eq 0 -and $localCorpus.Count -gt 0) {
    $fallbackRecords = $localCorpus |
        Sort-Object @{ Expression = {
                $rawLevel = Get-RecordLevelValue -Record $_
                $level = Resolve-MeanLevel -Intensity $rawLevel -Text ([string]$_.text) -Tags @($_.tags) -Pattern ([string]$_.pattern)
                [math]::Abs((Get-MeanLevelRank $MeanLevel) - (Get-MeanLevelRank $level))
            } }, @{ Expression = { -1 * [double]($_.intensity ?? 1) } } |
        Select-Object -First $Limit

    foreach ($record in $fallbackRecords) {
        $rawLevel = Get-RecordLevelValue -Record $record
        $candidateMeanLevel = Resolve-MeanLevel -Intensity $rawLevel -Text ([string]$record.text) -Tags @($record.tags) -Pattern ([string]$record.pattern)
        $localSource = if ($record.PSObject.Properties.Name -contains "source" -and -not [string]::IsNullOrWhiteSpace([string]$record.source)) { [string]$record.source } else { "local-seed" }
        $localMatches.Add((New-QuoteRecord -Text ([string]$record.text) -Tags @($record.tags) -Pattern ([string]$record.pattern) -Source $localSource -MeanLevel $candidateMeanLevel -Score 0.1))
    }
}

$orderedCandidates = @($remoteMatches | Sort-Object -Property score -Descending) + @($localMatches | Sort-Object -Property score -Descending)

$seen = @{}
$merged = New-Object System.Collections.Generic.List[object]
foreach ($candidate in $orderedCandidates) {
    $key = Normalize-Text ([string]$candidate.text)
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
    usageNote = "Use these lines as network-backed style texture only. Synthesize new wording instead of copying."
}

$result | ConvertTo-Json -Depth 8
