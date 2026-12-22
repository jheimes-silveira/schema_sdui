# Provisiona service account GCP + secret FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO no GitHub.
# Requer: usuário logado no Firebase CLI (firebase login) e token GitHub (gh auth ou git credential).

$ErrorActionPreference = 'Stop'
$ProjectId = 'schema-sdui-demo'
$Repo = 'jheimes-silveira/schema_sdui'
$SecretName = 'FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO'
$SaId = 'github-firebase-hosting'
$SaEmail = "$SaId@$ProjectId.iam.gserviceaccount.com"

$cfgPath = Join-Path $env:USERPROFILE '.config\configstore\firebase-tools.json'
if (-not (Test-Path $cfgPath)) { throw "firebase-tools.json não encontrado. Rode: firebase login" }
$cfg = Get-Content $cfgPath -Raw | ConvertFrom-Json
$access = $cfg.tokens.access_token
$expiresAt = [int64]$cfg.tokens.expires_at
$nowMs = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
if (-not $access -or $expiresAt -le $nowMs) {
  throw 'Access token do Firebase CLI expirado. Rode: firebase login --reauth'
}
$authHdr = @{ Authorization = "Bearer $access" }

function Invoke-Gcp($Method, $Uri, $BodyObj) {
  $params = @{ Method = $Method; Uri = $Uri; Headers = $authHdr }
  if ($BodyObj) {
    $params.ContentType = 'application/json'
    $params.Body = ($BodyObj | ConvertTo-Json -Depth 10 -Compress)
  }
  Invoke-RestMethod @params
}

$existing = @()
try {
  $list = Invoke-Gcp Get "https://iam.googleapis.com/v1/projects/$ProjectId/serviceAccounts"
  $existing = $list.accounts
} catch { }

$found = $existing | Where-Object { $_.email -eq $SaEmail }
if (-not $found) {
  Invoke-Gcp Post "https://iam.googleapis.com/v1/projects/$ProjectId/serviceAccounts" @{
    accountId   = $SaId
    displayName = 'GitHub Actions Firebase Hosting'
  } | Out-Null
  Start-Sleep -Seconds 3
}

$policy = Invoke-Gcp Post "https://cloudresourcemanager.googleapis.com/v1/projects/${ProjectId}:getIamPolicy" @{}
$member = "serviceAccount:$SaEmail"
foreach ($role in @('roles/firebasehosting.admin', 'roles/firebase.viewer')) {
  $binding = $policy.bindings | Where-Object { $_.role -eq $role }
  if ($binding) {
    if ($binding.members -notcontains $member) {
      $binding.members += $member
    }
  } else {
    $policy.bindings += @{ role = $role; members = @($member) }
  }
}
Invoke-Gcp Post "https://cloudresourcemanager.googleapis.com/v1/projects/${ProjectId}:setIamPolicy" @{ policy = $policy } | Out-Null

$encodedEmail = [Uri]::EscapeDataString($SaEmail)
$keyUri = "https://iam.googleapis.com/v1/projects/$ProjectId/serviceAccounts/$encodedEmail/keys"
$keyResp = Invoke-Gcp Post $keyUri @{}

$keyB64 = $keyResp.privateKeyData
$jsonBytes = [Convert]::FromBase64String($keyB64)
$jsonText = [Text.Encoding]::UTF8.GetString($jsonBytes)
$keyFile = Join-Path $env:TEMP "firebase-sa-schema-sdui-demo.json"
[System.IO.File]::WriteAllText($keyFile, $jsonText)

if (-not $env:GH_TOKEN) {
  $cred = @"
protocol=https
host=github.com
"@ | git credential fill 2>$null
  if ($cred -match 'password=(.+)') { $env:GH_TOKEN = $Matches[1].Trim() }
}
if (-not $env:GH_TOKEN) { throw 'GH_TOKEN ausente. Rode: gh auth login' }

$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
  gh secret set $SecretName --repo $Repo --body $jsonText | Out-Null
} else {
  throw 'gh CLI não encontrado no PATH.'
}

Remove-Item -Force $keyFile -ErrorAction SilentlyContinue
Write-Host "Secret $SecretName configurado em $Repo"
Write-Host "Service account: $SaEmail"