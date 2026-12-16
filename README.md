# AA-Custom — Android Auto (NBT-AAD) MINI용 커스텀

MINI Custom App Installer 의 **Android Auto 탭 → 'MINI용 커스텀'** 릴리스를 만드는 레포입니다(2026-12-16 설치 앱 레포에서 분리).
Sq00ky/Supra-iDrive6-Android-Auto(NBT-AAD) 공식 릴리스를 **재빌드 없이** 앱의 AA payload 포맷으로 재포장하고, iDrive 메뉴를 한국어로 바꿉니다.

| 경로 | 내용 |
|---|---|
| `.github/workflows/repack-aa-release.yml` | 재포장·릴리스(수동 실행, 공식 태그 입력, 비우면 최신 정식) → 태그 `aa-<공식태그>`(같은 태그가 있으면 `-r2`, `-r3` …), `mini-aa-payload-<태그>.zip` |
| `.github/workflows/import-releases.yml` | 설치 앱 레포의 예전 `aa-v*` 릴리스를 옮겨 온 것(한 번 쓴 도구) |

한국어 메뉴 스크립트(`patch/ko_aa_texts.py`, `patch/menu_location.py`)는 **Carplay_Hud_Custom** 의 패치 체인에 있어 빌드 때 받아 씁니다.

NBT-AAD 는 PolyForm Noncommercial 1.0.0(개인·취미용, 판매 금지).
Required Notice: Copyright (c) 2026 nanaisu - NBT-AAD (https://github.com/Sq00ky/Supra-iDrive6-Android-Auto)
