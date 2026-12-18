$ErrorActionPreference = "Stop"

function Assert-FileContains {
  param(
    [Parameter(Mandatory = $true)][string]$Path,
    [Parameter(Mandatory = $true)][string]$Pattern,
    [Parameter(Mandatory = $true)][string]$Message
  )

  $content = Get-Content -Raw -LiteralPath $Path
  if ($content -notmatch $Pattern) {
    throw "$Message (`"$Pattern`" not found in $Path)"
  }
}

function Assert-FileNotContains {
  param(
    [Parameter(Mandatory = $true)][string]$Path,
    [Parameter(Mandatory = $true)][string]$Pattern,
    [Parameter(Mandatory = $true)][string]$Message
  )

  $content = Get-Content -Raw -LiteralPath $Path
  if ($content -match $Pattern) {
    throw "$Message (`"$Pattern`" found in $Path)"
  }
}

Assert-FileContains -Path "index.md" -Pattern "Weizheng Wang" -Message "Homepage should lead with the academic identity"
Assert-FileContains -Path "index.md" -Pattern "Selected Publications" -Message "Homepage should include a selected publications index"
Assert-FileContains -Path "index.md" -Pattern "Research Experience" -Message "Homepage should include selected research experience"
Assert-FileContains -Path "index.md" -Pattern "When Retrieval Is Not Binding" -Message "Homepage should feature the first-listed co-first-author visual-memory manuscript"
Assert-FileContains -Path "index.md" -Pattern "MulRobBench:" -Message "Homepage should feature the MulRobBench preprint"
Assert-FileContains -Path "index.md" -Pattern "jetson-vlm-lab" -Message "Homepage should link the Jetson VLM Lab project"
Assert-FileContains -Path "index.md" -Pattern "DEIM_Jetson_Acceleration" -Message "Homepage should link the DEIM Jetson project"
Assert-FileContains -Path "index.md" -Pattern "IEEE ICIP" -Message "Homepage should feature the ICIP paper"
Assert-FileContains -Path "index.md" -Pattern "Zayed University" -Message "Homepage should include the research assistant experience"
Assert-FileContains -Path "index.md" -Pattern "Huawei MindSpore" -Message "Homepage should include the MindSpore research internship"

