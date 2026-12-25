#!/bin/bash
# Puts the public web page together in site/ from out/, brand/ and build/app.apk
cd "$(dirname "$0")/.."; 
rm -rf site/*; mkdir -p site; touch site/.gdignore; cp out/*.bin out/*.js out/*.jpg out/index.html site/; cp build/app.apk site/SheruBhai-GoldenCity.apk; cp brand/icon_192.png brand/icon_512.png site/; cp brand/logo_1024.png site/logo.png
python3 - <<'P'
import json
D='site/'; t=open(D+'index.html').read()
t=t.replace('<style>','''<link rel="icon" type="image/png" href="icon_192.png"><link rel="apple-touch-icon" href="icon_512.png"><link rel="manifest" href="manifest.json"><meta name="theme-color" content="#20130a">
<meta name="description" content="Walk, drive and fly through Sheru Bhai's Golden City. Free 3D open-world game for phone and laptop.">
<meta property="og:title" content="Sheru Bhai's Golden City"><meta property="og:description" content="Every car flies. Everyone salutes. Play free on your phone or laptop."><meta property="og:image" content="/logo.png"><meta property="og:type" content="website">
<style>
#app{position:fixed;top:max(16px,env(safe-area-inset-top));right:max(16px,env(safe-area-inset-right));display:flex;align-items:center;gap:10px;padding:7px 18px 7px 7px;border-radius:16px;background:#20130aee;border:2px solid #f0b73e;color:#fff3d9;text-decoration:none;font-weight:700;z-index:5;touch-action:auto}
#app img{width:46px;height:46px;border-radius:11px}#app small{display:block;font-weight:500;opacity:.8}#app:focus-visible{outline:3px solid #fff3d9}.playing #app{display:none}''',1)
t=t.replace('<script src="engine.js">','<a id="app" href="SheruBhai-GoldenCity.apk" download><img src="icon_192.png" alt=""><span>Get the Android app<small>Free, 78 MB</small></span></a>\n<script src="engine.js">',1)
t=t.replace("window.gameReady=open;","window.gameReady=open;window.gameStarted=()=>document.body.classList.add('playing');",1); assert "gameStarted" in t and 'id="app"' in t
open(D+'index.html','w').write(t)
json.dump({"name":"Sheru Bhai's Golden City","short_name":"Golden City","start_url":"/","display":"fullscreen","orientation":"landscape","background_color":"#20130a","theme_color":"#20130a","icons":[{"src":"icon_192.png","sizes":"192x192","type":"image/png"},{"src":"icon_512.png","sizes":"512x512","type":"image/png"}]},open(D+'manifest.json','w'))
json.dump({"headers":[{"source":"/(.*).apk","headers":[{"key":"Content-Type","value":"application/vnd.android.package-archive"},{"key":"Content-Disposition","value":"attachment; filename=\"SheruBhai-GoldenCity.apk\""}]},{"source":"/(.*).bin","headers":[{"key":"Content-Type","value":"application/octet-stream"}]}]},open(D+'vercel.json','w'))
P
