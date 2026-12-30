# Epilogue VI

**Life after purgatory.** Finish the story, then keep living in Leonida.

When you finish the story, you are put back just before its finale: the last missions wait on your map for good, and
nothing you do moves the story on. Epilogue VI takes them off the map and out of the mission list, lets you choose which
safehouse to live in, and leaves you to it.

The mod does not finish, skip or delete any mission. It only stops the last ones from being on offer, and switching it
off brings them back.

## What it does

- Holds the last main missions back once the story is over. Starts by itself, also on saves finished before.
- Lets you choose your home among the story's safehouses. Homes the story closed behind you open again,
  and only the home you picked is on the map.
- Rebuilds Key Lento, for $75,000 from the bank account or for free with a switch. Lucia can sleep
  there too, and Dolores has her tank back.
- Your partner lives with you at Key Lento, the motel and Bayside. When you play Jason, Lucia has the game's own routine for each of
  these homes; when you play Lucia, the mod gives Jason one: about the place in the evening, in bed at night.
- Bayside is furnished as it was when the two lived there.
- Dolores can be fed once a day, for a small focus boost.
- A car you leave near your home stands there again after loading, up to three at each home.
- Opens and tidies the Chapter 2 motel once you live there.
- Can keep every safehouse of the story open at once.
- Can start right after VCIA Takedown instead.

## The way back (experimental)

After the ending the mod asks where life should go on: here, where the story ended, or back in the days after VCIA
Takedown. The second answer moves the story back to that step with the title's own story jump. Nobody has played the
story on from there yet, so **make a manual save first**. Your money is put back afterwards. If you pick the first
answer, the story is not moved.

## Settings

| Setting | Default | What it does |
| --- | --- | --- |
| Epilogue | on | Holds the last main missions back once the story is over |
| Start after VCIA Takedown | off | Free play from there on; the story waits until you switch this off |
| Free Key Lento rebuild | off | The house costs nothing |
| All safehouses | off | Every safehouse is open and on the map, not only the one you picked |
| Partner at home | on | You live together at Key Lento, the motel and Bayside. The newer homes are the game's own |
| Cars at home | on | A car you leave near your home stands there again after loading |

The same switches are in VISE Menu under **Extensions & Custom Menus → Epilogue VI**, with **Choose your home** and
**Start the epilogue now**.

## Good to know

- Needs VISE and title build 1.0.2.1. Back up your saves first.
- Don't use it together with the single-file version in VISE's `user-scripts` folder. Keep one of the two.
- **Before you remove the mod:** load each save the epilogue ran in, switch **Epilogue** off, wait for the message and
  save. The missions come back, homes the mod opened close, and those the story had open are open again. What stays: the
  deeds of the homes you were given (the game may keep showing those homes on the map) and the money spent on Key Lento.
  The way back can't be undone; only a save from before brings the ending back.
- **Works with Homestead** (tested with 0.5.3): rebuild Key Lento in one of the two mods, not in both, and use either
  Homestead's **Lives here** or this mod's **Partner at home**.
- **Works with ViceGarage** (tested with 0.6.0) and **Load Where Saved**: a car that is in one of ViceGarage's lots stays there.
- Jason's and Lucia's own cars are never copied: after a load, the game's own car is put back where it stood. A car from the
  street is rebuilt if the game hasn't kept it, with parts and paint, but not with damage or what lies in the trunk.
- **"Head out"** in the partner's menu can be picked at Key Lento, the motel and Bayside, but your partner stays at home for now.
- If you were in or near the Bayside flat before you picked it, Boobie's things stay until you load a savegame or come back from
  far away.
- **Not together with** other mods for the story's safehouses (Keys to the Keys, Home Sweet Home, Jason's House, Bayside,
  Y Hotel or Starlet Motel Safehouse) or with The World Is Yours: they change the same things. The
  [full list](https://github.com/aeternitas97/epilogue-vi/blob/main/docs/COMPATIBILITY.md) is on the project page.
- Lucia's REST at Key Lento comes from this mod, as the game keeps that bed for Jason: same place in the bed, the same
  stamina boost, and a list of times to sleep until. There is no alarm to set.
- Tested on PengVIn on copies of one savegame. Not tested yet: living in the homes over a long time, and playing the
  last chapters after switching the mod off.

Nearly all of the mod is in `scripts/epilogue_vi.luau`, the same file as in the version for other launchers. The Rust part
hands it to VISE, passes the settings on, and lets the game's own routine run in your home (`src/house.rs`, `src/headout.rs`):
it changes a few numbers in the game's memory while you live there and puts them back afterwards.
The script is a copy of the one in the project's main folder: <https://github.com/aeternitas97/epilogue-vi>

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
