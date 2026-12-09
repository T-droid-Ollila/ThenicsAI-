# Run this AFTER installing Flutter and Android Studio on Windows.
# Generates official Android Gradle scaffolding around the included Dart source.
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
flutter create --platforms=android --org com.thenicsai --project-name thenicsai .
$manifest = "android/app/src/main/AndroidManifest.xml"
$content = Get-Content $manifest -Raw
$permissions = @'
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
'@
if ($content -notmatch 'android.permission.CAMERA') {
    $content = $content -replace '(<manifest\b[^>]*>)', (('$1' + "`n" + $permissions))
}
if ($content -notmatch 'android.permission.INTERNET') {
    $content = $content -replace '(<manifest\b[^>]*>)', (('$1' + "`n    <uses-permission android:name=`"android.permission.INTERNET`" />"))
}
# Email verification and password recovery callback for Supabase PKCE.
$intentFilter = @'
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="thenicsai" android:host="auth-callback" />
            </intent-filter>
'@
if ($content -notmatch 'android:scheme="thenicsai"') {
    $content = $content -replace '(</activity>)', ($intentFilter + "`n" + '$1')
}
Set-Content -Path $manifest -Value $content -Encoding UTF8
# Local testing against HTTP FastAPI endpoint; production must always use HTTPS.
$debugManifest = "android/app/src/debug/AndroidManifest.xml"
New-Item -ItemType Directory -Force -Path (Split-Path $debugManifest) | Out-Null
@'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:usesCleartextTraffic="true" />
</manifest>
'@ | Set-Content $debugManifest -Encoding UTF8
# Camera / RevenueCat need minSdk 24 or above; latest Flutter defaults may already meet this.
$gradle = "android/app/build.gradle.kts"
if (Test-Path $gradle) {
  $gradleContent = Get-Content $gradle -Raw
  $gradleContent = $gradleContent -replace 'minSdk\s*=\s*flutter\.minSdkVersion', 'minSdk = 24'
  $gradleContent = $gradleContent -replace 'targetSdk\s*=\s*flutter\.targetSdkVersion', 'targetSdk = 36'
  $gradleContent = $gradleContent -replace 'compileSdk\s*=\s*flutter\.compileSdkVersion', 'compileSdk = 36'
  Set-Content -Path $gradle -Value $gradleContent -Encoding UTF8
}
flutter pub get
Write-Host "Android project scaffolded. Demo: flutter run --dart-define=DEMO_MODE=true" -ForegroundColor Green
