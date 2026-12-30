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
- [Removing the mod](#removing-the-mod)
- [Troubleshooting](#troubleshooting)

Epilogue VI is a single file, `epilogue_vi.luau` (on mod sites with the version in its name). It runs inside **VISE**, so VISE has to be installed first. Only PengVIn
has been tested so far. The steps for the other launchers follow VISE's own guide; if something differs on yours, please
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

This is the setup the mod was tested on.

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

Nothing more is needed. If you want the game's own, livelier routine for your partner at home, you can build a small library for
Windows or Linux from one file: see [`library/README.md`](../library/README.md) in the ZIP. PengVIn's package has it built in.

## Check that it works

1. Start the game and **load your save**.
2. Open VISE Menu:

   | | |
   | --- | --- |
   | Keyboard | **Insert** (or **F4**, on older VISE installs) |
   | Controller | **RB + D-pad left** (PlayStation: **R1 + D-pad left**) |

3. Go to **Extensions & Custom Menus → Epilogue VI**. If the page is there, the mod runs.

`vise.log` should also have a line `epilogue_vi: ready` with the version. The log is next to your runner's `.exe`; on
PengVIn it is `.pengvin/logs/vise.log` in your mods folder.

What happens next depends on your save:

- **Story not finished:** nothing, until it is.
- **Story finished before you installed the mod:** walk a few steps, and the mod asks its two questions. If nothing
  happens within a minute, choose **Start the epilogue now** on the mod's page.

## Updating

1. Close the game.
2. Replace `epilogue_vi.luau` with the new one.

Your settings and savegames stay as they are. There's no need to switch the mod off first.

Keep only **one** copy in the folder: VISE runs every script it finds there, so two versions would run at the same time.

**From a mod site such as Viper**, the file has the version in its name, for example `epilogue_vi-0.5.0.luau`. Rename it to
`epilogue_vi.luau` when you put it in the folder. It then replaces the old version, and your switches stay as they were. If you
keep the numbered name, delete the old file and check the three switches on the mod's page: VISE keeps them under the file's
name, so they start from their defaults.

## Getting a save back to normal

The mod can be undone, save by save, with its own switch. Do this before you remove it, before you change to another
safehouse mod, and before you use a story or savegame tool.

1. **Load the save** you want back to normal.
2. Set **Epilogue** to **Off** on the mod's page.
3. Wait for the message *"Switched off: the last main missions are back on the map."*
4. **Save the game** in the same slot.
5. The epilogue ran in other saves too? Leave the switch off, and do the same with each of them.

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
| Deeds of the homes you were given | **Stay** in the inventory. They do no harm, but the game may keep showing those homes on the map |
| Money paid for Key Lento | **Stays** spent |
| Which home you had picked | Stays noted. Switch the epilogue on again and you live there again, without paying twice |
| The way back to the days after VCIA Takedown | **Cannot be undone.** The story really stands there. Only a save from before brings the ending back |

## Removing the mod

1. Get every save the epilogue ran in back to normal, as above.
2. Close the game and delete `epilogue_vi.luau`.

**Already deleted it?** Your save should still load. In our test, the game put the finale back on offer by itself, but its
entry in the mission list was not complete, and the homes stayed as they were. To put that right, install the mod again,
switch **Epilogue** off, save, and then delete it.

Switching the script off under **VISE Menu → Luau Scripts** counts as deleting it. Use the mod's own **Epilogue** switch
first.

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
| Two house icons at Key Lento | Another mod handles the house too. See [Compatibility](COMPATIBILITY.md). |
| The game doesn't go back to the days after VCIA Takedown | Walk a few steps; the game waits for that. If it still doesn't arrive after about three minutes, load the save you made before. |
