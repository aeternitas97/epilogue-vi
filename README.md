# Epilogue VI

![Epilogue VI: life after purgatory](images/epilogue-vi.jpg)

**Life after purgatory.** Finish the story, then keep living in Leonida.

**Pull requests and collaboration are welcome.** Got an idea, a fix or a feature you'd like to build? Open an
[issue](https://github.com/aeternitas97/epilogue-vi/issues) to talk it over, or send a pull request. [For developers](#for-developers) shows where everything is.
You can also reach me on Discord: `calebmaestro`.

The mod is also on **[GTA6-Mods.fr](https://gta6-mods.fr/epilogue-vi/)**, a French mod site.

When you finish the story, the game puts you back just before its finale. The last missions wait on your map for good,
and nothing you do moves the story on. Epilogue VI takes them off the map and out of the mission list, lets you choose
which safehouse to live in, and leaves you to it.

> **Early release.** It has been tested on PengVIn (Linux) and Tequila (Windows 11) so far, on copies of one savegame. Please back
> up your saves before you install it, and [tell us how it goes](#reporting-a-problem) on yours.

This page names the story's safehouses and one mission, VCIA Takedown. Otherwise it has no spoilers.

## Highlights

- **Every safehouse unlocked.** The story locks doors and elevator floors behind you. Pick a home, or open them all, and you can walk in.
- **The game's own interaction prompt.** Hold the left trigger next to your partner and pick from the stock menu, just as in the story: **Head out**, the
  heart and more. No extra keys and no mod menu. For Key Lento, the motel and Bayside this needs the [optional library](library/README.md).
- **Works beside Homestead and ViceGarage.** Your garages, your cars and a Key Lento you bought in Homestead stay yours, whether Epilogue VI is on,
  off or removed. [More on other mods](docs/COMPATIBILITY.md)
- **One switch, and the save is clean again.** Turn **Epilogue** off, and your save stands where the story left it: the finale on the map, the Penthouse
  as your only safehouse, every garage you bought still yours. [What goes back, and what stays](docs/INSTALL.md#getting-a-save-back-to-normal)
- **The same on every system.** One script for Windows and Linux, on any launcher that runs VISE.

| | |
| --- | --- |
| ![The epilogue starts: the last main missions leave the map](images/epilogue-starts.jpg) | ![Choosing a safehouse](images/choose-your-safehouse.jpg) |

![The Epilogue VI page in VISE Menu](images/menu.jpg)

## What it does

- **Ends the loop.** Once the story is over, the finale leaves the map and the mission list. This starts by itself, also on saves you finished before
  you installed the mod.
- **Lets you pick your home** among the story's safehouses. Only that one is on the map. A switch opens all of them instead.
- **Rebuilds Key Lento**, for $75,000 from your bank account or for free. Dolores is back in her tank; feed her once a day for a small focus boost.
- **Lets Lucia sleep at Key Lento.** The story only ever lets Jason use that bed. She has her own movements there and gets the same stamina
  boost. The beds in all other homes are the game's own, for both of them.
- **Tidies up the Chapter 2 motel** and gives **Bayside** the couple's furniture back.
- **Your partner lives with you** at Key Lento, the motel and Bayside, whichever of the two you play. With the [optional library](library/README.md)
  this is the game's own routine, **Extended Home Life**; with only the script it is a simpler version.
- **They talk like people who live there.** What Jason and Lucia say about another home, the ruin or the last missions is exchanged for everyday talk.
- **Your cars stay at home.** Park near your home, and the car stands there again after loading, up to three at each home.
- **Can start early.** Many players like the time right after VCIA Takedown best. One switch holds the story there.

The mod doesn't finish, skip or delete any mission. It only stops the last ones from being on offer.

## What you need

| | |
| --- | --- |
| Game | Version **1.0.2.1**, offline single-player |
| [VISE](https://github.com/letilav0/VISE/releases) | **1.2.0** or newer, with VISE Menu |
| Epilogue VI | `EpilogueVI-x.y.z.zip` from this repository's Releases page |

## Quick install

1. Back up your saves.
2. Install VISE and start the game once, to see that VISE Menu opens (**Insert** or **F4**, on a controller
   **RB + D-pad left**).
3. Close the game and unzip Epilogue VI.
4. Copy `epilogue_vi.luau` into VISE's scripts folder:

   | Your launcher | Folder |
   | --- | --- |
   | Windows launchers and runners | `scripts\` next to the runner's `.exe` |
   | PengVIn on Linux | `.pengvin/data/vise/user-scripts/` inside your PengVIn mods folder |

5. Optional, for Extended Home Life: copy the file for your system from the ZIP's `optional` folder into VISE's `plugins` folder.
6. Start the game, load your save and open **VISE Menu → Extensions & Custom Menus → Epilogue VI**.

**Updating?** Close the game and replace `epilogue_vi.luau`, and the library if you use it. Saves and switches stay. If your old file has a number
in its name, delete it. [More on updating](docs/INSTALL.md#updating)

The **[full installation guide](docs/INSTALL.md)** has the folder for each launcher, plus updating, removing and
troubleshooting.

## How to use it

### If you haven't finished the story yet

Just play. After the ending, hold **Continue** on the "Story complete" page. Once you have walked a few steps, the mod
asks two questions:

1. **Where should life go on?** Here, where the story ended, or back in the days after VCIA Takedown.
2. **Where do you want to live?** Pick a safehouse, or decide later.

Going back to the days after VCIA Takedown is **experimental**: nobody has played the story on from there yet. Make a
manual save first, and walk a few steps once you arrive, or the game doesn't finish the change.

### If you had already finished the story

Load that save and walk a few steps. The mod sees that the story has ended and asks the same two questions. If nothing
happens within a minute, open the mod's menu page and choose **Start the epilogue now**.

### The menu

| Row | What it does | At first |
| --- | --- | --- |
| **Epilogue** | Holds the last missions back once the story is over. Off: they come back. | On |
| **Start after VCIA Takedown** | Holds the story from that mission on, without finishing it. | Off |
| **Free Key Lento rebuild** | The house costs nothing instead of $75,000. | Off |
| **All safehouses** | Every safehouse of the story is open and on the map, not just the one you picked. | Off |
| **Partner at home** | Your partner lives with you at Key Lento, the motel and Bayside. | On |
| **Extended Home Life** | Your partner has the game's own routine at these three homes. Needs the [library](library/README.md); without it, or switched off, the script's simpler version runs. | On |
| **Cars at home** | A car you leave near your home stands there again after loading. | On |
| **Start the epilogue now** | In case the mod didn't notice that your story has ended. Asks first. | |
| **Choose your home** | Asks again where you want to live. | |

The switches apply to every save. Whether the epilogue runs, and which home you chose, is kept in each savegame. With PengVIn's package, set **Partner at
home** and **Extended Home Life** on the mod's own settings page.

## With Homestead and ViceGarage

- **Rebuild Key Lento in one of the two, not in both.** If you bought it in Homestead, it stays Homestead's, and Epilogue VI charges nothing for it.
- **Your partner can only live in one place.** If you use **Lives here** in Homestead, switch **Partner at home** off here.

[Compatibility](docs/COMPATIBILITY.md) has the details, and the mods that don't go together with this one, such as Keys to the Keys.

## Good to know

- **Before you delete the mod**, switch **Epilogue** off in each save it ran in, and give it a minute: the mod asks the game for an autosave.
- **Where you wake up:** near the place you saved at, or else at the home you chose. For the exact spot, use a mod such as Load Where Saved.
- **Lucia's bed at Key Lento:** with the library she has the game's own bed menu, with the phone and the alarm. With only the script she picks how long to
  sleep from a list, there is no alarm, and the blanket is white while she is in it. Jason's bed there and the beds in all other homes are the game's own.
- **Cars:** Jason's and Lucia's own cars are never copied, the game's own car is put back in its spot. Cars from the street are rebuilt if the game hasn't
  kept them, with parts and paint, but without damage or what lies in the trunk.
- **Moving a save between Windows and Linux (PengVIn):** the mod's notes in the save have another name there and have to be renamed by hand, or the mod
  starts fresh and asks its questions again. [How to](docs/INSTALL.md#moving-a-save-between-windows-and-linux)
- **Boobie's things may stay for a while** if you were in or near the Bayside flat before you picked it. Load a savegame, or come back from far away.
- **Phone calls and chatter** about the story may go on, also about Key Lento having burned down.

## What has been tested

On copies of one savegame, with game 1.0.2.1. The story was moved forward with a test tool, not played through, so a real playthrough is exactly what we
would like to hear about.

| Setup | |
| --- | --- |
| PengVIn on Linux, VISE 1.2.0, more briefly 1.2.2 | Works, with PengVIn's package, with the library, and with only the script |
| Tequila 1.0.0 on Windows 11, VISE 1.2.2 | Works, with the library and with only the script (tried with 0.5.2) |
| Every other launcher | Not tested by us yet |

| What | |
| --- | --- |
| The ending is noticed, the finale leaves the map, both questions; also on a save finished before | Works |
| Restarting the game: finale still held, home still open, nothing asked again | Works |
| Each of the story's homes picked as yours, and all of them at once | Works, on the map too |
| The doors, and the elevators of the Y Hotel and the Penthouse | Work since 0.5.2 |
| Waking up at your home when the game would take another one | Works at Key Lento with the library; with only the script at Key Lento, the motel, the Y Hotel and the Penthouse |
| Talk that fits the home | Works with the library, at Key Lento and the motel. With only the script: works at Key Lento, tried with one conversation started by hand |
| The beds in all five homes, for Jason and for Lucia | Work |
| The wardrobe in all five homes | Works for Jason; not tried with Lucia |
| Your partner at Key Lento, the motel and Bayside, playing either of the two | Works |
| Dolores' tank and feeding her; Bayside furnished for the two | Works |
| Own cars and street cars at home, after a restart; calling one with the Scooter Bros app | Works: none lost, none twice |
| With Homestead 0.5.3 and ViceGarage 0.6.0, on PengVIn | Works: epilogue on, off, and file removed |
| Switching off, and loading the save without the mod | Works: the finale is back, only the Penthouse is open |
| Going back to the days after VCIA Takedown | Works: the money stays. Nobody has played the last chapters from there yet |

## For developers

| Folder | What is in it |
| --- | --- |
| `scripts` | The mod: one script, the same for every launcher |
| `library` | The optional library for Windows and Linux, to build yourself |
| `pengvin` | The package for PengVIn's mod catalog. `cargo build --release --locked` in that folder builds it. The script in it is a copy of the one in `scripts` |
| `test` | The script's own checks |

[How it works](docs/HOW-IT-WORKS.md) explains the rest.

## Reporting a problem

Open an **[issue](https://github.com/aeternitas97/epilogue-vi/issues/new/choose)** and pick **Something doesn't work**. The form asks for what we need. These
points help most:

1. **One problem per issue**, with the home or feature in the title: "Y Hotel: elevator doesn't react".
2. **Your setup:** launcher and its version, VISE version, Epilogue VI version (on its menu page), Windows or Linux, with or without the library.
3. **Where and who:** which home, whether **All safehouses** is on, playing Jason or Lucia, and how you got past the ending (with the mod
   installed, or finished before).
4. **Steps:** what you did, what you expected, what happened, and whether it happens every time.
5. **Other mods** you have installed. If you can, try once with only VISE and Epilogue VI.
6. **`vise.log`**, copied right after the problem and before the next start, which begins a new one. It is next to your runner's `.exe`; on
   PengVIn it is `.pengvin/logs/vise.log` in your mods folder. Look through it first: folder names can contain your user name.

Check first that you have the newest version, and whether someone has [reported it already](https://github.com/aeternitas97/epilogue-vi/issues?q=is%3Aissue).
Please keep story spoilers out of the title.

**It works on your setup?** That helps too: pick **It works** and name your launcher.

## Questions

**Will it spoil the story?** The mod stays quiet until the story is over. The home list does name later safehouses, so
don't open **Choose your home** before you have seen them.

**Does it change my story progress?** No. The step the story waits at stays where it is. The only exception is the
experimental way back, which moves the story on purpose.

**Can I play the ending again?** Yes. Switch **Epilogue** off and the finale returns to the map. Leave it off until you
are done. If you went back to the days after VCIA Takedown, the story goes on from there instead.

**Can I change my home later?** Yes, with **Choose your home**.

**Does it work online?** No. It is for offline single-player only.

## Credits

Epilogue VI is made by **aeternitas97**, with help from Claude. It stands on the work of others, and this is all of them:

| Who | Work | What Epilogue VI owes to it |
| --- | --- | --- |
| **letilav0** and contributors | [VISE](https://github.com/letilav0/VISE) | Runs the script, and its menu holds the switches |
| **Ethan Aldrich** | [ViceHook](https://github.com/0x000NULL/vicehook) and its save editor | How the game's story is built, step by step |
| **vake** | Fully Unfucked | Research into the story's missions and what keeps them on the map |
| **boink821-ux** | [The World Is Yours](https://github.com/boink821-ux/TheWorldIsYours) | How the game marks its endings |
| **seven** | [Homestead](https://git.gtahub.st/seven/homestead) | The idea of paying to rebuild Key Lento |
| **PatchLabs** | [Starlet Motel Safehouse](https://github.com/PatchLabs/starlet-motel-safehouse-pengvin) | Which parts of the motel are boarded up, and which doors are locked |
| **extralifemike** | [Jason's House](https://github.com/extralifemike/jasons-house-safehouse) | Brought the Key Lento house back as a safehouse before we did |
| **fb6cujo** | [Keys to the Keys](https://github.com/fb6cujo/keys-to-the-keys) | The first to give Lucia the bed at Key Lento; led the way for much of the work on that house, its life, the map icons and the characters' own cars. Also the way past the crash behind "Head out", and the lasting record that says whose bed it is |
| **sjackp** | [Bayside Safehouse](https://github.com/sjackp/bayside-safehouse) | How to let a home's own routine run after its chapter: your partner's life at Key Lento, the motel and Bayside. Also which furniture belongs to the two at Bayside, and which doors are the flat's |
| **sjackp** | [Y Hotel Safehouse](https://github.com/sjackp/y-hotel-safehouse) | Which floor of the Y Hotel the elevators leave out once the story has moved on |
| **OHHIM**, **AR.Levis** | Better Crims and its PengVIn port | How the game puts the partner away and brings them back |
| **Leering** | [PandaMart](https://github.com/Leering/PandaMart) | How the game's own lying scenes can be used for sleeping in a bed |
| **keiranross** | [Help Me! – Call 911](https://github.com/keiranross/HelpMe) | How to list the cars near a place |
| **utachiwana** | [Load Where Saved](https://github.com/utachiwana/gta6-load-where-saved) | How the game saves its cars, and how to know one again by its number |
| **ViceGarage** | [ViceGarage](https://github.com/vicegarage/vicegarage) | Where the game lists the cars the characters own |
| **The Leonida Patrol contributors** | Leonida Patrol, in the [PengVIn community mods](https://git.gtahub.st/pengvin-community/pengvin-community-mods) | How to read a car's parts and put them on another |

Thanks also to **gw1337**, who reviewed the mod for GTAHub and found faults we had missed, and to everyone who tests it.

Did we miss you, or get something wrong? Please open an issue, and it will be put right.
