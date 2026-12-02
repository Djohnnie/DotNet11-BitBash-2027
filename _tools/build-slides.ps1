[CmdletBinding()]
param(
    [int[]]$OnlySlides
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$slides = Join-Path $root '_slides'
$resources = Join-Path $root '_resources'
[IO.Directory]::CreateDirectory($slides) | Out-Null

function DataUri([string]$path, [string]$mime) {
    "data:$mime;base64,$([Convert]::ToBase64String([IO.File]::ReadAllBytes($path)))"
}

# BitBash 2027 Rock 'n' Roll palette: bitbash.nl cyan/pink/purple accents on a purple vinyl-nebula night,
# with the cream and grape of the edition logo for headings and retro shadows.
$night = '#0d0719'
$nightLight = '#2b1248'
$cyan = '#269bb9'
$pink = '#e459bb'
$hotPink = '#f924a1'
$purple = '#c248d6'
$grape = '#a6519b'
$cream = '#fdf3d7'
$bodyColor = '#f3ecf7'
$muted = '#b3a3cc'
$rule = '#3d2a5c'

$bodyFont = DataUri (Join-Path $resources 'fonts\Montserrat-Variable.woff2') 'font/woff2'
$headingRegular = DataUri (Join-Path $resources 'fonts\Agdasima-400.woff2') 'font/woff2'
$headingBold = DataUri (Join-Path $resources 'fonts\Agdasima-700.woff2') 'font/woff2'
$logo = DataUri (Join-Path $resources 'bitbash-logo.png') 'image/png'
$titleBackground = DataUri (Join-Path $resources 'background.png') 'image/png'
$editionLogo = DataUri (Join-Path $resources 'rocknroll.png') 'image/png'
$speakerPhoto = DataUri (Join-Path $resources 'speaker-photo.jpg') 'image/jpeg'
$qrCode = DataUri (Join-Path $resources 'qrcode.svg') 'image/svg+xml'
$zureSvg = [IO.File]::ReadAllText((Join-Path $resources 'zure.svg')).Replace('currentColor', '#ffffff')
$zureLogo = "data:image/svg+xml;base64,$([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($zureSvg)))"
$repoUrl = 'https://github.com/Djohnnie/DotNet11-BitBash-2027'
$repoLabel = 'github.com/Djohnnie/DotNet11-BitBash-2027'

# Deterministic stage-light backdrop: faint stars plus coloured bokeh lights, echoing the edition artwork.
$random = [Random]::new(2027)
$stars = for ($i = 0; $i -lt 90; $i++) {
    $x = $random.Next(0, 1920)
    $y = $random.Next(0, 1080)
    $r = [Math]::Round(0.6 + $random.NextDouble() * 1.4, 1)
    $opacity = [Math]::Round(0.12 + $random.NextDouble() * 0.4, 2)
    "<circle cx='$x' cy='$y' r='$r' fill='#ffffff' fill-opacity='$opacity'/>"
}
$bokehColors = @('bokeh-red', 'bokeh-blue', 'bokeh-orange', 'bokeh-pink')
$bokeh = for ($i = 0; $i -lt 18; $i++) {
    # Keep the lights in the margins, clear of headings, body text, the BitBash logo and the footer.
    do {
        $x = $random.Next(0, 1920)
        $y = $random.Next(0, 1080)
        $inContent = $x -gt 60 -and $x -lt 1860 -and $y -gt 140 -and $y -lt 1060
        $inHeader = ($x -gt 60 -and $x -lt 560 -and $y -gt 60 -and $y -lt 140) -or ($x -gt 1530 -and $y -lt 170)
    } while ($inContent -or $inHeader)
    $r = $random.Next(7, 18)
    $opacity = [Math]::Round(0.35 + $random.NextDouble() * 0.45, 2)
    "<circle cx='$x' cy='$y' r='$r' fill='url(#$($bokehColors[$i % $bokehColors.Count]))' fill-opacity='$opacity'/>"
}
$nebula = @(
    "<g filter='url(#haze)'>"
    "<ellipse cx='1500' cy='180' rx='520' ry='230' fill='$purple' fill-opacity='0.22'/>"
    "<ellipse cx='260' cy='860' rx='480' ry='210' fill='$grape' fill-opacity='0.18'/>"
    "<ellipse cx='900' cy='80' rx='420' ry='140' fill='#3b3fb5' fill-opacity='0.16'/>"
    "<ellipse cx='1760' cy='860' rx='360' ry='260' fill='$hotPink' fill-opacity='0.12'/>"
    '</g>'
) -join "`n"

# A vinyl record peeking in from the bottom-right corner, with the tri-colour label from the edition artwork.
$vinylCx = 1990
$vinylCy = 1160
$grooves = for ($r = 250; $r -le 610; $r += 12) {
    $opacity = if ($r % 60 -eq 10) { '0.10' } else { '0.045' }
    "<circle cx='$vinylCx' cy='$vinylCy' r='$r' fill='none' stroke='#ffffff' stroke-opacity='$opacity'/>"
}
$vinyl = @(
    "<circle cx='$vinylCx' cy='$vinylCy' r='625' fill='#07030d' fill-opacity='0.6' stroke='$grape' stroke-opacity='0.5' stroke-width='3'/>"
    ($grooves -join "`n")
    "<path d='M$($vinylCx - 590) $vinylCy A590 590 0 0 1 $($vinylCx - 417) $($vinylCy - 417)' fill='none' stroke='$pink' stroke-opacity='0.35' stroke-width='6' stroke-linecap='round'/>"
    "<path d='M$($vinylCx - 470) $($vinylCy - 140) A490 490 0 0 1 $($vinylCx - 300) $($vinylCy - 387)' fill='none' stroke='#ffffff' stroke-opacity='0.12' stroke-width='4' stroke-linecap='round'/>"
    "<path d='M$vinylCx $vinylCy L$($vinylCx - 220) $vinylCy A220 220 0 0 1 $($vinylCx - 110) $($vinylCy - 190) Z' fill='$cream' fill-opacity='0.55'/>"
    "<path d='M$vinylCx $vinylCy L$($vinylCx - 110) $($vinylCy - 190) A220 220 0 0 1 $vinylCx $($vinylCy - 220) Z' fill='$cyan' fill-opacity='0.55'/>"
) -join "`n"
$backdrop = @(
    '<rect width="1920" height="1080" fill="url(#glow)"/>'
    $nebula
    "<g>`n$($stars -join "`n")`n</g>"
    "<g>`n$($bokeh -join "`n")`n</g>"
    $vinyl
) -join "`n"

# The title slide uses the edition artwork, shifted right so the record sits beside the title.
$titleBackdrop = @(
    "<rect width='1920' height='1080' fill='$night'/>"
    "<image x='520' y='-40' width='1760' height='1152' preserveAspectRatio='xMidYMid slice' href='$titleBackground'/>"
    '<rect width="1920" height="1080" fill="url(#title-fade)"/>'
    '<rect width="1920" height="1080" fill="url(#title-floor)"/>'
) -join "`n"

$defs = @"
<defs>
  <clipPath id="speaker-photo-clip"><circle cx="360" cy="560" r="215"/></clipPath>
  <style>
    @font-face{font-family:Montserrat;font-weight:100 900;src:url('$bodyFont') format('woff2')}
    @font-face{font-family:Agdasima;font-weight:400;src:url('$headingRegular') format('woff2')}
    @font-face{font-family:Agdasima;font-weight:700;src:url('$headingBold') format('woff2')}
    text{font-family:Montserrat,sans-serif;font-weight:400;fill:$bodyColor}
    .heading{font-family:Agdasima,sans-serif;font-weight:700;fill:$cream;text-transform:uppercase;letter-spacing:1px;filter:url(#retro)}
    .label{font-family:Agdasima,sans-serif;font-size:28px;letter-spacing:4px;font-weight:400;fill:$pink}
    .muted{fill:$muted}
  </style>
  <filter id="retro" x="-5%" y="-20%" width="115%" height="150%">
    <feDropShadow dx="3" dy="3" stdDeviation="0" flood-color="$grape" flood-opacity="0.9"/>
  </filter>
  <filter id="haze" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="70"/></filter>
  <filter id="lift" x="-10%" y="-10%" width="120%" height="120%">
    <feDropShadow dx="0" dy="8" stdDeviation="14" flood-color="#000000" flood-opacity="0.55"/>
  </filter>
  <linearGradient id="accent" x1="0" y1="0" x2="1" y2="0">
    <stop stop-color="$cyan"/><stop offset="0.5" stop-color="$purple"/><stop offset="1" stop-color="$hotPink"/>
  </linearGradient>
  <radialGradient id="glow" cx="0.8" cy="0.15" r="0.95">
    <stop stop-color="$nightLight"/><stop offset="1" stop-color="$night"/>
  </radialGradient>
  <linearGradient id="title-fade" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="1920" y2="0">
    <stop offset="0.27" stop-color="$night"/><stop offset="0.45" stop-color="$night" stop-opacity="0.65"/><stop offset="0.62" stop-color="$night" stop-opacity="0"/>
  </linearGradient>
  <linearGradient id="title-floor" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0.75" stop-color="$night" stop-opacity="0"/><stop offset="1" stop-color="$night" stop-opacity="0.7"/>
  </linearGradient>
  <radialGradient id="bokeh-red"><stop stop-color="#ffd6d6"/><stop offset="0.25" stop-color="#ff3b5c"/><stop offset="1" stop-color="#ff3b5c" stop-opacity="0"/></radialGradient>
  <radialGradient id="bokeh-blue"><stop stop-color="#dfe6ff"/><stop offset="0.25" stop-color="#3d6bff"/><stop offset="1" stop-color="#3d6bff" stop-opacity="0"/></radialGradient>
  <radialGradient id="bokeh-orange"><stop stop-color="#fff0d0"/><stop offset="0.25" stop-color="#ff9a3c"/><stop offset="1" stop-color="#ff9a3c" stop-opacity="0"/></radialGradient>
  <radialGradient id="bokeh-pink"><stop stop-color="#ffd9f0"/><stop offset="0.25" stop-color="$hotPink"/><stop offset="1" stop-color="$hotPink" stop-opacity="0"/></radialGradient>
  <g id="record">
    <circle r="12" fill="#120a20" stroke="$pink" stroke-width="2.5"/>
    <circle r="7.5" fill="none" stroke="$pink" stroke-opacity="0.45" stroke-width="1"/>
    <circle r="3.5" fill="$cream"/>
  </g>
</defs>
"@

function Bullet([int]$cx, [int]$cy) {
    "<use href='#record' x='$cx' y='$cy'/>"
}

function Text([int]$x, [int]$y, [string]$value, [int]$size = 32, [string]$class = '') {
    '<text x="{0}" y="{1}" font-size="{2}" class="{3}">{4}</text>' -f $x, $y, $size, $class, [Security.SecurityElement]::Escape($value)
}

function Lines([int]$x, [int]$y, [string[]]$values, [int]$size = 32, [int]$gap = 52, [string]$class = '') {
    for ($i = 0; $i -lt $values.Count; $i++) {
        Text $x ($y + $i * $gap) $values[$i] $size $class
    }
}

function SaveSlide([string]$name, [string]$title, [string]$description, [string]$body, [string]$number, [string]$section = 'WHAT''S NEW IN .NET 11') {
    if ($OnlySlides.Count -gt 0 -and [int]($name -replace '\D', '') -notin $OnlySlides) {
        return
    }
    $safeTitle = [Security.SecurityElement]::Escape($title)
    $safeDescription = [Security.SecurityElement]::Escape($description)
    if ($number -eq '01') {
        $slideBackdrop = $titleBackdrop
        $slideHeader = @(
            "<image x='100' y='70' width='300' height='100' href='$logo'/>"
            "<image x='1190' y='40' width='660' height='384' filter='url(#lift)' href='$editionLogo'/>"
        ) -join "`n"
        $slideFooter = ''
    } else {
        $slideBackdrop = $backdrop
        $slideHeader = @(
            (Text 100 105 $section 28 'label')
            "<image x='1560' y='60' width='260' height='87' href='$logo'/>"
        ) -join "`n"
        $slideFooter = @(
            "<path d='M100 985H1820' stroke='$rule'/>"
            "<a href='$repoUrl'>$(Text 100 1030 $repoLabel 24 'muted')</a>"
            "<text x='1820' y='1034' text-anchor='end' font-size='34' class='heading'>$number</text>"
            "<image x='1526' y='880' width='294' height='75' href='$zureLogo'/>"
        ) -join "`n"
    }
    $svg = @"
<?xml version="1.0" encoding="utf-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="3840" height="2160" viewBox="0 0 1920 1080" role="img" aria-labelledby="title description">
<title id="title">$safeTitle</title>
<desc id="description">$safeDescription</desc>
$defs
$slideBackdrop
<rect width="1920" height="8" fill="url(#accent)"/>
$slideHeader
$body
$slideFooter
</svg>
"@
    [IO.File]::WriteAllText((Join-Path $slides $name), $svg, [Text.UTF8Encoding]::new($false))
}

$body = @(
    (Text 100 375 'What''s new in' 110 'heading')
    (Text 100 495 '.NET 11 & C# 15' 110 'heading')
    '<rect x="100" y="545" width="180" height="8" fill="url(#accent)"/>'
    (Lines 100 625 @('A tour of the latest .NET platform', 'and C# language updates') 38 56)
    (Text 100 845 'Johnny Hooyberghs' 46 'heading')
    (Text 100 900 'BitBash 2027 / Veenendaal, The Netherlands' 26 'muted')
) -join "`n"
SaveSlide 'slide-01.svg' 'What''s new in .NET 11 and C# 15?' 'Opening slide for a tour of .NET 11 and C# 15 at the BitBash 2027 Rock ''n'' Roll Edition in Veenendaal, over a vinyl record in a purple nebula.' $body '01' 'WHAT''S NEW IN .NET 11'

$body = @(
    (Text 100 245 'Johnny Hooyberghs' 92 'heading')
    "<image x='145' y='345' width='430' height='430' preserveAspectRatio='xMidYMid slice' clip-path='url(#speaker-photo-clip)' href='$speakerPhoto'/>"
    '<circle cx="360" cy="560" r="215" fill="none" stroke="url(#accent)" stroke-width="4"/>'
    (Bullet 750 380)
    (Lines 780 390 @('Focus on .NET application development,', 'Azure cloud, and generative AI') 34 44)
    (Bullet 750 500)
    (Lines 780 510 @('18 years of professional experience', 'as a software enthusiast') 34 44)
    (Bullet 750 620)
    (Lines 780 630 @('Microsoft MVP in Developer Technologies', 'and Azure since 2020') 34 44)
    (Bullet 750 780)
    (Text 780 790 'Public speaker and trainer' 34)
) -join "`n"
SaveSlide 'slide-02.svg' 'Johnny Hooyberghs' 'Speaker introduction with photo, professional background, and interests.' $body '02' 'ABOUT THE SPEAKER'

$body = @(
    (Text 100 245 'Explore the code and examples.' 88 'heading')
    (Text 100 315 'Scan to open the .NET 11 and C# 15 repository' 30)
    "<a href='$repoUrl'><image x='690' y='340' width='540' height='540' href='$qrCode'/></a>"
) -join "`n"
SaveSlide 'slide-03.svg' 'Explore the code and examples' 'QR code linking to the .NET 11 and C# 15 examples repository.' $body '03' 'FOLLOW ALONG'

$supportPolicyUrl = 'https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core'
$body = @(
    (Text 100 245 '.NET ships every November' 88 'heading')
    (Text 100 310 'Even versions: Long Term Support (3 years)  /  Odd versions: Standard Term Support (2 years)' 28)
    for ($year = 2023; $year -le 2030; $year++) {
        $x = 420 + ($year - 2023) * 190
        "<path d='M$x 395V820' stroke='$rule' stroke-dasharray='4 8'/>"
        (Text ($x - 20) 350 'NOV' 18 'muted')
        (Text ($x - 30) 382 "$year" 26)
    }
    # Today marker: December 2026, one month after the .NET 11 release. Drawn before the bars so they sit on top.
    $todayX = 420 + 3 * 190 + [int](190 / 12)
    "<path d='M$todayX 395V820' stroke='$hotPink' stroke-width='3' stroke-dasharray='2 6' stroke-linecap='round'/>"
    "<text x='$($todayX + 10)' y='818' class='label' style='font-size:22px;fill:$hotPink'>TODAY</text>"
    for ($version = 8; $version -le 12; $version++) {
        $isLts = $version % 2 -eq 0
        $duration = if ($isLts) { 3 } else { 2 }
        $track = if ($isLts) { 'LTS' } else { 'STS' }
        $color = if ($isLts) { $cyan } else { $pink }
        $x = 420 + ($version - 8) * 190
        $y = 410 + ($version - 8) * 84
        $width = $duration * 190
        $isPlanned = $version -ge 12
        $isLatest = $version -eq 11
        $label = if ($isPlanned) { ".NET $version *" } else { ".NET $version" }
        $outline = if ($isPlanned) { "stroke-dasharray='8 6'" } else { '' }
        $fillOpacity = if ($isLatest) { '0.32' } else { '0.18' }
        $strokeWidth = if ($isLatest) { 3 } else { 2 }
        $barText = if ($isLatest) { "$track / $duration years / Out now" } else { "$track / $duration years" }
        (Text 100 ($y + 40) $label 42 'heading')
        "<rect x='$x' y='$y' width='$width' height='56' rx='12' fill='$color' fill-opacity='$fillOpacity' stroke='$color' stroke-width='$strokeWidth' $outline/>"
        $textOffset = if ($isLatest) { 34 } else { 22 }
        (Text ($x + $textOffset) ($y + 36) $barText 24)
        "<circle cx='$x' cy='$($y + 28)' r='6' fill='$color'/>"
        "<path d='M$($x + $width) $($y + 16)v24' stroke='$color' stroke-width='3'/>"
    }
    (Text 100 865 '* .NET 12: planned release. .NET 11 released 10 Nov 2026. Bars show support duration; exact end dates follow Patch Tuesday.' 22 'muted')
    "<a href='$supportPolicyUrl'>$(Text 100 925 'Source: Microsoft .NET support policy' 20 'muted')</a>"
) -join "`n"
SaveSlide 'slide-04.svg' '.NET release cadence' 'Annual November releases, with three years of LTS support for even versions and two years of STS support for odd versions. Timeline from November 2023 to November 2030; .NET 11 released in November 2026 and .NET 12 is planned.' $body '04' 'RELEASE CADENCE'

# Release-date snapshot from Microsoft's release metadata, verified on 2 December 2026.
$releaseNotesUrl = 'https://github.com/dotnet/core/blob/main/release-notes/11.0/releases.json'
$previewReleases = @(
    @{ Name = 'Preview 1'; Date = '2026-02-10' }
    @{ Name = 'Preview 2'; Date = '2026-03-10' }
    @{ Name = 'Preview 3'; Date = '2026-04-14' }
    @{ Name = 'Preview 4'; Date = '2026-05-12' }
    @{ Name = 'Preview 5'; Date = '2026-06-09' }
    @{ Name = 'Preview 6'; Date = '2026-07-14' }
    @{ Name = 'Preview 7'; Date = '2026-08-11' }
    @{ Name = 'RC 1'; Date = '2026-09-08' }
    @{ Name = 'RC 2'; Date = '2026-10-13' }
    @{ Name = 'RC 3'; Date = '2026-10-25' }
    @{ Name = 'GA 11.0'; Date = '2026-11-10' }
)
$body = @(
    (Text 100 245 'The road to .NET 11' 88 'heading')
    (Text 100 315 '2026 / Seven previews and three release candidates, then general availability on 10 November' 30)
    "<path d='M120 590H1800l-16 -10m16 10l-16 10' fill='none' stroke='$muted' stroke-width='4'/>"
    for ($i = 0; $i -lt $previewReleases.Count; $i++) {
        $release = $previewReleases[$i]
        $x = 170 + $i * 157
        $above = $i % 2 -eq 0
        $labelY = if ($above) { 455 } else { 715 }
        $connectorY = if ($above) { 520 } else { 660 }
        $isGa = $release.Name.StartsWith('GA')
        $isRc = $release.Name.StartsWith('RC')
        $color = if ($isGa) { $hotPink } elseif ($isRc) { $cyan } else { $pink }
        $date = [datetime]::ParseExact($release.Date, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
        $dateLabel = $date.ToString('dd MMM yyyy', [Globalization.CultureInfo]::InvariantCulture)
        "<path d='M$x 590V$connectorY' stroke='$color' stroke-width='2'/>"
        if ($isGa) {
            "<circle cx='$x' cy='590' r='26' fill='$hotPink' fill-opacity='0.25'/>"
            "<circle cx='$x' cy='590' r='15' fill='$hotPink' stroke='$cream' stroke-width='4'/>"
        } else {
            "<circle cx='$x' cy='590' r='11' fill='$color' stroke='$night' stroke-width='4'/>"
        }
        "<text x='$x' y='$labelY' text-anchor='middle' font-size='40' class='heading'>$($release.Name)</text>"
        "<text x='$x' y='$($labelY + 44)' text-anchor='middle' font-size='26'>$dateLabel</text>"
    }
    "<circle cx='110' cy='840' r='6' fill='$pink'/>"
    (Text 130 848 'Previews: public testing, not supported' 24)
    "<circle cx='690' cy='840' r='6' fill='$cyan'/>"
    (Text 710 848 'Release candidates: go-live support' 24)
    "<circle cx='1220' cy='840' r='6' fill='$hotPink'/>"
    (Text 1240 848 'GA: STS, supported until 14 Nov 2028' 24)
    "<a href='$releaseNotesUrl'>$(Text 100 925 'Source: Microsoft .NET 11 release metadata / Dates verified 2 Dec 2026' 20 'muted')</a>"
) -join "`n"
SaveSlide 'slide-05.svg' '.NET 11 previews, release candidates and general availability' 'Left-to-right timeline of all seven .NET 11 previews, three release candidates and the general availability release on 10 November 2026, with release dates from February to November 2026.' $body '05' '.NET 11 RELEASE TIMELINE'

function SaveFeatureSlide([int]$number, [string]$title, [string[]]$features) {
    $columnCount = if ($features.Count -gt 6) { 2 } else { 1 }
    $rowCount = [Math]::Ceiling($features.Count / [double]$columnCount)
    $rowGap = if ($rowCount -gt 8) { 48 } elseif ($rowCount -gt 6) { 58 } else { 70 }
    $bodyParts = [Collections.Generic.List[string]]::new()
    $bodyParts.Add((Text 100 245 $title 88 'heading'))
    $bodyParts.Add('<rect x="100" y="280" width="180" height="8" fill="url(#accent)"/>')

    for ($i = 0; $i -lt $features.Count; $i++) {
        $column = if ($columnCount -eq 2) { $i % 2 } else { 0 }
        $row = if ($columnCount -eq 2) { [Math]::Floor($i / 2) } else { $i }
        $x = if ($column -eq 0) { 100 } else { 990 }
        $y = 350 + $row * $rowGap
        $bodyParts.Add((Bullet ($x + 8) ($y - 9)))
        $bodyParts.Add((Text ($x + 32) $y $features[$i] 26))
    }

    $body = $bodyParts -join "`n"
    $slideNumber = $number.ToString('00')
    SaveSlide "slide-$slideNumber.svg" $title "Overview of .NET 11 and C# 15 features: $title." $body $slideNumber 'FEATURE OVERVIEW'
}

[xml]$solution = [IO.File]::ReadAllText((Join-Path $root 'DotNet11AndCSharp15.slnx'))
$sections = @($solution.Solution.Folder | Where-Object { $_.Name -match '^/\d+\. [^/]+/$' })
$featureSlideNumber = 6
foreach ($section in $sections) {
    $title = $section.Name.Trim('/') -replace '^\d+\.\s+', ''
    $features = @(
        $solution.Solution.Folder |
            Where-Object { $_.Name.StartsWith($section.Name) -and $_.Name -ne $section.Name } |
            ForEach-Object { ($_.Name.TrimEnd('/') -split '/')[-1] -replace '^\d+\.\s+', '' }
    )
    SaveFeatureSlide $featureSlideNumber $title $features
    $featureSlideNumber++
}

$body = @(
    (Text 100 245 'Any questions?' 92 'heading')
    (Text 100 315 'Continue exploring .NET 11 and C# 15' 30)
    "<a href='$repoUrl'><image x='690' y='340' width='540' height='540' href='$qrCode'/></a>"
) -join "`n"
SaveSlide 'slide-13.svg' 'Thank you' 'Thank you for joining this overview of .NET 11 and C# 15. Scan the QR code to open the repository.' $body '13' 'THANK YOU'

Write-Host "Built selected slides in $slides"
