#!/usr/bin/env python3
"""aa_no_hud.py <plugin-dir> <payload-dir> — MINI용 커스텀: NBT-AAD 의 계기판·HUD 설정을 메뉴에서 빼고 기본으로 끈다(2026-12-16).

MINI 는 HUD 를 'AA HUD 고급설정'(AA_HUD_CUSTOM / AA_HUD_WIDE_VIEW)이 그리므로, NBT-AAD 자체의 계기판·HUD 그리기는 쓰지 않는다.
  1. 설정 페이지(state 14)의 'Cluster & HUD' 버튼을 지운다 → 그 아래 페이지(길안내 표시, 계기판 지도 프로필, HUD 프로필, 계기판
     패널, 노래 제목·미디어 카드·온도)는 들어갈 길이 없어진다. 모든 NbtAad*.xml 에서(Direct 변형 포함, 있으면).
  2. <payload>/clear-flags.txt 에 그 설정들의 플래그 파일 이름을 적는다 → 설치 앱이 설치 때 /var/opt/aa/ 에서 지움
     (예전 버전에서 켜 둔 것이 메뉴 없이 남지 않게). 없을 때가 기본값 '꺼짐'(nbt_aad_app.cpp: 모두 off by default).
v1.9.133 기준: <button action="1558" id="1563" model="1603" text="Cluster &amp; HUD"/>.
"""
import pathlib, re, sys

FLAGS = ["kombi-nav", "kombi-media", "kombi-clock", "kombi-card", "kombi-card-square", "kombi-card-first",
         "kombi-temps", "kombi-temps-f", "kombi-video"]

plugin, payload = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
row = re.compile(r'[ \t]*<button\b[^>]*\btext="Cluster &amp; HUD"[^>]*/>[ \t]*\r?\n')
total = 0
for x in sorted(plugin.glob("NbtAad*.xml")):
    s = x.read_text(encoding="utf-8")
    s2, n = row.subn("", s)
    if n:
        x.write_text(s2, encoding="utf-8")
    total += n
    print("aa_no_hud: %s: %d row(s) removed" % (x.name, n))
main = plugin / "NbtAad.xml"
if main.exists() and 'text="Cluster &amp; HUD"' in main.read_text(encoding="utf-8").split("<hmiState id=\"25\"")[0].split("</pluginApps>")[-1]:
    sys.exit("aa_no_hud: a 'Cluster & HUD' row is still in NbtAad.xml")
if total == 0:
    sys.exit("aa_no_hud: no 'Cluster & HUD' row found (the menu changed upstream: check before releasing)")
(payload / "clear-flags.txt").write_text("\n".join(FLAGS) + "\n", encoding="utf-8")
print("aa_no_hud: clear-flags.txt:", " ".join(FLAGS))
