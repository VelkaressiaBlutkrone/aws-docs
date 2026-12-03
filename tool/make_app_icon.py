# -*- coding: utf-8 -*-
"""브랜드 아이콘 생성기 (A6-3, 2026-11-19).

`flutter_app/lib/pages/home/home_header.dart` 의 헤더 마크를 그대로 확대한다 —
**26×26 · 반지름 7 · accent(#0E8175) 배경 · 흰 「구름사다리」 글리프**(2026-12-03, 이전에는 흰 'A' 글자).
앱 안에서 보는 마크와 런처에서 보는 아이콘이 같아야 한다(사용자 승인 2026-11-19).

왜 생성기를 커밋하나: 재현할 수 없는 바이너리를 레포에 두지 않기 위해서다. 색이나 비율을
바꿀 때 손으로 다시 그리지 않아도 된다. 가드가 이 파일의 존재를 단정한다.

필요: Pillow · fontTools · brotli (woff2 디코드).
사용:  py tool/make_app_icon.py          # 생성
       py tool/make_app_icon.py --check  # 쓰지 않고 치수만 출력
       py tool/make_app_icon.py --store  # Play 스토어 아이콘·기능 그래픽(docs/play/assets)
       py tool/make_app_icon.py --notification  # 미디어 알림 아이콘(D1-b)
"""
import functools
import pathlib
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "flutter_app"
RES = APP / "android/app/src/main/res"
WOFF2 = APP / "assets/fonts/PretendardVariable.woff2"

# 헤더 마크의 비율(home_header.dart 실측) — 숫자를 바꾸려면 거기와 함께 바꾼다.
MARK_BOX = 26
MARK_RADIUS = 7 / MARK_BOX        # 0.269
ACCENT = (0x0E, 0x81, 0x75)       # app_theme.dart: accent: Color(0xFF0E8175)
ON_ACCENT = (0xFF, 0xFF, 0xFF)

# 브랜드 글리프 「구름사다리」(2026-12-03 — Antigravity CLI A안, 사용자 선택). 512 단위.
# ⚠️ flutter_app/lib/widgets/cloud_ladder_mark.dart 의 CloudLadderGeometry 와 같은 수치여야
# 한다 — cloud_ladder_mark_test.dart 가 두 파일을 맞댄다. 한 줄에 한 이름으로 적는다(가드가
# 줄 단위로 읽는다).
CLOUD_CIRCLES = [(160, 204, 56), (262, 184, 76), (358, 210, 50)]
CLOUD_BASE = (160, 204, 358, 260)
GATE = (176, 188, 336, 262, 34)
RAILS = [(196, 208, 224, 406), (288, 208, 316, 406)]
RAIL_RADIUS = (14,)
RUNGS = [(210, 232, 302, 256), (210, 294, 302, 318), (210, 356, 302, 380)]
GLYPH_BOX = (104, 108, 408, 406)
# 마크 한 변에 대한 글리프 너비 — 512 아이콘에서 글리프가 차지하는 너비다.
MARK_GLYPH = (GLYPH_BOX[2] - GLYPH_BOX[0]) / 512

SS = 4  # 슈퍼샘플링 배수 — 작은 크기에서 도형 가장자리가 깨지지 않게 한다.

# 런처 아이콘(레거시) 밀도별 px
MIPMAP = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
# 적응형 foreground 는 108dp 캔버스(= 레거시의 2.25배)이고, 마스크가 중앙 72dp(66.7%)만
# 남긴다. 그래서 글리프는 **그 72dp 를 헤더의 컨테이너로 보고** 비율을 적용한다.
ADAPTIVE_SCALE = 108 / 48
SAFE_RATIO = 72 / 108


@functools.lru_cache(maxsize=None)
def instanced_font(weight: int = 800) -> pathlib.Path:
    """Pretendard Variable(woff2) 을 주어진 wght 로 인스턴스화해 TTF 로 뽑는다.

    PIL 은 woff2 를 읽지 못하고, 가변 축을 지정할 수도 없다.
    ⚠️ 굵기마다 한 번만 만든다 — PIL 이 연 TTF 를 Windows 에서 다시 덮어쓰면
    `OSError: [Errno 22]` 로 실패한다(make_og_image.py 가 같은 굵기를 두 번 부르다 걸렸다).
    """
    font = TTFont(str(WOFF2))  # woff2 디코드는 brotli 가 한다
    static = instancer.instantiateVariableFont(font, {"wght": weight})
    static.flavor = None
    out = pathlib.Path(tempfile.gettempdir()) / ("PretendardW%d.ttf" % weight)
    static.save(str(out))
    return out


