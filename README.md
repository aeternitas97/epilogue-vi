# Epilogue VI

![Epilogue VI: life after purgatory](images/epilogue-vi.jpg)

**Life after purgatory.** Finish the story, then keep living in Leonida.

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
- **Lucia can sleep at Key Lento (PengVIn version only, for now).** The story only ever lets Jason use that bed. This part
  can't be done in a script, so it is not in the download on this page. See [Good to know](#good-to-know).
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
| **Start the epilogue now** | In case the mod didn't notice that your story has ended. Asks first. | |
| **Choose your home** | Asks again where you want to live. | |

The switches apply to every save. Whether the epilogue runs, and which home you chose, is kept in each savegame.

## Good to know

- **Removing the mod:** switch **Epilogue** off and save *before* you delete the file. See
  [Removing the mod](docs/INSTALL.md#removing-the-mod).
- **After switching off:** the deeds of homes you were given stay in your inventory, and the game may keep showing those
  homes on the map.
- **Where you wake up:** loading a save puts you where the game decides, not always at the home you chose. A mod such as
  Load Where Saved changes that.
- **Homestead and other house mods:** they can run side by side. Rebuild Key Lento in one of them, not in both. See
  [Compatibility](docs/COMPATIBILITY.md).
- **Lucia's bed at Key Lento:** with the download on this page only Jason can use it. The PengVIn version of the mod opens
  it to her too; there she stands beside the bed while she sleeps, as she has no scene of her own yet.
- **Your own cars** are kept at Key Lento by the game itself. Cars you don't own are not saved there.
- **Phone calls and chatter** about the end of the story may go on if you stay where it ended.

## What has been tested

Tested with game 1.0.2.1 and VISE 1.2.0 on PengVIn (Linux). The story was moved forward with a test tool, not played
through, so a real playthrough is exactly what we would like to hear about.

| | |
| --- | --- |
| Both outcomes of the finale are noticed | Works |
| "Story complete", Continue, the finale leaves the map, both questions | Works |
| Restarting the game and loading that save | Works: finale still held, home still open, nothing asked again |
| Key Lento stands again; the motel has no boards or tape on any side | Works, seen from outside |
| Side by side with Homestead 0.5.3 | Works, with Key Lento not bought in Homestead |
| A save that finished the story before the mod was installed | Works: noticed by itself |
| Rebuilding Key Lento for free | Works: nothing is charged |
| Going back to the days after VCIA Takedown | Works: the money stays, and switching off brings back only the story's next step. |
| Choosing each of the story's homes on a finished save | Works: each one is switched on and counts as yours |
| The map shows only the home you picked, also after moving, and after a restart | Works |
| Dolores' tank at Key Lento | Works |
| Jason's bed at Key Lento: the prompt and lying down | Works |
| Lucia's bed at Key Lento (PengVIn version) | Works: she sleeps, the time passes and she wakes up in the room |
| Wardrobes, and the beds in the other reopened homes | Not tested yet |
| Windows, and every launcher other than PengVIn | Not tested yet |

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

Epilogue VI is made by **aeternitas97**, with help from Claude. It stands on the work of others:

- **letilav0** and contributors: [VISE](https://github.com/letilav0/VISE), which runs the script.
- **Ethan Aldrich**: ViceHook, and working out how the game's story is built.
- **vake**: Fully Unfucked, and research into the story's missions.
- **fb6cujo**: [Keys to the Keys](https://github.com/fb6cujo/keys-to-the-keys), which showed how the game's own bed at
  Key Lento can be opened to Lucia. The PengVIn version does it the same way.
- The authors of **The World Is Yours** and **Homestead**: how the game marks its endings, and the idea of paying to
  rebuild Key Lento.
