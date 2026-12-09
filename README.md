# 조명 부하 계산기

분전반 조명 부하를 빠르게 계산하는 안드로이드 앱입니다. v1.0.4부터 **간선 · 전선 선정**(단상 220V·3상 380V,
**허용전류 70% 권장** + 거리 m수 전압강하로 굵기 자동 추천, F-CV 표준 굵기 **직접 선택**, F-CV 표·접지선 GV) 탭이 함께 들어 있고,
v1.0.5부터 분기별 **`미사용(0개)`** 과 단상 케이블 기본 표기 **`3C`**(허용전류는 2가닥 통전 2C 값 적용)가 들어 있습니다.
웹 화면(`www/index.html`) 하나로 동작하고, [Capacitor](https://capacitorjs.com/)로 감싸 APK로 빌드합니다.

## APK 내려받기 (폰에서 바로 설치)

**https://github.com/jskim2866/lighting-calc/releases/latest/download/lighting-calc.apk**

1. 폰 브라우저에서 위 링크를 누르면 `lighting-calc.apk` 가 바로 내려받아집니다. (압축 풀 필요 없음)
2. 내려받은 파일을 눌러 설치합니다.
3. "출처를 알 수 없는 앱" 설치가 막혀 있으면, 안내창에서 설정으로 들어가 브라우저(또는 파일 앱)의
   **앱 설치 허용**을 켜 주세요. 한 번만 허용하면 됩니다.
4. 이후 화면에 생긴 **조명 부하 계산기** 아이콘을 눌러 실행합니다.

> Android가 정식 스토어가 아닌 APK를 처음 설치할 때 나오는 경고이며, 이 앱은 인터넷 통신을 하지 않습니다.

> 지금 저장소에 들어 있는 APK는 `v1.0.5` 릴리스(위 링크)이며, 아래 자동 빌드는 아직 켜지지 않았습니다.
> 피클의 GitHub 연동에 **Workflows 권한**이 없어 워크플로우 파일만 푸시가 거부되기 때문입니다.
> 권한이 켜지면 `.github/workflows/build-apk.yml` 을 올려 푸시할 때마다 자동 빌드·배포됩니다.

## 자동 빌드 (Workflows 권한 승인 후)

`.github/workflows/build-apk.yml` — `main` 브랜치에 푸시하거나 Actions 탭에서 수동 실행하면

1. Node 20 / JDK 17 / Android SDK 준비
2. `npm install` → `npx cap add android` (안드로이드 프로젝트 생성)
3. `scripts/apply-android-assets.sh` — 앱 아이콘·스플래시·앱 이름 적용
4. `npx cap sync android` → `./gradlew assembleDebug`
5. `app-debug.apk` → `lighting-calc.apk` 로 이름을 바꿔 **GitHub Release(`v1.0.0`)** 에 업로드 + Actions 아티팩트 백업

## 구성

| 경로 | 내용 |
| --- | --- |
| `www/index.html` | 앱 화면 (HTML/CSS/JS 한 파일, 외부 요청 없음) |
| `capacitor.config.json` | `appId: com.jskim2866.lightingcalc`, `appName: 조명 부하 계산기` |
| `assets/icon.png` | 원본 아이콘 (1024×1024) |
| `assets/android/` | 안드로이드 리소스 오버레이 — `mipmap-*`(48~192px) 아이콘, 적응형 아이콘(`mipmap-anydpi-v26`), `mipmap-*` 전경(108dp), `drawable-*/splash.png` |
| `scripts/apply-android-assets.sh` | 생성된 `android/` 에 위 리소스를 덮어쓰고 `strings.xml` 의 앱 이름, 서명 키, 버전 표기를 맞춤 |
| `keystore/lighting-calc.keystore` | 고정 디버그 서명 키. 빌드하는 기계마다 키가 달라지면 새 APK가 기존 앱 위에 설치되지 않는다(서명 충돌). 그래서 저장소에 함께 둔다 — 비밀번호·결제 정보를 다루지 않는 개인용 앱이다. |

`android/` 폴더는 빌드할 때마다 새로 생성되므로 저장소에 넣지 않습니다(`.gitignore`).

## 로컬 빌드 (참고)

Node 20+, JDK 17, Android SDK 가 있는 환경에서:

```bash
npm install
npx cap add android
bash scripts/apply-android-assets.sh
npx cap sync android
cd android && ./gradlew assembleDebug
# 결과: android/app/build/outputs/apk/debug/app-debug.apk
```

## 버전 올리기

`package.json` 의 `version`, `android/app/build.gradle` 의 `versionCode`/`versionName`, 워크플로우의 `tag_name`(예: `v1.0.2`), Release 본문의 버전 표기를 함께 바꿔 푸시합니다.
