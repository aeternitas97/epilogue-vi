# How it works

For the curious, and for anyone who wants to build on it. Almost all of it is in
`scripts/epilogue_vi.luau`, which is the same for every launcher. A small [optional library](../library/README.md) adds the game's own home life at
Key Lento, the motel and Bayside. The PengVIn package has that library built in, and a settings page. Its source is in the folder
[`pengvin`](https://github.com/aeternitas97/epilogue-vi/tree/main/pengvin).

**Holding a mission back.** The game keeps a list of content that is switched on, and a main mission is on offer while its
content is. The mod switches that off with the function the game itself uses, and clears two flags of the mission's entry
in the mission list. The step of the story behind it stays active. Nothing is passed, failed or skipped, which is why the
missions can come back.

**Knowing that the story is over.** The game marks its endings with tags. The mod waits until one of them is set and none
of the closing parts is running any more, for ten seconds in a row. After "Story complete", the game loads a state from
before the finale, but the tags stay in it. That is how the mod also knows a story that ended before it was installed.

**After every load** the game puts the finale back on offer. The mod reads its notes and holds it again within seconds.

**Homes.** Each safehouse has a switch, a map icon and a deed. The mod sets the ones of the home you choose and notes which
of them it set itself, so that only those are undone later. Only one home is
open at a time, as in the story, unless **All safehouses** is on. Whether a home is on the map is a mark of its own ("discovered"): the mod sets it for the
home you picked, clears it for the others and puts the old marks back at the end. The deed is asked for the way the story does it. For two homes
that brings nothing, so theirs is put beside the others directly.

**Key Lento and the motel** get their looks back only while you are near, and are left to the story again when you go. Dolores'
tank is an object the mod sets over her on its table.

**Lucia's bed** at Key Lento is Jason's alone in the game: its REST prompt asks for him. For Lucia the script puts up a prompt of
its own, in the game's style, and then uses the game's own functions: she lies down on the side of the bed the game gives her
when Jason is the one you play, the screen goes dark, the clock moves on, the stamina boost is switched on, the game is asked
to save, and she gets up.

With the library it is the game's own bed. The library makes the REST prompt ask for Lucia while she is played, and has the game load the
lying-down scene it already has for her, on her own side, instead of Jason's. Both have to be settled before the house loads. The scene was not made for this room: getting in and out would
lead her through the wall, so the script darkens the picture for that moment and puts her beside the bed.
The game settles whose bed it is while the house loads, and a save can start right there. So the library looks for the prompt while the game is still
starting, and changes it as soon as the save runs.

**Doors and elevators.** A safehouse the story has closed can have a locked door. The script asks the game to unlock the doors it knows, by their numbers, once a second
while the home is open and you are near, and takes the request back when the home is closed again and you are away. The Y Hotel's elevators leave out the suite's
floor while a certain condition of the story is active, and the Penthouse's own elevators do the same with another one. While you are near, the script switches that
condition off and notes it in the savegame. It switches it on again when you leave or the epilogue ends, but never while you are still upstairs.

**Your partner at home.** The game has a script for every safehouse that decides what your partner does there. For Key Lento it
is only allowed to run in Chapter 1, for the motel in Chapter 2 and for Bayside in Chapter 3. The library finds that entry in the game's memory and writes the present chapter's
number into it, as long as that is your open home. Bayside's entry also names chapters it must not run in; those
are replaced by one that is long over. It writes the old numbers back when you switch **Extended Home Life**, the partner or the epilogue
off, move out, or close the game. Scripts can't write to memory, so without the library (and whenever it doesn't find the
entry) the script does a simpler version by itself: it takes your partner home in the evening, sends them to the game's own resting
places there, and puts them to bed at night while you aren't looking. When you play Lucia
with the library, the game keeps Jason at home but has little for him to do in these homes, so the script sends him to its places
there and leaves the rest to the game.

**"Head out".** The partner's menu offers it in every home. In the older homes the game's script then follows a pointer that is not
there, and the game closes. Before a home's script may start, the library looks for that one jump in the script and leads it past the
crash. If it cannot find it for certain, the home life stays off.

**Bayside.** After the story moves on, the flat is Boobie's: other furniture and a bare bed. The script asks the game to take that
furniture out and put the couple's own in, with the game's own functions. The game refuses this while it is holding on to something in
the loaded flat. So after loading a savegame it is done while the screen is still dark, and otherwise tried again every second.

**Cars at home.** When you get out of a car within about 45 metres of your home, the script notes its place, heading and the
number the game gives to every car it keeps, in the savegame, one list for each home.

- *Cars the characters own.* The game has a list of them: which garage each one is in, and which one each character has out in the
  world. After loading a save it takes the played character's car back to the story's last home. For some ten seconds after a
  load these cars are awake wherever they are, so the script finds them by their number across the whole map and puts them back in
  their spot. It looks once more a second later, in case the game has moved one again. A car it missed is moved when the game wakes it at a home of the story. An owned car is never made, deleted or changed, and one
  that has gone into a garage, or that you have sent for, is left alone.
- *Cars from the street.* No garage knows them. For these the script also notes the model and the parts. If the game has not
  kept the car, it asks for the same model, puts the parts on and sets it down once you are near but not watching.

Boats, aircraft and cars that belong to a running mission are left alone.

**Dolores' mouse** is an object that is there for a few seconds. The day she was last fed is noted in the savegame.

**What is stored where**

| Where | What |
| --- | --- |
| VISE's storage, for all saves | The switches |
| The savegame | Whether the epilogue runs, what was held back, your home, which homes were on the map, whether Key Lento is paid for, which elevator floors were locked, the day Dolores was last fed, the cars left at each home |

**Game version.** The numbers in the script belong to game version 1.0.2.1. Another version needs new ones.
