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

**Lucia's bed** at Key Lento is Jason's alone in the game: its REST prompt asks for him, and its scene is made for him. The game also has that scene for
Lucia, but there she comes and goes on the side where this house has a wall. And it has her own movements for this very bed, from Chapter 1.

- *With the library* the prompt asks for Lucia while you play her, and the house loads her scene. In the loaded scene, getting in, getting up and waking up lead to
  her movements from Chapter 1. Those are made around another point of the house than the scene, so the library also tells the game where they belong,
  for these movements in this scene alone. The camera shots of her waking up are left out, as they would film the empty side. All of it happens
  only while you are Lucia and near the house, and is put back when you leave. Prompt, menu, phone and alarm are the game's. Jason's bed and those in the other
  homes are never touched.
- *Without it* the script puts up a prompt of its own, in the game's style, and plays the same movements. The blanket is part of the bed, and the game sets its
  own bed right again a moment after anything moves it. So the script hides that one, puts a second bed in its place and moves the blanket of
  this one with her. While she sleeps the clock moves on, the stamina boost is switched on and the game is asked to save. The same is there with the
  library when it came too late for the house, until you have been away once. Then the second blanket gets the red cover too, which only the
  library can give it.

**Waking up.** A savegame notes where you were, and the game looks for a place to wake up near it. If there is none, it takes the home of the present part of the
story. The library steps in at that one question and answers with your home. Without it, the script sees that you were put somewhere else and brings
you home before the picture comes back.

**Talk at home.** One of the game's scripts starts all talk between the two at home. It gets a conversation picked by how far the story is, not by the home,
and hands its number to six of the game's functions: make it, load it, add the two speakers, play it, ask how far it is, stop it. The library looks at the
number when the conversation is made. If it belongs to the last missions or to another home, another number goes to all six instead: a greeting if you just
came in, otherwise everyday talk, begun by the same person. It never starts a conversation by itself. Talk while waking up, goodbyes and remarks about
what somebody does stay as they are. Without the library the script looks ten times a second whether a conversation of a list has been made,
stops it before the first word and plays another.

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