Assert-FileContains -Path "about.markdown" -Pattern "Research Interests" -Message "About page should foreground research interests"
Assert-FileContains -Path "_data/listings.yml" -Pattern "title: Research Experience" -Message "The projects URL should now present research experience"
Assert-FileContains -Path "_data/experience.yml" -Pattern "MindNLP" -Message "Research experience should include MindNLP work"
$mulrobbench = [regex]::Match((Get-Content -Raw -LiteralPath "_data/publications.yml"), '(?ms)^- id: "mulrobbench".*?(?=^- id:|\z)').Value
if ($mulrobbench -notmatch 'arXiv preprint' -or $mulrobbench -notmatch 'arxiv\.org/abs/2607\.23870' -or $mulrobbench -match 'Submitted to') {
  throw "MulRobBench should link the arXiv preprint without a journal submission status"
}
Assert-FileContains -Path "_data/publications.yml" -Pattern "Submitted to <em>IEEE Journal of Selected Topics in Applied Earth Observations and Remote Sensing" -Message "H2T-DEIM should use the CV's current submission venue"
Assert-FileContains -Path "_data/listings.yml" -Pattern "Submitted manuscripts are not yet accepted" -Message "Submission status should be explicit"
Assert-FileContains -Path "_data/publications.yml" -Pattern "045355" -Message "The Engineering Research Express article number should match the CV"
Assert-FileContains -Path "_data/publications.yml" -Pattern "Improved YOLOv11" -Message "The earlier YOLOv11 paper should be retained"
Assert-FileContains -Path "_data/publications.yml" -Pattern "Ordos Open-Pit Coal Mine" -Message "The earlier Ordos paper should be retained"
$publications = Get-Content -Raw -LiteralPath "_data/publications.yml"
if ($publications -notmatch '14\(23\), 4451\. Published 3 December 2026' -or $publications -notmatch 'www\.mdpi\.com/2227-7390/14/23/4451') {
  throw "The Differenced-EMA paper should link to its verified publication"
}
$gold = [regex]::Match($publications, '(?ms)^- id: "gold-volatility".*?(?=^- id:|\z)').Value
if (-not $gold -or [regex]::Matches($publications, '^- id: "gold-volatility"', 'Multiline').Count -ne 1) {
  throw "the published Mathematics paper should occur exactly once"
}
if ($gold -notmatch 'Xueping Diao<sup>\*</sup>, Xueqiang Lv, <strong>Weizheng Wang</strong>, Junyi Wu' -or
    $gold -notmatch '<em>Mathematics</em>, 14\(21\), 4115\. Published 9 November 2026' -or
    $gold -notmatch 'www\.mdpi\.com/2227-7390/14/21/4115') {
  throw "The Mathematics citation should preserve verified authors and the publisher's citation"
}
if ([regex]::Matches($publications, '^- id:', 'Multiline').Count -ne 15) {
  throw "Publications should retain all 13 earlier entries plus both published Mathematics papers"
}
if ([regex]::Matches($publications, 'Submitted to <em>').Count -ne 6 -or
    [regex]::Matches($publications, 'Submitted to <em>IEEE ICASSP 2027').Count -ne 4) {
  throw "Publications should label six manuscripts as submitted, four submitted to ICASSP 2027"
}
@("index.md", "_data/publications.yml") | ForEach-Object {
  Assert-FileNotContains -Path $_ -Pattern "Submitted to ICIP|Under review" -Message "Publication status should not use the outdated ICIP submission or unconfirmed review status"
}
Assert-FileContains -Path "awards.md" -Pattern "Challenge Cup" -Message "Awards page should include Challenge Cup recognition"
Assert-FileContains -Path "_config.yml" -Pattern "Academic website" -Message "Site description should use an academic identity"
Assert-FileContains -Path "_layouts/default.html" -Pattern "Skip to content" -Message "Default layout should provide a skip link"
Assert-FileContains -Path "_layouts/default.html" -Pattern "theme-color" -Message "Default layout should declare a theme color"
Assert-FileContains -Path "_layouts/default.html" -Pattern 'rel="canonical"' -Message "Pages should declare their canonical URL"
Assert-FileContains -Path "_config.yml" -Pattern 'url: "https://wz-wang\.com"' -Message "Site URLs should use the custom domain"
if ((Get-Content -Raw -LiteralPath "CNAME").Trim() -ne "wz-wang.com") {
  throw "CNAME should match the configured custom domain"
}
@("index.md", "about.markdown") | ForEach-Object {
  Assert-FileContains -Path $_ -Pattern "18 August 2026" -Message "Degree completion date should be current"
  Assert-FileContains -Path $_ -Pattern "7 October 2026" -Message "Degree conferral date should be current"
  Assert-FileContains -Path $_ -Pattern "[Tt]estamur issued by (\*\*)?Adelaide University" -Message "Testamur issuer should be explicit"
  Assert-FileContains -Path $_ -Pattern "GPA[^\r\n]*4\.02" -Message "Undergraduate GPA should use the confirmed value"
}
@("index.md", "about.markdown", "_config.yml") | ForEach-Object {
  Assert-FileNotContains -Path $_ -Pattern "master's student|expected|90\.84|4\.02\s*/" -Message "Profile should not contain stale degree or unverified GPA wording"
}
@("index.md", "_data/experience.yml") | ForEach-Object {
  Assert-FileContains -Path $_ -Pattern "Research Assistant · February–August 2026 · Remote" -Message "Research assistant appointment should use the completed contract dates"
  Assert-FileNotContains -Path $_ -Pattern "Research Assistant[^\r\n]*present" -Message "Research assistant appointment should not imply current employment"
}
Assert-FileContains -Path "_data/software.yml" -Pattern "smoke evaluation" -Message "Jetson VLM validation should stay within the CV scope"

@("index.md", "about.markdown", "_config.yml") | ForEach-Object {
  Assert-FileNotContains -Path $_ -Pattern "Industry Track" -Message "Academic pages should not expose an industry track"
  Assert-FileNotContains -Path $_ -Pattern "job applications" -Message "Academic pages should not use job-application positioning"
  Assert-FileNotContains -Path $_ -Pattern "AI/ML researcher and builder" -Message "Academic pages should not use the old dual-track identity"
}

@("index.md", "_data/experience.yml") | ForEach-Object {
  Assert-FileNotContains -Path $_ -Pattern "CleanSlateTab|SnapPin|DailyPaper|research-writing-harness" -Message "Primary academic pages should omit unrelated product projects"
}

Assert-FileNotContains -Path "index.md" -Pattern "\p{So}" -Message "Homepage should not use symbol-style emoji icons"

$sourceCv = Get-FileHash -LiteralPath "Weizheng_Wang_CV.pdf"
$siteCv = Get-FileHash -LiteralPath "assets/CV.pdf"
if ($sourceCv.Hash -ne $siteCv.Hash) {
  throw "Both existing English CV URLs should serve the same PDF"
}
if (-not (Test-Path -LiteralPath "assets/CV-zh.pdf" -PathType Leaf)) {
  throw "The Chinese CV download should exist"
}

Write-Host "Content verification passed."
