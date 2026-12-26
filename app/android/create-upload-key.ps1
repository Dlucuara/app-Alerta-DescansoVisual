# Creates the key that signs the Android release, and key.properties, which
# tells Gradle where it is. Run it once, from any folder:
#
#   powershell -ExecutionPolicy Bypass -File app\android\create-upload-key.ps1
#
# It asks for a new password without showing it. The key stays outside the
# repository and git ignores key.properties. See docs/en/android-release.md.
param(
    [string]$KeyStore = (Join-Path $env:USERPROFILE 'keys\offscreen-upload.jks'),
    [string]$Properties = (Join-Path $PSScriptRoot 'key.properties'),
    [SecureString]$Password
)
$ErrorActionPreference = 'Stop'

function ConvertTo-PlainText([SecureString]$Secret) {
    (New-Object System.Net.NetworkCredential('', $Secret)).Password
}

# Losing or replacing a key in use is worse than stopping here.
foreach ($file in $KeyStore, $Properties) {
    if (Test-Path -LiteralPath $file) {
        Write-Host "$file already exists. Nothing was changed."
        exit 1
    }
}

$keytool = @(
    "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe"
    (Get-Command keytool.exe -ErrorAction SilentlyContinue).Source
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if (-not $keytool) {
    Write-Host 'keytool was not found. Install Android Studio or a JDK.'
    exit 1
}

if ($Password) {
    $plain = ConvertTo-PlainText $Password
} else {
    $plain = ConvertTo-PlainText (Read-Host 'New password for the key' -AsSecureString)
    if ($plain -cne (ConvertTo-PlainText (Read-Host 'Repeat it' -AsSecureString))) {
        Write-Host 'The passwords are different. Nothing was created.'
        exit 1
    }
}
# Only characters that keytool and key.properties read the same way.
if ($plain -cnotmatch '^[!-~]{12,}$') {
    Write-Host 'Use 12 or more characters: letters without accents, digits and symbols, no spaces.'
    exit 1
}

New-Item -ItemType Directory -Force (Split-Path $KeyStore) | Out-Null
# Through the environment: a command line is visible to other programs.
$env:UPLOAD_KEY_PASSWORD = $plain
try {
    # The name is public: it goes in every signed app.
    & $keytool -genkeypair -keystore $KeyStore -storetype PKCS12 -alias upload `
        -keyalg RSA -keysize 4096 -validity 10000 -dname 'CN=Off Screen' `
        -storepass:env UPLOAD_KEY_PASSWORD -keypass:env UPLOAD_KEY_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'keytool could not create the key.' }
} finally {
    Remove-Item Env:\UPLOAD_KEY_PASSWORD
}

$lines = @(
    "storeFile=$($KeyStore.Replace('\', '/'))"
    'keyAlias=upload'
    "password=$($plain.Replace('\', '\\'))"
)
[System.IO.File]::WriteAllLines($Properties, $lines)
Write-Host ''
Write-Host "Key:      $KeyStore"
Write-Host "Settings: $Properties"
Write-Host 'Now keep a copy of the key and its password somewhere safe, outside this PC.'
