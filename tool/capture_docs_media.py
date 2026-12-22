#!/usr/bin/env python3
"""Captura screenshots e frames da vitrine Flutter Web para docs/images/."""

from __future__ import annotations

import argparse
import asyncio
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "images"
FRAMES_DEMO = OUT / "demo-frames"
FRAMES_NAV = OUT / "navegacao-frames"

DESKTOP = {"width": 1440, "height": 900}
MOBILE = {"width": 430, "height": 932}


async def enable_semantics(page) -> None:
    await page.evaluate(
        "() => document.querySelector('flt-semantics-placeholder')?.click()"
    )
    await page.wait_for_timeout(1600)


async def goto_tab(page, label: str) -> None:
    await page.get_by_role("button", name=re.compile(label, re.I)).first.click()
    await page.wait_for_timeout(900)


async def dismiss_flutter_overlays(page) -> None:
    await page.keyboard.press("Escape")
    await page.wait_for_timeout(250)


async def toggle_theme(page) -> None:
    """Tema no rodapé do menu lateral 1 (Editor ou Eventos)."""
    for tab in ("Editor", "Eventos"):
        await goto_tab(page, tab)
        await page.wait_for_timeout(400)
        if await _click_theme_button(page):
            return
    raise RuntimeError("Botão de tema não encontrado (menu lateral 1)")


async def toggle_theme_on_active_tab(page) -> None:
    """Alterna tema sem mudar de aba (GIF demo não deve pular para Eventos)."""
    if not await _click_theme_button(page):
        raise RuntimeError("Botão de tema não visível na aba ativa")


async def _click_theme_button(page) -> bool:
    btn = page.get_by_role("button", name="Alternar tema claro/escuro")
    if await btn.count() == 0:
        return False
    await dismiss_flutter_overlays(page)
    try:
        await btn.first.scroll_into_view_if_needed(timeout=5_000)
    except Exception:
        pass
    await btn.first.click(force=True, timeout=15_000)
    await page.wait_for_timeout(700)
    return True


async def add_demo_components(page) -> None:
    for part in ("Coluna", "Botão", "Input"):
        add = page.get_by_role(
            "button", name=re.compile(rf"Adicionar {part} ao device", re.I)
        )
        if await add.count() > 0:
            await add.first.click()
            await page.wait_for_timeout(400)


async def open_mobile_palette(page) -> None:
    btn = page.get_by_role("button", name=re.compile(r"Menu 1.*Componentes", re.I))
    if await btn.count() > 0:
        await btn.first.click(timeout=5_000)
    else:
        # FAB canto superior esquerdo (Flutter Web nem sempre expõe o tooltip).
        await page.mouse.click(28, 28)
    await page.wait_for_timeout(600)


async def open_mobile_inspector(page) -> None:
    btn = page.get_by_role("button", name=re.compile(r"Menu 2.*Inspector", re.I))
    if await btn.count() > 0:
        await btn.first.click(timeout=5_000)
    else:
        size = page.viewport_size or MOBILE
        await page.mouse.click(size["width"] - 28, 28)
    await page.wait_for_timeout(600)


async def select_mobile_canvas_node(page) -> None:
    """Seleciona um nó no device para o inspector mobile mostrar propriedades."""
    size = page.viewport_size or MOBILE
    cx = size["width"] // 2
    for dy in (360, 420, 300, 480):
        await page.mouse.click(cx, dy)
        await page.wait_for_timeout(280)


async def select_canvas_node(page) -> None:
    """Seleciona um bloco no device para o inspector desktop mostrar propriedades."""
    # Flutter Web: overlays de semântica interceptam cliques em get_by_text.
    size = page.viewport_size or DESKTOP
    cx = size["width"] // 2
    # Device costuma ficar no centro horizontal; blocos na metade superior do frame.
    for dy in (120, 200, 280, 360):
        await page.mouse.click(cx, dy)
        await page.wait_for_timeout(280)
    for pattern in (r"Adicionar Botão", r"Adicionar Coluna"):
        el = page.get_by_role("button", name=re.compile(pattern, re.I))
        if await el.count() > 0:
            # Segundo clique no canvas após adicionar garante seleção do último nó.
            await page.mouse.click(cx, 320)
            await page.wait_for_timeout(350)
            return


async def expand_rails_if_needed(page) -> None:
    for tip in ("Expandir painel de componentes", "Expandir painel do inspector"):
        btn = page.get_by_role("button", name=tip)
        if await btn.count() > 0:
            await btn.first.click()
            await page.wait_for_timeout(350)


async def shot(page, name: str) -> None:
    path = OUT / name
    await page.screenshot(path=str(path), full_page=False)
    print("PNG", path.name)


async def frame(page, folder: Path, idx: int) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / f"{idx:03d}.png"
    await page.screenshot(path=str(path), full_page=False)
    print("frame", path.name)