def draw_glyph(s: int, glyph_ratio: float) -> Image.Image:
    """한 변 s px 캔버스 한가운데에 글리프의 **알파 마스크**(L)를 그린다.

    입구(GATE)는 구름에서 **뚫는다** — 마스크에서 0 으로 지우므로 배경이 무엇이든(불투명한
    accent 든 투명이든) 그 색이 비쳐 보인다. 적응형 foreground·알림 아이콘처럼 배경이 없는
    자산도 같은 함수로 그린다.
    """
    mask = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(mask)
    gx0, gy0, gx1, gy1 = GLYPH_BOX
    k = s * glyph_ratio / (gx1 - gx0)
    ox = (s - (gx1 - gx0) * k) / 2 - gx0 * k
    oy = (s - (gy1 - gy0) * k) / 2 - gy0 * k

    def box(v):
        return [ox + v[0] * k, oy + v[1] * k, ox + v[2] * k, oy + v[3] * k]

    for cx, cy, r in CLOUD_CIRCLES:
        d.ellipse(box((cx - r, cy - r, cx + r, cy + r)), fill=255)
    d.rectangle(box(CLOUD_BASE), fill=255)
    d.rounded_rectangle(box(GATE[:4]), radius=GATE[4] * k, fill=0,
                        corners=(True, True, False, False))
    for rail in RAILS:
        d.rounded_rectangle(box(rail), radius=RAIL_RADIUS[0] * k, fill=255)
    for rung in RUNGS:
        d.rectangle(box(rung), fill=255)
    return mask


def draw_mark(size: int, ttf: pathlib.Path | None = None, *, glyph_ratio: float,
              radius_ratio: float | None, transparent_bg: bool) -> Image.Image:
    """한 장을 그린다. radius_ratio 가 None 이면 모서리를 깎지 않은 사각형을 칠한다.

    transparent_bg 이면 바탕 없이 흰 글리프만 그린다(적응형 foreground·알림 아이콘).
    ttf 는 「A」 글자 마크 시절의 인자다 — 호출부(make_og_image.py)와의 호환으로만 남긴다.
    """
    s = size * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if not transparent_bg:
        if radius_ratio is None:
            d.rectangle([0, 0, s - 1, s - 1], fill=ACCENT + (255,))
        else:
            d.rounded_rectangle([0, 0, s - 1, s - 1],
                                radius=s * radius_ratio, fill=ACCENT + (255,))
    white = Image.new("RGBA", (s, s), ON_ACCENT + (255,))
    img.paste(white, (0, 0), draw_glyph(s, glyph_ratio))
    return img.resize((size, size), Image.LANCZOS)


def save(img: Image.Image, path: pathlib.Path, *, rgb: bool = False) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    (img.convert("RGB") if rgb else img).save(path, "PNG", optimize=True)


STORE = ROOT / "docs/play/assets"
# 기능 그래픽의 원본 — Antigravity CLI A안(2026-12-03, 사용자 선택). 글자 없이 마크와 학습
# 단계(검증 카드 세 장)만 그린다. ⚠️ 안의 마크 도형은 위 CLOUD_* 와 같은 수치여야 한다
# (cloud_ladder_mark_test.dart 가 본다).
FEATURE_SVG = STORE / "feature-graphic.svg"
CHROME = pathlib.Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe")


def render_svg(svg: pathlib.Path, w: int, h: int) -> Image.Image:
    """SVG 를 헤드리스 Chrome 으로 w×h PNG 로 그린다(PIL 에는 SVG 렌더러가 없다)."""
    import subprocess
    html = pathlib.Path(tempfile.gettempdir()) / "make_app_icon_feature.html"
    html.write_text(
        "<!doctype html><html><head><meta charset='utf-8'><style>"
        "html,body{margin:0;padding:0}svg{display:block;width:%dpx;height:%dpx}"
        "</style></head><body>%s</body></html>"
        % (w, h, svg.read_text(encoding="utf-8")), encoding="utf-8")
    out = pathlib.Path(tempfile.gettempdir()) / "make_app_icon_feature.png"
    if out.exists():
        out.unlink()
    subprocess.run([str(CHROME), "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--window-size=%d,%d" % (w, h), "--screenshot=%s" % out,
                    html.as_uri()], capture_output=True, timeout=60, check=False)
    assert out.exists(), "Chrome 이 기능 그래픽을 그리지 못했다: %s" % CHROME
    img = Image.open(out).convert("RGB")
    assert img.size == (w, h), img.size
    return img


def main_store(check: bool) -> None:
    """Play 스토어 그래픽(A8-2). 런처·웹 자산은 건드리지 않는다.

    - 아이콘 512×512 32-bit PNG: Play 가 30% 마스크·그림자를 직접 씌우므로
      **모서리를 깎지 않은 정사각형**으로 그린다("Don't round the edges of your final asset").
    - 기능 그래픽 1024×500 no alpha: FEATURE_SVG 를 그린다(필요: 설치된 Chrome).
    가드: flutter_app/test/store_assets_test.dart.
    """
    icon = draw_mark(512, glyph_ratio=MARK_GLYPH,
                     radius_ratio=None, transparent_bg=False)
    w, h = 1024, 500
    feature = render_svg(FEATURE_SVG, w, h)
    if not check:
        save(icon, STORE / "icon-512.png")
        save(feature, STORE / "feature-graphic.png", rgb=True)
    sys.stdout.write("%s store: icon-512.png 512px, feature-graphic.png %dx%d\n"
                     % ("CHECK" if check else "WROTE", w, h))


