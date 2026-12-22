**한국어** · [English](README.en.md)

# AA-Custom — Android Auto (NBT-AAD) MINI용 커스텀

MINI Custom App Installer 의 **Android Auto 탭 → 'MINI용 커스텀'** 릴리스를 만드는 레포입니다(2026-12-16 설치 앱 레포에서 분리).
Sq00ky/Supra-iDrive6-Android-Auto(NBT-AAD) 공식 릴리스를 **재빌드 없이** 앱의 AA payload 포맷으로 재포장하고, iDrive 메뉴를 한국어로 바꿉니다.

| 경로 | 내용 |
|---|---|
| `.github/workflows/repack-aa-release.yml` | 재포장·릴리스(수동 실행: 우리 버전 + 공식 태그, 비우면 최신 정식) → 태그 `aa-<버전>`, 이름 'MINI Android Auto <버전>'(공식 태그는 본문에), `mini-aa-payload-<태그>.zip`. 이미 있는 버전은 거부(올린 릴리스는 바꾸지 않음) |
| `.github/workflows/import-releases.yml` | 설치 앱 레포의 예전 `aa-v*` 릴리스를 옮겨 온 것(한 번 쓴 도구) |

한국어 메뉴 스크립트(`patch/ko_aa_texts.py`, `patch/menu_location.py`)는 **Carplay_Hud_Custom** 의 패치 체인에 있어 빌드 때 받아 씁니다.

NBT-AAD 는 PolyForm Noncommercial 1.0.0(개인·취미용, 판매 금지).
Required Notice: Copyright (c) 2026 nanaisu - NBT-AAD (https://github.com/Sq00ky/Supra-iDrive6-Android-Auto)

## USB로 업데이트 (AA HUD 고급설정 → "Android Auto USB 업데이트")

AA HUD 고급설정(AA HUD Wide View 또는 AA HUD)이 설치된 차는 컴퓨터·휴대폰 없이 USB로 Android Auto(MINI용 커스텀)를 업데이트할 수 있습니다.

1. 릴리스의 `mini-aa-payload-<버전>.zip` 을 USB 맨 위에 풉니다(안에 `androidauto/` 폴더가 보이면 됨).
2. 휴대폰을 Android Auto로 연결한 채(설치는 Android Auto 안에서 돕니다) USB를 꽂고, ConnectedDrive → AA HUD 고급설정 → **Android Auto USB 업데이트** 를 누릅니다.
3. 체크 표시가 잠깐 켜지면 끝. 헤드유닛을 다시 켜면 새 버전이 적용됩니다. 과정은 USB의 `mini_aa_update_<시각>.log` 에 남습니다.

설치 내용은 앱 설치와 같습니다(Connected 메뉴 위치, 계기판·HUD 설정 끔 포함). 실패하면 이전 버전이 그대로 남습니다. 스크립트: `tools/aa-usb.sh`.
