#!/usr/bin/env python3
"""把 PRIVACY.md 轉成網站上的 site/privacy/index.html。內容只維護 PRIVACY.md 這一份。

Markdown 用 GitHub 的轉換 API（透過 gh，需要已登入或有 GH_TOKEN），不用另外安裝套件。
"""
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANGS = {"正體中文": "zh-Hant", "english": "en", "日本語": "ja"}

body = subprocess.run(
    ["gh", "api", "markdown", "-f", "mode=markdown", "-F", f"text=@{ROOT / 'PRIVACY.md'}"],
    check=True, capture_output=True, text=True, encoding="utf-8",
).stdout

# GitHub 會把標題包一層並附上永久連結圖示；這裡換回單純的標題。
body = re.sub(
    r'<div class="markdown-heading"><h(\d) class="heading-element">(.*?)</h\1><a [^>]*>.*?</a></div>',
    r"<h\1>\2</h\1>", body,
)

# 每個語言一個 section：給錨點，也讓瀏覽器用正確語言的字型。
head, *rest = re.split(r"<h2>(.*?)</h2>", body)
parts = [head]
for title, content in zip(rest[::2], rest[1::2]):
    anchor = title.lower()
    parts.append(f'<section id="{anchor}" lang="{LANGS[anchor]}"><h2>{title}</h2>{content}</section>\n')
if len(rest) != 2 * len(LANGS):
    raise SystemExit("PRIVACY.md 的語言區塊（## 標題）和預期的不一樣")

page = f"""<!doctype html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src 'self'; style-src 'self'; base-uri 'none'; form-action 'none'">
<title>Lowbeam 隱私權政策 · Privacy Policy</title>
<link rel="canonical" href="https://lowbeam.limaois.me/privacy/">
<link rel="icon" href="../img/icon.png">
<link rel="stylesheet" href="../style.css">
</head>
<body>
<header class="hero"><nav><a class="brand" href="../"><img src="../img/icon.png" width="32" height="32" alt="">Lowbeam</a></nav></header>
<article class="doc">
{"".join(parts)}</article>
</body>
</html>
"""
out = ROOT / "site" / "privacy" / "index.html"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(page, encoding="utf-8")
print(out)