# 알림 small icon 의 밀도별 px — 기준은 24dp 다.
NOTIFICATION = {"mdpi": 24, "hdpi": 36, "xhdpi": 48, "xxhdpi": 72, "xxxhdpi": 96}


def main_notification(check: bool) -> None:
    """미디어 알림·잠금화면의 small icon (D1-b).

    ⚠️⚠️ **런처 아이콘을 그대로 쓰면 안 된다.** 안드로이드는 small icon 의 **알파 채널만**
    쓰고 그것을 강조색으로 칠한다 — 런처 아이콘은 사각형 전체가 불투명하라서 잠금화면
    미디어 카드에 **글리프 없는 단색 원**으로 나온다(2026-11-21 에뮬레이터 실측).
    그래서 배경 없이 **흰 글리프만** 그린다. 적응형 foreground 와 같은 그림이고 캔버스만 작다.

    ⚠️ 이 자원도 런타임 이름 조회(`androidNotificationIcon` → `getIdentifier`)로 찾으므로
    `res/raw/keep.xml` 이 지켜 줘야 릴리스에서 지워지지 않는다.
    """
    ttf = instanced_font()
    made = []
    for density, px in NOTIFICATION.items():
        img = draw_mark(px, ttf, glyph_ratio=MARK_GLYPH,
                        radius_ratio=None, transparent_bg=True)
        if not check:
            save(img, RES / ("drawable-%s/ic_stat_lecture.png" % density))
        made.append(("drawable-%s/ic_stat_lecture.png" % density, px))
    sys.stdout.write("%s %d files\n" % ("CHECK" if check else "WROTE", len(made)))
    for name, px in made:
        sys.stdout.write("  %-46s %dpx\n" % (name, px))


def main() -> None:
    check = "--check" in sys.argv
    if "--store" in sys.argv:
        main_store(check)
        return
    if "--notification" in sys.argv:
        main_notification(check)
        return
    ttf = instanced_font()
    made = []

    for density, px in MIPMAP.items():
        # 레거시 런처 아이콘 — 헤더 마크를 그대로 확대한다.
        legacy = draw_mark(px, ttf, glyph_ratio=MARK_GLYPH,
                           radius_ratio=MARK_RADIUS, transparent_bg=False)
        # 적응형 foreground — 배경은 색 리소스가 맡고, 글리프만 그린다.
        fg_px = round(px * ADAPTIVE_SCALE)
        fg = draw_mark(fg_px, ttf, glyph_ratio=MARK_GLYPH * SAFE_RATIO,
                       radius_ratio=None, transparent_bg=True)
        if not check:
            save(legacy, RES / ("mipmap-%s/ic_launcher.png" % density))
            save(fg, RES / ("mipmap-%s/ic_launcher_foreground.png" % density))
        made += [("mipmap-%s/ic_launcher.png" % density, px),
                 ("mipmap-%s/ic_launcher_foreground.png" % density, fg_px)]

    # 웹 — 지금 `web/icons/*` 도 Flutter 기본이라 같은 자산으로 맞춘다.
    web = APP / "web"
    for px in (192, 512):
        plain = draw_mark(px, ttf, glyph_ratio=MARK_GLYPH,
                          radius_ratio=MARK_RADIUS, transparent_bg=False)
        # maskable 은 바깥 20% 가 잘릴 수 있으므로 배경을 꽉 채우고 글리프를 안쪽에 둔다.
        maskable = draw_mark(px, ttf, glyph_ratio=MARK_GLYPH * 0.8,
                             radius_ratio=None, transparent_bg=False)
        if not check:
            save(plain, web / ("icons/Icon-%d.png" % px), rgb=True)
            save(maskable, web / ("icons/Icon-maskable-%d.png" % px))
        made += [("web/icons/Icon-%d.png" % px, px),
                 ("web/icons/Icon-maskable-%d.png" % px, px)]

    fav = draw_mark(32, ttf, glyph_ratio=MARK_GLYPH,
                    radius_ratio=MARK_RADIUS, transparent_bg=False)
    if not check:
        save(fav, web / "favicon.png")
    made.append(("web/favicon.png", 32))

    sys.stdout.write("%s %d files\n" % ("CHECK" if check else "WROTE", len(made)))
    for name, px in made:
        sys.stdout.write("  %-46s %dpx\n" % (name, px))


if __name__ == "__main__":
    main()
