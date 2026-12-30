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

> **Early release.** It has been tested on one launcher so far (PengVIn on Linux), on copies of one savegame. Please back
> up your saves before you install it, and [tell us how it goes](#help-us-test) on yours.

No story spoilers on this page. The only mission named is VCIA Takedown.

![The Epilogue VI page in VISE Menu](images/menu.jpg)

## What it does

- **Ends the loop.** The finale leaves the map and the mission list once you have finished the story.
- **Starts by itself.** Finish the story, press Continue on the "Story complete" page and walk a few steps.
- **Lets you pick your home.** Choose any of the story's safehouses. Homes the story closed behind you open again,
  and only the home you picked is on the map.
- **Rebuilds Key Lento.** The house stands again, for $75,000 from your bank account, or for free if you prefer.
  Dolores is back in her tank.
- **Lucia can sleep at Key Lento.** The story only ever lets Jason use that bed. Now she has her own side of it. She can
  sleep until morning, noon, evening or night, and wakes up with the same stamina boost.
- **Your partner lives with you.** At Key Lento, the motel and Bayside, Jason and Lucia share the home again. Your partner is
  there from the evening to the morning: in the kitchen, on the sofa, at the railing, and at night on their side of the bed.
  A small [optional library](library/README.md) brings back the game's own, livelier routine for Lucia in these homes when you
  play Jason. PengVIn's package has it built in.
- **Bayside is yours again.** The flat looks as it did when the two lived there: their furniture, and a made bed.
- **Dolores gets hungry.** Feed her at her tank, once a day, for a small focus boost.
- **Your cars stay at home.** Park near your home, and the car stands there again after loading, up to three at each home.
  Jason's and Lucia's own cars are the real ones, never copies.
- **All safehouses at once, if you like.** One switch opens every safehouse of the story and puts them all on the map.
- **Tidies up the Chapter 2 motel.** Choose it as your home, and the boards and police tape are gone from the whole motel.
- **Works on finished saves.** Load a save whose story ended before you installed the mod, and it starts there too.
- **Can start early.** Many players like the time right after VCIA Takedown best. One switch holds the story there.
- **Can be undone.** Switch it off and the missions come back, for example to play the ending again.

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

5. Start the game, load your save and open **VISE Menu → Extensions & Custom Menus → Epilogue VI**.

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
| **Partner at home** | Your partner lives with you at Key Lento, the motel and Bayside. With PengVIn's package, use the switch on the mod's own settings page. | On |
| **Cars at home** | A car you leave near your home stands there again after loading. | On |
| **Start the epilogue now** | In case the mod didn't notice that your story has ended. Asks first. | |
| **Choose your home** | Asks again where you want to live. | |

The switches apply to every save. Whether the epilogue runs, and which home you chose, is kept in each savegame.

## Works with Homestead

You can run **[Homestead](https://git.gtahub.st/seven/homestead)** next to Epilogue VI. Tested with Homestead 0.5.3 and Epilogue VI
0.5.0 on PengVIn: both run, and Key Lento, its bed, your partner and Dolores work as they should.

- **Rebuild Key Lento in one of the two, not in both.** Homestead keeps listing it for sale; ignore that if you rebuilt it here.
- **Your partner can only live in one place.** If you use **Lives here** in Homestead for Jason or Lucia, switch **Partner at
  home** off here. The two have not been tested against each other.

More on this, and on other mods: [Compatibility](docs/COMPATIBILITY.md).

## Good to know

- **Undoing it:** switch **Epilogue** off, wait for the message and save, in each save it ran in. Do that *before* you
  delete the file. [Getting a save back to normal](docs/INSTALL.md#getting-a-save-back-to-normal) lists what goes back
  and what stays.
- **Where you wake up:** loading a save puts you where the game decides, not always at the home you chose. A mod such as
  Load Where Saved changes that.
- **Other safehouse mods**, such as Keys to the Keys, change the same things as this one: use one of them. The full list is
  in [Compatibility](docs/COMPATIBILITY.md).
- **Lucia's bed at Key Lento:** her REST comes from this mod, Jason's from the game. Hers has no alarm to set.
- **Your own cars:** Jason's and Lucia's own cars are never copied. The game's own car is put back in its spot, so your garages
  and the Scooter Bros app stay right. This works for the car each of them has out in the world, the same on every launcher.
  Call another car with the app, and the one that goes into a garage stays there.
- **Cars from the street** you left at your home are rebuilt after loading if the game hasn't kept them, with their parts
  and paint, but without damage or what lies in the trunk.
- **"Head out" does nothing yet.** Hold the left trigger near your partner and the game shows its own menu. With the library, **Head
  out** can be picked at Key Lento, the motel and Bayside, but your partner stays at home.
- **Boobie's things may stay for a while.** If you were in or near the Bayside flat before you picked it, the game holds on to
  what is in there. Load a savegame, or come back from far away, and it is furnished as yours.
- **Your partner goes to bed while you aren't looking.** With only the script, they get into bed, and out of it, when neither they nor
  the bed are in view, or while the screen is dark because you go to sleep yourself.
- **Phone calls and chatter** about the end of the story may go on if you stay where it ended.

## What has been tested

Tested with game 1.0.2.1 and VISE 1.2.0 on PengVIn (Linux), and more briefly with VISE 1.2.2. The story was moved forward with
a test tool, not played through, so a real playthrough is exactly what we would like to hear about.

| | |
| --- | --- |
| Both outcomes of the finale are noticed | Works |
| "Story complete", Continue, the finale leaves the map, both questions | Works |
| Restarting the game and loading that save | Works: finale still held, home still open, nothing asked again |
| Key Lento stands again; the motel has no boards or tape on any side | Works, seen from outside |
| Side by side with Homestead 0.5.3 | Works, with Key Lento not bought in Homestead and nobody set to live in a Homestead home |
| Your partner at Key Lento, the motel and Bayside, with only the script | Works, playing either of the two: about the place in the evening, in bed at night, up in the morning |
| Lucia at Key Lento, the motel and Bayside with the game's own routine | Works, with PengVIn's package and with the [optional library](library/README.md) on Linux. The library has not been run on Windows yet |
| Your partner at the Y Hotel and the Penthouse | At home there by the game itself. Our test save still counted Chapter 4 as running, so the Y Hotel may differ on yours |
| Bayside furnished for the two: picked from elsewhere, after a restart, and after loading from the pause menu | Works |
| Feeding Dolores, with the focus boost | Works |
| All safehouses open and on the map at once | Works, and switching it off leaves only your home |
| A street car left at the motel, after restarting the game | Works: same car, same spot, same paint |
| Jason's and Lucia's own cars left at Key Lento, after restarting the game | Works, also with nothing but the script: the game's real cars, same spots, none left at the Penthouse |
| Calling a car with the Scooter Bros app while another one stands at home | Works: each car is there once, and the one sent to a garage stays there after a restart |
| Together with ViceGarage, a car noted at home and then sent to one of its lots | Works: the car stays in ViceGarage's lot |
| Lucia's own car left at Bayside, Jason's at the Y Hotel and a street car in the Penthouse garage, after restarting the game | Works, with nothing but the script: all three in their spots, none twice |
| A save that finished the story before the mod was installed | Works: noticed by itself |
| Rebuilding Key Lento for free | Works: nothing is charged |
| Going back to the days after VCIA Takedown | Works: the money stays, and switching off brings back only the story's next step. |
| Choosing each of the story's homes on a finished save | Works: each one is switched on and counts as yours |
| The map shows only the home you picked, also after moving, and after a restart | Works |
| Dolores' tank at Key Lento | Works |
| Jason's bed at Key Lento: the prompt and lying down | Works |
| Lucia's bed at Key Lento | Works: she lies down, the time passes, she gets up again with the stamina boost, and the game saves |
| The beds at the motel, Bayside, the Y Hotel and the Penthouse, for Jason and for Lucia | Work: each has their own side, and the time passes |
| The wardrobe in all five homes | Works for Jason; not tried with Lucia |
| Windows, and every launcher other than PengVIn | Not tested yet |

## For developers

| Folder | What is in it |
| --- | --- |
| `scripts` | The mod: one script, the same for every launcher |
| `library` | The optional library for Windows and Linux, to build yourself |
| `pengvin` | The package for PengVIn's mod catalog. `cargo build --release --locked` in that folder builds it. The script in it is a copy of the one in `scripts` |
| `test` | The script's own checks |

[How it works](docs/HOW-IT-WORKS.md) explains the rest.

## Help us test

Tried it on another launcher, or on a real finished save? Please open an issue and say which launcher, which VISE version
and what happened, also when everything worked. For a problem, attach `vise.log`: every line of this mod starts with
`epilogue_vi:`.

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
| **fb6cujo** | [Keys to the Keys](https://github.com/fb6cujo/keys-to-the-keys) | The first to give Lucia the bed at Key Lento; led the way for much of the work on that house, its life, the map icons and the characters' own cars. Also the way past the crash behind "Head out" |
| **sjackp** | [Bayside Safehouse](https://github.com/sjackp/bayside-safehouse) | How to let a home's own routine run after its chapter: your partner's life at Key Lento, the motel and Bayside. Also which furniture belongs to the two at Bayside |
| **OHHIM**, **AR.Levis** | Better Crims and its PengVIn port | How the game puts the partner away and brings them back |
| **Leering** | [PandaMart](https://github.com/Leering/PandaMart) | How the game's own lying scenes can be used for sleeping in a bed |
| **keiranross** | [Help Me! – Call 911](https://github.com/keiranross/HelpMe) | How to list the cars near a place |
| **utachiwana** | [Load Where Saved](https://github.com/utachiwana/gta6-load-where-saved) | How the game saves its cars, and how to know one again by its number |
| **ViceGarage** | [ViceGarage](https://github.com/vicegarage/vicegarage) | Where the game lists the cars the characters own |
| **The Leonida Patrol contributors** | Leonida Patrol, in the [PengVIn community mods](https://git.gtahub.st/pengvin-community/pengvin-community-mods) | How to read a car's parts and put them on another |

Thanks also to **gw1337**, who reviewed the mod for GTAHub and found faults we had missed, and to everyone who tests it.

Did we miss you, or get something wrong? Please open an issue, and it will be put right.
