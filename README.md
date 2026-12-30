# GearLens v1.23

GearLens is **InfoGear redrawn with [nui](https://github.com/jintawk/nui)**: the same numbers, cards and commands,
drawn with the game's own windows, fonts, gauges and item icons. It began as InfoGear 2.0 and became its own addon so
the two can be told apart. InfoGear itself is a patched and restructured fork of **GearInfo** by Sebyg666
(https://github.com/sebyg666/GearInfo), based on GearInfo 1.7.2.9. See CHANGES.md for everything that was fixed or
changed.

**Author:** Valdimar @ Phoenix  **Version:** 1.23  **Commands:** `//gl`, `//gearlens`

## Coming from InfoGear

* **Install:** get it from [github.com/Valdimar/GearLens](https://github.com/Valdimar/GearLens) (Code > Download ZIP).
  The zip's folder is called `GearLens-main`: put it in `Windower4/addons/` and rename it `GearLens`, then
  `//lua load gearlens`. The DLL comes with it (`libs/_gearlens.dll`), so there's nothing to build. **Updating:**
  `//lua unload gearlens` before copying the new files in, or Windows refuses to replace the DLL ("access denied").
* **Don't load InfoGear and GearLens together.** Both send `gs c gearinfo` to Gearswap and track the same things.
  Unload InfoGear first (`//lua unload infogear`), and take it out of your Windower `init.txt` if it loads there.
* **Your setup comes with you:** the first time a character loads GearLens, its InfoGear files are copied from
  `addons/InfoGear/data/`: settings (position, scale, columns, which cards are shown...), cards per job, snapshots,
  saved monster evasions and the saved gear. Chat lists what was copied. InfoGear's own files aren't changed, and a
  character that already has GearLens settings isn't copied again.
* **Commands** are the same with `//gl` instead of `//ig` (`//gl show da`, `//gl why dt`, `//gl snap tp`...).
* **The Gearswap command is still `gs c gearinfo ...`**, so your Gearswap files work unchanged.
* GearLens has its own `data/` folder. **Update check (1.22):** a few seconds after you log in it reads the version
  on GitHub and says in chat whether you're up to date or an update is out. With `//gl chat off` only the UPDATE AVAILABLE line
  still shows (1.23).

![GearLens](docs/banner.png)

This is a multi-purpose addon that tracks your currently equipped gear and buffs to display valuable information.

![GearLens display](docs/display.png)

The addon can be used in conjunction with Gearswap to facilitate gear swapping.

## The game-window display

The display is drawn with [nui](https://github.com/jintawk/nui) by jintawk, so it's built from the game's
own art, read from your install:

* **The panel is a game window** in the window style you picked in the game's config menu (all eight styles;
  change it in game and the panel changes with it), with `GearLens  DRG/SAM` on its frame.
* **Cards** are tiles inside it: a small caption in its section's colour (haste red, defence lavender, melee
  yellow...) over the number, white, or red over its cap, both in the game's nameplate serif. A caption or number too
  wide for its tile is drawn smaller so it always fits inside (the tiles never grow). The sections and groups are the
  same as before (below).
* **Cap gauges:** a capped stat gets the game's HP/MP-style gauge under its number, showing how close you are to
  the cap: steel under it, green at it, red over it. These have one: Gear.H (256), Magic.H (448), JA.H (256),
  Total.H (820), DT / BDT (50), PDT / MDT (50, more with PDT II / MDT II), F.Cast (80), MBB (40), Cure (50),
  Cure II (30), SB (50), SB II (50), Snap (70), SIRD (102); and (1.9) Speed (+60%, the game's movement speed cap),
  Hit % (99%, 95% two-handed) and DW, which fills toward the Dual Wield your haste needs for the delay cap (what you
  have plus the Needed card), green when you have exactly that and red when you have more than you need.
* **The hover box** is a game window next to the mouse: the card and its number in the serif, then one line per
  thing that adds to it, with **each item's icon**, its slot (`Head`, `Ring 1`, `Back`...), the item and what it
  gives; buffs (with the caster), food, set bonuses and job traits below. The card under the mouse lights up.
  **To cap (1.9):** a card with a cap has a line right under the heading with what's left, e.g.
  `To cap: 6 to go (cap 50)`, `To cap: at the cap (60%)` or `To cap: over by 10 (cap 50)`. Haste is in 1024ths like
  the cards, with the percent beside it (1.11): `Total.H  704 (68.8%)`, `To cap: 116 = 11.3% to go (cap 820 = 80.1%)`.
  The DW card says what it really is (1.11): `Needs: 6 more (31 for the delay cap)`, `Needs: exactly enough` or
  `Needs: 4 more than needed`.
  **Conditional gear (1.6):** the parts of a description that only count sometimes (`Nighttime:`, `Daytime:`,
  `Dusk to dawn:`, `On Firesdays:`, `Vs. dragons:`, weather, latent effects...) get a line of their own, e.g.
  `Feet  Ninja Kyahan: Nighttime: Movement Speed +25% (now)`. `(now)` / `(not now)` is shown for night, day, dusk to
  dawn and the day of the week; for the rest GearLens can't tell, so there's no tag. These lines are never added to
  the number (pet, set and Unity lines are left out: they're counted elsewhere).
* **Size:** drawn at the game's UI scale, so the panel is the size of the game's own windows (on a 4K screen with a
  1920-wide UI it's twice as big, like the game's). `//gl scale <0.5-2>` resizes it on top of that; `//gl size` and
  `//gl columns` work as before.
* **Crisp text (1.10):** everything is placed on whole screen pixels, so text and edges don't start partway into a
  pixel and smear. Captions and numbers have a soft dark shadow one pixel down and right, so they stand out from the
  see-through window (`//gl shadow off` turns it off). **`//gl scale crisp`** picks the size closest to yours where
  one unit is a whole number of screen pixels (e.g. 1.6 pixels per unit becomes 2): the frame, gauges and text then
  line up with the screen exactly; the panel gets a little bigger or smaller. `//gl scale` alone says how many
  pixels per unit you have now. (The serif is still shrunk from the game's nameplate font with smoothing; that part
  is inside nui.)
* Drag it, lock it (`//gl lock`), and it hides in cutscenes, as before. Clicks on the panel don't reach the game.
* **Zoning (1.22):** the panel disappears as soon as you start to zone and comes back a few seconds after you arrive
  (Attainment hides while zoning too; docked to GearLens, Attainment 1.35+ also hides whenever the panel does).
* **Show / hide (1.12):** `//gl hide` hides the whole panel and `//gl show` brings it back; `//gl toggle` flips it.
  It's saved per character, so a hidden panel stays hidden after a reload (chat says so when GearLens loads).
  GearLens keeps tracking while hidden (Gearswap updates, snapshots and `//gl why` work as usual), and a docked
  Attainment (1.35 or newer) hides with the panel and comes back with it. To turn cards off, name them: `//gl hide da`, or
  `//gl hide all` for every card.
* **Grow up (1.15):** `//gl grow up` keeps the panel's bottom edge where it is, so it grows and shrinks upward when
  cards come and go (a job change, `//gl show`, columns, scale). Handy when it sits low on the screen or something is
  docked under it. `//gl grow down` (the default) keeps the top edge instead. Switching keeps the panel where it is
  now; dragging sets the edge it keeps. It never grows past the top of the screen. Saved per character, and it works
  for the classic cards too.
* **Docking (1.2):** other windows can snap to the panel's edges and move with it. Attainment does: drag it against
  the panel, or `//att dock gearlens [top|bottom|left|right]`. Then dragging GearLens drags Attainment along.
  `//gl dock` lists what's docked. The hover box stays on top of a docked window (1.3), and a window docked below
  keeps its title readable: GearLens rejoins nui so the window can be drawn on top of it (1.8; both blink once
  when it docks), or, failing that, the panel leaves a gap in its bottom edge for it (1.7), kept to a strip along
  the edge (1.9) so it can't open a see-through block in the panel. Docked windows are
  remembered across a reload of GearLens (1.6), so they keep following; `//gl dock clear` forgets them. (How it
  works is at the top of `Dock_Host.lua`.)
* Text in the game font is **ASCII only**: anything else shows as `?`.
* Running other nui addons at the same time is fine (they share one hook and one copy of the art).

**`//gl ui`** says how the display is drawn now and what nui is doing (that line is what to report if something
looks wrong), and (1.9) the draw order of every nui addon, bottom to top, e.g. `gearlens, attainment`: a later one is
drawn over an earlier one, so that's Attainment on top. `//gl ui text` switches to InfoGear's classic cards, `//gl ui nui` back to the game windows (both reload
the addon; saved per character).

### Building the DLL

nui is a C++ library, compiled into this addon's own DLL, `libs/_gearlens.dll`, which is the only extra file it
needs (no installer, nothing shared with other addons). **The GitHub repo includes a ready-built DLL**, so you only
need this if you'd rather build it yourself or change `plugin/`. The source is `plugin/`: `GearLensModule.cpp` (20 lines),
`exports.def`, `build.sh` / `build.bat`, and `plugin/nui/`, an unchanged copy of nui 1.2.10 (BSD 3-Clause,
`plugin/NUI-LICENSE`). You need MinGW-w64 for **32-bit** Windows (the game is 32-bit).

1. Install MSYS2 from [msys2.org](https://www.msys2.org/), open **MSYS2 MINGW32** and run
   `pacman -S mingw-w64-i686-gcc`.
2. Unload GearLens if it's loaded (`//lua unload gearlens`): the game locks a loaded DLL.
3. Double-click `plugin/build.bat` (it expects MSYS2 in `C:\msys64`; set `MSYS2=<folder>` otherwise), or in the
   MSYS2 MINGW32 window run `sh /c/path/to/Windower4/addons/GearLens/plugin/build.sh`.
   On Linux or WSL: `sudo apt install g++-mingw-w64-i686`, then `sh plugin/build.sh`.

It prints `built libs/_gearlens.dll`. **Without the DLL** GearLens still works: it draws the classic cards and says
in chat that the DLL is missing. If nui can't hook the game (a game update it doesn't know yet), it waits 20
seconds, then draws the classic cards and says why.

**Commands:** `//gl` or `//gearlens` (InfoGear used `//ig`, the original GearInfo `//gi`). `//gl help` lists the topics, `//gl help <topic>` or
`//gl help <command>` the details. The Gearswap command is still `gs c gearinfo ...`, so existing Gearswap files keep working.

## Nexus

GearLens carries `nexus_client.lua`, so when **Nexus** (the manager for the nui addons) is loaded it reports in by
itself: Nexus decides which window is drawn on top where two overlap (the lower one, so its frame title isn't covered),
and its panel can show, hide, lock and unlock GearLens (`//gl show` / `hide` / `lock on` / `lock off`). Nothing is sent
anywhere while Nexus isn't loaded. See Nexus's README. **Keep the Nexus lines** (marked 1.13 in `GearLens.lua`,
`Nui_Display.lua`, `Dock_Host.lua`) and the file `nexus_client.lua` when changing GearLens.

## Commands

Toggles take an optional `on` / `off` (without one they flip); commands that take a number show the current value
when typed without one. A card's name on its own toggles it (`//gl da` = `//gl show da`), except six names that are
also commands: `eva`, `stp`, `dw`, `snap`, `regen` and `refresh` (use `//gl show snap` etc. for those cards). A mistyped
command suggests the closest one. Old spellings still work (`//gl s wstp`, `//gl ugs true`, `//gl show cor`...).

| command | what it does |
|---|---|
| **Display** | |
| `//gl columns 4\|5\|6` | Cards per row (4 = default). (also `cols`) |
| `//gl size normal\|small` | Card size; small = smaller cards and text. |
| `//gl scale <0.5-2>\|crisp` | Size of the whole display (1 = normal); crisp = the nearest size that lines up with the screen's pixels. |
| `//gl shadow [on\|off]` | A soft shadow under the captions and numbers (game windows; on by default). |
| `//gl lock [on\|off]` | Lock the display so it can't be dragged. |
| `//gl hover [on\|off]` | Breakdown box when the mouse is over a card. |
| `//gl show` / `//gl hide` / `//gl toggle` | Show / hide the whole panel, or flip it (saved per character). |
| `//gl grow [up\|down]` | Which way the panel grows when cards are added: down (top edge fixed, default) or up (bottom edge fixed). |
| `//gl cutscene [on\|off]` | Hide the display during cutscenes. |
| `//gl dock [clear]` | Which windows are docked to the panel (Attainment: `//att dock gearlens`); clear forgets them. |
| `//gl ui [nui\|text]` | Game windows (nui, default) or the classic cards; alone: how it's drawn now. |
| **Cards** | |
| `//gl cards` | List every card and group, * = shown. |
| `//gl show <card\|group\|all> [on\|off]` | Turn cards on (flips without on / off). On its own: shows the panel. Groups: `main` (the standard cards), `melee`, `ranged`, `magic`, `tank`, `recovery`, `misc`, `pet`. |
| `//gl hide <card\|group\|all>` | Turn cards off (`all` = every card). On its own: hides the panel. |
| `//gl jobcards [on\|off]` | Each main job keeps its own cards. |
| **Looking into the numbers** | |
| `//gl why dt\|pet` | What each item gives to your DT / your pet's DT. |
| `//gl snap <name> \| snap del <name>` | Save every card's value under a name. |
| `//gl diff <name>` | What changed since that snapshot. |
| `//gl snaps` | List your snapshots. |
| `//gl eva [number]` | Your target's evasion, for the Hit % card (/check adds its level). |
| `//gl settings` | Show your current GearLens settings. (also `status`) |
| **Buffs, food and party** | |
| `//gl food [name\|off]` | The food GearLens counts; set or clear it by hand. |
| `//gl sanction regen\|refresh\|food` | The bonus you picked for Sanction. |
| `//gl sigil regen\|refresh\|food` | The bonus you picked for Sigil. |
| `//gl regen [number]` | HP per tick added to Regen spells on you (caster's potency). |
| `//gl refresh [number]` | MP per tick added to Refresh spells on you. |
| `//gl brd [bonus] \| add <name> <bonus> \| del <name>` | Bards' song bonus (March etc.). |
| `//gl cor [bonus] \| add <name> <bonus> \| del <name> \| msgs` | CORs' Phantom Roll +#; msgs = roll chat messages. |
| `//gl geo [bonus] \| add <name> <bonus> \| del <name>` | GEOs' Geomancy +#. |
| `//gl dnc [on\|off]` | Haste Samba comes from a main DNC. |
| **Adding numbers by hand (until reload)** | |
| `//gl stp [number]` | Store TP to add (0 clears). |
| `//gl dw [number]` | Dual Wield to add. |
| `//gl dwn [number]` | Dual Wield needed to add. |
| `//gl ghaste [number]` | Gear Haste to add. |
| `//gl mhaste [number]` | Magic Haste to add. |
| `//gl jahaste [number]` | Job Ability Haste to add. |
| `//gl manual [clear]` | List the numbers added by hand / clear them all. |
| **Gearswap** | |
| `//gl ugs [on\|off]` | Send haste / DW to Gearswap automatically. (also `updategs`) |
| `//gl update` | Send to Gearswap once now. |
| `//gl wstp save\|clear` | Keep your current TP per hit as a second line / remove it. (also `save`, `s`, `delete`, `d`) |
| **Other** | |
| `//gl rank [number]` | Your Unity rank (for Unity gear). |
| `//gl parse` | Read all your gear again (after changing Unity rank). |
| `//gl reload` | Reload GearLens, keeping party and buffs. (also `r`) |
| `//gl chat [on\|off]` | Off: GearLens writes nothing to chat by itself (songs, rolls, food, load messages, warnings...); everything is still counted, and replies to your `//gl` commands and the UPDATE AVAILABLE line still show. Saved per character. |
| `//gl debug [on\|off]` | Debug messages. |
| `//gl help [topic\|command]` | This list; e.g. //gl help buffs, //gl help show. (also `?`) |

The original wiki (https://github.com/sebyg666/GearInfo/wiki) still describes the features; replace `//gi` with `//gl`.

## Cards (from InfoGear; the classic look is `//gl ui text`)

The sections, groups, columns and extra cards below apply to both displays. The textures, pixel sizes and fonts
described here are the classic cards' only; the game-window display's tiles are sized in game units (above), and
`//gl scale` / `//gl size` / `//gl columns` work on both. Version numbers in brackets in this section, like
(InfoGear 1.29), are InfoGear's; GearLens's own changes are marked with a plain 1.x (CHANGES.md has both).


The widgets are drawn as flat dark cards, 4 across (228 px wide, the same width as the original), each with a small coloured caption over a big bold number, on a
plain dark panel. A number over its cap turns soft red. The old bracket tiles, header strips and logo are gone;
the only art is `textures/cards/card.png` and `textures/cards/panel.png`.

![Cards](docs/heading-cards.png)

![cards](docs/layout-cards.png)

* Which cards are shown is still set with `//gl show ...` (`//gl show all`, `//gl hide all`). The standard cards are
  `haste`, `dt`, `tp`, `acc`, `att`, `eva`, `def`, `stp`, `dw`, `ma` and `speed`; `main` (1.16) is all of them
  together (`//gl show main on`, `//gl hide main`), the row `//gl cards` lists as `main`.
* **Speed** card (on by default, `//gl show speed` to toggle): your movement speed as +/- %, the same number as
  Windower's SpeedChecker addon (the game's own speed value, so gear, Flee, Bolt's Role, slows and weight all count;
  on a mount it's the mount's speed against walking). Red while you're slower than normal. Its hover box (1.4) lists
  the gear with Movement speed (Shneddick Ring, Carmine Cuisses...) and Mazurka / Bolter's Roll when GearLens sees them.
  Gear speed bonuses don't stack (only the highest counts), so (1.6) every speed piece but the one that counts is
  marked `(only the highest counts)`, night speed (Ninja Kyahan) included while it's night.
* `//gl scale <0.5-2>` resizes the whole display (1 = normal). Saved per character.
* `//gl columns 4|5|6` sets how many cards go in a row (4 by default, the original width). Wider is shorter:
  with 18 cards, 4 across is 228 x 204 px, 5 across 284 x 164, 6 across 340 x 164. The cards stay in their groups (below). Saved per character.
* `//gl size small|normal` (InfoGear 1.14): small cards (44 x 30 px instead of 54 x 38) with smaller text (6 / 9 pt
  instead of 7 / 11), about a third less space; columns and grouping stay as they are. Saved per character. With 18
  cards: normal 4 across 228 x 204, small 188 x 164; 6 across 340 x 164 / 280 x 132. Sizes are `card_sizes` in
  `Layouts.lua`. (`//gl scale` still works on top of either.)

  ![Sizes](docs/heading-sizes.png)

  ![sizes](docs/sizes.png)
* **Grouping** (InfoGear 1.28): every card sits in a small group of cards that belong together, and the groups in
  sections, each with its own caption colour, always in this order:

  | section | groups (colour) |
  |---|---|
  | attack speed | Gear.H / Magic.H / JA.H / Total.H, then DW + Needed, MA + Needed (red, DW / MA blue) |
  | defence | DT / PDT / MDT / BDT, then Eva. / Def. / M.Eva / MDB, then Phalanx / Enmity / SIRD (lavender, Eva. etc. cream) |
  | melee | TP/h / to WS / aft WS / STP, Acc / Att, DA / TA / QA, Crit / Crit.D, WSD / PDL, SB / SB II (yellow) |
  | ranged | R.TP/h / R.to WS / R.aft WS, R.Acc / R.Att, Snap / Rapid (green) |
  | magic | F.Cast / Cons.MP, M.Acc / MAB / MBB / MBB II, Cure / Cure II (purple) |
  | recovery | HP / MP, Regen / Refresh / Regain (teal) |
  | pet | Pet DT / Pet Regen (mint) |
  | anywhere | Speed, TH and UGS take the lowest free space |

  A group that fits in a row is never split. A section starts where the last one ended. It only uses the free space
  in that row out of order when doing so saves a whole row, so the panel stays as small as before. The order and
  the groups are `card_groups` at the top of `Layouts.lua`, and the colours are `card_section_colors`.

  ![Columns](docs/heading-columns.png)

  ![columns](docs/columns.png)
* Drag the panel to move it, as before. `//gl lock` (InfoGear 1.29) locks it in place so it can't be dragged by accident
  (the hover box still works); `//gl lock` again unlocks it.
* **Cutscenes** (InfoGear 1.29): the display hides during cutscenes and comes back after. `//gl cutscene` turns this off.
* **Extra stat cards** (InfoGear 1.7), off until you turn them on (except Regen / Refresh / Regain, on since InfoGear 1.26). `//gl cards` lists them; `//gl show <name>` toggles
  one, `//gl show <group>` a whole group:

  | group | cards (name) | red when |
  |---|---|---|
  | `melee` | DA `da`, TA `ta`, QA `qa`, Crit `crit`, Crit.D `critdmg`, SB `sb`, SB II `sb2`, WSD `wsd`, PDL `pdl` | SB over 50; SB II over 50, or SB + SB II over 75 |
  | `ranged` | Snap `snap`, Rapid `rapid` | Snapshot over 70 |
  | `magic` | F.Cast `fc`, M.Acc `macc`, MAB `mab`, MBB `mbb`, MBB II `mbb2`, Cure `cure`, Cure II `cure2`, Cons.MP `conserve` (InfoGear 1.27) | Fast Cast over 80, MBB over 40, Cure over 50, Cure II over 30 |
  | `tank` | M.Eva `meva`, MDB `mdb`, Phalanx `phalanx`, Enmity `enmity`, SIRD `sird` (Spell interruption rate down, InfoGear 1.27) | SIRD over 102 |
  | `recovery` | Regen `regen`, Refresh `refresh`, Regain `regain` (InfoGear 1.26, **on by default**): HP / MP / TP per tick from your gear **plus your buffs**: Regen / Refresh spells, Paeon, Ballad, Dancer's / Evoker's / Tactician's Roll, GEO Regen / Refresh bubbles | |
  | `misc` | HP `hp`, MP `mp`, TH `th` | |
  | `pet` | Pet Regen `petregen`: the Regen your gear gives your pet (every pet type together). Pet DT `petdt`: your pet's damage taken from your gear, **physical / magic** (e.g. `34/25`), every pet type together (Pet, Wyvern, Avatar, Automaton, Luopan lines, plus the DRG JSE neck's Wyvern DT). Only shown on a pet job: main BST, DRG, SMN, PUP or GEO, or /SMN, /BST. The pet's innate damage taken is added on top: the wyvern's -40% on DRG, the luopan's -50% on GEO (InfoGear 1.29) (gear part capped at 50, total at 87.5). Avatars, automatons and jug pets have none listed | either number over 50 |

  Regen / Refresh from a **spell** count the tier GearLens saw cast on you, at the spell's base value (Regen 5 / 12 /
  20 / 30 / 40, Refresh 3 / 6 / 9, BG-Wiki); the caster's own bonuses (Regen potency gear, Light Arts, merits) can't be
  seen, so add them yourself with `//gl regen <n>` / `//gl refresh <n>` (InfoGear 1.29): that many HP / MP per tick are added
  to every Regen / Refresh spell on you (e.g. `//gl regen 12` if your WHM's gear adds 12). Companion's Roll is added to
  Pet Regen.

  These are **your gear's** numbers (augments and set bonuses included), plus buffs GearLens tracks for the same
  stat (GEO bubbles, rolls), food and Ionis etc. **PDL (1.18)** counts **Aria of Passion** on top of your gear, from
  the bard's song bonus (`//gl brd`): +15.6% at +2 up to +22.1% at +7 (BG-Wiki), 1.3% per +1 (+13% for a bard with no
  bonus set).
  **Job traits, merits and job points** (InfoGear 1.29) are added too, so the cards show your real totals:

  | card | job part |
  |---|---|
  | DA | WAR trait 10 (main or /WAR), WAR merits +1 each, WAR job point gifts (up to +10) |
  | TA | THF trait 5 / 6 (lv 95), THF merits +1 each, THF gifts (up to +8): 19 at most |
  | Crit / Crit.D | Critical Hit Rate merits +1 each, WAR gifts; Crit.D: WAR / THF / DRK / DRG / DNC gifts |
  | SB | MNK / NIN / DNC traits (main or sub), MNK gifts, DNC's job point tiers: MNK 35, DNC 32, NIN 27 at most |
  | WSD | job point gifts (WAR...) |
  | F.Cast | RDM trait (main 30, /RDM 15) + RDM gifts: 38 at most |
  | MAB | BLM trait up to 40, RDM up to 28 (main or sub), gifts |
  | Cons.MP | GEO trait up to 43, BLM 31, SCH 28 (main or sub) |
  | M.Acc / M.Eva / MDB | job point gifts |
  | TH | THF trait 1 / 2 (lv 45), /THF 1 |
  | SIRD | Spell Interruption Rate merits, 2 each |

  The job part is listed on its own in the hover box. Blue Mage traits from set spells and WHM's Cure Potency gifts
  aren't counted. The values are in `Card_Traits` at the bottom of `Job_Traits.lua` (BG-Wiki / FFXIclopedia).
  When the gear reader learns a new stat (InfoGear 1.7; GearLens 1.4 for Movement speed), your saved gear is read
  again once on the next load (chat says so), so the new stats are known.

  ![Extra Cards](docs/heading-extra-cards.png)

  ![extra cards](docs/layout-cards-extra.png)
* **JSE neck ranks** (InfoGear 1.10): the augmentable JSE necks (Futhark Torque, Knight's Beads, War. Beads... all 22 jobs,
  base / +1 / +2) get their rank bonuses added, e.g. Futhark Torque +2 R25: Damage taken -7%, HP+60, STR/MND+15.
  Windower can't read these from the item, so they come from `res/JSE_Neck_Ranks.lua` (max-rank values from
  [BG-Wiki](https://www.bg-wiki.com/ffxi/Category:JSE_Necks)). Exact at max rank; below it they are scaled by rank.
* **Limbus ranked accessories** (InfoGear 1.11): Murky Ring, Murky Mantle, Alabaster Earring, Alabaster Mantle get their
  rank bonuses, exact for every rank R1-R30 (`res/Limbus_Ranks.lua`, from the FFXIAH thread "Augment Tables for
  Limbus Gear (r1 to 30)"). The Limbus racial armor (Hope / Trust / Bravery / Justice / Mercy sets, NQ / HQ1 / HQ2)
  and the Limbus weapons (Skia ... Telopanos) get their rank bonuses too (InfoGear 1.20, `res/Limbus_Armor_Ranks.lua`): every
  armor piece ranks up the same way (the growth depends only on a stat's R30 value), reproducing the BG-Wiki tables
  of Sworn Crown / Sabatons, Prestige Platemail, Duty Crown, Clemency Somen and Revelation Platemail; R30 is exact.
  Weapons follow Telopanos Grip's table (every stat from R1), so the grips are exact at every rank.
* **Unity gear** (InfoGear 1.11): all 215 Unity reward items, regenerated from the game's own item descriptions; items with
  two Unity stats (e.g. Imp. Wing Hairpin DEX and AGI) get both. Set your Unity rank with `//gl rank #`.
* `//gl why pet` / `//gl why dt` (InfoGear 1.15): lists what each equipped item gives to Pet DT or to your DT / PDT / MDT /
  BDT, with the rank GearLens read for ranked gear, and the total. Handy when a number looks wrong.
* **Hover breakdown** (InfoGear 1.27): put the mouse over a card and a box lists what makes up its number: each equipped
  item (with its rank for ranked gear), your food, Ionis / Sanction / Sigil, set bonuses, and the buffs that add to it
  (who cast them, if known), plus a short note on what else counts (skill, traits...). It updates while it's open.
  `//gl hover` turns it off / on (on by default, saved per character).
* **Cards per job** (InfoGear 1.27): each main job remembers its own cards. Set up your cards on WHM, change to WAR and set
  them up there, and switching back brings each set back. A job you haven't been on yet starts with the cards you
  had. Saved in `data/<name>_jobs.lua`. `//gl jobcards` turns it off (one set of cards for every job, as before).
* **Food** (InfoGear 1.27): the food you eat is read from its own item description and added to your totals while the
  Food effect is on, so Acc, Att, STP, MAB, M.Acc, HP... include it. Percent stats (InfoGear 1.29) are worked out from your
  stat before food, up to the cap: "Accuracy+10% (Max. 100)" with 870 accuracy is +87, with 1100 it's +100. This uses
  the Acc / Att / Eva / Def cards' totals (and the game's max HP / MP), so a card that's hidden counts its food at the
  cap; the hover box shows "10% of 870, max 100". Chat says what was counted, and again
  when it wears off. `//gl food` shows it; `//gl food <name>` sets it by hand (e.g. after eating with GearLens
  unloaded), `//gl food off` clears it.
* **Ionis, Sanction, Sigil** (InfoGear 1.27): their stats are added while the effect is on, from `res/Field_Buffs.lua`
  (edit it to change them).
  * **Ionis:** every coalition is taken as fully edified, but BG-Wiki only gives numbers for Couriers' (Accuracy +20,
    Evasion +20), so those are in: the Accuracy (with Ranged Accuracy +20 and 3% haste) from the Ionis buff code,
    the Evasion from the file (InfoGear 1.31: the Accuracy used to be counted twice). The rest (Pioneers' Attack / MAB, Peacekeepers' DEF / MDB / recovery, Scouts'
    Conserve MP / Fast Cast, Couriers' M.Acc / M.Eva / Crit / haste, Peacekeepers' max HP / MP) are in the file at 0:
    put a number in and it counts.
  * **Sanction / Sigil:** you pick one bonus, which Windower can't see, so tell GearLens with
    `//gl sanction regen|refresh|food` and `//gl sigil regen|refresh|food`. Sanction's Regen / Refresh are 1 per tick
    (BG-Wiki); Sigil's isn't published, so 1 is assumed. (InfoGear 1.29) They count only while they work: Sanction's Regen
    under 95% HP, Refresh under 75% MP (BG-Wiki, Imperial Defense 8); Sigil's Regen under 75% HP, Refresh under 65%
    MP (players' testing at top ranks). The thresholds are in `res/Field_Buffs.lua`.
  * **Signet** adds nothing: its Defense / Evasion bonus only applies against weaker targets and has no published
    amount.
* **Hit %** (InfoGear 1.29, `//gl show hit`, melee group): your chance to hit your target with the main hand, BG-Wiki's
  formula: 75 + (Accuracy - Evasion) / 2 - 2 x (target level - your level), between 20% and 99% (95% two-handed).
  Windower can't see a monster's evasion or level, so: target it and `//gl eva 1300` saves the evasion for every
  monster with that name, and `/check` adds its level (both kept in `data/<name>_mobs.lua`). Until the evasion is
  set the card shows `--`. Red under 80%. Uses the Acc. card's number, so that card has to be on. The hover box shows
  the sum.
* **Weapon swaps** (InfoGear 1.29): changing weapons updates the cards within a couple of frames (on the equip packet) and
  works out your weapon skill with the new gear at once, so Acc / Att / TP are right straight away.
* **Snapshots** (InfoGear 1.27): `//gl snap tp` saves the value of every card (shown or not) as "tp";
  `//gl diff tp` lists what's different now, e.g. `Acc. 1312 -> 1290 (-22)`. `//gl snaps` lists them,
  `//gl snap del tp` deletes one. Saved in `data/<name>_snaps.lua`, so they survive reloads.
* **Per-character profiles:** every character has its own `data/<CharacterName>_settings.xml` with the panel
  position, scale and every `//gl show` toggle, so each character keeps its own display. Logging in on another
  character loads that character's profile, and chat says so:

  ```
  [GearLens] Loaded profile layout for Valdimar.
  [GearLens] Author: Valdimar @ Phoenix 1.23, based on InfoGear and GearInfo by Sebyg666
  ```
* At the top of `Layouts.lua`: `card_columns` (4, the default for `//gl columns`), `card_caption_size` / `card_value_size` (fonts), `card_order`, `card_caption_colors` and `card_alert` (the over-cap red).
