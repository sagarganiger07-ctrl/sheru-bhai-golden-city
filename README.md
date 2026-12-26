<p align="center"><img src="brand/logo_round_1024.png" width="180" alt="Golden City logo"></p>

# Sheru Bhai's Golden City

A 3D open-world game for phones and laptops, made with **Blender** and **Godot 4.5**. You play Sheru Bhai, a white lion in a white suit, in a golden city with an endless river all round it, and a second, golden island at the end of a long stone bridge.

**Play now, no install:** https://sheru-bhai-golden-city.vercel.app
**Android app:** use the "Get the Android app" button on that page.

![The mansion](docs/home.jpg)

| Golden City at night | Inside the family home |
|---|---|
| ![Night](docs/night.jpg) | ![Home](docs/family-home.jpg) |

| Golden Island | On the endless river |
|---|---|
| ![Golden Island](docs/golden-island.jpg) | ![Speedboat](docs/speedboat.jpg) |

| Swimming in the river | A hill in the sea |
|---|---|
| ![Swimming](docs/swimming.jpg) | ![Hill](docs/hills.jpg) |

## What you can do
- Walk, run and jump, drive cars and bikes, and fly every one of them, plus helicopters and jets
- Driving buttons as in other racing games: arrows, gas and brake pedals, nitro, horn, and a speed dial; every vehicle has its own top speed, from 208 km/h for the 1938 classic to 504 km/h for the hypercar, before nitro
- Board a jet ski, a speedboat, a yacht or a river steamer, and steer it over water that never ends
- Cross Ram Setu, the stone bridge, to the Golden Island with its palace, throne, beach and pier
- Swim in the river with a proper crawl, dive to the bottom among the fish, and climb out over the bank
- Cars, bikes and aircraft go into the water for real: they splash, float, fill up and sink, and he swims out
- Trees, palms, lamp posts and hills are solid, also for wings and rotors
- People salute when he comes near, and stand still while they do
- His son rides along in every car, bike, helicopter and plane
- A fall from the sky looks like one: he lies on the wind, then rolls or lands on one knee
- Bullets fly straight and can be seen; cars smoke, burn, explode and stay as burnt wrecks
- Walk inside homes, shops and towers, with lifts, chairs and stairs
- Control time, weather, traffic, police, cars and boats from Sheru's phone, and send short messages in its Chat
- Money, time, weather, settings and the chat are kept on the device for the next visit
- Hear the animals greet you in Hindi, clearly: everything else gets quieter while someone speaks
- Race through rings in the sky, or bid at the Golden Auction
- Police come only after a crime, and nothing can hurt Sheru Bhai

## Controls
| | Laptop | Phone |
|---|---|---|
| Move, look | WASD, mouse | left thumb, right side |
| Jump, run | Space, Shift | picture buttons; the circle alone only walks |
| Drive, steer a boat | WASD, C for nitro, H for the horn | arrows, pedals, nitro and horn |
| Swim: up and out, dive | Space, Shift | picture buttons |
| Enter, fly | E, F | picture buttons |
| Phone, guns, dialogues | P, Q, M | picture buttons |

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
