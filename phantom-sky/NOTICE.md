# Notice

The sky shader in this project (`sky.fsh`: the `ys_hash13`, `ys_noise3`, `ys_fbm3`, `ys_tonemap`
and `ys_phantommist` functions) is derived from **SkyFX by 2660master**, licensed
**GPL-3.0-or-later**. The copy it was taken from is the one bundled in SoberClient, which credits
SkyFX as the origin of its sky shaders.

This project is therefore also distributed under the **GNU General Public License v3.0 or later**
(see `LICENSE`). If you share the built jar with anyone, you must also make this source available
under the same license and keep this notice.

The hand-outline shader (`assets/phantom_sky/shaders/post/hand_outline.fsh`) re-implements the technique of SoberClient's `item_aura.fsh` (a ring of 24 directions around the pixels where the held item was drawn), and is distributed under the same GPL-3.0-or-later terms.

Nothing else from SoberClient is included: no client code, no modules, no other assets.
