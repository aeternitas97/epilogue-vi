# Changelog

## 0.5.3 (2026-12-31)

**You wake up at the home you picked, Lucia goes to bed with her own movements, and the two talk like people who live there.**

Fixed:

- **Loading a save at the wrong safehouse.** When the game finds no place near your save where you can wake up, it takes the story's own home, such as the
  Penthouse, whichever one you picked. You now wake up at your home instead. With the optional library the game is never sent there at all; with only the
  script you are brought home while the picture is dark. Reported by **DBCooper** on GTA6-Mods.fr. Load Where Saved keeps working: if it is installed, it
  decides where you wake up.
- **The Chapter 2 motel stayed boarded up** and its door locked when it had been open before the mod closed it, both with **All safehouses** on and with
  the motel picked as your home. It is tidied up now whoever opened it.
- **Saves changed with a savegame editor**, where safehouses are already unlocked:
  - With **All safehouses** on, Key Lento is no longer on the map as a burned house. It joins the others once it is rebuilt, and is open again as it was
    when you switch the epilogue off.
  - Homes that were open already get their deeds too.
  - Switching off also takes back the "safehouse unlocked" marks the mod had set there.

New:

- **Talk that fits your home.** The game picks what Jason and Lucia say at home by the story, so after the ending they talked about the Penthouse in
  every safehouse. What belongs to another home or to the last missions is now exchanged for everyday talk of theirs, in their own voices. Come home, and
  you may be greeted. With the library this happens before a word is said; with only the script, the talk made for the Penthouse is cut off and exchanged.
- **Key Lento is no longer talked about as a ruin** once it is rebuilt: 28 of their lines about the state it was in are left out.
- **Lucia gets in and out of bed at Key Lento with her own movements**, on the room side of the bed: she sits down, lies back, and gets up again in the
  bedroom. They are the game's, from Chapter 1.
  - With the library this is the game's own bed from start to finish: its REST prompt, its menu with the phone, sleep and the alarm, and the scene of her
    waking up.
  - With only the script she has the mod's REST prompt and picks the time from a list. The picture goes dark while the clock moves on, and the blanket is
    white while she is in it.
  - Jason's bed there and the beds in all other homes are the game's own, as before.
- **No ankle monitor** for Lucia while the epilogue is on.

Changed:

- With the library, the picture no longer goes dark when Lucia gets into or out of bed at Key Lento. That hid how the game's scene took her through the
  wall; now she doesn't go that way.
- A good part of the script and the library was tidied up. Nothing works differently because of it.

Not tested:

- The special intimacy prompt (two red hearts, as opposed to the normal single-heart romance prompt) still shows at home and can be triggered. What follows
  it is the game's own and was not tried.
- Being woken by the alarm in Lucia's bed at Key Lento. Getting in, getting up, and sleeping until a time you pick were.

## 0.5.2 (2026-12-30)

**Every safehouse of the story is properly unlocked now**, doors and elevators included.

Fixed:

