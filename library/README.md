# The optional library: your partner's full home life

Epilogue VI works without this. The script alone already has your partner living with you at Key Lento, the Starlet Motel and
Bayside: home in the evening, on the sofa, in the kitchen or at the railing, and in bed at night.

The game has a livelier routine of its own for each of these homes, the one you know from the story: your partner moves about
on their own, goes to bed by themselves, and has the menu when you hold the left trigger near them. The game only runs it in that home's own
chapter. Letting it run later takes a change in the game's memory, and a script can't make one. This small library can.

It makes a difference **when you play Jason**. When you play Lucia, the game gives Jason nothing to do in these homes, so there the
script's own version goes on as before.

**You build it yourself**, from the one file `epilogue_vi_home.cpp` in this folder. That takes a few minutes, once.

| | |
| --- | --- |
| PengVIn | You may not need this: Epilogue VI from the PengVIn community mods has it built in. If you use that one, stop here |
| Game | Version **1.0.2.1** only. On any other version the library leaves itself out |
| VISE | 1.2.0 or newer, already working, with `epilogue_vi.luau` in its `scripts` folder |

## What you need from VISE

One file, `vise.h`. Get it from [VISE's repository](https://github.com/letilav0/VISE), in `sdk/include/`, and put it in this folder, next to
`epilogue_vi_home.cpp`.

## Windows

1. Install the free [Build Tools for Visual Studio](https://visualstudio.microsoft.com/downloads/) (under **Tools for Visual Studio**) and tick
   **Desktop development with C++**. If you have Visual Studio with C++, you have them already.
2. In the Start menu, open **x64 Native Tools Command Prompt for VS**. It has to be the **x64** one.
3. Go to this folder and build:

   ```bat
   cd /d "C:\path\to\EpilogueVI\library"
   cl /std:c++17 /O2 /EHsc /MT /LD epilogue_vi_home.cpp /Fe:epilogue_vi_home.asi
   ```

4. Close the game and copy `epilogue_vi_home.asi` into the `plugins` folder next to `vise_core.dll`:

   ```text
   <runner folder>\
   ├── vise_core.dll
   ├── plugins\
   │   └── epilogue_vi_home.asi   <- here
   └── scripts\
       └── epilogue_vi.luau
   ```

The other files `cl` leaves behind (`.obj`, `.lib`, `.exp`) are not needed.

## Linux

1. Install a C++ compiler: `sudo pacman -S gcc` on Arch and CachyOS, `sudo apt install g++` on Debian, Ubuntu and Mint,
   `sudo dnf install gcc-c++` on Fedora.
2. In this folder, build:

   ```bash
   g++ -std=c++17 -O2 -shared -fPIC -fvisibility=hidden epilogue_vi_home.cpp -o epilogue_vi_home.so
   ```

3. Close the game and copy `epilogue_vi_home.so` into VISE's `plugins` folder:

   | | |
   | --- | --- |
   | PengVIn | `~/.local/share/pengvin/mods/vise/plugins/`. Make the folder if it isn't there. If the file is gone after a VISE update, copy it again |
   | Other native runners | `plugins/` in your runner's folder, where VISE's installer put its own files |

**A Windows runner through Proton or Wine** needs the Windows file, `epilogue_vi_home.asi`, not the `.so`.

## Check that it works

Start the game, load your save and go home. `vise.log` should have these lines:

```text
epilogue_vi: library: ready
epilogue_vi: library: home life at Bayside: on
epilogue_vi: library: "head out": leads past the crash
```

`vise.log` is next to your runner's `.exe`; on PengVIn it is `.pengvin/logs/vise.log` in your mods folder.

| Instead | What it means |
| --- | --- |
| No line with `library:` | VISE didn't load it. Check the folder and the file's ending, `.asi` on Windows and `.so` on Linux |
| `made for game version 1.0.2.1` | Your game is another version |
| `the routine of ... isn't there` | The game hasn't loaded it yet. After a few tries the script's own version takes over |
| `its script is there but not as expected` | The library couldn't make **Head out** safe, so it stopped. The script's own version takes over |
| `PengVIn's version of Epilogue VI is installed` | You have both. Remove this one |

## What has been tested

| | |
| --- | --- |
| Linux, on PengVIn with VISE 1.2.0 and 1.2.2 | Built with the command above and tried in the game at all three homes |
| Windows | It builds without errors against Microsoft's own files, but nobody has run it in the game yet. Please tell us how it goes |

## Good to know

- The switch is the same: **Partner at home** in VISE Menu. Off means the library puts everything back.
- It changes the game's memory only, never a file and never your savegame. What it changes is at the top of the `.cpp`.
- To remove it, close the game and delete the file from `plugins`.
- **Head out** in your partner's menu can be picked, but your partner stays at home for now.
