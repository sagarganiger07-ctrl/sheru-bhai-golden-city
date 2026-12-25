<p align="center"><img src="brand/logo_round_1024.png" width="180" alt="Golden City logo"></p>

# Sheru Bhai's Golden City

A 3D open-world game for phones and laptops, made with **Blender** and **Godot 4.5**. You play Sheru Bhai, a white lion in a white suit, in a golden city with a river all round it.

**Play now, no install:** https://sheru-bhai-golden-city.vercel.app
**Android app:** use the "Get the Android app" button on that page.

![The mansion](docs/home.jpg)

| Golden City at night | Inside the family home |
|---|---|
| ![Night](docs/night.jpg) | ![Home](docs/family-home.jpg) |

## What you can do
- Walk, run and jump, drive cars and bikes, and fly every one of them, plus helicopters and jets
- Driving buttons as in other racing games: arrows, gas and brake pedals, nitro, horn, and a speed dial; the fastest car reaches about 400 km/h, and 560 with nitro
- Trees, palms and lamp posts are solid
- His son rides along in every car, bike, helicopter and plane
- A fall from the sky looks like one: he lies on the wind, then rolls or lands on one knee
- Bullets fly straight and can be seen; cars smoke, burn, explode and stay as burnt wrecks
- Walk inside homes, shops and towers, with lifts, chairs and stairs
- Control time, weather, traffic and police from Sheru's phone
- Hear the animals greet you in Hindi, clearly: everything else gets quieter while someone speaks
- Race through rings in the sky, or bid at the Golden Auction
- Police come only after a crime, and nothing can hurt Sheru Bhai

## Controls
| | Laptop | Phone |
|---|---|---|
| Move, look | WASD, mouse | left thumb, right side |
| Jump, run | Space, Shift | picture buttons; the circle alone only walks |
| Drive | WASD, C for nitro, H for the horn | arrows, pedals, nitro and horn |
| Enter, fly | E, F | picture buttons |
| Phone, guns, song | P, Q, M | picture buttons |

## Folders
| Folder | What is in it |
|---|---|
| `scripts`, `shaders` | the game code and how surfaces look |
| `models`, `audio` | characters, vehicles, buildings and sounds |
| `blender` | Python scripts that build the models; `logo_icons.py` makes the app icons |
| `out`, `tools` | the web page and the script that puts the site together |
| `tests` | the game playing itself to check its own rules |

## Build it yourself
Open the folder in Godot 4.5.1 with its export templates installed. Then:

```bash
godot --headless --import
godot --headless --export-release Web build/index.html
godot --headless -- test=rules
```

For the Android app, use your own signing key. The key for the released app is private and is not in this repository.

## Credits
Game sounds are real recordings, free to use (CC0), from Kenney and OpenGameArt: see `audio/CREDITS.md`. Voices were made with the open Kokoro voice model. The font is Baloo 2. Sheru Bhai is based on a popular internet character, and this is a fan-made game.
