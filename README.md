# Epilogue VI

![Epilogue VI: life after purgatory](images/epilogue-vi.jpg)

**Life after purgatory.** Finish the story, then keep living in Leonida.

**Pull requests and collaboration are welcome.** Got an idea, a fix or a feature you'd like to build? Open an
[issue](https://github.com/aeternitas97/epilogue-vi/issues) to talk it over, or send a pull request: [Contributing](https://github.com/aeternitas97/epilogue-vi/blob/main/CONTRIBUTING.md) has what to keep in mind, and [For developers](#for-developers) shows
where everything is.
You can also reach me on Discord: `calebmaestro`.

The mod is also on **[GTA6-Mods.fr](https://gta6-mods.fr/epilogue-vi/)**, a French mod site.

When you finish the story, the game puts you back just before its finale. The last missions wait on your map for good,
and nothing you do moves the story on. Epilogue VI takes them off the map and out of the mission list, lets you choose
which safehouse to live in, and leaves you to it.

> **Early release.** It has been tested on PengVIn (Linux) and Tequila (Windows 11) so far, on copies of our own savegames. Please back
> up your saves before you install it, and [tell us how it goes](#reporting-a-problem) on yours.

This page names the story's safehouses and one mission, VCIA Takedown. Otherwise it has no spoilers.

## Highlights

- **Every safehouse unlocked.** The story locks doors and elevator floors behind you. Pick a home, or open them all, and you can walk in.
- **The game's own interaction prompt.** Hold the left trigger next to your partner and pick from the stock menu, just as in the story: **Head out**, the
  heart and more. No extra keys and no mod menu. For Key Lento, the motel and Bayside this needs the [optional library](library/README.md).
- **Works beside Homestead and ViceGarage.** Your garages, your cars and a Key Lento you bought in Homestead stay yours, whether Epilogue VI is on,
  off or removed. [More on other mods](docs/COMPATIBILITY.md)
- **An experimental extra at Key Lento, if you like.** Off until you turn it on. [More on it](#an-experimental-feature-at-key-lento-spoiler), behind a spoiler fold
- **Your ending counts, if you like.** With **True Canon Endings**, free play follows the way your own story ended. [More on it](#true-canon-endings), without spoilers
- **One switch, and the save is clean again.** Turn **Epilogue** off, and your save stands where the story left it: the finale on the map, the Penthouse
  as your only safehouse, every garage you bought still yours. [What goes back, and what stays](docs/INSTALL.md#getting-a-save-back-to-normal)
- **The same on every system.** The same scripts for Windows and Linux, on any launcher that runs VISE.

| | |
| --- | --- |
| ![The epilogue starts: the last main missions leave the map](images/epilogue-starts.jpg) | ![Choosing a safehouse](images/choose-your-safehouse.jpg) |

<details>
<summary>⚠️ <b>Spoiler: a picture of the mod's menu, with the experimental feature's rows</b> (click to show)</summary>

![The Epilogue VI page in VISE Menu](images/menu.jpg)

The picture is from 0.5.5. The list scrolls: **Choose your home** and, since 0.5.5+hotfix1, a row for each home and one for going back are below the edge.

</details>

## What it does

- **Ends the loop.** Once the story is over, the finale leaves the map and the mission list. This starts by itself, also on saves you finished before
  you installed the mod.
- **Lets you pick your home** among the story's safehouses. Only that one is on the map. A switch opens all of them instead.
- **Rebuilds Key Lento**, for $75,000 from your bank account or for free. Dolores is back in her tank; feed her once a day for a small focus boost.
- **Lets Lucia sleep at Key Lento.** The story only ever lets Jason use that bed. She has her own movements there and gets the same stamina
  boost. The beds in all other homes are the game's own, for both of them.
- **Tidies up the Chapter 2 motel** (**Starlet Motel** in the mod's list) and gives **Bayside** (**Bayside Apartment**) the couple's furniture back.
- **Your partner lives with you** at Key Lento, the motel and Bayside, whichever of the two you play. With the [optional library](library/README.md)
  this is the game's own routine, **Extended Home Life**; with only the script it is a simpler version.
- **They talk like people who live there.** What Jason and Lucia say about another home, the ruin or the last missions is exchanged for everyday talk. With the
  library their phone texts fit your home as well.
- **Switching character starts at home.** Switch with the game's own character wheel (hold **D-pad right**) after a while apart, and the other one starts at the
  home you picked. Needs the library.
- **Savegames stay the story's.** The homes in your saves are the ones the story has there, even if the mod is gone one day.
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
4. Copy both files from the ZIP's `scripts` folder, `epilogue_vi.luau` and the second script, into VISE's scripts folder. The second is only for the experimental feature; the mod works without it. That feature comes only with the ZIP and with PengVIn's package, not with the single script file.

   | Your launcher | Folder |
   | --- | --- |
   | Windows launchers and runners | `scripts\` next to the runner's `.exe` |
   | PengVIn on Linux | `.pengvin/data/vise/user-scripts/` inside your PengVIn mods folder |

5. Optional, for Extended Home Life, all of True Canon Endings, and starting at your home: copy the file for your system from the ZIP's `optional` folder into VISE's `plugins` folder.
6. Start the game, load your save and open **VISE Menu → Extensions & Custom Menus → Epilogue VI**.

**Updating?** Close the game, replace `epilogue_vi.luau` and the second script beside it, and replace the library if you use it. All of them have to be from the same version. Saves and switches stay. If your old file has a number
in its name, delete it. **Coming from 0.5.3 or older?** Load and save each savegame once. [More on updating](docs/INSTALL.md#updating)

### Updating from 0.5.3 or older: turning on the new features

Nothing new switches itself on when you update: **True Canon Endings** and the experimental feature are off until you turn them on. The questions after the ending don't come
again in a savegame where you have answered them, so use the mod's menu: **VISE Menu → Extensions & Custom Menus → Epilogue VI**.

**True Canon Endings** (for finished stories only)

1. Replace the [library](library/README.md) too, or add it: the option needs it for all of it. With only the script, just a part works.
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

The **[full installation guide](docs/INSTALL.md)** has the folder for each launcher, plus updating, removing and
troubleshooting.

## How to use it

### If you haven't finished the story yet

Just play. After the ending, hold **Continue** on the "Story complete" page. Once you have walked a few steps, the mod
asks two questions:

1. **Where should life go on?** Here, where the story ended, which is what we recommend; here, the way your own ending left it, with [True Canon Endings](#true-canon-endings); or back in the days after VCIA Takedown.
   The answer with your own ending is there only with the [library](library/README.md). A spoiler warning comes first, and if you turn back there, it is the same as the first answer.
2. **Where do you want to live?** Pick a safehouse, or decide later. If your ending already comes with a home, this is not asked.

When Key Lento becomes your home and the switch of [the experimental feature](#an-experimental-feature-at-key-lento-spoiler) is still off, the mod also asks about it, once in that savegame.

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
| **Extended Home Life** | Your partner has the game's own routine at these three homes, Lucia the game's bed menu at Key Lento, and phone texts fit your home. Needs the [library](library/README.md); without it, or switched off, the script's simpler version runs. | On |
| **Cars at home** | A car you leave near your home stands there again after loading. | On |
| **True Canon Endings** | Free play follows the way your own story ended. For finished stories only. Off: nothing changes. [More](#true-canon-endings) | Off |
| **Set your ending** | For True Canon Endings. Opens a spoiler warning first. | |
| **Start the epilogue now** | In case the mod didn't notice that your story has ended. Asks first. | |
| **Choose your home** | Asks again where you want to live. Before the epilogue runs on a save, it only says: "This is set when the mod is activated on your save." | |
| **Home: Key Lento**, **Starlet Motel**, **Bayside Apartment**, **Y Hotel**, **Penthouse** | One row each: move in there without the list. If Key Lento still has to be paid for, a page names the price, and a second press within 15 seconds pays. | |
| **Go back to the days after VCIA Takedown** | Experimental, so save first. The same as that answer after the ending. Needs a second press within 15 seconds. Only once the story is over. | |

<details>
<summary>⚠️ <b>Spoiler: the experimental feature's menu rows</b> (click to show)</summary>

| Row | What it does | At first |
| --- | --- | --- |
| **Tomas at Key Lento (experimental)** | Experimental. Only at Key Lento, only with Lucia, and only after you turn this on. Expect glitchy animations until further work and patches are done. Lucia can pick him up, carry him and lay him down. [More](#an-experimental-feature-at-key-lento-spoiler) | Off |
| **Feeding** | For Tomas: with him in her arms, Lucia can give him the bottle. | Off |

</details>

The switches apply to every save. Whether the epilogue runs, and which home you chose, is kept in each savegame. With PengVIn's package, set **Partner at
home** and **Extended Home Life** on the mod's own settings page.

### True Canon Endings

After the ending the game goes on as if nothing had happened. With this option, free play follows the way your own story ended.

1. Finish the story first. The option does nothing before that.
2. Choose **Set your ending** in the mod's menu, or, with the library, pick "Here, the way my own ending left it" when the mod first asks where life should go on. A spoiler warning comes first. Your answer also switches **True Canon Endings** on, if it was off. The switch counts for all your savegames. The ending itself is set for each savegame.

- Part of the option takes effect a moment after you switch it on. A hint says so.
- Your choice can change who you can play and where you live. The list of endings says where you would start, and a hint tells you afterwards.
- The mod may pick a home that fits. You can choose another one afterwards. If Key Lento has to be rebuilt for that, it asks before it takes the $75,000.
- You need the optional [library](library/README.md) for all of it; with only the script, just a part works.
- Change it or switch it off at any time, and what it changed goes back. Only the $75,000 for Key Lento stay spent, if you paid them.
- If you go back to the days after VCIA Takedown, the whole option rests.

**Finished the story?** [What it does for each ending, and its limits](docs/SPOILERS-True-Canon-Endings.md). That page is full of spoilers.

### An experimental feature at Key Lento (spoiler)

<details>
<summary>⚠️ <b>Spoiler: an experimental new feature at Key Lento</b> (click to show)</summary>

**Tomas is experimental.** It works **only at Key Lento**, **only with Lucia**, and **only after you turn on his switch**, which is off by default. When Key Lento becomes your home and his switch is still off, the mod asks once in that savegame. You live there already? Turn on his switch in the menu. **Expect glitchy animations** until further work and patches are done: he can sit low in her arm and pass through it. The switch is **Tomas at Key Lento (experimental)** in the mod's menu.

- Key Lento has to be rebuilt; you don't have to live there. He lies in his crib while the epilogue runs. To make room, the crib stands a little further along the wall and a plant moves to the corner; both go back when he leaves.
- Playing Lucia, stand (not crouched) at the crib and face it: **PICK UP**. Back at the crib: **LAY DOWN**.
- While she holds him she can only walk, not run and not crouch, and only inside the home and on its decks. (The crouching matters on the decks: inside, the game doesn't allow it anyway.) If she goes further away, he is back in his crib, and also if she takes out her phone, gets hurt or is wanted by the police, or when a mission begins. After ten minutes she lays him down by herself.
- With **Feeding** on, **FEED** comes up while she holds him.
- Jason can't pick him up yet, and the other homes have no crib.
- With **True Canon Endings** on, he is there only where it fits your ending.
- He needs the second script, `epilogue_vi_tomas.luau`, but not the library.

</details>

## With Homestead and ViceGarage

- **Rebuild Key Lento in one of the two, not in both.** If you bought it in Homestead, it stays Homestead's, and Epilogue VI charges nothing for it.
- **Your partner can only live in one place.** If you use **Lives here** in Homestead, switch **Partner at home** off here.

[Compatibility](docs/COMPATIBILITY.md) has the details, and the mods that don't go together with this one, such as Keys to the Keys.

## Good to know

- **Before you delete the mod**, switch **Epilogue** off in each save it ran in, and give it a minute: the mod asks the game for an autosave. If the mod is
  gone already, saves written with 0.5.5 or newer still have the story's own homes in them. Older ones need to be loaded and saved once for that.
- **To delete it**, close the game and remove all of it: `epilogue_vi.luau` and the second script beside it (both file names start with `epilogue_vi`) from VISE's `scripts` folder, `epilogue_vi_home.asi` or `.so` and
  `epilogue_vi_home.off` from `plugins`, and the settings, `epilogue_vi.json` in `scripts/.data`. Or, on PengVIn, the package's folder `epilogue-vi` and what PengVIn kept for it. After that nothing of
  Epilogue VI is left as a file in the game's folders; its notes inside your savegames stay and do nothing. [Every file and its place](docs/INSTALL.md#removing-the-mod)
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

On copies of our own savegames, with game 1.0.2.1. The story was moved forward with a test tool, not played through, so a real playthrough is exactly what we
would like to hear about.

| Setup | |
| --- | --- |
| PengVIn on Linux, VISE 1.2.0, more briefly 1.2.2 | Works, with PengVIn's package, with the library, and with only the script |
| Tequila 1.0.0 on Windows 11, VISE 1.2.2 | Works: an earlier build of 0.5.5+hotfix1, with the library. Saving without the library was tried with a test build before that. The final build was started once: it runs with the library, and the leftover at Key Lento stays gone. Not tried: Tequila 1.1.0, Tequila Native and VISE 1.3.0. |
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
| The wardrobe in all five homes | Works for Jason; with Lucia seen at Key Lento only |
| Your partner at Key Lento, the motel and Bayside, playing either of the two | Works |
| Dolores' tank and feeding her; Bayside furnished for the two | Works |
| Own cars and street cars at home, after a restart; calling one with the Scooter Bros app | Works: none lost, none twice |
| With Homestead 0.5.3 and ViceGarage 0.6.0, on PengVIn | Works: epilogue on, off, and file removed |
| Switching off, and loading the save without the mod | Works: the finale is back, only the Penthouse is open |
| New in 0.5.5, on PengVIn: a save made with the epilogue on, loaded without the mod | Works, tried with an earlier test build of 0.5.5: the homes and the missions are as the story has them |
| New in 0.5.5, on PengVIn: switching character starts at home (library) | Works: Key Lento and Bayside with both, the Y Hotel with Lucia |
| New in 0.5.5, on PengVIn: phone texts that fit the home (library) | Works: seen in all five homes |
| New in 0.5.5, on PengVIn: True Canon Endings | Works with the library, but a few parts of it have not been seen yet; not tried with only the script. [Details, with spoilers](docs/SPOILERS-True-Canon-Endings.md) |
| New in 0.5.5: the fixes for **Choose your home** and for paying for Key Lento | Tested outside the game only |
| New in 0.5.5, on PengVIn: a save made at a home that isn't yours any more starts at the one you picked (library); Key Lento whole from the first picture | Works: seen with a few saves at Key Lento and the motel |
| New in 0.5.5, on PengVIn: such a save with **Epilogue** switched off | Works: it starts where it was saved. The very first start after updating can still begin at the home you picked, because the older version left no such file. After one start with 0.5.5 it is right. |
| New in 0.5.5: the new answer after the ending and the hint after it | Tested outside the game only |
| 0.5.5+hotfix1 on Windows, an earlier build, started eight times: a home's deed, with bed, fridge and wardrobe at Key Lento; questions with VISE's text labels and keys used up, and giving up after three tries; Lucia's bed prompt; the finished bedroom; the leftover at Key Lento gone; the new menu rows, with Starlet Motel's pressed | Works |
| 0.5.5+hotfix1 on Windows, the final build, started once: the library runs and finds Lucia's bed prompt; the leftover at Key Lento and its prompt stay gone; no repeating hitch warnings from VISE at Key Lento | Works |
| New in 0.5.5+hotfix1, found in the review for PengVIn's catalog: the script loaded anew while the game runs, the library's note that the mod is off, the log's words about a call another mod has | Not tried on Windows. For PengVIn and outside the game, see the rows below |
| The finished 0.5.5 | Started three times on PengVIn, as the same build with extra log lines: no errors in the log. The other points marked as new were seen with earlier test builds of 0.5.5 |
| The finished 0.5.5+hotfix1 | Started three times on PengVIn with VISE 1.2.6: also a script reload in the running game, a save right after it and a fresh start with that save |
| New in 0.5.5+hotfix1, on PengVIn: Key Lento chosen from its menu row inside the house, the bedroom finished, the leftover at Key Lento gone, questions with VISE's text labels used up, giving up after three tries, a part of the mod switching itself off | Works |
| New in 0.5.5+hotfix1: really going back with the new row (its page was seen), the home rows other than Key Lento's and Starlet Motel's, paying from a row; the library's note that the mod is off, written again after it failed; the log's words about a call another mod has | Tested outside the game only |
| Going back to the days after VCIA Takedown | Worked with earlier versions: the money stays. Not tried again since, and nobody has played the last chapters from there yet |

<details>
<summary>⚠️ <b>Spoiler: how the experimental feature was tested</b> (click to show)</summary>

| What | |
| --- | --- |
| New in 0.5.5: Tomas at Key Lento | Tomas, built into 0.5.5, was seen in the game on PengVIn: the question about him, answered with yes (it comes once Lucia has walked a few steps), picking him up, carrying him, his sounds, and laying him down at the crib. Feeding, and that she cannot crouch with him, were tried only earlier, as a test mod of his own. The answer "Not now" was tested outside the game only. |

</details>

## For developers

| Folder | What is in it |
| --- | --- |
| `scripts` | The mod, the same for every launcher: `epilogue_vi.luau`, and a second script for the experimental feature |
| `library` | The optional library for Windows and Linux, to build yourself |
| `pengvin` | The package for PengVIn's mod catalog. `cargo build --release --locked` in that folder builds it. The scripts in it are copies of those in `scripts` |
| `test` | The mod's own checks. Some have story spoilers |

[How it works](docs/HOW-IT-WORKS.md) explains the rest, and [Contributing](https://github.com/aeternitas97/epilogue-vi/blob/main/CONTRIBUTING.md) says how to send a change.

Tests for contributors: see [Testing](https://github.com/aeternitas97/epilogue-vi/blob/main/docs/TESTING.md). Some of the test files tell how the story ends; each says so in its first line.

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

**Will it spoil the story?** The mod stays quiet until the story is over. The home list names all of the story's
safehouses, and it opens only once the epilogue runs. If you use **Start after VCIA Takedown**, that is before the last missions, so it can name one
you haven't seen. **Set your ending** warns you first.

**Does it change my story progress?** No. The step the story waits at stays where it is. The only exception is the
experimental way back, which moves the story on purpose.

**Can I play the ending again?** Yes. Switch **Epilogue** off and the finale returns to the map. Leave it off until you
are done. If you went back to the days after VCIA Takedown, the story goes on from there instead.

**Can I change my home later?** Yes, with **Choose your home** or the home's own row in the mod's menu.

**Does it work online?** No. It is for offline single-player only.

## Credits

Epilogue VI is made by **aeternitas97**, with help from Claude. It stands on the work of others, and this is all of them:

| Who | Work | What Epilogue VI owes to it |
| --- | --- | --- |
| **letilav0** and contributors | [VISE](https://github.com/letilav0/VISE) | Runs the script, and its menu holds the switches |
| **Ethan Aldrich** | [ViceHook](https://github.com/0x000NULL/vicehook) and its save editor | How the game's story is built, step by step. Also numbers used by the experimental feature |
| **vake** | Fully Unfucked | Research into the story's missions and what keeps them on the map |
| **boink821-ux** | [The World Is Yours](https://github.com/boink821-ux/TheWorldIsYours) | How the game marks its endings, how the character wheel can be shut, and how places have several looks |
| **seven** | [Homestead](https://git.gtahub.st/seven/homestead) | The idea of paying to rebuild Key Lento |
| **PatchLabs** | [Starlet Motel Safehouse](https://github.com/PatchLabs/starlet-motel-safehouse-pengvin) | Which parts of the motel are boarded up, and which doors are locked |
| **extralifemike** | [Jason's House](https://github.com/extralifemike/jasons-house-safehouse) | Brought the Key Lento house back as a safehouse before we did |
| **fb6cujo** | [Keys to the Keys](https://github.com/fb6cujo/keys-to-the-keys) | The first to give Lucia the bed at Key Lento; led the way for much of the work on that house, its life, the map icons and the characters' own cars. Also the way past the crash behind "Head out", and the lasting record that says whose bed it is |
| **sjackp** | [Bayside Safehouse](https://github.com/sjackp/bayside-safehouse) | How to let a home's own routine run after its chapter: your partner's life at Key Lento, the motel and Bayside. Also which furniture belongs to the two at Bayside, and which doors are the flat's |
| **sjackp** | [Y Hotel Safehouse](https://github.com/sjackp/y-hotel-safehouse) | Which floor of the Y Hotel the elevators leave out once the story has moved on |
| **OHHIM**, **AR.Levis** | Better Crims and its PengVIn port | How the game puts the partner away and brings them back. Also the game's prompts for each button |
| **Leering** | [PandaMart](https://github.com/Leering/PandaMart) | How the game's own lying scenes can be used for sleeping in a bed. Also a size used by the experimental feature |
| **keiranross** | [Help Me! – Call 911](https://github.com/keiranross/HelpMe) | How to list the cars near a place |
| **utachiwana** | [Load Where Saved](https://github.com/utachiwana/gta6-load-where-saved) | How the game saves its cars, and how to know one again by its number. Also where the game asks for a place to wake up |
| **obfuscated-loop** | Do Not Disturb, in the [PengVIn community mods](https://git.gtahub.st/pengvin-community/pengvin-community-mods) | How the phone's calls wait, and how to tell which of the game's scripts is asking |
| **ZazaTsar** | The Contractor | How a prompt of a mod gets into the corner, beside the game's own |
| **ACDevkit** | [Kerosene](https://github.com/ACDevkit/Kerosene) | How the game's scripts ask for a character |
| **OpenVI-CE** | [Strings Database](https://github.com/OpenVI-CE-Team/GTA6-StringsDatabase) | The names of the map's pieces, and of movements and sounds used by the experimental feature |
| **ViceGarage** | [ViceGarage](https://github.com/vicegarage/vicegarage) | Where the game lists the cars the characters own |
| **The Leonida Patrol contributors** | Leonida Patrol, in the [PengVIn community mods](https://git.gtahub.st/pengvin-community/pengvin-community-mods) | How to read a car's parts and put them on another |

Thanks also to **gw1337**, who reviewed the mod for GTAHub and found faults we had missed, and to everyone who tests it.

Did we miss you, or get something wrong? Please open an issue, and it will be put right.
