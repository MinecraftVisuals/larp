# Phantom Sky (Fabric, Minecraft 1.21.11)

A small client-side Fabric mod that gives you:

1. **A black sky with thin white veins** (the "Phantom Mist" sky), by replacing the vanilla sky shader.
2. **A white outline and soft glow around the item in your hand** (first person), using a full-screen
   post effect that runs after the hand is drawn.

Fabric API is **not** required, only Fabric Loader. Nothing is sent to servers.

## Get the jar (no setup on your PC)

1. Create a **private** GitHub repo and push this folder to it.
2. Open the repo's **Actions** tab, click the latest **build** run, and download the **phantom-sky-mod** artifact.
3. Unzip it and put `phantom-sky-1.2.0.jar` in your `mods` folder (not the `-sources` jar).
   Needs Minecraft **1.21.11** with Fabric Loader.

Or build locally with Java 21+: `./gradlew build` and take the jar from `build/libs/`.

## Settings

**Sky:** top of `src/main/resources/assets/minecraft/shaders/core/sky.fsh`

| Setting | What it does |
|---|---|
| `BLACK_BACKGROUND` | `1` = pure black with white lines (default), `0` = original gray mist |
| `SKY_TIME` | A different arrangement of the veins |
| `NIGHT_DIM` / `NIGHT_LEVEL` | Dim the sky at night so the moon and stars stay visible |

**Hand outline:** `src/main/resources/assets/phantom_sky/post_effect/hand_outline.json`

| Setting | What it does |
|---|---|
| `OutlineColor` | `[r, g, b, strength]`, default white `[1, 1, 1, 1]` |
| `Width` | Thickness of the solid edge, in pixels at 1080p (default 2.5) |
| `Glow` | Size of the soft glow beyond the edge (default 10) |

To turn the hand outline off, remove `"GameRendererMixin"` from
`src/client/resources/phantom_sky.client.mixins.json`.

## How the hand outline works (and where it can go wrong)

Vanilla clears the depth buffer right before drawing the first-person hand, so afterwards "depth is
below 1.0" marks exactly the held item. The post effect outlines those pixels. The mod turns the effect
on only while the hand is really being drawn: first person, HUD visible, not spectating or sleeping, and
something in the **main hand**.

- If you ever see **white outlines along terrain edges**, that assumption is wrong on your setup. Tell me.
- Offhand-only items get no outline (an empty main hand would show an outlined bare arm).
- Third-person view and other players' items are not outlined.
- Iris/Optifine shader packs replace post effects and the sky and will override this.

## Known limitations (read this)

- **Untested in-game.** This was written without running Minecraft 1.21.11 or downloading its build
  dependencies. Shaders pass a GLSL compiler, the post-effect JSON copies vanilla's real format, and
  every Java name was checked against the 1.21.11 Yarn mappings, but nothing has been launched.
  If the **build** fails, send me the error from the failed Actions run. If Gradle says the Yarn version
  doesn't exist, set `yarn_mappings=1.21.11+build.3` in `gradle.properties`. If the **game** misbehaves,
  check `logs/latest.log` for `phantom_sky`, `post_effect` or `core/sky`.
- **Static sky.** The vanilla sky shader has no time input, so the veins do not drift.
- Distant fog still uses vanilla's color, so the horizon may look slightly bluish.

## Sky-only alternative (no Fabric)

`tools/make-sky-only-pack.sh` builds a plain resource pack with just the sky.
Don't install it alongside this mod.

## License

GPL-3.0-or-later. Sky shader derived from SkyFX by 2660master; hand outline technique from SoberClient's
`item_aura` shader. See `NOTICE.md`.