async def run(url: str) -> None:
    try:
        from playwright.async_api import async_playwright
    except ImportError as exc:
        raise SystemExit(
            "Instale: pip install playwright && playwright install chromium"
        ) from exc

    OUT.mkdir(parents=True, exist_ok=True)
    for d in (FRAMES_DEMO, FRAMES_NAV):
        if d.exists():
            for f in d.glob("*.png"):
                f.unlink()
        d.mkdir(parents=True, exist_ok=True)

    async with async_playwright() as p:
        browser = await p.chromium.launch()
        page = await browser.new_page()
        await page.goto(url, wait_until="domcontentloaded", timeout=120_000)
        await page.wait_for_timeout(8_000 if "web.app" in url else 5_000)
        await enable_semantics(page)

        # --- Desktop light: editor + content ---
        await page.set_viewport_size(DESKTOP)
        await goto_tab(page, "Editor")
        await expand_rails_if_needed(page)
        await add_demo_components(page)
        await page.wait_for_timeout(500)
        await shot(page, "editor-desktop-light.png")
        await select_canvas_node(page)
        await shot(page, "inspector-desktop-light.png")
        await dismiss_flutter_overlays(page)

        # --- Desktop dark editor ---
        await toggle_theme(page)
        await shot(page, "editor-desktop-dark.png")
        await toggle_theme(page)

        # --- Events desktop ---
        await goto_tab(page, "Eventos")
        await page.wait_for_timeout(800)
        await shot(page, "events-desktop-light.png")
        await toggle_theme(page)
        await shot(page, "events-desktop-dark.png")
        await toggle_theme(page)

        # --- Preview desktop (uses editor schema) ---
        await goto_tab(page, "Preview")
        await page.wait_for_timeout(800)
        await shot(page, "preview-desktop-light.png")

        # --- Mobile light: editor home ---
        await page.set_viewport_size(MOBILE)
        await goto_tab(page, "Editor")
        await page.wait_for_timeout(600)
        await shot(page, "home-light-mobile.png")
        await shot(page, "editor-mobile-light.png")

        # --- Mobile inspector ---
        await open_mobile_inspector(page)
        await page.wait_for_timeout(500)
        await shot(page, "inspector-light-mobile.png")
        await page.keyboard.press("Escape")
        await page.wait_for_timeout(300)

        # --- Mobile events ---
        await goto_tab(page, "Eventos")
        await page.wait_for_timeout(800)
        await shot(page, "events-light-mobile.png")

        # --- Mobile dark: editor palette + home ---
        await goto_tab(page, "Eventos")
        await toggle_theme(page)
        await goto_tab(page, "Editor")
        await shot(page, "home-dark-mobile.png")
        await open_mobile_palette(page)
        await page.wait_for_timeout(500)
        await shot(page, "editor-palette-dark-mobile.png")
        await page.keyboard.press("Escape")
        await goto_tab(page, "Eventos")
        await page.wait_for_timeout(600)
        await shot(page, "events-dark-mobile.png")

        # --- Dialog dark (Desconto 20%) ---
        await goto_tab(page, "Eventos")
        info_btn = page.get_by_role("button", name="O que este evento faz?")
        if await info_btn.count() > 0:
            await info_btn.first.click()
        await page.wait_for_timeout(700)
        await shot(page, "dialog-dark-mobile.png")
        await page.keyboard.press("Escape")
        await page.wait_for_timeout(300)

        # --- demo.gif frames (desktop / Flutter Web — não mobile) ---
        await page.set_viewport_size(DESKTOP)
        await goto_tab(page, "Editor")
        await toggle_theme(page)
        await goto_tab(page, "Editor")
        await expand_rails_if_needed(page)
        await page.wait_for_timeout(600)
        fi = 0
        await frame(page, FRAMES_DEMO, fi)
        fi += 1
        add_btn = page.get_by_role("button", name=re.compile("Adicionar Botão", re.I))
        if await add_btn.count() > 0:
            await add_btn.first.click()
        await page.wait_for_timeout(500)
        await select_canvas_node(page)
        await page.wait_for_timeout(400)
        await frame(page, FRAMES_DEMO, fi)
        fi += 1
        await goto_tab(page, "Eventos")
        await page.wait_for_timeout(700)
        await frame(page, FRAMES_DEMO, fi)
        fi += 1
        await toggle_theme_on_active_tab(page)
        await frame(page, FRAMES_DEMO, fi)
        fi += 1
        await goto_tab(page, "Preview")
        await page.wait_for_timeout(700)
        await frame(page, FRAMES_DEMO, fi)
        fi += 1
        await goto_tab(page, "Editor")
        await expand_rails_if_needed(page)
        await toggle_theme_on_active_tab(page)
        await page.wait_for_timeout(500)
        await frame(page, FRAMES_DEMO, fi)

        # --- navegacao.gif frames (desktop / Flutter Web) ---
        await page.set_viewport_size(DESKTOP)
        for i, tab in enumerate(("Editor", "Eventos", "Preview")):
            await goto_tab(page, tab)
            if tab == "Editor":
                await expand_rails_if_needed(page)
            await page.wait_for_timeout(700)
            await frame(page, FRAMES_NAV, i)

        await browser.close()

    print("Capturas concluídas em", OUT)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--url",
        default=os.environ.get(
            "VITRINE_URL", "https://schema-sdui-demo.web.app"
        ),
        help="URL da vitrine web (live demo ou build local)",
    )
    parser.add_argument(
        "--local",
        action="store_true",
        help="Atalho: http://127.0.0.1:8765",
    )
    args = parser.parse_args()
    url = "http://127.0.0.1:8765" if args.local else args.url
    asyncio.run(run(url.rstrip("/") + "/"))


if __name__ == "__main__":
    main()