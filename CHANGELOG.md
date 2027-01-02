# Changelog

## 0.5.5+hotfix1 (2027-01-01)

**0.5.5 Hotfix 1**

Fixes only, no new content. On Windows the homes work again as they should, and the mod's questions can no longer repeat without end.

Fixed on Windows:

- **Bed, wardrobe and fridge did nothing at a home you picked** ([#5](https://github.com/aeternitas97/epilogue-vi/issues/5)). The mod could not give you the home's deed, because it looked for the game at a
  fixed place in memory. On Windows the game lies somewhere else. The mod now asks VISE where the game is. If you live in such a home already, the deed comes by itself after loading.
  Reported by **marcocostello** and **Solvin-gif**.
- **Saving without the library** had the same fault: a home the mod had opened stayed open in the savegame.
- **Lucia's bed at Key Lento, with the library:** it searched for the bed's prompt in a part of memory that is empty on Windows. It now searches all of the part the game can use there.

Fixed everywhere:

- **Two text boxes in turn, without end.** When the list of answers could not open, for example because other mods had used up VISE's text labels, the mod asked its two questions again and again.
  Reported by a player on Windows.
  - The list now has two more ways to show its answers, so it opens even then.
  - If it still fails three times, the mod stops asking until the next start of the game, and a page says so: "No choice was made." It also says how to get the last missions back. Where a setting in `vise.ini` can help, a second page names it.
  - You can choose without the list, too. The mod's menu page has a row for each home, such as **Home: Key Lento**, and **Go back to the days after VCIA Takedown** (experimental: save first).
    That row, and Key Lento while it still has to be paid for, need a second press within 15 seconds.
- **The bedroom at Key Lento stayed half built** if you were at the house when you chose it as your home. It is finished within seconds now.
- **A leftover at Key Lento** is out of sight now, and so is the game's prompt to look at it. Details are in the fold below.
- **Below the deck after an answer.** The button that answers a question no longer does something else in the game as well, such as a jump over the railing.
- **If a part of the mod runs into an error,** that part switches itself off and says so once. The rest goes on, and switching **Epilogue** off still works. Before, one error could stop the whole mod without a word.
- **Other things that could repeat or hang** now end: a list that is open when a mission begins, the screen goes dark or you die is closed and asked again later, reminders come a few times at most, and the mod gives up bringing you
  home if something else keeps moving you.
- **The library could rest without need.** Two installed copies of it keep apart by a short message. The library also took some wrongly formed messages from other scripts for an older copy of itself, and then rested until the next start of the game: no Extended Home Life, and not
  the game's own bed menu for Lucia at Key Lento. It now accepts only what a real copy sends. We saw this only with a test script and know of no mod that caused it.

Found by **gw1337**, who reviews the mod for PengVIn's catalog:

- **Savegames right after a script reload.** When VISE loads a changed script anew in the running game, the library could forget for about a second which homes to write back as the story has them. A save made in that moment could keep the mod's homes as open. Fixed in the script and in the library.
- **The library's note that the mod is switched off** (`epilogue_vi_home.off`) stays right when writing it fails once: it is tried again every minute, and the log says so once.
- **When another mod already has one of the game's calls the library answers,** the log says it in plain words. Only that part of the library is off.
- **A check before reading.** The library checks VISE's table before it reads its note in the savegame.

<details>
<summary>⚠️ <b>Spoiler: the leftover at Key Lento</b> (click to show)</summary>

- **A second Dolores under the porch stairs of Key Lento.** She belongs to the burned house. She and her eggs are out of sight while the house is rebuilt, and so is the game's prompt to look at her.
  Switch the mod off, and they are back. Dolores in her tank is not touched.

</details>

<details>
<summary>⚠️ <b>Spoiler: one home's rule with True Canon Endings</b> (click to show)</summary>

- **The Penthouse could stay open with True Canon Endings on.** It closed only once you had picked another home. Now, if you live there or have no home yet, the Starlet Motel is your home at once, for free, and the mod then asks
  where you want to live. Switch the option off, and it is as before. With only the script, the game itself still counts the Penthouse as an open home, so you may wake up or switch character there. Reported by a player.

</details>

<details>
<summary>⚠️ <b>Spoiler: fixes for the experimental feature at Key Lento</b> (click to show)</summary>

- **Tomas sank into his crib** when you came back from far away. He keeps his height now.
- His crib is found even when the game's own list leaves it out.
- **FEED** also shows when other mods have used up VISE's text labels.
- Things for Tomas that were still on their way when the script was unloaded kept places in VISE's list of 64, which all scripts share, until the game closed. They are let go of now. Found by **gw1337**. Still a limit: the game makes such a thing all the same afterwards, under the house floor, and no script can remove it then.

</details>

Tested in the game on Linux, on PengVIn:

The final build, started three times with VISE 1.2.6 (in the first two, the library still left out two lines of its log):

- It starts, and the leftover at Key Lento and its prompt stay gone, also after a trip far away.
- The script loaded anew in the running game: everything is given back and set up again, and a save made right after has the homes as the story has them. Loaded in a fresh start, all is as before.
- The mod's menu page, a question's list, REST at the bed, and switching the mod off.

Earlier builds of this version, with VISE 1.2.0:

- Key Lento chosen with its new menu row while standing in the house: the bedroom is finished a few seconds later.
- The leftover at Key Lento and its prompt are gone, also after a trip far away, and back with the mod switched off. Feeding Dolores in her tank is still offered.
- With VISE's text labels and text keys used up on purpose, two questions one after the other opened their lists with the right words.
- With everything VISE has for such texts used up on purpose: three tries about ten seconds apart, then the two pages, once each. Nothing more came in the next minute, and the game stayed playable.
- An answer given at the railing of the deck: Lucia stayed where she was (tried once).
- Saved, closed the game, started it and loaded: the home is as before, and the leftover and its prompt are still gone.
- **Go back to the days after VCIA Takedown**, first press only: its page comes up.
- A part of the mod made to fail on purpose: one page says so, the rest goes on, and **Epilogue** can still be switched off.
- Twelve kinds of wrongly formed messages from another script: the mod's script ignores them, and the library goes on working. A message in the form a second copy sends still makes it rest.

<details>
<summary>⚠️ <b>Spoiler: tests of the two parts above</b> (click to show)</summary>

- With the library: the Penthouse as home, **True Canon Endings** switched on: the motel at once, then the question; the elevators leave out the Penthouse's floors. Switched off again: the Penthouse is home again.
- Tomas lies at the same height before and after a trip far away, and **FEED** shows with the text labels and keys used up. After saving, a restart and loading, all is as before.
- On Windows, with the earlier build: the same rule for the Penthouse, on and off again, and **FEED** with the text labels and keys used up. The Penthouse's elevators were not tried on foot after coming back.

</details>

Tested on Windows 11, with Tequila 1.0.0 (Classic) and VISE 1.2.2:

- The final build, one start, without an error in the log:
  - It starts with the library, and the library finds Lucia's bed prompt at Key Lento.
  - The leftover at Key Lento and its prompt stay gone, also after a trip far away and after switching the mod off and on.
  - Two minutes of standing at Key Lento: no hitch warning from VISE in any of 12 ten-second stretches. The earlier build had them in 13 of 15: its part that switches the prompt off read the game's memory far more often.
- An earlier build of this version, before the fixes found by gw1337. Eight starts, without an error in the log:
  - The deed of the home arrives, and at Key Lento bed, fridge and wardrobe are offered.
  - With VISE's text labels used up, with the text keys used up too, and with everything used up: the lists opened the second way and the third way, and in the last case the mod gave up after three tries and showed its two pages once.
  - The library finds Lucia's bed prompt at Key Lento. Two searches missed it, and the next one found it each time.
  - The bedroom is finished at once, and the leftover and its prompt are gone.
  - The new menu rows are there, and **Home: Starlet Motel** works.
- A still earlier test build: REST and the wardrobe at Key Lento with both characters, and saving without the library.

Not tested, and what remains:

- Tequila 1.1.0, which the reports came from, Tequila Native, and VISE 1.3.0, which came out on 1 January.
- On Windows, the final build did not repeat what only the earlier build was tested for: the deed, bed, fridge and wardrobe, the questions, the menu rows, and the parts in the fold above.
- On Windows: the fixes found by gw1337, which came after the eight starts there. The script loaded anew was tried on Linux; the library's note that the mod is off, written again after it failed, and the log's words about a call another mod has were tested outside the game only.
- On Windows, VISE still logs single hitch warnings when loading, arriving, leaving and switching the mod off or on.
- In the game: really going back with the new row (its second press), the home rows other than Key Lento's and Starlet Motel's, paying from a row, and the other repeats that now end. They were tested outside the game.
- Two real copies of the library side by side in the game.
- The library still reads its savegame note from two threads, while VISE's header keeps that call for the script's thread: VISE offers no other way to read a savegame's note at the moment the game decides where a loaded game starts. We are asking the catalog's reviewer for the supported way. VISE guards the store itself, and we have seen no fault from it.
- A script that sends exactly what the library of 0.5.0 or 0.5.1 sends still makes the library rest: that can't be told apart from a real old copy.
- Why the list could not open for the player who reported it is not known. We could only cause it on purpose.

## 0.5.5 (2027-01-01)

**0.5.5 Update**

Free play can follow the way your own story ended, your savegames stay right even without the mod, and a fault with the pause menu is fixed. One more new feature is experimental and sits behind a spoiler fold below.

New:

<details>
<summary>⚠️ <b>Spoiler: an experimental new feature at Key Lento</b> (click to show)</summary>

- **Tomas at Key Lento (experimental).** It works **only at Key Lento**, **only with Lucia**, and **only after you turn on his switch**, which is off by default. When Key Lento becomes your home and his switch is still off, the mod asks once in that savegame. You live there already? Turn on his switch in the menu. **Expect glitchy animations** until further work and patches are done: he can sit low in her arm and pass through it.
  He lies in his crib while the epilogue runs. Lucia can pick him up, walk around the house and its decks with him and lay him down
  again, and with **Feeding** on she can give him the bottle.
  - While she holds him she can only walk, only inside the home and on its decks, and she cannot crouch. After ten minutes she lays him down by herself.
  - He has a script of his own, `epilogue_vi_tomas.luau`. Put it beside `epilogue_vi.luau`. It comes only with the ZIP and with PengVIn's package, not with the single script file.

</details>

- **True Canon Endings**, off by default: free play follows the way your own story ended. It is for finished stories only.
  - After the ending the mod asks where life should go on, and this is now one of the answers, if you have the library. Or choose **Set your ending** in the mod's menu. A spoiler warning
    comes first, and your answer switches the option on. The switch counts for all your savegames. The ending itself is set for each savegame. You can change it or switch it off at any time, and what it changed goes back. Only money you paid for Key Lento stays spent.
  - Your choice can change who you can play and where you live. Behind the warning, the list says where you would start, and a hint afterwards says who can be played. You can still choose another home.
  - Part of the option takes effect a moment after you switch it on. If Key Lento has to be rebuilt for it, the mod asks
    before it takes the $75,000.
  - If you go back to the days after VCIA Takedown, the whole option rests.
  - You need the optional library for all of it; with only the script, just a part works.
  - What exactly it does, and its limits, is in a file of its own, because it gives the endings away: `docs/SPOILERS-True-Canon-Endings.md`.
- **Clean savegames.** What the game writes into a save about its homes is now what the story has there, while you play on in the home you picked. So the
  homes in a save are right even if the mod is gone one day. **Saves from 0.5.3 or older:** load and save each one once with 0.5.5.
- **Loading starts at your home.** A save made at a home that isn't yours any more now starts at the one you picked. Before, the game could begin at the old one and move you afterwards. Needs the library.
  With Load Where Saved installed, that mod decides. With **Epilogue** switched off, the game starts where the save says; the library keeps an empty file, `epilogue_vi_home.off`, beside itself for that. The very first start after updating can still begin at the home you picked, because the older version left no such file. After one start with 0.5.5 it is right.
- **Removing the mod:** the install guide now lists every file to delete.
- **Switching character starts at home.** Switch to the other one after a while apart, and they start at the home you picked, not at the story's own. Needs the
  library.
- **Phone texts that fit your home.** The two no longer write from the Penthouse when you live somewhere else, and a few reminders of the missions the mod
  holds back are not delivered. Needs the library.
- **For contributors:** contributing guidelines and a form for pull requests.

Fixed:

- **The pause menu could stop reacting:** it opened, but took no presses. This could happen when two messages came up at the same moment. The mod's messages now
  come one after the other.
- **Key Lento looked destroyed for a moment after loading.** The picture now waits, for a few seconds at most, until the house is whole.
- **Choose your home before the story was over.** The menu row already worked then, although the epilogue wasn't running. Picking a home could close the one the
  story had given you, and Key Lento could cost $75,000 and still stay a ruin. Until the epilogue runs on a save, the row now only
  says: "This is set when the mod is activated on your save."
- **Key Lento is never paid for without asking.** If another mod had rebuilt the house and was gone later, switching the epilogue on again took the $75,000
  without a question.
- **Waking up with All safehouses on.** On the first load after starting the game, a save made at another open home could put you at the home you had
  picked. The mod now leaves you where you saved.
- **The roof of Key Lento** is mended on the outside too. It still had the tarp on it after the rebuild.

Tested in the game with this version, on PengVIn:

- Starting at the picked home from a save made at a home that is closed now, with Key Lento whole from the first frame, and, with **Epilogue** switched off, starting where the game was saved.

<details>
<summary>⚠️ <b>Spoiler: how the experimental feature was tested</b> (click to show)</summary>

- Tomas, built into 0.5.5, was seen in the game on PengVIn: the question about him, answered with yes (it comes once Lucia has walked a few steps), picking him up, carrying him, his sounds, and laying him down at the crib. Feeding, and that she cannot crouch with him, were tried only earlier, as a test mod of his own. The answer "Not now" was tested outside the game only.

</details>

Not tested:

- 0.5.5 on Windows. It was tested on Linux with PengVIn; the scripts and the library are built from the same source for both.
- In the game: the new answer after the ending, the hint after it, and the fixes for **Choose your home** and for paying for Key Lento. They were tested outside the game.
- Waking up with **All safehouses** on: seen with a save made at the Penthouse and with Load Where Saved installed, not yet at the other homes or without that mod.
- A few parts of True Canon Endings. They are listed in its file.
- Whether rain still comes in at Key Lento.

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
