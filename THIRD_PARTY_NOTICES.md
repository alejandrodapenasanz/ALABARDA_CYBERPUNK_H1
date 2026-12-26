# Third-party notices — H03/H04 experimental samples

D-103 (2026-12-18): local A-018/A-008 revision removes the two rear sight disks and adjusts the right thumb articulation. Original source files and existing credits/license conditions are retained.

D-102 (2026-12-16): the existing A-008 arm mesh bound to A-018 is split into right and left parts in Blender. The revolver uses the right hand to hold/fire and the left only for reloading. Original sources, UVs, weights, credits and license conditions are retained; no additional third-party assets.

## D-065 · Customizable Crosshair 1.2.1 · 2026-12-13

[Customizable Crosshair](https://github.com/MarkVelez/godot-customizable-crosshair/tree/c2daf22cf1f2f4770eb7f5c82caf47a3c5f8ee3a) by Mediocracy. Copyright (c) 2024-present Mark Velez. Distributed under the [MIT License](addons/customizableCrosshair/LICENSE). ALABARDA adds an inherited scene, HUD integration and player preferences. Include the copyright and license text with distributions.

## D-060 · Local pistol models and Blender renders · 2026-12-12

- [Chaos JKE-X1 Maelstrom cyberpunk](https://sketchfab.com/3d-models/chaos-jke-x1-maelstrom-cyberpunk-5b466f3f65624565bc6825d5bf8954a8) by [leoxx300](https://sketchfab.com/leoxx300), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) per embedded credits.
- [low-poly Hudson H9](https://sketchfab.com/3d-models/low-poly-hudson-h9-43d2f680cdb44222ba7436afcdcc6a59) by [D_U](https://sketchfab.com/DU1701), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) per embedded credits.

ALABARDA regrouped and aligned the meshes, omitted loose display objects, animated the models, exported view and world versions for Godot and lit the Blender renders.

On 2026-12-13, ALABARDA adjusted the upper silhouette of the supplied Chaos model in Blender for both Godot versions (D-064).

D-051 runtime additions (2026-12-07):
- "Vintage Laptop – PS1 Style" — Claudjr96, https://sketchfab.com/3d-models/vintage-laptop-ps1-style-71f23f1d8b8344b7ba7ce46b9d4e73e0 , [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Copied unchanged to resources/art_samples/attrezzo/; scaled, tinted and given a screen overlay at runtime.
- "PS1 CCTV Camera" — ivanovartem826, https://sketchfab.com/3d-models/ps1-cctv-camera-d70a860c74f84fedb22d0c6e1d7d8574 , [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Copied unchanged; scaled/rotated at runtime with a state light.
- PSX office pack (valsekamerplant, CC0, credited below): monitor, TV, desktop brick, tower and horizontal desktop copied unchanged. CRT TV-VHS (loafbrr, CC0, credited below) copied unchanged.
- RetroPSX Regular UZI — Todai, creator-purchased pack; exact license text not supplied. Converted by tools/art/convert_uzi.py; animation clips are original project work on the supplied rig; muzzle sprite copied.
- Tactical A3000 (GoldSrc model and sounds) — author, source and license not documented. Converted by tools/art/convert_a3000.py for local use on the creator's instruction.
- screen_display GIFs — provenance not documented; they appear to show frames of a third-party audiovisual work. Local use only on the creator's instruction; do not distribute until rights are cleared.

Upload instruction (2026-12-07, D-050): the creator explicitly requests pushing the branch with all currently supplied assets, including Retro Pc, the suppressed pistol, the revolver and their local derivatives. Their earlier Git exclusions below are historical and superseded by this instruction. Existing credits and documented license uncertainties remain unchanged; authorization to upload does not supply missing license text. New supplied folders Tactical A3000, attrezzo and guns are archived unchanged without runtime integration; author/source/license identification remains pending.

First-person arms for all weapons (2026-12-06, D-048): `resources/viewmodels/arms/weapon_grips.glb` derives only from Drillimpact's CC0 1.0 PSX First Person Arms (existing credit below). Original mesh, UV, gloves and 52-bone rig retained; native grab gestures adapted into weapon-specific grip poses. Generated with `tools/art/prepare_weapon_arms.py`; source/output hashes in the adjacent `conversion.json`. No Source revolver data is included in this shared derivative. Revolver-local license exclusions remain unchanged.

Local revolver revision (2026-12-06, D-047): creator-supplied EoTech variant, 44-bone rig and 19 clips, converted with Blender/SourceIO. Creator explicitly confirms permission to use and adapt this package; author, official URL and exact license text were not supplied. Sources and derivatives remain excluded from Git/public distribution, with a procedural fallback. Reuses A-008 PSX First Person Arms by Drillimpact (CC0 1.0, existing credit below): arm mesh/UV and glove texture fitted and rebound to the revolver skeleton. Weapon enlarged relative to hands; source files unchanged. No redistribution rights for the revolver are inferred from the arms license. [Provenance and changes](docs/ASSET_REGISTRY.md).

Local visual trial (2026-12-04, D-046): creator-supplied Retro Pc and Silenced Five-Seven are used only through optional local derivatives under `resources/local_experiments/`; both source folders and derivatives are excluded from Git/public distribution. The creator states that the assets come from a friend and that they hold a license. Exact authorship, source URL and license terms were not supplied; no verified redistribution grant is claimed. Five-Seven preview identifies “Echo Five-Seven / Default model retextured”. Original files unchanged; adapted orientation/scale/materials, PC display UV, converted pistol body texture. Missing suppressor material replaced by original plain dark metal; supplied hands, animations and audio are not used. Prior procedural weapon/CRT fallbacks remain available. Full local record: [ASSET_REGISTRY](docs/ASSET_REGISTRY.md).

SourceIO 6.1.0 — REDxEYE, MIT, [official release](https://github.com/REDxEYE/SourceIO/releases/tag/6.1.0). External conversion tool used with Blender 4.5.3, not bundled with the project. Its license does not license imported game assets. Neon diagnostic graphics remain original project code.


Safehouse workstation revision (2026-12-04, D-044): reuses the credited CRT TV (loafbrr, CC0), office desk (valsekamerplant, CC0) and Home Video font (GGBotNet, CC0 1.0). Five CRT instances, scale/tint changes, and replacement screen materials only; original files unchanged. Diagnostic graphics, animations, keyboard, supports and cables are original project code (A-015). The user's reference images are not incorporated or redistributed.

The complete development transfer also includes the original verified CRT, HomeVideo, Industrial Exterior, Office and First Person Arms packs under assets/, for experimentation. Their source bytes remain unchanged and the credits/licenses below apply to the original files as well as the selected samples. Malorian, PSXAmmoBoxes and the Electronics pack with unverified third-party image provenance remain excluded; see docs/GITHUB_TRANSFER.md and the per-file checkout manifest. This does not designate any pack as final game art.

H04 reuses these samples. Source model/texture/font bytes remain unchanged. Runtime instance changes: roughness floor 0.78, metallic ceiling 0.3, moderate desk/barrel tint, placement and material filtering. HomeVideo is additionally rendered on two physical signs. Original service cabinet, wall panel and transit case in resources/art_kit were authored for this project with Blender; they contain no third-party geometry or images. Blender 4.5.3 is an external authoring tool, not distributed with the project.

- GdUnit4 6.2.3 — Copyright (c) 2023 Mike Schulze; MIT. Full notice: [LICENSE](addons/gdUnit4/LICENSE). Source: https://github.com/godot-gdunit-labs/gdUnit4/tree/v6.2.3 . Unmodified development dependency.
- PSX Industrial Environment Asset Pack (local Industrial_exterior_v2) — godgoldfear. Source: https://godgoldfear.itch.io/psx-industrial-environment-asset-pack . [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Original models/textures unchanged; selected instance scaled and positioned in the H03 lab, material filtering adjusted at runtime. Attribution retained for distribution of these samples.
- CRT TV Asset — loafbrr, https://loafbrr.itch.io/crt-tv-asset , CC0 1.0. Experimental CRT instance, original file unchanged.
- Home Video font 0.9 — GGBotNet, https://ggbot.itch.io/home-video-font , CC0 1.0. Regular TTF unchanged; full license in resources/art_samples/font/License.txt.
- PSX style office pack — valsekamerplant, https://valsekamerplant.itch.io/psx-style-opulent-office , CC0. Selected desk unchanged; filtering/placement at runtime.
- PSX First Person Arms — Drillimpact, https://drillimpact.itch.io/psx-first-person-arms-free , CC0 1.0. Selected current GLB unchanged; placement, scale and animation preview at runtime.

B5 (2026-12-03) adds no third-party files. The safehouse reuses already-listed assets at runtime: the CRT TV, the PSX office desk, the Home Video font, the H04 own kit and one Barrel_1 and one Ventilation_1 instance from the PSX Industrial Environment Asset Pack (CC BY 4.0, credited above). The doorbell tone is generated in code.

CC0 credits are voluntary. The public scene has no dependency on Malorian or PSXAmmoBoxes. The creator's local lab can optionally load their supplied Malorian file (Wildenza, https://wildenza.itch.io/psx-malorian-armscyberpunk, CC0 stated by the author), with instance-only material/transform adjustments for testing. This file and its textures are excluded from public packaging under resources/local_experiments/. Third-party design rights are not certified by this notice. Original user-supplied packs remain unchanged under assets/.gdignore. This notice does not authorize distribution of the complete original asset collection.
# D-059 · AS_VAL, VIHR_SR-3 y VS_VIN · 2026-12-12

Modelos y atlas suministrados por el creador en `assets/GUNS`. Autor, URL oficial,
licencia y permisos de distribución sin documentar. Adaptación local en Blender con
animaciones propias y brazos A-008 de Drillimpact (CC0). Sin publicación.

# A-024 · Beretta M9 / PSX Pistol Pack · revisión local D-056

Fuente suministrada por el creador: `assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M/`.
Autor, URL oficial, versión y licencia exacta no documentados (UNVERIFIED).
Adaptación local expresamente solicitada el 2026-12-11: reconstrucción del atlas desde las
imágenes incluidas y materiales propios de silenciador/gatillo. Originales intactos.
El 2026-12-12 se revisaron las curvas de animación propias en Blender (D-057).
D-058 añade una superficie cilíndrica con textura propia y una pose sobre A-008 (CC0).
No se declara permiso comercial o de distribución ni se publica esta revisión.
Detalle y hashes en `docs/ASSET_REGISTRY.md` y
`resources/local_experiments/beretta_m9/texture_revision.json`.
# Ninja Character PSX Style (D-104 / A-031)

"Ninja Character PSX Style" by vinrax (https://sketchfab.com/vinrax), supplied GLB from https://sketchfab.com/3d-models/ninja-character-psx-style-160f0a294cee42979c782f63c0becb03.
Licensed under Creative Commons Attribution 4.0 International: https://creativecommons.org/licenses/by/4.0/ (attribution and license recorded in the supplied GLB's asset.extras).
Changes by ALABARDA, 2026-12-19: bind-pose and scale normalization, Blender rig preparation, original guard, movement, defense, attack, hit and death animations, and Godot integration. No endorsement by the original author is implied. Original supplied model remains unchanged.

## Originales archivados · 2026-12-26

Declaraciones conservadas de los metadatos de los modelos suministrados; sin modificaciones.

- **Desert Eagle N64** ? dactilardesign (https://sketchfab.com/dactilardesign). Fuente: https://sketchfab.com/3d-models/desert-eagle-n64-0ffb11b6938c4ab8a7fd33714cebb9ad. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/GUNS/desert_eagle_n64.glb`.
- **Lowpoly Tec9 Rigged** ? void (https://sketchfab.com/void22). Fuente: https://sketchfab.com/3d-models/lowpoly-tec9-rigged-573d0a2bbb4143008fdc6afdbaa2c0c9. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/GUNS/lowpoly_tec9_rigged.glb`.
- **[Retro] MP5SD** ? Firewarden3D (https://sketchfab.com/Firewarden). Fuente: https://sketchfab.com/3d-models/retro-mp5sd-eaf0a97afd4e45c599d769a816490b30. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/GUNS/retro_mp5sd.glb`.
- **Drug Pack** ? streetpharmacy (https://sketchfab.com/streetpharmacy). Fuente: https://sketchfab.com/3d-models/drug-pack-af40636101a3437786e2998f96b716f4. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/PROPS/drug_pack.glb`.
- **USB Stick** ? ZwiebelGames (https://sketchfab.com/ZwiebelGames). Fuente: https://sketchfab.com/3d-models/usb-stick-066385e7e4fa4602b9bb6cf799bb8097. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/PROPS/usb_stick.glb`.
- **Weed Bag Half Full** ? streetpharmacy (https://sketchfab.com/streetpharmacy). Fuente: https://sketchfab.com/3d-models/weed-bag-half-full-c8e17ed670fe4c87b71d977f92f777fb. Licencia declarada en el GLB: CC-BY-4.0 (http://creativecommons.org/licenses/by/4.0/). Original sin modificaciones: `assets/PROPS/weed_bag_half_full.glb`.

## D-106 integration · 2026-12-26

Used in the game, unchanged bytes (scale, rotation, position and a static rest-pose flatten in Godot only). Each is licensed under Creative Commons Attribution 4.0 International: https://creativecommons.org/licenses/by/4.0/ (license recorded in the supplied GLB's asset.extras). No endorsement by the original authors is implied.

- "[Retro] MP5SD" by Firewarden3D (https://sketchfab.com/Firewarden), https://sketchfab.com/3d-models/retro-mp5sd-eaf0a97afd4e45c599d769a816490b30
- "Lowpoly Tec9 Rigged" by void (https://sketchfab.com/void22), https://sketchfab.com/3d-models/lowpoly-tec9-rigged-573d0a2bbb4143008fdc6afdbaa2c0c9
- "Desert Eagle N64" by dactilardesign (https://sketchfab.com/dactilardesign), https://sketchfab.com/3d-models/desert-eagle-n64-0ffb11b6938c4ab8a7fd33714cebb9ad
- "PS1 / PSX STYLE - Desert Eagle - LOWPOLY" by Disme_B_red (https://sketchfab.com/Disme_B_red), https://sketchfab.com/3d-models/ps1-psx-style-desert-eagle-lowpoly-697b277695254870bc23a312868478ca (only the assembled parts of the sheet are shown)
- "Drug Pack" by streetpharmacy (https://sketchfab.com/streetpharmacy), https://sketchfab.com/3d-models/drug-pack-af40636101a3437786e2998f96b716f4
- "USB Stick" by ZwiebelGames (https://sketchfab.com/ZwiebelGames), https://sketchfab.com/3d-models/usb-stick-066385e7e4fa4602b9bb6cf799bb8097

PSX MAC-10, Franchi SPAS-12 PS1 style and PSX Adrenaline Syringe: licence declared by the creator (2026-12-26); author and source UNVERIFIED, not for publication until documented.
