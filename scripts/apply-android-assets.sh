#!/usr/bin/env bash
# 안드로이드 플랫폼(android/)이 생성된 뒤 실행: 앱 아이콘·스플래시·앱 이름을 우리 것으로 교체한다.
#   npx cap add android  →  bash scripts/apply-android-assets.sh  →  npx cap sync android
set -euo pipefail

RES="android/app/src/main/res"
OVERLAY="assets/android"

if [ ! -d "$RES" ]; then
  echo "!! $RES 가 없습니다. 먼저 'npx cap add android' 를 실행하세요." >&2
  exit 1
fi

# 1) Capacitor 기본 아이콘/스플래시 제거 (Android 8+ 적응형 아이콘 xml 포함 → 기본 초록 안드로이드 아이콘 방지)
rm -rf "$RES/mipmap-anydpi-v26" "$RES/mipmap-anydpi"
find "$RES" -type f \( -name 'splash.png' -o -name 'ic_launcher.png' -o -name 'ic_launcher_round.png' \
  -o -name 'ic_launcher_foreground.png' -o -name 'ic_launcher*.xml' \) -delete

# 2) 우리 리소스 병합
cp -a "$OVERLAY"/. "$RES"/

# 3) 앱 이름
STRINGS="$RES/values/strings.xml"
python3 - "$STRINGS" <<'PY'
import re, sys
path = sys.argv[1]
app_name = "조명 부하 계산기"
xml = open(path, encoding="utf-8").read()

def set_string(xml, name, value):
    pat = re.compile(r'(<string name="%s">)(.*?)(</string>)' % re.escape(name), re.S)
    if pat.search(xml):
        return pat.sub(lambda m: m.group(1) + value + m.group(3), xml)
    return xml.replace("</resources>", '    <string name="%s">%s</string>\n</resources>' % (name, value))

for key in ("app_name", "title_activity_main"):
    xml = set_string(xml, key, app_name)

open(path, "w", encoding="utf-8").write(xml)
print(xml)
PY

# 4) 고정 서명 키 — 빌드할 때마다 같은 키로 서명해, 새 APK가 기존 설치 위에 그대로 업데이트되도록 한다.
#    (기본값은 빌드하는 기계마다 새 디버그 키를 만들어 서명이 충돌한다)
GRADLE="android/app/build.gradle"
if ! grep -q 'lighting-calc.keystore' "$GRADLE"; then
  cat >> "$GRADLE" <<'GRADLE'

// 저장소에 함께 둔 고정 디버그 서명 키 (업데이트가 기존 설치 위에 덮어 설치되도록)
android {
    signingConfigs {
        debug {
            storeFile rootProject.file("../keystore/lighting-calc.keystore")
            storePassword "android"
            keyAlias "androiddebugkey"
            keyPassword "android"
            storeType "PKCS12"
        }
    }
}
GRADLE
fi

# 5) 앱 버전 표기 (package.json version 과 맞춤)
VERSION=$(python3 -c "import json;print(json.load(open('package.json'))['version'])")
python3 - "$GRADLE" "$VERSION" <<'PY'
import re, sys
path, version = sys.argv[1], sys.argv[2]
s = open(path, encoding="utf-8").read()
s = re.sub(r'versionName\s+"[^"]*"', 'versionName "%s"' % version, s, count=1)
open(path, "w", encoding="utf-8").write(s)
print("versionName:", version)
PY

# 6) 확인
echo "--- 아이콘 리소스 ---"
find "$RES" -name 'ic_launcher*' -o -name 'splash.png' | sort
echo "--- app_name ---"
grep -o '<string name="app_name">[^<]*</string>' "$STRINGS"
