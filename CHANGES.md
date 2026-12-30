# GearLens changes

GearLens is InfoGear 1.33 redrawn with nui. It started as InfoGear 2.0 and was renamed so the two addons can be
told apart. InfoGear's own history (and GearInfo's, before it) is below.

## GearLens 1.23 – chat-off fixes

* **UPDATE AVAILABLE always shows**, even with `//gl chat off`, so a new release on GitHub isn't missed. The other
  update-check lines (up to date, couldn't check...) still follow `//gl chat`.
* Fix: with `//gl chat off`, the Sanction / Sigil "tell GearLens which bonus you picked" reminder was marked as shown
  without being shown, so after `//gl chat on` it didn't come back until a reload. Now it shows the next time it applies.
* README: Attainment hides by itself while zoning (since its 1.7), docked to GearLens or not; the 1.22 note said a docked
  window stays put. "(test version)" is gone from the version line.

## GearLens 1.22 – zoning, GitHub

* **The panel disappears when you zone:** it hides at the zone-out packet (0x00B), so it's gone for the whole loading
  screen, and comes back 2-3 seconds after the zone-in packet (0x00A), once your character is in the new zone (if no
  zone-in is seen, a minute after zoning out). The hover box goes with it; a docked window stays put, as in a cutscene.
  `cutscene_check()` in `Extras.lua`, flags set in `incoming_chunk` (`GearLens.lua`).
* **On GitHub:** [github.com/Valdimar/GearLens](https://github.com/Valdimar/GearLens), with the addon's files at the
  top of the repo. GitHub's Download ZIP gives a `GearLens-main` folder, which has to be renamed `GearLens`. Since
  2026-12-23 the repo also has the ready-built `libs/_gearlens.dll` (Valdimar's build of nui 1.2.10, 691,200 bytes),
  so users don't have to build it; `plugin/` is still there to build it yourself.
* **Update check** is back (`update_check.lua`, the same as GearGrid's): a few seconds after login it reads
  `_addon.version` from `GearLens.lua` on GitHub and always says the result (up to date, UPDATE AVAILABLE, newer than
  GitHub, couldn't check). Like every other automatic line, `//gl chat off` silences it.
* `ReadMe.md` is now `README.md`, the same file as the repo's front page.

## GearLens 1.21 – //gl chat off means all of it

* **`//gl chat off` now silences everything GearLens writes to chat by itself**, not just the song, Bolster, food,
  Sanction / Sigil and job-card lines: Phantom Roll lines, the load messages ("Loaded profile layout", the author
  line, "panel hidden"), "your gear is read again", DLL / nui warnings, docking notices and the rest. Only the reply
  to a `//gl` command you type still shows (so `//gl food`, `//gl why dt`, `//gl settings` and `//gl chat on` work as
  usual). Everything is still counted. While it's off, GearLens doesn't hide the game's own roll lines either, so you
  see the game's (or Battlemod's) instead of none. Every message goes through one gate at the top of `GearLens.lua`
  (`chat_on()`, `command_reply`).

## GearLens 1.20 – //gl chat

* **`//gl chat [on|off]`** turns GearLens's automatic chat lines off or on: the song lines
  (`Manen -> "Valor Minuet V": ...`) and "Lost <song>", "Bolster detected", food eaten / worn off, the Sanction / Sigil
  "tell GearLens which bonus you picked" reminder and "Showing your WAR cards". Everything is still counted; only the
  lines stop. On by default, saved per character, shown in `//gl settings`. Replies to your own commands
  (`//gl food`, `//gl why`...) always show, and Phantom Roll lines keep their own switch, `//gl cor msgs`.

## GearLens 1.19 – Aria (and Scherzo) really counted

* **Fix:** 1.18 knew Aria of Passion's values, but the song was never linked to the bard who sang it, so it wasn't
  counted and got no chat line. A new song buff is linked to the caster's spell through a list of buff names
  (`Buff_association` in `Packet_parsing.lua`), and Aria's buff ("Aria", id 213 in Windower's resources; the spell is
  418) wasn't on it. Neither was Sentinel's Scherzo's ("Scherzo", 222), so Scherzo was never counted either. Both are
  now, with the chat line like the other songs: `Manen -> "Aria of Passion": Physical Damage Limit +13, ...`.

## GearLens 1.18 – Aria of Passion

* **Aria of Passion** is counted: the PDL card adds its Physical Damage Limit to your gear's, and its hover box lists
  it with the bard who sang it. The value follows the bard's song bonus (`//gl brd`, or `//gl brd add <name> <bonus>`):
  BG-Wiki's +15.6% at +2 to +22.1% at +7, 1.3% per +1, so +13% for a bard with no bonus set. Song values with a
  decimal show it in the chat line (`Physical Damage Limit +22.1`).
* **Fix:** a song from a bard on your `//gl brd` list whose type has no per-song bonus entry (Aria, Scherzo,
  Sirvente, Dirge) stopped the buff code with an error; that entry counts as 0 now. A song bonus over +10 is capped
  at the song tables' +10.

## GearLens 1.17 – card toggles are saved

* **Fix:** `//gl show` / `//gl hide` for cards and groups never saved the settings. With cards per job on (the
  default) the per-job file kept them, but with `//gl jobcards off` a reload brought the old cards back. Every
  successful card toggle saves now.
* Checked every card (44) and group (8, with `main`) headlessly through the real commands: on, off, flip, flip with one
  card of a group off, the bare name, `all` and an unknown name (301 checks, all pass).
* README: six card names are also commands, so typing the bare name runs the command instead of flipping the card:
  `eva`, `stp`, `dw`, `snap`, `regen`, `refresh` (use `//gl show <name>` for those).

## GearLens 1.16 – a `main` group

* **`//gl show main` / `//gl hide main`** turn every standard card on or off together (haste, dt, tp, acc, att, eva,
  def, stp, dw, ma, speed). `//gl cards` already listed them as a row called `main`, but `main` wasn't accepted
  ("No card or group called "main""). Without on / off it flips, like the other groups: `//gl show main on` to be sure.

## GearLens 1.15 – grow upward

* **`//gl grow up`:** the panel keeps its bottom edge where it is and grows / shrinks upward when cards come and go
  (job change, `//gl show`, columns, scale). `//gl grow down` is the old way and the default. Switching keeps the panel
  where it is; a drag sets the edge that's kept; the top never goes above the screen (the kept edge doesn't move, so
  the panel goes back once it's shorter). Saved per character (`display.grow`, and `display.pos.bottom` beside
  `pos.y`); works on both displays (`anchor_after_layout()` in `Image_processing.lua`).

## GearLens 1.14 – no settings warnings on load

* **Fix:** every load said `Could not safely merge values for 'global/display/visible'` (and `.../shadow`), "string
  expected (default: true), got boolean (true)". The defaults for `//gl show / hide` (1.12) and `//gl shadow` (1.10)
  were the text `'true'`, but Windower reads `true` in the settings file back as a boolean. They're booleans now
  (defaults and what the commands save), so the file and the defaults agree. Saved values are kept: the code reads
  either kind.

## GearLens 1.13 – works with Nexus

* **Nexus:** GearLens carries `nexus_client.lua` (new file), so when Nexus is loaded it knows where the panel is and draws
  it above or below the other nui windows. Its panel can show, hide, lock and unlock GearLens (`//gl show` / `hide` /
  `lock on` / `lock off`). Nothing changes without Nexus. (The same hooks as an earlier "1.12" made in parallel, now on top
  of this 1.12.)

## GearLens 1.12 – show / hide the panel

* **`//gl hide` / `//gl show` / `//gl toggle`** hide and show the whole panel, saved per character: a hidden panel
  stays hidden after a reload (and doesn't flash on load), and chat says how to bring it back. It uses the same
  hiding as cutscenes, so tracking and Gearswap updates go on, and a docked window stays where it is.
* **Changed:** `//gl hide` on its own used to turn every card off; that's `//gl hide all` now. `//gl show` on its own
  used to list the cards; that's `//gl cards`. With a card or group name they work as before (`//gl hide da`).
* **Fix:** the hover box could open over a hidden panel (classic cards, in a cutscene); it doesn't now.

## GearLens 1.11 – hover box wording, haste percents

* **Haste in percent too:** the hover box of the Gear / Magic / JA / Total haste cards shows the percent beside the
  1024ths, in the heading (`Total.H  704 (68.8%)`) and the To cap line (`To cap: 116 = 11.3% to go (cap 820 = 80.1%)`).
* **DW card wording:** its line said `To cap: 6 to go (cap 31)`, but 31 is the Dual Wield your haste needs for the
  delay cap, not a cap on DW. It now reads `Needs: 6 more (31 for the delay cap)`, `Needs: exactly enough (...)` or
  `Needs: 4 more than needed (...)`.
* **Less work per hover refresh:** the conditional parts of each item's description (1.6) are read once per item and
  remembered, instead of every refresh (4 a second, 16 slots).

## GearLens 1.10 – crisper text

* **Whole screen pixels:** every coordinate GearLens sends nui is now rounded to a whole screen pixel instead of a
  whole unit. With the game's UI scale a unit is often a fraction of pixels (1.6 on a 2560-wide screen with a
  1600-wide UI), so text, tile edges and gauges started partway into a pixel and were smeared over two. Nothing
  changes size. (`L.set_scale()` / `px()` in `nui_layer.lua`.)
* **Text shadow:** captions, numbers and the hover box's heading get a soft black shadow (70%) one screen pixel down
  and right, like the game's own labels. `//gl shadow [on|off]` (saved per character, on by default). The hover
  box's lines are in the menu font, which nui draws additively, so a shadow can't darken under them.
* **`//gl scale crisp`:** sets the scale closest to yours where one unit is a whole number of screen pixels, so the
  frame art, gauges and text line up with the screen exactly (the panel gets a little bigger or smaller).
  `//gl scale` alone now says how many screen pixels a unit is and what crisp would pick.

## GearLens 1.9 – docking fixes, more gauges, "To cap" in the hover box

* **Reorder fixes (1.8's swap).** If GearLens couldn't rejoin nui within 20 seconds and fell back to the classic
  cards, the docked window that had left nui for the swap was never told to come back, so it stayed off nui. It's
  told now. And a reorder request that arrived while GearLens was still joining (on load, or mid-swap) was answered
  at once, so the window joined first and ended up under the panel again; it's answered once GearLens is on nui.
* **`//gl ui` shows the draw order** of every nui addon, bottom to top (`gearlens, attainment`: Attainment on
  top), and GearLens's slot.
* **The backup title gap (1.7) is only a notch now:** it's kept to a 9-unit strip along the edge the docked
  window's title sits on (`U.cover_edge`), so a tall cover can't leave the see-through block it did.
* **More gauges:** Speed (toward the +60% movement speed cap), Hit % (99%, or 95% two-handed) and DW (toward the
  Dual Wield your haste needs: what you have plus the Needed card; red when you have more than you need, so the DW
  number turns red then too). Values like `+18%` and `87%` are read as numbers for the gauge (`card_number()`).
* **"To cap" in the hover box:** every card with a cap gets a line right under the heading:
  `To cap: 6 to go (cap 50)`, `To cap: at the cap (60%)`, `To cap: over by 10 (cap 50)`.
* **README:** version numbers that are InfoGear's are labelled so (`(InfoGear 1.29)`), so they don't read as
  GearLens versions; the cards section says which parts describe only the classic look.

## GearLens 1.8 – a docked window can be drawn on top

* nui draws addons in the order they joined it, and an addon that joins takes the lowest free place. A docked window
  drawn under the panel (Attainment, when GearLens joined after it) can now leave nui and send `//gl dock reorder
  <cmd>`: GearLens leaves and joins again, taking the lower place, then answers `//<cmd> dock reordered gearlens`
  and the window joins after it, on top. Both blink once. The position message now ends with
  `cover,reorder,slot=<n>` (what GearLens understands, and its place in the draw order). Attainment 1.11 does this,
  so the gap from 1.7 is only a fallback.

## GearLens 1.7 – a docked window's title isn't covered

* A window docked below the panel has its frame title on the panel's bottom edge, and nui could draw the panel over
  it (addons are drawn in the order they joined nui, not by z). The window now sends where its title is
  (`//gl dock cover <cmd> x y w h`) and the panel is drawn with a gap there, the way the game's own window titles
  break the frame line. Attainment 1.10 does this. GearLens's position message ends with `cover` so a window knows
  it can send it (an older GearLens would answer it in chat).

## GearLens 1.6 – docking survives reloads, conditional gear in the hover box

* **Docking survives a reload.** GearLens kept the windows docked to it only in memory, so after `//gl reload`,
  `//gl ui ...` or a crash Attainment stopped following until it docked again. They're now saved in
  `data/dock_followers.lua` and sent the panel's position as soon as GearLens loads. A window restored that way
  gets every move but not the 5-second resend until it says hello again, so an addon that was unloaded meanwhile
  isn't sent a command every 5 seconds. `//gl dock` marks those `(from before the last reload)`; new
  `//gl dock clear` forgets them all.
* **Fewer commands while dragging:** moves go to docked windows at most every 3 frames instead of every frame (the
  last position always goes out), and the 5-second resend uses real time (`os.time`) instead of CPU time
  (`os.clock`), so it really is every 5 seconds.
* **Speed hover box:** positive movement speed on gear doesn't stack (only the highest piece counts), so every speed
  piece except the one that counts is marked `(only the highest counts)`, counting night speed while it's night.
* **Conditional gear in the hover box:** the parts of a description that only count sometimes (`Nighttime:`,
  `Daytime:`, `Dusk to dawn:`, `On Firesdays:`, `Vs. dragons:`, weather, latents...) used to be dropped. They now
  get their own line on every card they touch, e.g. `Ninja Kyahan: Nighttime: Movement Speed +25% (now)`, tagged
  `(now)` / `(not now)` for night, day, dusk to dawn and the day of the week. They're never added to the number.
  Pet, avatar, trust, set and Unity parts are left out (your pet's stats, or counted elsewhere).
  (`conditional_parts()` in `Gear_Processing.lua`, `condition_now()` in `Extras.lua`.)

## GearLens 1.5 – the Speed card's hover box is the right size

* The hover box splits each line at its first colon (`Shneddick Ring:` / `Movement Speed +18%`). The note at the
  bottom isn't an item line, but 1.4's Speed note had a colon in it, so only the part before the colon was drawn
  while the box was sized for the whole line: a wide, mostly empty box. Notes are never split now, and the Speed
  note is shorter: `(the game's own speed value)`.

## GearLens 1.4 – the Speed card's hover box lists your speed gear

* Hovering the Speed card showed nothing about your gear: the gear reader didn't know "Movement speed" at all, and
  the Speed card had no hover entry. Both are fixed, so Shneddick Ring, Carmine Cuisses, Herald's Gaiters and the
  rest show up as `Ring 1  Shneddick Ring: Movement Speed +18%`, plus Mazurka / Bolter's Roll when GearLens sees
  them. The card's number is unchanged: it's still the game's own speed value, which already counted the ring.
* The saved gear is read again once on the first load (gear parser 9), so items you already own get the new stat.

## GearLens 1.3 – the hover box stays on top of docked windows

* nui draws each addon in the order it joined, not by z, so Attainment (loaded after GearLens) covered the hover
  box. GearLens now tells docked windows where the hover box is (`//<cmd> dock tip gearlens x y w h`, all 0 when it
  closes), and Attainment 1.6 leaves a hole there, so the box reads as being on top.

## GearLens 1.2 – other windows can dock to the panel

* New `Dock_Host.lua`: another addon's window can snap to an edge of the panel and move with it. Attainment 1.5 is
  the first (`//att dock gearlens`, or drag it against the panel). The other addon says `//gl dock hello <its
  command>`; GearLens then sends it the panel's edges in window pixels whenever they change (moving, resizing,
  cards added or removed, hiding in cutscenes). Nothing is sent until an addon asks.
* `//gl dock` lists the windows docking to the panel.

## GearLens 1.1 – captions fit their tiles

* Card captions (`Phalanx`, `Enmity`, `Refresh`, `Regen`...) ran past their tiles: the game's menu font only comes in
  one size. Captions are now drawn in the nameplate serif (the numbers' font) at a smaller size, 9 px cap height
  (8 on `//gl size small`), and any caption still too wide for its tile is shrunk until it fits, with at least
  3 px to spare on each side. Numbers keep the same rule. The tiles and the panel are exactly the same size as in 1.0.
* Sizes are `cap_px` / `val_px` in `U.sizes` at the top of `Nui_Display.lua`; the side margin is `U.text_margin`.

## GearLens 1.0 – InfoGear redrawn with the game's own windows (nui)

* **Its own addon:** folder, main file and `_addon.name` are `GearLens`; commands `//gl` / `//gearlens` (every help
  line and message says `//gl`); DLL `libs/_gearlens.dll` (`plugin/GearLensModule.cpp`); its own `data/` folder.
  The Gearswap command stays `gs c gearinfo`, so Gearswap files keep working.
* **First load copies InfoGear's files** for that character (settings, cards per job, snapshots, monster evasions,
  saved gear) from `addons/InfoGear/data/`, so nothing has to be set up again. InfoGear's files aren't changed.
* **No update check** (`update_check.lua` removed): GearLens isn't on GitHub.
* **New look:** the display is drawn with [nui](https://github.com/jintawk/nui) by jintawk: the panel is a real
  game window in the window style you picked in the game's config (all eight; changing it in game changes the
  panel), titled `GearLens  DRG/SAM`. Captions are the game's menu font in their section's colour, the numbers its
  nameplate serif. Each card is a tile with a faint wash of its section's colour.
* **Cap gauges:** capped stats (Gear / Magic / JA / Total haste, DT / PDT / MDT / BDT, F.Cast, MBB, Cure, Cure II,
  SB, SB II, Snap, SIRD) get the game's HP/MP-style gauge under the number: steel under the cap, green at it, red
  over it.
* **Hover box** is a game window too: the card's name and number in the serif, then one line per source with each
  item's icon (read from your install) beside the gear, its slot (`Ring 1`, `Back`...), the item and what it gives.
  The card under the mouse lights up.
* **Size:** the panel is drawn at the game's UI scale, so it's the size of the game's own windows (bigger than
  InfoGear's on most screens). `//gl scale` still resizes it on top of that, `//gl size` and `//gl columns` work as
  before, and the grouping is the same.
* **New `//gl ui`:** alone it says how the display is drawn and nui's status; `//gl ui text` goes back to
  InfoGear's classic cards, `//gl ui nui` to the game windows (both reload, saved per character).
* **Needs `libs/_gearlens.dll`**, built from `plugin/` (nui 1.2.10, unchanged, plus a 20-line glue file). Without
  it, or if nui can't hook the game within 20 seconds, GearLens draws InfoGear's classic cards and says why in chat.
* Text in the game font is ASCII only; anything else shows as `?`.
* Everything else (numbers, commands, Gearswap, snapshots, per-job cards) is unchanged.

# InfoGear history

# InfoGear v1.0 (formerly GearInfo 1.7.2.9, patched)

Drop-in folder: `InfoGear/` -> copy it to `Windower4/addons/InfoGear/` and load it with `//lua l infogear`.
Based on the **GearInfo 1.7.2.9** zip, not master (1.7.2.10) - compare before merging. Original author: Sebyg666.

## The rename
| | before | now |
|---|---|---|
| addon / folder / main file | `GearInfo` / `GearInfo.lua` | `InfoGear` / `InfoGear.lua` (Windower needs all three to match) |
| version | 1.7.2.8 (string in the file) | `1.0` |
| commands | `//gi`, `//gearinfo` | `//ig`, `//infogear` (help text and messages updated) |
| reload command used internally | `lua r gearinfo` | `lua r infogear` |
| **Gearswap command** | `gs c gearinfo ...` | **unchanged on purpose** - your existing Gearswap files listen for it |

Things to know:
* **Do not load GearInfo and InfoGear together** - both would send `gs c gearinfo` to Gearswap and draw on the same screen spots. Unload GearInfo first: `//lua u gearinfo`.
* Settings and your saved gear are stored per addon folder, so InfoGear starts fresh. To keep them, copy the old `GearInfo/data/` folder into `InfoGear/data/`.
* If you want the Gearswap command renamed to `infogear` as well, it is three strings in `InfoGear.lua` (search for `gs c gearinfo`) plus your Gearswap files - say so and it can be done, but it breaks existing Gearswap setups until they are updated.

**Not tested in-game.** Everything was tested outside the game with a small Lua runner and Windower stubs
(`sh tests/run_all.sh`, needs Lua 5.3/5.4 – the addon itself runs on Windower's Lua 5.1).
Diffs per step are in `diffs/` (`4_rename_to_infogear.diff` is the rename), the code before each step is in `baselines/`.

## Step 1 – bug fixes
| Problem | Fix |
|---|---|
| Attack / evasion / defence were wrong unless the **Acc** widget was shown (base STR/AGI/VIT and base weapon skill were only added inside `get_player_acc`, which mutated the shared table) | New `build_combined_stats()` runs once per update; `get_player_acc` no longer modifies its input. Test: acc hidden gave att/eva/def 89/356/256, now 440/391/331 (same as the old "acc shown" values). |
| Hand-to-Hand base skill never counted (`hand-to-hand` vs Windower's `hand_to_hand` key) | `skill_key()` maps both spaces and hyphens to `_`. |
| Hand-to-Hand attack counted `Buffs_inform['Attack']` twice | removed the second addition |
| Total haste: manual gear haste counted twice, Ionis haste (`g_haste`) missing | `get_total_haste` uses `Gear_info.Haste + g_haste` (manual already inside) |
| Moving along one axis looked like standing still (`and` instead of `or`); `nul`/`null` typos; `x` twice, no `z` | fixed in `check_player_movement` and `Statics.lua` |
| `R.Acc` widget never removed (deleted block 20 instead of 19) | fixed |
| `gs c gearinfo ...` sent ~4x/second even when nothing changed | sent only on change, plus a heartbeat every 20 updates (~5 s) so a reloaded Gearswap catches up; `//ig update` always sends. Command format unchanged. |
| Crashes: nil `get_player()` at the login screen; unknown buff/spell ids; spells missing from `Blue_Mage_Spells`; weapons without `delay`; Aggressor body check called `:contains()` on a number | guarded |

## Step 2 – tables instead of if/elseif, direct lookups
* New `Job_Traits.lua`: all job trait ladders (acc/eva/att/def, Smite, Store TP, Dual Wield, hand-to-hand delay)
  are data + one `by_level()` helper; Blue Mage trait code (was copied six times) is `blu_trait_rank()`; job-point
  gifts are `gift_bonus()`. `Gear_Processing.lua` 1114 -> 624 lines, `Calculator.lua` 440 -> 206.
* `res.items[id]`, `DW_Gear[id]`, `Unity_rank[id]`, `Set_bonus_by_item_id[id]`, `Martial_Arts_Gear[id]`,
  `res.spells[id]`, `res.job_abilities[id]` instead of scanning tables (the action handler runs for every action in the zone).
* Verified against the old code on 5,852 scenarios (every job x level, every sub job/level, job point tiers, 400 random
  Blue Mage spell sets, martial arts gear): **15 rows differ, all intentional** (below).

## Step 3 – `Display.lua`
`update()` and all widget code moved to `Display.lua` (~400 lines of copy-paste -> small helper-based functions).
Gear stats, `Total_haste` and the `DW` flag are now calculated **before** and independent of the widgets.
Old vs new `update()` compared on 18,000 random updates (including widgets being toggled on and off): identical,
except for the intentional changes below. A deliberately injected bug is detected by the same test.

## Intentional behaviour changes – please double-check these
1. **Samurai Store TP** had gaps (levels 30/31, 50/51, 70/71, 90/91 returned 0). Tiers now start at 30/50/70/90
   (main) and 30 (sub). I assumed that is what the `> 31` etc. were meant to be – confirm against game data.
2. **Puppetmaster evasion**: the original gives nothing at levels 60-76 (`> 76`, probably meant `> 59`). I **kept**
   that behaviour and marked it in `Job_Traits.lua` (`{60, 0}`) – fix it once you know the right value.
3. Gearswap now receives the real haste value and DW flag even when the haste / DW widgets are hidden
   (before: `nil`/stale haste, and `DW` was only ever set to true while the DW widget was visible).
4. Captions follow state: `Acc.`/`Acc.1`, `Att.`/`Att.1` when an off-hand weapon appears, `R.to WS` after WS TP ends.
5. PDT/MDT with a positive second tier (PDT2/MDT2 > 0) show a value instead of a stale `0`.
6. Hidden evasion/defence widgets are no longer calculated every update.

## Known, not done
* COR roll message can fail when a target is not a party member (`rollMembers` has holes, `Action_Processing.lua`).
* `get_player_skill_in_gear`'s combat/magic-skill branch is dead code (`player_base_skills.player_skill`).
* `check_equipped` still scans the whole saved gear table a few times per second – worth caching, but needs in-game testing.
* `centre_all_text()` runs every 2 frames; only recompute when text changes.

## v1.4 – new display
* The 4-across bracket-tile display is replaced by **cards**: flat rounded cards, 4 across in 54 x 38 px (228 px wide like the original), small coloured
  caption over a big bold number, on a plain dark panel (`Layouts.lua`, `textures/cards/`).
* Removed: the logo, the old textures and theme folders (`default/`, `custom1/`, the `_title` / `_double` strips,
  `zz*.png`), and the commands that only applied to them: `//ig theme`, `//ig show logo`. The `show_logo` and
  `image_folder_name` settings are no longer used (an old settings file that still has them is fine).
* New: `//ig scale <0.5-2>` (setting `display.scale`).
* `check_positions()` / `get_position()` / `centre_all_text()` / `update_all()` in `Image_processing.lua` apply the
  plan from `Layouts.lua`; `Display.lua` calls `check_positions()` right after a card is created.
* The panel is the existing background prim (created first, so it sits under the cards) with `panel.png` on it.
* Over-cap values use `alert_color` (set from the layout, a soft red) in `set_value` in `Display.lua`.
* Tested outside the game only: Lua 5.1 with Windower stubs, 2,500 random widget sets at scales 0.5–2 (every card
  placed, no overlaps, all inside the panel); `docs/layout-cards.png` is rendered from that code. **Not tested
  in-game.** Things to look at: the panel texture on the background prim, and card textures at scales other than 1.
* Removed the three chat notices about the 1.7.2.2 settings change that were printed on every load.

## v1.5 – GEO bubbles and Swordplay
* **Geo-/Indi-Fury** now raise attack: the bubble was stored as `Attack_perc`, the attack formula reads
  `Attack perc` (355/1024 = +34.7% at 900 skill). Sylvie (UC)'s Indi-Fury was a flat +384 attack, now 384/1024 (+37.5%).
* **Geo-/Indi-Barrier** now raise defence, as a percentage (407/1024 = +39.8% at 900 skill, BG-Wiki). Defence also
  counts flat DEF and VIT from buffs now (it only counted gear before).
* **Geo-/Indi-Voidance** now raise evasion. Evasion also counts AGI and Evasion from buffs (so Aggressor's -25
  evasion now shows too). Ranged attack counts STR from buffs.
* **Bolster** is detected: it was recorded as `Bolster` but checked as `bolster`, so Bolstered bubbles counted at
  normal strength. The Soul Voice / Bolster flags are also worked out per party member now; before, one member
  with the buff marked everyone after them in the party list.
* **Swordplay** (RUN, buff 532): accuracy and evasion, +3 when used, +3 per tick, up to +60 (BG-Wiki). Futhark
  Mitons / +1 / +2 / +3 on your hands when it's used start it 3 / 5 / 7 / 9 ticks in (+12 / +18 / +24 / +30).
  The game doesn't report the current value, so it's worked out from the time since the buff appeared, with
  **3 s per tick as an estimate** (`swordplay_tick_seconds` at the top of `Buff_Processing.lua`).
* Runes themselves only change elemental resistance, which InfoGear doesn't show, so they aren't calculated.
* Tested outside the game: the defence / evasion / attack formulas and Swordplay with Lua 5.1 and stubs
  (Barrier 1022 -> 1428 def, x2 under Bolster 1834; Voidance +65 eva; Swordplay +30 at 0 s with Mitons +3, +60
  cap). The Bolster party-packet change isn't covered by a test (it needs real packets).

## v1.5 – load message
* On load, chat shows the character's profile and the author line:
  `[InfoGear] Loaded profile layout for <character>.` / `[InfoGear] Author: Valdimar @ Phoenix <version>, based on GearInfo by Sebyg666`.
  At the login screen (no character yet) only the author line is shown.
* `_addon.author` is now `Valdimar @ Phoenix`; GearInfo by Sebyg666 is credited in the load line and the README.
* Display settings were already per character (`data/<CharacterName>_settings.xml`: position, scale, show toggles);
  no change needed there.

## v1.6 – movement speed
* New **Speed** card (block 30, after STP): `+18%` etc., red when below +0%. Same formula as Windower's SpeedChecker:
  `100 x (movement_speed / 5 - 1)` from your own character, so it includes gear, Flee, Bolt's Role, Quickening,
  slows and weight. Mounted it shows the mount's speed against walking (also as SpeedChecker does).
* `//ig show speed` toggles it (setting `show_speed`, on by default); `//ig show all` / `//ig hide` include it.
* Tested outside the game: matches SpeedChecker's output for 5.0 / 5.9 / 6.25 / 4.0 / 8.0 (mounted).

## v1.7 – extra stat cards, gear reading fixes
* **28 new cards**, all off by default, in 5 groups (`//ig cards`, `//ig show <card|group>`; `//ig show all` /
  `//ig hide` include them): melee DA/TA/QA, Crit, Crit.D, SB, SB II, WSD, PDL; ranged Snapshot, Rapid Shot; magic
  Fast Cast, M.Acc, MAB, MBB, MBB II, Cure, Cure II; tank M.Eva, MDB, Phalanx, Enmity; misc HP, MP, Regen, Refresh,
  Regain, TH. Caps (BG-Wiki) turn the number red: Fast Cast 80, MBB 40, Cure 50, Cure II 30, Snapshot 70,
  Subtle Blow 50 each / 75 together. Gear totals plus tracked buffs; traits / job points / merits not included.
* **Gear reader** learns all of those, with the wordings found in the game's item descriptions and augments
  (`"Mag. Atk. Bns."`, `"M. Def. B."`, `Mag. Eva.`, `"Phalanx" received`, `Magic burst damage II`, `"Quad Attack"`...).
  Stats that only look similar are kept apart: Magic critical hit rate, Cure potency received, `"Double Attack"
  damage`, Magic Accuracy skill.
* **Fix – conditional and pet stats:** the description is now cut at the earliest of ~45 prefixes (Pet, Avatar,
  Wyvern, **Automaton**, Luopan, Trust, Latent effect, Unity Ranking, Set, Song effects, Reives, Campaign, Besieged,
  weather, days, "Vs. ...", ear/ring pair bonuses...). Before, only 6 were checked, in a fixed order, so e.g.
  `Automaton: "Refresh"+4`, `Reives: Damage taken-10%` or `On Lightningdays: Accuracy+15` counted as always on (this
  affected haste and DT too), and a pet line could overwrite your own value (Arasy Sainti: Accuracy 10 instead of 15).
* **Fix – PDT/MDT:** `Physical Damage taken` / `Magic Damage taken` (capital D) were counted as general DT.
* Set bonus names `Critical Hit Rate`, `Cure potency (II)` are mapped to the stat names.
* **One-time re-read of saved gear:** each character's `_data.lua` is read again on the first load of 1.7
  (`GEAR_PARSER_VERSION` in `InfoGear.lua`, `parser_version` in the settings file), so nobody has to `//ig parse`.
* Tested outside the game: the parser over all 23,456 item descriptions in Windower's resources (counts per stat,
  every miss explained by a pet / latent / unity prefix, spot checks on ~20 well-known items), old vs new parser on
  the existing stats (all 1,203 differences are the fixes above), toggles, cap colours, layout checks with the new
  cards. Not tested in game.

## v1.8 – columns
* `//ig columns 4|5|6` (or `//ig cols`): cards per row, saved per character (`display.columns`, default 4). The panel
  resizes right away. Other values are refused.
* Tested outside the game: the command (valid, out of range, no value), and 2,700 random card sets at 4, 5 and 6
  columns and scales 0.5 / 1 / 2 (every card placed, no overlaps, inside the panel, never more cards in a row than
  the setting).

## v1.8 – columns
* `//ig columns 4|5|6` (or `//ig cols`): cards per row, saved per character as `display.columns` (default 4).
  Other values are refused with a message; the panel resizes at once.
* Tested outside the game: the command (4/5/6, out of range, no value) and 2,700 random layouts at 4, 5 and 6
  columns and scales 0.5–2 (every card placed, no overlaps, no row wider than the setting).

## v1.9 – grouped rows at 4, 5 and 6 columns
* Cards are placed by group instead of one fixed order (`card_groups` in `Layouts.lua` replaces `card_order`):
  a group that fits in a row stays in one row, a bigger one wraps from the start of a new row, and small groups
  (Eva/Def, DW, MA, Speed, short extra groups) fill gaps in earlier rows, first gap first. UGS goes in the last
  row, or the first gap when that is full. STP now sits with the melee TP cards.
* Panel sizes are unchanged from v1.8 for the same cards (no extra rows from the grouping in the tested sets).
* Tested outside the game: 1,500 random card sets at 4/5/6 columns with no group split when it would fit, plus the
  earlier checks (every card placed, no overlaps, no row wider than the setting).

## v1.10 – JSE neck rank bonuses, augment freeze
* **JSE neck ranks:** Windower's extdata gives only the path and rank of the Dynamis - Divergence JSE necks, never
  their bonus stats, so e.g. Futhark Torque +2's Damage taken -7% was never counted (swapping it for Warder's Charm
  +1 left DT unchanged). New `res/JSE_Neck_Ranks.lua`: all 66 necks (22 jobs x base / +1 / +2) with their max-rank
  bonuses from BG-Wiki (Category:JSE_Necks), limited to stats InfoGear shows (HP, MP, attributes, DT, DA, TA, Crit,
  Store TP, PDL, Fast Cast, MBB, MAB, Evasion, Enmity). The current rank is read from the item; below max rank the
  bonuses are scaled by rank / max rank (rounded toward 0), which is an estimate. If the rank can't be read, max
  rank is assumed. The bonus is added to a copy, so the saved gear file isn't changed.
* **Fix – freeze on re-augmented gear:** when the saved copy of an augmented item had fewer augment lines than the
  one worn, `check_equipped` errored and the whole display stopped updating. Now that is treated as "no match" (the
  item is read again).
* Tested outside the game with the real `check_equipped`: Futhark Torque +2 at R25 / R20 / unreadable rank, swap
  to Warder's Charm +1 (DT -7 -> 0), repeated updates (no build-up), the re-augmented case (no error).

## v1.11 – Limbus accessories, all Unity gear
* **Limbus ranked accessories:** new `res/Limbus_Ranks.lua` with the exact bonus at every rank R1-R30 for Murky
  Ring, Murky Mantle, Alabaster Earring and Alabaster Mantle (FFXIAH, "Augment Tables for Limbus Gear (r1 to 30)";
  Murky Mantle's Magic Damage isn't shown). The JSE necks and these share one lookup (`Ranked_Gear`).
* **Rank detection:** an item that was never augmented now counts as rank 0 (before, "rank unreadable" always meant
  max rank). An item with a rank path but no readable rank is still taken as max rank.
* **Unity gear:** `res/Unity_Gear.lua` regenerated from the "Unity Ranking:" lines of every item description in
  Windower's resources: 205 items with stats InfoGear tracks (was 151; 10 more give only Conserve MP, MP while
  healing, avatar MAB or resistances). Items can have several Unity stats (Imp. Wing Hairpin: DEX and AGI). The
  151 existing entries were checked against the game text: all matched, except Cure potency now uses the Cure card's
  name and Imp. Wing Hairpin (+1) also gets AGI. Same rank formula as before (rank 1 = best), now also correct for
  negative ranges (Enmity-).
* `GEAR_PARSER_VERSION` 3: saved gear is read again once, since Unity values are stored in it.
* Not yet: rank augments of the Limbus racial armor (75 pieces, ids 24120-24194); their base stats are read as usual.
* Tested outside the game: Murky Ring at R30 / R25 / R15 / R1 / not augmented, Alabaster Mantle at R30 / R22 / R10
  (match the forum tables), the JSE neck cases again, Unity values at ranks 1 / 6 / 12 against the old formula.

## v1.12 – Pet DT
* New card **Pet DT** (`//ig show pet` or `petdt`, off by default): the damage taken your gear gives your pet, as
  physical / magic (DT + PDT / DT + MDT), shown positive like your own DT cards. One card for every pet type: the
  "Pet:", "Wyvern:", "Avatar:", "Automaton:" and "Luopan:" parts of descriptions all count (gear is job-locked, so
  in practice it's your current pet). Red over 50 (pets cap like players, BG-Wiki). Pet abilities and traits (Stout
  Servant, Spirit Bond, Steady Wing...) aren't included.
* The gear reader reads those parts separately before cutting them off, so your own stats don't change (checked on
  all 23,456 items: 0 changes; 78 items give pet damage taken, e.g. Idris Luopan DT -25%).
* DRG JSE neck (Dragoon's Collar / +1 / +2): Wyvern Damage taken -15 / -20 / -25% at max rank added to the rank table.
* `GEAR_PARSER_VERSION` 4: saved gear is read again once.

## v1.13 – pet cards only on pet jobs
* The pet card group (Pet DT) is shown only on a pet job: main BST, DRG, SMN, PUP or GEO, or support job SMN or BST
  (a /DRG can't call a wyvern, a /PUP can't activate an automaton). On other jobs it's hidden, but `//ig show pet`
  stays on, so it comes back by itself on a pet job. Lists: `pet_main_jobs` / `pet_sub_jobs` in `Display.lua`.
* Tested outside the game: 11 main/sub combinations with the real card update code.

## v1.14 – small card size
* `//ig size normal|small` (setting `display.size`, default normal): small cards are 44 x 30 px with 6 pt captions
  and 9 pt numbers (normal 54 x 38, 7 / 11 pt), so the panel takes about a third less space. Columns, grouping and
  scale work the same in both. Card sizes, fonts and text positions are in `card_sizes` (`Layouts.lua`); the plan
  now carries the font sizes and text positions, so Image_processing.lua no longer has them hard-coded.
* Tested outside the game: the command (normal / small / any case / unknown), 1,800 random small layouts at 4/5/6
  columns and scales 0.5–2, renders of both sizes (docs/sizes.png).

## v1.15 – Pet DT absorb fix, //ig why
* **Fix – Pet DT:** "Wyvern: Absorbs damage taken +N%" (all four Peltast's Mezail, and other absorb lines) was read
  as +N% pet damage taken, cancelling out real pet DT (Peltast's Mezail +3 + Dragoon's Collar +2 R25 showed 7 instead
  of 25). Absorb lines are now skipped. 72 items give pet damage taken (was 78 with the absorb lines); your own stats
  are unchanged on every item.
* **New `//ig why pet` / `//ig why dt`:** lists each equipped item's Pet DT / PDT / MDT (or your DT / PDT / MDT /
  BDT), the rank read for ranked gear, and the totals.
* `GEAR_PARSER_VERSION` 5: saved gear is read again once.
* Tested outside the game: Mezail (all 4) no pet DT; a DRG set (Mezail +3, Dgn. Collar +2 R25, Ptero. Fin. G. +3)
  through the real check_equipped -> Pet DT 25/36, and the why listing.

## v1.16 – wyvern innate damage taken
* On main DRG the Pet DT card adds the wyvern's innate -40% damage taken on top of the gear part: shown =
  min(gear, 50) + 40, up to the 87.5% overall cap (BG-Wiki, Wyvern (Dragoon Pet)). Red still means the gear part is over
  50 (wasted). Shown as whole numbers so it fits (87.5 -> 87). `wyvern_innate_dt` / `pet_dt_overall_cap` in Display.lua.
  Absorbs damage taken (Peltast's Mezail) stays out: it's a chance to absorb a hit, not damage taken.
* `//ig why pet` lists the wyvern's innate -40 as its own line on DRG.
* Tested outside the game: DRG set (Dgn. Collar +2 R25, Ptero. Fin. G. +3) 65/76; same gear on BST 25/36; gear
  33 -> 73/73; gear over the cap -> 87/87 red; no gear on DRG 40/40.

## v1.17 – Pet Regen
* New card **Pet Regen** (`petregen`, in the `pet` group: `//ig show pet` toggles both pet cards): the "Regen"+N your
  gear gives your pet, every pet type together like Pet DT. Only shown on a pet job. "Adds "Regen" effect" lines give no
  number and set bonuses are separate, so neither is counted. `//ig why pet` lists it per item too.
* `GEAR_PARSER_VERSION` 6: saved gear is read again once.
* Tested outside the game: 50 items give pet Regen (Ptero. Greaves +2 +7, Arasy Lance +5, Bagua Sandals +2 +4...);
  your own stats unchanged on every item; layout checks with the new card at both sizes.

## v1.18 – augments (Ambuscade capes) and abbreviations
* **Augment short forms:** `"Dbl.Atk."` (Double Attack) and `"Triple Atk."` (Triple Attack), as Windower writes the
  Ambuscade cape options, are now read. Before, a DA / TA cape added nothing to DA / TA.
* **`Eva.` on its own** is read as Evasion: the cape option `Eva.+20 /Mag. Eva.+20` gave only the Magic Evasion half,
  and many AF+3 / relic / Nyame descriptions write evasion as `Eva.+74` (21 items, e.g. Pel. Vambraces +3, Chasseur's
  Gants +3, Leth. Houseaux +3, Nyame Gauntlets / Sollerets), so their Evasion was never counted. Nyame's
  `Magic Eva.+112` is read too.
* **Pet augments:** augment lines with "Pet:" / "Wyvern:" / "Avatar:" were skipped entirely; they now go through the
  same reader as descriptions, so `Pet: Damage taken -5%`, `Pet: Phys. dmg. taken`, `Pet: Magic dmg. taken` and
  `Pet: "Regen"+10` (Ambuscade pet capes etc.) count toward Pet DT / Pet Regen. The pet's other stats still don't count
  as yours.
* `GEAR_PARSER_VERSION` 7: saved gear is read again once.
* Tested outside the game: 15 typical Ambuscade capes (augment text built exactly as Windower's extdata does), before
  and after in separate runs; all 711 standard augments; every item description (23 values changed, all of them the
  Evasion / Magic Eva. fixes above).

## v1.19 – README images
* The README's opening images (the old GearInfo logo and a screenshot of the old bracket-tile display, both on Imgur)
  are replaced with `docs/banner.png` (a new InfoGear wordmark in the card style) and `docs/display.png` (the current
  display, rendered from the addon's own layout code at 2x). The other README images (`layout-cards`, `sizes`,
  `columns`, `layout-cards-extra`) already show the current layout.

## v1.20 – Limbus racial armor and weapon ranks
* New `res/Limbus_Armor_Ranks.lua`, generated from the R30 values per slot (sheet of the BG-Wiki pages): 155 items,
  i.e. the 5 racial sets x 5 slots x NQ / HQ1 / HQ2 (Justice / Magnificent / Duty, Hope / Perfection / Revelation,
  Trust / Prestige / Sworn, Bravery / Intrepid / Indomitable, Mercy / Grace / Clemency) and the Limbus weapons
  (Skia, Arctus, Auge, Telognophos, Daduchos, Telopanos). Shown stats: Accuracy, Ranged / Magic Accuracy, Attack,
  Ranged Attack, DA, TA, QA, Store TP, PDL, MAB, Phalanx (received), Enmity, HP, VIT. Not shown: Damage, Magic
  Damage, Blood Pact damage, pet stats.
* Growth per rank: exact BG-Wiki tables for Sworn Crown, Duty Crown and Clemency Somen (used for their whole slot,
  NQ to HQ2). Elsewhere: [1] and [4] +1 per rank from R1; [2] from R15 and [3] from R20 (Bravery: R16 / R26),
  +1 every 2 ranks but at most the R30 value minus 1 per 3 ranks still to go, which reproduces the four known tables
  except 2 values (1 off); big weapon numbers grow in proportion. R30 is exact for every piece.
* Uses the same rank reading as the JSE necks and Murky / Alabaster gear (`Ranked_Gear`).
* Tested outside the game: Sworn Crown R30 + Duty Cyclas R20 through the real check_equipped (TA 7, Store TP 3,
  Phalanx 4); spot checks against the pasted tables (Revelation Platemail DA +1 at R15, +3 at R20).

## v1.21 – Limbus weapon ranks
* Limbus weapons now grow like BG-Wiki's Telopanos Grip table: every group starts at R1 (not R15 / R20 like the
  armor); stats worth 30 at R30 go +1 per rank; bigger ones follow the grip's HP curve (+4 / +3 / +2 per rank for
  every 100 at R1-15 / R16-25 / R26-30), e.g. HP+300 = +12 / +9 / +6 per rank. The grips (Arctus to Telopanos) match
  the wiki at all 30 ranks; R30 stays exact for every weapon.

## v1.22 – one growth rule for all Limbus armor
* All Limbus armor sets, slots and tiers rank up the same way: a stat's growth depends only on its R30 value. So the
  three per-item tables (Sworn Crown, Duty Crown, Clemency Somen) are gone and every piece uses the one rule. Checked
  against six BG-Wiki tables (Sworn Crown, Sworn Sabatons, Prestige Platemail, Duty Crown, Clemency Somen, Revelation
  Platemail): 139 of 141 values match; the 2 others (Clemency Somen Enmity R29, Sworn Crown Phalanx R23) contradict
  other tables with the same R30 value, so they look like wiki typos.

## v1.23 – new banner

* `docs/banner.png` replaced: outlined 2x2 card icon beside the InfoGear wordmark, a six-colour rule (the card caption colours) under both, and the tagline "gear, buffs & caps at a glance". No code changes.

## v1.24 – Ecliptic Attrition crash fix

* Fixed `Action_Processing.lua:239: attempt to perform arithmetic on field 'boost' (a nil value)`: using Ecliptic Attrition when InfoGear didn't know the Luopan's bubble (cast before the addon loaded, or the party list had been rebuilt) crashed. Now it's skipped in that case, and a missing boost counts as 1.
* Also guarded: a Luopan that has just despawned no longer errors in the GEO bubble check, and Indi/Geo potency uses x1 when the boost is unknown.

## v1.25 – README section headings

* New heading images in the banner's style (outlined card icon, six-colour rule, the command in lavender) above the Cards, Sizes, Columns and Extra Cards pictures: `docs/heading-cards.png`, `heading-sizes.png`, `heading-columns.png`, `heading-extra-cards.png`. No code changes.

## v1.26 – Regen / Refresh / Regain cards

* Regen, Refresh and Regain are now their own group, `recovery` (`//ig show recovery`), and **on by default**; characters that had them off get them turned on once. HP / MP / TP stay in `misc`.
* They now add your buffs to your gear: Regen / Refresh spells cast on you (the tier InfoGear saw cast, at base potency: Regen 5/12/20/30/40, Refresh 3/6/9 from BG-Wiki), Army's Paeon, Mage's Ballad, Dancer's / Evoker's / Tactician's Roll and GEO Regen / Refresh bubbles. These buff values were already worked out but were dropped before reaching the cards.
* Pet Regen adds Companion's Roll.

## v1.27 – hover breakdown, cards per job, food, Ionis / Sanction / Sigil, snapshots, SIRD / Conserve MP

* **Hover breakdown:** mouse over a card shows what makes up its number (items, food, field buffs, set bonuses, buffs). `//ig hover` toggles it (on by default).
* **Cards per job:** each main job keeps its own shown cards (`data/<name>_jobs.lua`); `//ig jobcards` toggles this.
* **Food:** the food you eat is read from its item description (percent stats at their cap) and added while the Food effect is on. `//ig food [name|off]`.
* **Ionis / Sanction / Sigil:** stats from the new `res/Field_Buffs.lua`. Ionis: Couriers' Accuracy +20 / Evasion +20 (BG-Wiki); the other coalitions' values are listed at 0 until known. Sanction / Sigil: `//ig sanction|sigil regen|refresh|food`, 1 per tick. Signet: nothing (no published amount).
* **Snapshots:** `//ig snap <name>`, `//ig diff <name>`, `//ig snaps`, `//ig snap del <name>` (`data/<name>_snaps.lua`).
* **New cards:** SIRD (`sird`, tank group, red over 102) and Conserve MP (`conserve`, magic group). The gear parser now reads "Spell interruption rate down" and "Conserve MP"; saved gear is read again once (parser version 8).
* New file `Extras.lua` holds all of the above.

## v1.28 – cards sorted into sections

* All cards (main and extra) are in named groups inside sections, in a fixed order: attack speed (haste, DW, MA), defence (DT..., Eva / Def / M.Eva / MDB, Phalanx / Enmity / SIRD), melee (TP, Acc / Att, DA / TA / QA, Crit, WSD / PDL, SB), ranged, magic (F.Cast / Cons.MP, nuking, Cure), recovery (HP / MP, Regen / Refresh / Regain), pet. Speed, TH and UGS take the lowest free space.
* Each section has one caption colour (`card_section_colors` in Layouts.lua).
* Packing: a section continues where the last one ended. It only fills that row out of order when that saves a row, so the default display stays the same size as before (228 x 204 px for 18 cards at 4 across).
* README pictures redrawn with the new order.

## v1.29 – job traits, real food %, thresholds, lock, cutscenes, Hit %, weapon swaps, luopan DT

* **Job traits, merits and job points** on the extra cards (DA, TA, Crit, Crit.D, SB, WSD, F.Cast, MAB, Cons.MP, M.Acc, M.Eva, MDB, TH, SIRD): `Card_Traits` in Job_Traits.lua, listed in the hover box. Checked: THF TA 19, RDM Fast Cast 38, MNK SB 35, DNC SB 32 at max job points (BG-Wiki).
* **Food percentages** worked out from your stat before food (Acc / Att / R.Acc / R.Att / Eva / Def from the cards, HP / MP from the game), capped at the food's max; the cap is used when the total isn't known.
* **Sanction / Sigil** count only under their HP / MP thresholds (`below_hpp` / `below_mpp` in res/Field_Buffs.lua).
* **`//ig regen <n>` / `//ig refresh <n>`**: per-tick bonus added to Regen / Refresh spells cast on you.
* **Ionis**: haste and max HP / MP entries added (0 until the values are known).
* **`//ig lock`**: the display can't be dragged.
* **Cutscenes**: the display hides while you're in one (`//ig cutscene` toggles).
* **Hit % card** (`hit`, melee group): BG-Wiki hit rate against your target; evasion set with `//ig eva <n>` per monster name, level from /check (`data/<name>_mobs.lua`).
* **Weapon swaps**: update on the equip packet (0x050) and recalculate skill in gear at once.
* **Pet DT**: the luopan's innate -50% is added on GEO (BG-Wiki), like the wyvern's -40% on DRG.

## v1.30 – commands cleaned up

* All commands are in one list in the new `Commands.lua` (names, usage, help, code); `//ig help` is made from it: `//ig help` lists topics, `//ig help <topic|command>` the details.
* Toggles take on / off (`//ig lock on`, `//ig show da off`, `//ig ugs off`, `//ig dnc on`, `//ig debug off`...); number commands show the current value when typed without one (`//ig stp`, `//ig rank`, `//ig regen`, `//ig brd`...).
* `//ig hide <card|group>` turns one off (`//ig hide` alone still hides everything); `//ig show all` / `//ig hide all`. A card's name alone toggles it (`//ig da`).
* `//ig cards` lists the main cards too. New: `//ig settings` (everything in one place), `//ig manual [clear]` (the numbers added by hand), `//ig wstp save|clear`, `//ig cor msgs [on|off]`.
* Unknown commands say "Did you mean ...?" instead of printing the whole help.
* Fixed: `//ig brd`, `cor`, `geo`, `save`, `delete` with nothing after them crashed; every bard added with `brd add` shared one settings table (changing one changed all); `geo add` saved the bonus as text; help showed `//gs stp` instead of `//ig stp`; typos ("maunal", "Duel Wield"); the leftover `//ig test` command is gone.
* Every chat message now reads `[InfoGear] ...`.

## v1.31 – comments everywhere, two fixes

* **Comments** in every file: each file starts with what it does and how it fits in, and every function, table and tricky block says what it is for. The code itself is unchanged (checked token by token against 1.30, comments ignored); a few old comments that had gone out of date are corrected (cards 31-63, how UGS is placed, the extra cards now counting job traits).
* **Fix:** after a weapon change, weapon skill could be taken off twice (the skills packet and the weapon-change refresh both worked on the game's own skill table), so Acc / Att could stay too low until the next skills packet. Skill without gear is now worked out on a copy.
* **Fix:** Ionis's Accuracy +20 was counted twice in Adoulin (the buff code and res/Field_Buffs.lua). It's now only in the buff code (with Ranged Accuracy +20 and its 3% haste); Field_Buffs adds the Evasion +20.

## v1.32 – update check

* **Update check:** a few seconds after you log in, InfoGear reads the version on GitHub
  (github.com/Valdimar/InfoGear) once and says in chat when a newer one is out. It stays quiet if
  GitHub can't be reached. The code is in the new `update_check.lua`.

## v1.33 – update check always reports

* **Update check** now always says in chat what it found when the addon loads: up to date, UPDATE AVAILABLE
  (in a different colour), newer than GitHub (not released yet), or couldn't check (no HTTPS support / GitHub
  didn't answer). Before, it only spoke up when GitHub had a newer version.
