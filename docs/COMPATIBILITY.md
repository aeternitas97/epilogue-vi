# Compatibility

## The short version

Epilogue VI is careful with what other mods do. While the epilogue runs, only the story home you picked is open and
on the map; the story's other homes come back when you switch the epilogue off. It leaves Key Lento alone if another mod
has already rebuilt it.

Let only **one** mod change the same thing. That goes above all for Key Lento and for the story itself.

## Launchers

| Launcher | State |
| --- | --- |
| PengVIn (Linux), VISE 1.2.0 | Tested |
| Everything else that runs VISE | Should work, not tested yet. Reports are welcome. |

## Homestead

Tested together with version 0.5.3: both run, and Key Lento stands again when it is rebuilt through Epilogue VI.
Not tested yet: Key Lento **bought in Homestead** while the epilogue runs.

Both mods can bring Key Lento back, so pick one:

- **Rebuild it in Epilogue VI** if you only want the house as your home. Don't buy it in Homestead as well. Homestead still
  lists it for sale; ignore that.
- **Buy it in Homestead** if you want to furnish it. If you then choose Key Lento in Epilogue VI, it is meant to notice
  that the house already stands and to charge nothing.

You may see two house icons there. Homestead's guide mentions this too: one is the story's own home, the other is
Homestead's.

## Other kinds of mods

| Mod | Notes |
| --- | --- |
| Other mods that rebuild Key Lento, such as Home Sweet Home | Use one of them only. |
| Keys to the Keys | Both change the bed at Key Lento and the story's homes. Use one of them only. |
| Load Where Saved | Not tested together yet. It changes where you wake up after loading, which Epilogue VI doesn't touch. |
| Mods that skip, replay or unlock story missions | Can undo what the epilogue does, or the other way round. Switch **Epilogue** off before you use them. |
| Savegame editors | Switch **Epilogue** off and save before you edit the story of that save. |
| Police, traffic, weapon, graphics and sound mods | They don't touch the same things. |

## For mod authors

- The mod's own changes to Key Lento are ordered under the name `epiloguevi`, so they can be told apart from yours.
- It emits nothing, and it listens to one VISE event, `epilogue_vi:config`, with a table: `enabled`, `early` and `free`
  (true or false) and `home` (a home's key).
- Its notes are in the savegame under a name of their own, through `vise.gameui.save_set`.
