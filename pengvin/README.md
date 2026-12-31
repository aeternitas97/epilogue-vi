# Epilogue VI

**Life after purgatory.** Finish the story, then keep living in Leonida.

When you finish the story, you are put back just before its finale: the last missions wait on your map for good, and
nothing you do moves the story on. Epilogue VI takes them off the map and out of the mission list, lets you choose which
safehouse to live in, and leaves you to it.

The mod does not finish, skip or delete any mission. It only stops the last ones from being on offer, and switching it
off brings them back.

- **Works beside Homestead and ViceGarage**, tested with both at once. Your garages, your cars and a Key Lento you bought in Homestead stay yours, whether
  this mod is on, off or removed.
- **The game's own interaction prompt.** At Key Lento, the motel and Bayside you hold the left trigger next to your partner and pick from the stock menu, with **Head out** and the heart.
  No extra keys, no mod menu.
- **One switch, and the save is clean again.** Turn **Epilogue** off, and your save stands where the story left it: the finale on the map, the Penthouse as your only
  safehouse, every garage you bought still yours.

## What it does

- Holds the last main missions back once the story is over. Starts by itself, also on saves finished before.
- Lets you choose your home among the story's safehouses. Homes the story closed behind you open again,
  and only the home you picked is on the map. Their doors are unlocked, and the elevators of the Y Hotel and the
  Penthouse go all the way up.
- Rebuilds Key Lento, for $75,000 from the bank account or for free with a switch. Lucia can sleep
  there too, and Dolores has her tank back.
- Your partner lives with you at Key Lento, the motel and Bayside. The game's own home life runs there
  again, whichever of the two you play: **Head out** takes your partner along, and the heart is in their menu when they are in the mood.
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
| Extended Home Life | on | Your partner has the game's own routine at these three homes. Off: the script's simpler version |
| Cars at home | on | A car you leave near your home stands there again after loading |

The same switches are in VISE Menu under **Extensions & Custom Menus → Epilogue VI**, with **Choose your home** and
**Start the epilogue now**.

## Good to know

- Needs VISE and title build 1.0.2.1. Back up your saves first.
- **Updating:** in the launcher's **Mods** page. Saves and settings stay as they are.
- Don't use it together with the single-file version in VISE's `user-scripts` folder. Keep one of the two.
- **Moving a save between PengVIn and Windows:** the mod's notes in the save have another name there and have to be renamed by hand, or the mod starts
  fresh and asks its questions again. The [install guide](https://github.com/aeternitas97/epilogue-vi/blob/main/docs/INSTALL.md#moving-a-save-between-windows-and-linux) has the steps.
- **Before you remove the mod:** load each save the epilogue ran in, switch **Epilogue** off and give it a minute: the mod asks
  the game for an autosave. The finale is on the map again, homes the mod opened close, and those the story had open are open
  again. If you went back to the days after VCIA Takedown, the mod asks whether to go on to the ending again or to stay there.
  What stays: the money spent on Key Lento, and a note in the save that you once owned the homes.
- **With Homestead** (tested with 0.5.3): rebuild Key Lento in one of the two mods, not in both, and use either
  Homestead's **Lives here** or this mod's **Partner at home**.
- **With ViceGarage** (tested with 0.6.0) and **Load Where Saved**: a car that is in one of ViceGarage's lots stays there.
- Jason's and Lucia's own cars are never copied: after a load, the game's own car is put back where it stood. A car from the
  street is rebuilt if the game hasn't kept it, with parts and paint, but not with damage or what lies in the trunk.
- If you were in or near the Bayside flat before you picked it, Boobie's things stay until you load a savegame or come back from
  far away.
- **Not together with** other mods for the story's safehouses (Keys to the Keys, Home Sweet Home, Jason's House, Bayside,
  Y Hotel or Starlet Motel Safehouse) or with The World Is Yours: they change the same things. The
  [full list](https://github.com/aeternitas97/epilogue-vi/blob/main/docs/COMPATIBILITY.md) is on the project page.
- Lucia's bed at Key Lento is the game's own, on her side. The picture goes dark for a moment while she gets in and out, as the game's scene would take her
  through the wall. With **Extended Home Life** off, she has a simpler REST with a list of times.
- **Something doesn't work?** Please open an [issue](https://github.com/aeternitas97/epilogue-vi/issues/new/choose). The form asks for the versions, the home, who you
  played, the steps and `vise.log` (`.pengvin/logs/vise.log` in your mods folder).
- Tested on PengVIn on copies of one savegame; the script and the library also on Windows 11 with Tequila. Not tested yet: living in the homes over a long time, and playing the
  last chapters after switching the mod off.

Nearly all of the mod is in `scripts/epilogue_vi.luau`, the same file as in the version for other launchers. The Rust part
hands it to VISE and passes the settings on. `library/epilogue_vi_home.cpp`, the same optional library other launchers load as a file, is built in: it lets
the game's own routine run in your home, by changing a few numbers in the game's memory while you live there and putting them back afterwards.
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
| **fb6cujo** | [Keys to the Keys](https://github.com/fb6cujo/keys-to-the-keys) | The first to give Lucia the bed at Key Lento; led the way for much of the work on that house, its life, the map icons and the characters' own cars. Also the way past the crash behind "Head out", and the lasting record that says whose bed it is |
| **sjackp** | [Bayside Safehouse](https://github.com/sjackp/bayside-safehouse) | How to let a home's own routine run after its chapter: your partner's life at Key Lento, the motel and Bayside. Also which furniture belongs to the two at Bayside, and which doors are the flat's |
| **sjackp** | [Y Hotel Safehouse](https://github.com/sjackp/y-hotel-safehouse) | Which floor of the Y Hotel the elevators leave out once the story has moved on |
| **OHHIM**, **AR.Levis** | Better Crims and its PengVIn port | How the game puts the partner away and brings them back |
| **Leering** | [PandaMart](https://github.com/Leering/PandaMart) | How the game's own lying scenes can be used for sleeping in a bed |
| **keiranross** | [Help Me! – Call 911](https://github.com/keiranross/HelpMe) | How to list the cars near a place |
| **utachiwana** | [Load Where Saved](https://github.com/utachiwana/gta6-load-where-saved) | How the game saves its cars, and how to know one again by its number |
| **ViceGarage** | [ViceGarage](https://github.com/vicegarage/vicegarage) | Where the game lists the cars the characters own |
| **The Leonida Patrol contributors** | Leonida Patrol, in the [PengVIn community mods](https://git.gtahub.st/pengvin-community/pengvin-community-mods) | How to read a car's parts and put them on another |

Thanks also to **gw1337**, who reviewed the mod for GTAHub and found faults we had missed, to **miheev97-bot** and **unyolevi-create**, whose reports
led to the working elevators and doors in 0.5.2, and to everyone who tests it.

Did we miss you, or get something wrong? Please open an issue, and it will be put right.
