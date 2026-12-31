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

Epilogue VI is a single file, `epilogue_vi.luau` (on mod sites with the version in its name), plus a small [library](#optional-the-library) you can add if
you like. It runs inside **VISE**, so VISE has to be installed first. PengVIn on Linux
and Tequila on Windows 11 have been tested. The steps for the other launchers follow VISE's own guide; if something differs on yours, please
open an issue.

## Before you start

1. **Check your game version.** It has to be **1.0.2.1**. The mod relies on the inner parts of that exact version.
2. **Back up your saves.** Close the game and copy your whole save folder somewhere safe. Launchers keep it in different
   places; look in your launcher's settings if you don't know where.
3. **Download Epilogue VI.** Get `EpilogueVI-x.y.z.zip` from this repository's **Releases** page, not the
   "Source code" archive. Unzip it. You need `scripts/epilogue_vi.luau` from the folder inside.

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
2. Copy `epilogue_vi.luau` into the `scripts` folder there. The result looks like this:

   ```text
   <runner folder>\
   ├── larp.exe              (or your runner's .exe)
   ├── vise_core.dll
   ├── vise.ini
   ├── vise.log
   └── scripts\
       ├── epilogue_vi.luau  <- here
       └── lib\              (belongs to VISE, leave it as it is)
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
2. Copy `epilogue_vi.luau` into `.pengvin/data/vise/user-scripts/` in that folder. `.pengvin` starts with a dot, so
   file managers hide it; **Ctrl+H** shows it in most of them. Or run this in the folder where you unzipped the mod:

   ```bash
   cp scripts/epilogue_vi.luau ~/.local/share/pengvin/mods/.pengvin/data/vise/user-scripts/
   ```

3. Start the game and go on with [Check that it works](#check-that-it-works).

Two folders look right but aren't: every VISE update replaces `mods/vise/scripts/`, and VISE empties
`.pengvin/data/vise/scripts/` at every start.

### Or: the package from PengVIn's mod catalog

If Epilogue VI is in the launcher's mod catalog, you can install it there instead of copying the file. Use **one** of the
two ways, not both: delete the copied file from `user-scripts` first.

## Linux: other native runners

1. Download `VISE-Linux-Runner-Bundle-<version>-linux-x64.tar.gz` from
   [VISE's releases page](https://github.com/letilav0/VISE/releases) and extract it.
2. Install it into the folder of your runner:

   ```bash
   ./Install-VISE.sh --install /path/to/runner
   ```

3. Copy the mod:

   ```bash
   cp scripts/epilogue_vi.luau /path/to/runner/scripts/
   ```

4. Start the game with the `run-with-vise.sh` that VISE's installer put next to your runner.

## Linux: Windows runners through Proton or Wine

1. Install VISE's **Windows** bundle into your runner's folder, as described under [Windows](#windows).
2. Copy `epilogue_vi.luau` into the `scripts` folder there.
3. Wine has to load VISE's `xinput1_4.dll`. For a game started from Steam, set these launch options:

   ```text
   WINEDLLOVERRIDES="xinput1_4=n,b" %command%
   ```

   If you already use `WINEDLLOVERRIDES`, keep it and add `;xinput1_4=n,b` at its end.

## Optional: the library

Nothing more is needed. If you want **Extended Home Life**, the game's own, livelier routine for your partner at home, add the ready-made file for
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
2. Replace `epilogue_vi.luau` with the new one.
3. If you use the library, replace `epilogue_vi_home.asi` or `epilogue_vi_home.so` in the `plugins` folder too. Script and library belong together: use
   both from the same ZIP.
4. Start the game and look at the version at the top of the mod's menu page.

Your settings and savegames stay as they are. There's no need to switch the mod off first.

Keep only **one** copy of the script in the folder: VISE runs every script it finds there, so two versions would run at the same time.

**From a mod site such as Viper**, the file has the version in its name, for example `epilogue_vi-0.5.3.luau`. Rename it to
`epilogue_vi.luau` when you put it in the folder. It then replaces the old version, and your switches stay as they were. If you
keep the numbered name, delete the old file and check the switches on the mod's page: VISE keeps them under the file's
name, so they start from their defaults.

**On PengVIn**, update the package in the launcher's **Mods** page. If you copied the script and the library by hand, a VISE update can empty the `plugins`
folder; copy the library again then.

**From an older version to 0.5.3:** replace the library too, it belongs to the script. It comes ready-made in the ZIP. If you build your own, `talk.inc` is needed as well.

## Getting a save back to normal

The mod can be undone, save by save, with its own switch. Do this before you remove it, before you change to another
safehouse mod, and before you use a story or savegame tool.

1. **Load the save** you want back to normal.
2. Set **Epilogue** to **Off** on the mod's page.
3. Wait for the message *"Switched off: the last main missions are back on the map."*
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
| Homes the mod opened | Closed again |
| Homes the story had open | Open again |
| House icons on the map | As the story had them |
| Key Lento and the motel | Look as the story left them |
| Your partner living at Key Lento, the motel or Bayside | Lives as the story has it again |
| The furniture at Bayside | Boobie's again, at the latest after the next load |
| Cars you left at your home | Your own cars are the game's, so they stay; after a load the game parks them as it always did. Street cars are no longer rebuilt. The mod's list stays in the save and does nothing without it |
| Deeds of the homes you were given | **Stay** in the save as a note that you once owned them: the game refuses to delete them. The homes are closed all the same. Going back to the ending from the days after VCIA Takedown clears the deeds too |
| Homes you bought in Homestead | Not touched. Homestead keeps them in a file of its own |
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

1. Get every save the epilogue ran in back to normal, as above.
2. Close the game and delete `epilogue_vi.luau`, and `epilogue_vi_home.asi` or `epilogue_vi_home.so` if you added it.

**Already deleted it?** Your save should still load. In our test, the game put the finale back on offer by itself, but its
entry in the mission list was not complete, and the homes stayed as they were. To put that right, install the mod again,
switch **Epilogue** off, save, and then delete it.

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
| "Not during a mission" | Finish or leave the mission, then try again. |
| Key Lento is still burned down | Choose it as your home first. It is put back when you come near, and only while the epilogue runs. |
| "Your bank account does not hold that much" | The $75,000 come from the **bank**, not from the cash you carry. Pay some in, or switch on **Free Key Lento rebuild**. |
| An elevator at the Y Hotel or a safehouse door doesn't react | Update to 0.5.2 or newer; older versions left them locked. The home has to be the one you picked, or **All safehouses** has to be on. |
| The Penthouse isn't in the elevator's list | Use the Penthouse's own pair of elevators, about 25 metres south of the public pair in the lobby. The public one ends at the amenities. Before 0.5.2 the Penthouse floors were locked. |
| Lucia has a list of times at Key Lento instead of the game's bed menu, or a white blanket | The game's menu needs the library: it isn't there, or it is older than the script. If it is there, go away from the house once and come back. |
| They talk about the Penthouse at another home | Update to 0.5.3. If you use the library, it has to be from the same version as the script. |
| You moved a save between Windows and PengVIn, and the mod asks its questions again | The mod's notes have another name there. See [Moving a save between Windows and Linux](#moving-a-save-between-windows-and-linux). |
| Two house icons at Key Lento | Another mod handles the house too. See [Compatibility](COMPATIBILITY.md). |
| The game doesn't go back to the days after VCIA Takedown | Walk a few steps; the game waits for that. If it still doesn't arrive after about three minutes, load the save you made before. |
