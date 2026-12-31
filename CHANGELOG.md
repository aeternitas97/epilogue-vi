# Changelog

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
