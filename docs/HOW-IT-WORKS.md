# How it works

For the curious, and for anyone who wants to build on it. All of this version is in `scripts/epilogue_vi.luau`.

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
open at a time, as in the story. Whether a home is on the map is a mark of its own ("discovered"): the mod sets it for the
home you picked, clears it for the others and puts the old marks back at the end. The deed is asked for the way the story does it. For two homes
that brings nothing, so theirs is put beside the others directly.

**Key Lento and the motel** get their looks back only while you are near, and are left to the story again when you go. Dolores'
tank is an object the mod sets over her on its table.

**Lucia's bed** at Key Lento is Jason's alone in the game: its REST prompt asks for him. For Lucia the script puts up a prompt of
its own, in the game's style, and then uses the game's own functions: she lies down at the bed's own resting place, the
screen goes dark, the clock moves on, the stamina boost is switched on, the game is asked to save, and she gets up. Nothing in
the game's memory is changed.

**What is stored where**

| Where | What |
| --- | --- |
| VISE's storage, for all saves | The three switches |
| The savegame | Whether the epilogue runs, what was held back, your home, which homes were on the map, whether Key Lento is paid for |

**Game version.** The numbers in the script belong to game version 1.0.2.1. Another version needs new ones.
