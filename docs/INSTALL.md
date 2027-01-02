# Installing Epilogue VI

- [Before you start](#before-you-start)
- [Windows](#windows)
- [Linux: PengVIn](#linux-pengvin)
- [Linux: other native runners](#linux-other-native-runners)
- [Linux: Windows runners through Proton or Wine](#linux-windows-runners-through-proton-or-wine)
- [Optional: the library](#optional-the-library)
- [Check that it works](#check-that-it-works)
- [Updating](#updating)
- [Getting a save back to normal](#getting-a-save-back-to-normal)
- [Moving a save between Windows and Linux](#moving-a-save-between-windows-and-linux)
- [Removing the mod](#removing-the-mod)
- [Troubleshooting](#troubleshooting)
- [Reporting a problem](../README.md#reporting-a-problem)

Epilogue VI is one file, `epilogue_vi.luau` (as a single download with the version in its name). A second script, in the ZIP's `scripts` folder beside it, is only for [the experimental feature](../README.md#an-experimental-feature-at-key-lento-spoiler), which is off by default, and goes into the same folder. That feature comes only with the ZIP and with PengVIn's package, not with the single script file. There is also a small [library](#optional-the-library) you can add if
you like. It runs inside **VISE**, so VISE has to be installed first. PengVIn on Linux
and Tequila on Windows 11 have been tested. The steps for the other launchers follow VISE's own guide; if something differs on yours, please
open an issue.

<details>
<summary>⚠️ <b>Spoiler: what the second script is for</b> (click to show)</summary>

A second one, `epilogue_vi_tomas.luau`, is only for [Tomas at Key Lento](../README.md#an-experimental-feature-at-key-lento-spoiler) and goes into the same folder. He is experimental: it works only at Key Lento, only with Lucia, and only after you turn on his switch, which is off by default. When Key Lento becomes your home and his switch is still off, the mod asks once in that savegame. You live there already? Turn on his switch in the menu. Expect glitchy animations until further work and patches are done: he can sit low in her arm and pass through it. Tomas comes only with the ZIP and with PengVIn's package, not with the single script file.

</details>

## Before you start

1. **Check your game version.** It has to be **1.0.2.1**. The mod relies on the inner parts of that exact version.
2. **Back up your saves.** Close the game and copy your whole save folder somewhere safe. Launchers keep it in different
   places; look in your launcher's settings if you don't know where.
3. **Download Epilogue VI.** Get `EpilogueVI-x.y.z.zip` from this repository's **Releases** page, not the
   "Source code" archive. Unzip it. You need `scripts/epilogue_vi.luau` from the folder inside.

With the mod manager **aVIary**: since 0.5.5 it places both scripts and the library for Windows.

## Windows

### 1. Install VISE

Skip this if VISE Menu already opens in your game.

1. On [VISE's releases page](https://github.com/letilav0/VISE/releases), download
   `VISE-Runner-Bundle-<version>-windows-x64.zip`.
2. Extract the **whole** ZIP.
3. Double-click `Install-VISE.cmd` and follow it. Choose an option that includes **VISE Menu**, because Epilogue VI's
   settings are in it.
4. Start the game once, then close it. A file named `vise.log` should now be next to your runner's `.exe`.

Some launchers can do this for you: **VODKA** 0.7.0 and newer under **Mods → VISE**, and **Ignition** in its **Mods** tab.

### 2. Find your runner's folder

It is the folder with the `.exe` that runs the game, which isn't always the launcher's folder. After step 1 it holds
`vise_core.dll`, `vise.ini` and a `scripts` folder.

| Launcher or runner | Folder |
| --- | --- |
| VODKA | the folder with `vodka.exe` |
| Tequila | the folder with `tequila.exe` (not `native\`) |
| LarpCity, CNF-Larp, Larp | `Larp\bin\`, next to `larp.exe` |
| DILIH, Jaxe, Sousa, MiniXS | the folder with the runner's `.exe`, often `bin\` |
| Aura | `AURA\engine\`, next to `aura.exe` |
| LARPSLOP | `LARPSLOP\`, next to `larp.exe` |
| Vesper | `vesper\`, next to `vesper.exe` |
| ReVIctory, VIctory | the folder with `revictory.exe` or `victory.exe` |
| AmericasLauncher | `%LOCALAPPDATA%\AmericasLauncher\sources\<runner>\`, or your own runners folder |
| Coroq, Kelvaroq | uses a VISE package of its own (`VISE-Kelvaroq-...`); see [VISE's guide](https://github.com/letilav0/VISE) |

### 3. Add Epilogue VI

1. Close the game.
2. Copy both files from the ZIP's `scripts` folder, `epilogue_vi.luau` and the second script, into the `scripts` folder there. The result looks like this:

   ```text
   <runner folder>\
   ├── larp.exe              (or your runner's .exe)
   ├── vise_core.dll
   ├── vise.ini
   ├── vise.log
   └── scripts\
       ├── epilogue_vi.luau        <- here
       ├── (the second script)      <- and here
       └── lib\                    (belongs to VISE, leave it as it is)
   ```

3. Start the game and go on with [Check that it works](#check-that-it-works).

**VODKA:** VISE scripts don't go into the folder of the **Native mods** switch. That is a separate loader.

## Linux: PengVIn

This is the setup we have tested the most.

### 1. Install VISE

1. Open PengVIn's launcher and go to **Mods**.
2. Install **VISE** from the catalog and switch it **on**.
3. Start the game once, then close it. VISE makes its folders at the first start.

Use the VISE from PengVIn's catalog. The Linux and Windows bundles from VISE's own page are for other setups, and PengVIn
refuses their `.so` files.

### 2. Add Epilogue VI

1. Find your PengVIn mods folder. Unless you changed it in the settings, it is `~/.local/share/pengvin/mods`.
2. Copy both files from the ZIP's `scripts` folder, `epilogue_vi.luau` and the second script, into `.pengvin/data/vise/user-scripts/` in that folder. `.pengvin` starts with a dot, so
   file managers hide it; **Ctrl+H** shows it in most of them. Or run this in the folder where you unzipped the mod:

   ```bash
   cp scripts/epilogue_vi*.luau ~/.local/share/pengvin/mods/.pengvin/data/vise/user-scripts/
   ```

3. Start the game and go on with [Check that it works](#check-that-it-works).

Two folders look right but aren't: every VISE update replaces `mods/vise/scripts/`, and VISE empties
`.pengvin/data/vise/scripts/` at every start.

### Or: the package from PengVIn's mod catalog

If Epilogue VI is in the launcher's mod catalog, you can install it there instead of copying the files. Use **one** of the
two ways, not both: delete the copied files from `user-scripts` first.

## Linux: other native runners

1. Download `VISE-Linux-Runner-Bundle-<version>-linux-x64.tar.gz` from
   [VISE's releases page](https://github.com/letilav0/VISE/releases) and extract it.
2. Install it into the folder of your runner:

   ```bash
   ./Install-VISE.sh --install /path/to/runner
   ```

3. Copy the mod:

   ```bash
   cp scripts/epilogue_vi*.luau /path/to/runner/scripts/
   ```

4. Start the game with the `run-with-vise.sh` that VISE's installer put next to your runner.

## Linux: Windows runners through Proton or Wine

1. Install VISE's **Windows** bundle into your runner's folder, as described under [Windows](#windows).
2. Copy both files from the ZIP's `scripts` folder, `epilogue_vi.luau` and the second script, into the `scripts` folder there.
3. Wine has to load VISE's `xinput1_4.dll`. For a game started from Steam, set these launch options:

   ```text
   WINEDLLOVERRIDES="xinput1_4=n,b" %command%
   ```

   If you already use `WINEDLLOVERRIDES`, keep it and add `;xinput1_4=n,b` at its end.

## Optional: the library

Nothing more is needed. If you want **Extended Home Life**, the game's own, livelier routine for your partner at home, all of **True Canon Endings**, or to start at your home after loading and switching character, add the ready-made file for
your system. It is in the ZIP's `optional` folder.

1. Close the game.
2. Copy **one** file into VISE's `plugins` folder:

   | Your setup | File | Folder |
   | --- | --- | --- |
   | Windows | `epilogue_vi_home.asi` | `plugins\` next to `vise_core.dll` |
   | A Windows runner through Proton or Wine | `epilogue_vi_home.asi` | the same |
   | A native Linux runner | `epilogue_vi_home.so` | `plugins/` in your runner's folder |
   | PengVIn, script copied by hand | `epilogue_vi_home.so` | `mods/vise/plugins/` in `~/.local/share/pengvin`. Make the folder if it isn't there |
   | PengVIn, package from the mod catalog | none | It is built in |

3. Start the game. The switch is **Extended Home Life** on the mod's menu page, and it is on from the start.

[`library/README.md`](../library/README.md) lists what is different with and without it, and shows how to build it yourself.

## Check that it works

1. Start the game and **load your save**.
2. Open VISE Menu:

   | | |
   | --- | --- |
   | Keyboard | **Insert** (or **F4**, on older VISE installs) |
   | Controller | **RB + D-pad left** (PlayStation: **R1 + D-pad left**) |

3. Go to **Extensions & Custom Menus → Epilogue VI**. If the page is there, the mod runs.

`vise.log` should also have a line `epilogue_vi: ready` with the version, and with the library also `epilogue_vi: library: ready`. The log is next to your runner's `.exe`; on
PengVIn it is `.pengvin/logs/vise.log` in your mods folder.

What happens next depends on your save:

- **Story not finished:** nothing, until it is.
- **Story finished before you installed the mod:** walk a few steps, and the mod asks its two questions. If nothing
  happens within a minute, choose **Start the epilogue now** on the mod's page.

## Updating

1. Close the game.
2. Replace `epilogue_vi.luau` and the second script beside it with the new ones from the ZIP's `scripts` folder. Before 0.5.5 there was no second file; put it beside the first.
3. If you use the library, replace `epilogue_vi_home.asi` or `epilogue_vi_home.so` in the `plugins` folder too. Script and library belong together: use
   both from the same ZIP.
4. Start the game and look at the version at the top of the mod's menu page.

Your settings and savegames stay as they are. There's no need to switch the mod off first.

Keep only **one** copy of each script in the folder: VISE runs every script it finds there, so two versions would run at the same time.

**If you downloaded the single script**, it has the version in its name, for example `epilogue_vi-0.5.5+hotfix1.luau`. Rename it to
`epilogue_vi.luau` when you put it in the folder. It then replaces the old version, and your switches stay as they were. If you
keep the numbered name, delete the old file and check the switches on the mod's page: VISE keeps them under the file's
name, so they start from their defaults.

**On PengVIn**, update the package in the launcher's **Mods** page. If you copied the script and the library by hand, a VISE update can empty the `plugins`
folder; copy the library again then.

**From 0.5.5 to 0.5.5+hotfix1:** replace both scripts and the library. You don't have to load and save each savegame again. On Windows, the missing deed of a home you already live in comes by itself after loading.

**From an older version to 0.5.5:**

- Replace the library too, it belongs to the script. It comes ready-made in the ZIP. If you build your own, `talk.inc` is needed as well.
- **Load each savegame once and save it.** Saves from 0.5.3 or older have the home you picked written into them as open. After that, the homes in the save are
  the story's own, and it is right even without the mod.

### Updating from 0.5.3 or older: turning on the new features

Nothing new switches itself on when you update: **True Canon Endings** and the experimental feature are off until you turn them on. The questions after the ending don't come
again in a savegame where you have answered them, so use the mod's menu: **VISE Menu → Extensions & Custom Menus → Epilogue VI**.

**True Canon Endings** (for finished stories only)

1. Replace the [library](#optional-the-library) too, or add it: the option needs it for all of it. With only the script, just a part works.
2. Load a savegame with a finished story and choose **Set your ending**. A spoiler warning comes first. Your answer switches **True Canon Endings** on.
3. The switch counts for all your savegames. The ending itself is set for each savegame, so do step 2 in each.

To undo it, turn **True Canon Endings** off in the menu: what it changed goes back. Only money paid for Key Lento stays spent.

<details>
<summary>⚠️ <b>Spoiler: turning on the experimental feature</b> (click to show)</summary>

**Tomas** (experimental: only at Key Lento, only with Lucia, and only after you turn on his switch; expect glitchy animations until further work and patches are done)

1. Put `epilogue_vi_tomas.luau` from the ZIP beside `epilogue_vi.luau`. PengVIn's package has it already.
2. Turn on **Tomas at Key Lento (experimental)** in the menu, and **Feeding** if Lucia should be able to give him the bottle.
3. Key Lento has to be rebuilt. If it isn't yet, pick it with **Choose your home**.
4. Playing Lucia, stand at the crib and face it: **PICK UP**. Back at the crib: **LAY DOWN**.

To undo it, turn his switch off.

</details>

**The library:** replace the old file with the new one. Starting at your home after loading needs it. That Key Lento is whole when the picture comes needs only the script.

## Getting a save back to normal

The mod can be undone, save by save, with its own switch. Do this before you remove it, before you change to another
safehouse mod, and before you use a story or savegame tool.

1. **Load the save** you want back to normal.
2. Set **Epilogue** to **Off** on the mod's page.
3. Wait for the message *"Switched off: the last main missions are back on the map. The game saves within a minute."* If you went back to the days after VCIA
   Takedown, it says *"the story's next mission is back on the map"* instead.
4. **Only if you went back to the days after VCIA Takedown:** walk a few steps. The mod asks where your story should stand
   now. Pick **At the ending, as before** to get the finale back, or **Here** to play the last missions again.
5. **Give it a minute.** The mod asks the game for an autosave, and the game waits until its last one is a minute old. You can
   also save yourself.
6. The epilogue ran in other saves too? Leave the switch off, and do the same with each of them.

The save then stands where the story left it: the finale on the map, the Penthouse as your only safehouse, and every garage
you bought.

A save you never loaded with the mod is not changed by it. If you kept a copy of your save folder, putting that copy back
undoes everything at once, along with what you played since.

| What the mod changed | After switching off and saving |
| --- | --- |
| The last main missions | Back on the map and in the mission list |
| Homes the mod opened | Closed again. In saves written with 0.5.5 or newer they never were open |
| Homes the story had open | Open again |
| House icons on the map | As the story had them |
| Key Lento and the motel | Look as the story left them |
| Your partner living at Key Lento, the motel or Bayside | Lives as the story has it again |
| The furniture at Bayside | Boobie's again, at the latest after the next load |
| Cars you left at your home | Your own cars are the game's, so they stay; after a load the game parks them as it always did. Street cars are no longer rebuilt. The mod's list stays in the save and does nothing without it |
| Deeds of the homes you were given | **Stay** in the save as a note that you once owned them: the game refuses to delete them. The homes are closed all the same. Going back to the ending from the days after VCIA Takedown clears the deeds too |
| Homes you bought in Homestead | Not touched. Homestead keeps them in a file of its own |
| True Canon Endings | What it changed goes back, also when you switch only this option off. Your answer stays noted, and money paid for Key Lento stays spent |
| Money paid for Key Lento | **Stays** spent |
| Which home you had picked | Stays noted. Switch the epilogue on again and you live there again, without paying twice |
| The way back to the days after VCIA Takedown | Your choice: back at the ending with your money, or on from there with the last missions still to play |

## Moving a save between Windows and Linux

The mod keeps its notes inside the savegame: your home, the rebuilt Key Lento, the cars you left at home. PengVIn stores them under another name than
VISE does on Windows, so after a move the mod doesn't find them. Nothing in the story is lost, but the mod starts fresh.

**The easy way:** let it, and answer its questions again. If you had paid for Key Lento, switch on **Free Key Lento rebuild** first. Cars left at home
are not remembered.

**To keep the notes, rename them by hand.** This is for people who are at home in a hex editor. Work on a copy, with the game closed.

| | Name |
| --- | --- |
| PengVIn | `~pengvin/mods/vise/Epilogue VI` |
| Windows (Tequila) | `Epilogue VI` |

1. In the save folder, look for the files called `manifest` that contain one of these names. The numbered files beside it (`0`, `1`, `2`, ...) hold the data.
2. A `manifest` is a list of names. Each has its length in bytes before it, as a 4-byte number with the lowest byte first. The first two names are the save's own.
   After them comes one name for each numbered file, in order: the third name belongs to file `0`.
3. Change every name that starts as in the table to the other form, and its length with it. Leave the rest of the name as it is.
4. The names of the numbered files are in alphabetical order (by byte value, so capital letters come before `~`). Put them in order again, and rename the
   numbered files so that each keeps its own data.
5. Load the save. `vise.log` should say `Epilogue VI read late from ...: found`, and no question comes up.

PengVIn to Windows was tested in the game this way. From Windows to PengVIn the steps are the same backwards, but nobody has loaded such a save yet.

## Removing the mod

1. Get every save the epilogue ran in back to normal, as above, and save. Do this first: without the mod nothing can switch it off any more.
2. Close the game.
3. Delete the files below. **Always remove the library together with the scripts.** Without the script it still does one thing: the first save you load after
   starting the game can begin at the home you had picked.

**If you copied the files by hand:**

| File | Where | What it is |
| --- | --- | --- |
| `epilogue_vi.luau`, or the name of the single download, such as `epilogue_vi-0.5.5+hotfix1.luau`, if you kept it | VISE's `scripts` folder; on PengVIn `.pengvin/data/vise/user-scripts/` in your mods folder | The mod |
| The second script beside it (both file names start with `epilogue_vi`) | The same folder | The experimental feature |
| `epilogue_vi_home.asi` or `epilogue_vi_home.so` | VISE's `plugins` folder; on PengVIn `mods/vise/plugins/` | The library, if you added it |
| `epilogue_vi_home.off` | Beside the library | Made by the library while the mod is switched off, so after step 1 it is there. It is empty |
| `epilogue_vi.json` (or the numbered name of the single download with `.json`) | `.data` inside VISE's `scripts` folder; on PengVIn `.pengvin/data/vise/scripts/.data/` in your mods folder. Folders with a dot can be hidden | The mod's settings, kept by VISE. If you leave it and install the mod again one day, it starts with the old switches, so switched off |
| Files that begin with `epilogue_vi_home` in `plugins/.vise-hot/`, if that folder is there | In VISE's `plugins` folder | Copies of the library made by VISE, which also clears them itself |

<details>
<summary>⚠️ <b>Spoiler: the second script's file name</b> (click to show)</summary>

| File | Where | What it is |
| --- | --- | --- |
| `epilogue_vi_tomas.luau` | The same folder | Tomas |

</details>

On PengVIn, VISE also keeps working copies of the scripts in `.pengvin/data/vise/scripts/`. It clears them at the next start.

**If you installed PengVIn's package:** remove it in the launcher's **Mods** page, or delete the folder `epilogue-vi` in your mods folder. The library and its
`epilogue_vi_home.off` are in that folder. PengVIn keeps a few things of every mod; delete those of `epilogue-vi`, if they are there:

| In your mods folder | What it is |
| --- | --- |
| `.pengvin/settings/epilogue-vi.toml` and `.pengvin/config/epilogue-vi.toml` | The switches on PengVIn's settings page |
| `.pengvin/data/epilogue-vi/` | An empty folder |
| `.pengvin/logs/epilogue-vi.log` | A log |
| `.pengvin/data/vise/scripts/.data/epilogue_vi.json` | The mod's settings, kept by VISE |

**What is not a file of its own:** the mod's notes inside your savegames (your home, the rebuilt Key Lento, the cars you left at home). They do nothing without
the mod, and a save made with an earlier test build of 0.5.5 loaded fine without it. Old lines in `vise.log`, and one line with the name in PengVIn's list of mods,
`.pengvin/state.toml`, do nothing either.

After these steps no file of Epilogue VI is left in the game's folders.

**Already deleted it?** Your save still loads, and the game puts the finale back on offer by itself.

- **Saved with 0.5.5 or newer:** the homes in it are the story's own. In our test, with an earlier test build of 0.5.5, such a save had its homes, its missions and both characters as the game has them.
- **Saved with 0.5.3 or older:** the homes stay as they were, and the finale's entry in the mission list may not be complete. To put that right, install the mod
  again, switch **Epilogue** off, save, and then delete it.

Switching the script off under **VISE Menu → Luau Scripts**, or deleting the file while the game runs, puts the loaded save
back as well. Only the question from step 4 can't be asked then, so use the mod's own **Epilogue** switch if you went back to
the days after VCIA Takedown.

## Troubleshooting

| What you see | What to do |
| --- | --- |
| VISE Menu doesn't open | VISE itself isn't running. Look for `vise.log`. If there is none, repeat the VISE step for your launcher. |
| The menu opens, but there is no Epilogue VI page | The file is in the wrong folder, or its name doesn't end in `.luau`. Windows may hide a second ending, as in `epilogue_vi.luau.txt`. |
| `vise.log` shows an error with `epilogue_vi` | Check that VISE is 1.2.0 or newer and the game is 1.0.2.1. If both are right, please open an issue with the log. |
| The story is over, but nothing happens | Walk a few steps; the mod waits for that. If it still stays quiet after a minute, use **Start the epilogue now**. |
| "This savegame has not reached the finale yet" | **Start the epilogue now** is only for finished stories. For free roam before that, use **Start after VCIA Takedown**. |
| **Choose your home** only says "This is set when the mod is activated on your save." | The epilogue doesn't run on this save yet. Until it does, your homes are the story's. |
| The mod asks something, but there is no list to pick from | The game's idle camera is running. Move a stick, and the list is there. |
| With the list of **Set your ending** open, the D-pad also moves the mod's menu behind it | Close VISE Menu first, then answer. |
| "Not during a mission" | Finish or leave the mission, then try again. |
| Key Lento is still burned down | Choose it as your home first. It is put back when you come near, and only while the epilogue runs. |
| "Your bank account does not hold that much" | The $75,000 come from the **bank**, not from the cash you carry. Pay some in, or switch on **Free Key Lento rebuild**. |
| An elevator at the Y Hotel or a safehouse door doesn't react | Update to 0.5.2 or newer; older versions left them locked. The home has to be the one you picked, or **All safehouses** has to be on. |
| The Penthouse isn't in the elevator's list | Use the Penthouse's own pair of elevators, about 25 metres south of the public pair in the lobby. The public one ends at the amenities. Before 0.5.2 the Penthouse floors were locked. |
| Lucia has a list of times at Key Lento instead of the game's bed menu, or a white blanket | The game's menu needs the library: it isn't there, or it is older than the script. If it is there, go away from the house once and come back. |
| They talk about the Penthouse at another home | Update to 0.5.3. If you use the library, it has to be from the same version as the script. |
| You moved a save between Windows and PengVIn, and the mod asks its questions again | The mod's notes have another name there. See [Moving a save between Windows and Linux](#moving-a-save-between-windows-and-linux). |
| The pause menu opens, but takes no presses | Restart the game, and update to 0.5.5 or newer: in older versions two messages of the mod could come up at the same moment, which can cause this. If it happens with 0.5.5, please open an issue and name your other mods. |
| Key Lento is rebuilt, but still has a tarp on the roof | Update to 0.5.5 or newer. |
| The other character starts at the Penthouse when you switch | That needs the library of 0.5.5 or newer. If you switch back after a short while, they are where you left them, as the game has it. |
| Two house icons at Key Lento | Another mod handles the house too. See [Compatibility](COMPATIBILITY.md). |
| The game doesn't go back to the days after VCIA Takedown | Walk a few steps; the game waits for that. If it still doesn't arrive after about three minutes, load the save you made before. |
| Bed, wardrobe and fridge offer nothing at your home (Windows) | Update to 0.5.5+hotfix1: older versions could not give you the home's deed there. The bed offers REST in the afternoon or evening, not right after sleeping. |
| Two text boxes of the mod come in turn without end | Update to 0.5.5+hotfix1. |
| "Epilogue VI can't show its questions here" | VISE could not set the texts of the answers. Choose with the rows **Home: ...** in the mod's menu instead. If another mod has used up VISE's text labels, this can help: in `vise.ini` under `[vise]`, set `text_label_max_overrides = 4096` and `text_label_store_kib = 2048`, then start the game again. |
| "a part of the mod stopped after an error" | The rest goes on, and the part is back after the next start of the game. Please open an issue with `vise.log`: the line with `is off for this game start` names the part. |
| The bedroom at Key Lento has bare walls | Update to 0.5.5+hotfix1, or go away from the house and come back. |

<details>
<summary>⚠️ <b>Spoiler: a home that is missing from the list</b> (click to show)</summary>

| What you see | What to do |
| --- | --- |
| The Penthouse is not in the list of homes | **True Canon Endings** is on. That is on purpose: see [the page with spoilers](SPOILERS-True-Canon-Endings.md). |

</details>

<details>
<summary>⚠️ <b>Spoiler: something under the porch stairs of Key Lento</b> (click to show)</summary>

| What you see | What to do |
| --- | --- |
| A snake under the porch stairs of Key Lento | Update to 0.5.5+hotfix1. She belongs to the burned house; yours is in her tank inside. |

</details>

<details>
<summary>⚠️ <b>Spoiler: help with the experimental feature</b> (click to show)</summary>

| What you see | What to do |
| --- | --- |
| Tomas isn't there | He is experimental, and there only after you turn on **Tomas at Key Lento (experimental)**. Key Lento has to be rebuilt, and only Lucia can pick him up. Glitchy animations are to be expected until further work and patches are done. With **True Canon Endings** on he is there only where it fits your ending. |
| Tomas sits low in Lucia's arm, passes through it or moves oddly | Known. He is experimental, and glitchy animations are to be expected until further work and patches are done. |
| "Tomas comes with the full download (the ZIP), not with the single script file. Put its epilogue_vi_tomas.luau beside epilogue_vi.luau." | Copy `epilogue_vi_tomas.luau` from the ZIP's `scripts` folder into the folder where `epilogue_vi.luau` is. |

</details>
