# The optional library: "Extended Home Life"

Epilogue VI works without this. With it, your partner has the game's own home life at Key Lento, the Starlet Motel and Bayside, the one
you know from the story. The game only runs it in each home's own chapter. Letting it run later takes a change in the game's memory, and a
script can't make one. This small library can.

It is the same on every launcher: Windows, Linux and the PengVIn package are all built from the one file `epilogue_vi_home.cpp`.

## With and without it

You are without it when the library isn't installed, or when it had to leave itself out (see [Check that it works](#check-that-it-works)).
**Extended Home Life** in the menu switches your partner's home life; the last three rows of the table stay with the library either way.

| At Key Lento, the motel and Bayside, whichever of the two you play | With the library | Script only |
| --- | --- | --- |
| Your partner lives with you there | Yes | Yes |
| When your partner is home | The game decides, as in the story | From 6 in the evening to 10 in the morning |
| What Lucia does | The game's own routine for each home | Goes round a handful of places: the counter, the sofa, the railing |
| What Jason does | The game keeps him at home but has little for him to do there, so the script gives him its places | The script's places |
| Going to bed | By the game's own routine | At Key Lento she walks to it; elsewhere your partner gets in while you aren't looking |
| Lucia's bed at Key Lento, with her own movements | The game's own prompt and menu, with the phone and the alarm | The mod's prompt and a list of times; a white blanket |
| Talk about another home or the last missions | Exchanged before a word is said, at every home but the Penthouse | The talk made for the Penthouse is cut off and exchanged |
| Loading a save too far from any place to wake up | The game wakes you up at your home | You are brought home while the picture is dark |
| **Head out** in the partner's menu: they come along with you | Yes | No |
| The **heart** in the menu, when your partner is in the mood for it | Yes | No |
| **Talk** in the menu | When your partner is out with you, and at some moments at home | Shown at some places, such as the counter |

Everything else is in the script and stays the same either way:

- The epilogue itself, choosing your home, the homes on the map, the switches and undoing it all
- Rebuilding Key Lento, Dolores and feeding her, the tidy motel, Bayside's furniture
- The homes' doors, and the elevators of the Y Hotel and the Penthouse
- Cars at home, and starting after VCIA Takedown

If you switch **Extended Home Life** off, nothing is lost: the library puts back what it changed, and the script takes over.

## Ready-made files

The ZIP has both files ready in the folder `optional`: `epilogue_vi_home.asi` for Windows, also through Proton or Wine, and
`epilogue_vi_home.so` for native Linux runners. When you update the mod, replace this file too: script and library belong together. Copy the one for your runner into VISE's `plugins` folder, as shown in the last step of
[Windows](#windows) or [Linux](#linux). The rest of this page is for building it yourself.

## What you need from VISE

Two files next to `epilogue_vi_home.cpp`: `talk.inc`, which is always there, and `vise.h`. In this repository that is there already. The ZIP doesn't have it: get it from
[VISE's repository](https://github.com/letilav0/VISE), in `sdk/include/`.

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

Start the game, load your save and go home. `vise.log` should have these lines, among others:

```text
epilogue_vi: library: ready
epilogue_vi: library: home life at Bayside: on
epilogue_vi: library: waking up: ready
epilogue_vi: library: talk at home 1: ready
epilogue_vi: library: "head out": leads past the crash
epilogue_vi: library: "head out": the home lets your partner go
```

`vise.log` is next to your runner's `.exe`; on PengVIn it is `.pengvin/logs/vise.log` in your mods folder.

| Instead | What it means |
| --- | --- |
| No line with `library:` | VISE didn't load it. Check the folder and the file's ending, `.asi` on Windows and `.so` on Linux |
| `made for game version 1.0.2.1` | Your game is another version |
| `the routine of ... isn't there` | The game hasn't loaded it yet. After a few tries the script's own version takes over |
| `its script is there but not as expected` | The library couldn't make **Head out** safe, so it stopped. The script's own version takes over |
| `another one is installed and does this already` | You have it twice, for example with PengVIn's package, which has it built in. Remove this file |

## What has been tested

| | |
| --- | --- |
| 0.5.3 on Linux, on PengVIn with VISE 1.2.0 | Waking up at Key Lento; talk at Key Lento as Jason and at the motel as Lucia; Lucia's bed: the game's prompt and menu, getting in, getting up, sleeping and waking up; the motel's bed stays the game's own. Not tried: being woken by the alarm |
| Linux, on PengVIn with VISE 1.2.0 and 1.2.2 | Built with the command above and tried in the game at all three homes, playing Jason and playing Lucia: Head out and the heart |
| 0.5.2 on Windows 11, with Tequila 1.0.0 and VISE 1.2.2. The library of 0.5.3 is built from the same source | Tried in the game: loads, home life at all three homes, Head out and the heart as Jason, Lucia's bed, off and on again, ten minutes at home without a hitch. Not seen yet: Head out and the heart as Lucia |

## Good to know

- Its switch is **Extended Home Life** in VISE Menu. Off means the library puts everything back and the script takes over.
- It works in the game's memory only, never on a file and never on your savegame. It also answers eight of the game's own calls first, through VISE: one for
  waking up, six for talk at home, one for Lucia's bed. All of it is listed at the top of the `.cpp`. `talk.inc` holds nothing but the
  numbers of the game's conversations.
- To remove it, close the game and delete the file from `plugins`.
- **Head out:** your partner comes along. For the first minute the home leaves the two of you alone; after that, going back in means they are at home again.