- **Locked doors:** the Y Hotel suite, the Penthouse, the Bayside flat and the motel are unlocked when you pick them, or when all safehouses are open
  ([#3](https://github.com/aeternitas97/epilogue-vi/issues/3), [#4](https://github.com/aeternitas97/epilogue-vi/issues/4)).
- **Elevators:** those of the Y Hotel go up to the suite again, and the Penthouse's own pair goes up to its floors.
- Loading a save that starts at a safehouse: your partner's home life and Lucia's bed no longer depend on which part of the mod starts first.
- Switching off in the days after VCIA Takedown no longer closes the Y Hotel, which is the story's own home there.

New:

- **Extended Home Life**, a switch for the game's own home life at Key Lento, the motel and Bayside, whichever of the two you play. You interact with your
  partner through **the game's own interaction prompt**, and **Head out** and the heart work.
- The optional library it needs comes ready-made for Windows and Linux in the ZIP's `optional` folder. PengVIn's package has it built in.
- With the library, Lucia uses the game's own bed scene and sleep menu at Key Lento, on her own side.
- **Switching off leaves a clean save.** After going back to the days after VCIA Takedown, the mod asks whether your story should stand there or at its
  ending again. Switching the script off in VISE's own list puts everything back too. In each case the mod asks the game for an autosave.

Changed:

- The library is the same on Windows, Linux and PengVIn, built from one file.
- Tested on Windows 11 with Tequila 1.0.0, and together with Homestead 0.5.3 and ViceGarage 0.6.0 on PengVIn.

## 0.5.1 (2026-12-30)

Nothing changes in the game. If you have 0.5.0 from GitHub or a mod site, you can keep it.

- The PengVIn part of the mod now lives in this repository, in the folder `pengvin`, instead of in PengVIn's community mods.
  PengVIn's mod catalog can link straight to it, so updates get there sooner.
- For PengVIn there is a ready-made package beside the ZIP on the Releases page.

## 0.5.0 (2026-12-30)

New:

- Your partner lives with you at Key Lento, the motel and Bayside, on every launcher: home in the evening, about the place, and
  in bed at night.
- On PengVIn the game's own routine for these homes runs again when you play Jason, as it did in the story.
- An optional library, with a guide in `library/README.md`, that brings this routine to Windows and other Linux launchers. You
  build it yourself from one file.
- Bayside looks as it did when the two lived there, with their furniture and a made bed, instead of Boobie's things.
- Lucia has her own side of the bed at Key Lento, so both can lie in it at the same time.
- Dolores can be fed at her tank, once a day in the game's calendar. It gives a small focus boost, as in Chapter 1.
- A switch for all safehouses: every safehouse of the story is open and on the map. Off by default. Key Lento joins them
  once it is rebuilt, or when the rebuild is set to free.
- Cars at home. A car you leave within about 45 metres of your home stands there again after loading, up to three at each
  home. Jason's and Lucia's own cars are always the game's real ones, never copies, so garages and the Scooter Bros app stay
  right, on every launcher. A car from the street is rebuilt if the game hasn't kept it. On by default, with a switch of its own.
- A switch for the partner at home. On by default.

Changed:

- On PengVIn the mod changes a few numbers in the game's memory again: the chapter in which your home has its home life,
  and one jump in the game's own script for it, which would crash the game when you pick "Head out". All of it is put back
  when you switch it off or close the game. The savegame is not touched by it.
- Stairs, boards and the punching bag at Key Lento are repaired too, should the story have left them broken.
- The readme credits everyone whose work the mod builds on, the compatibility page lists the mods we know of, and the
  installation guide explains how to get a save back to normal.

## 0.4.2 (2026-12-29)

Fixed:

- Switching the epilogue off and on again opens the home you had picked. Before, it stayed closed and no home was on the
  map. Key Lento isn't paid for twice.
- The way back after the ending: your money stays noted until the game has really paid it back, also when the game
  refuses to go back.
- Switching the epilogue off before the way back has begun cancels it. It no longer starts by itself later.
- Switching the epilogue off, or reloading the script, while Lucia is in the bed at Key Lento gets her up again.
- If the list of times at the bed closes without an answer, Lucia gets up.
- Leaving Key Lento just as Dolores' tank appears no longer leaves a tank behind.

## 0.4.1 (2026-12-29)

New:

- Lucia can sleep at Key Lento in every version, not just on PengVIn. She lies down in the bed, picks a time, and wakes up
  with the same stamina boost Jason gets.

Changed:

- The PengVIn version no longer changes anything in the game's memory for this. All versions now run the same script.

## 0.4.0 (2026-12-29)

New:

- Only the home you picked is on the map. The others leave it, and come back when you switch the epilogue off.
- One home at a time, as in the story.
- Dolores is back in her tank at Key Lento.
- PengVIn version only: Lucia can use the bed at Key Lento. The way comes from Keys to the Keys by fb6cujo.

Fixed:

- Switching off "Start after VCIA Takedown" gives the story back at once.
- Switching the mod off closes a question that is still open.
- If the bank doesn't answer, the mod says so, and nothing is paid.
- Nothing is held back unless it could be noted in the savegame first, and notes that can't be read are left alone.
- The map mark of a home the mod opened is now really taken away again.

## 0.3.0 (2026-12-29)

First public version.

- The finale leaves the map and the mission list once the story is over.
- Choose your home among the story's safehouses.
- Key Lento can be rebuilt for $75,000, or for free with a switch.
- The Chapter 2 motel is open and tidy again.
- Saves that finished the story before the mod was there are recognised. "Start the epilogue now" is there in case not.
- "Start after VCIA Takedown" for free roam before the end of the story.
- Experimental: go back to the days after VCIA Takedown.
