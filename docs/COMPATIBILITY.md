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

Tested together: Homestead 0.5.3 and Epilogue VI 0.5.0, on PengVIn. Both run, and Key Lento stands again when it is rebuilt
through Epilogue VI, with its bed, your partner and Dolores. Not tested yet: Key Lento **bought in Homestead** while the
epilogue runs, and **Lives here** in Homestead together with **Partner at home**. Use one of those two.

Both mods can bring Key Lento back, so pick one:

- **Rebuild it in Epilogue VI** if you only want the house as your home. Don't buy it in Homestead as well. Homestead still
  lists it for sale; ignore that.
- **Buy it in Homestead** if you want to furnish it. If you then choose Key Lento in Epilogue VI, it is meant to notice
  that the house already stands and to charge nothing.

You may see two house icons there. Homestead's guide mentions this too: one is the story's own home, the other is
Homestead's.

## Other mods

| Mod | Together? | What to know |
| --- | --- | --- |
| Homestead 0.5.3 | Yes, tested | Rebuild Key Lento in one of the two, see above |
| Keys to the Keys | **No** | Both rebuild Key Lento, make it your home and change its bed. Use one of them |
| Home Sweet Home, Jason's House and others that rebuild Key Lento | **No** | Same house, same changes. Use one of them |
| Bayside Safehouse, Y Hotel Safehouse, Starlet Motel Safehouse, Checking Out | **No** | Epilogue VI opens and closes the same homes. Let one mod do it |
| The World Is Yours | **No** | Both change what comes after the ending |
| Mods that skip, replay or unlock story missions | Not at the same time | Switch **Epilogue** off and save before you use them |
| Savegame editors | Not at the same time | Switch **Epilogue** off and save before you edit the story or the homes of that save |
| ViceGarage | Yes, tested with 0.6.0 | A car that is in one of its lots is left there |
| Vice-Parq, Real Garages VI and other garage mods | Should work, not tested | A car that is in a garage of the game is left there. Switch **Cars at home** off if a garage mod is to decide alone |
| Load Where Saved | Yes, tested | It keeps your cars where you left them too. |
| Police, traffic, weapon, graphics and sound mods | Should work | They don't touch the same things |

"No" means: not made for each other. We have not tried every pair, and a save can end up with homes that neither mod
closes again. Changing from one to the other? Get the save back to normal with the first one before you install the next:
[Getting a save back to normal](INSTALL.md#getting-a-save-back-to-normal).

## For mod authors

- The mod's own changes to Key Lento are ordered under the name `epiloguevi`, so they can be told apart from yours.
- It listens to one VISE event, `epilogue_vi:config`, with a table: `enabled`, `early`, `free`, `all`, `partner` and `cars` (true or
  false) and `home` (a home's key). `house` is for its library only. It emits one event, and only once the library has made itself
  known: `epilogue_vi:partner` with `on`, once a second.
- Its notes are in the savegame under a name of their own, through `vise.gameui.save_set`.
