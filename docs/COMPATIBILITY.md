# Compatibility

## The short version

While the epilogue runs, only the story home you picked is open and on the map, or all of them with **All safehouses**. Switching it off brings back what
the story had. Epilogue VI leaves Key Lento alone if another mod
has already rebuilt it.

Let only **one** mod change the same thing. That goes above all for Key Lento and for the story itself.

Switching the epilogue off, or removing the mod while the game runs, only takes back what Epilogue VI did. What you own through other mods stays.

## Launchers

| Launcher | State |
| --- | --- |
| PengVIn (Linux), VISE 1.2.0 | Tested. More briefly with VISE 1.2.2 |
| Tequila 1.0.0 (Windows 11), VISE 1.2.2 | Tested, with and without the library |
| Everything else that runs VISE | Should work, not tested yet. Reports are welcome. |

## Homestead and ViceGarage

Tested on PengVIn: Homestead 0.5.3, ViceGarage 0.6.0 and Epilogue VI with its library, all three at once, on a copied save.

| | |
| --- | --- |
| Epilogue on | The home you picked is open, the garages are yours |
| Epilogue switched off | The finale is back, the story's homes are as before, the garages are still yours |
| Epilogue VI's file removed while the game runs | The same |
| Key Lento **bought in Homestead** | Stays furnished and stays Homestead's, with the epilogue on and off |

There was no error in the log in any of these. **Not tested yet:** **Lives here** in Homestead together with **Partner at home** (use one of
the two), and a car standing in a ViceGarage lot at the moment the epilogue is switched off.

Both mods can bring Key Lento back, so pick one:

- **Rebuild it in Epilogue VI** if you only want the house as your home. Don't buy it in Homestead as well. Homestead still
  lists it for sale; ignore that.
- **Buy it in Homestead** if you want to furnish it. If you then choose Key Lento in Epilogue VI, it notices that the house already stands
  and charges nothing.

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
| ViceGarage | Yes, tested with 0.6.0 | Garages stay yours with the epilogue on, off or removed. A car that is in one of its lots is left there |
| Vice-Parq, Real Garages VI and other garage mods | Should work, not tested | A car that is in a garage of the game is left there. Switch **Cars at home** off if a garage mod is to decide alone |
| Load Where Saved | Yes, tested | It keeps your cars where you left them too. |
| Police, traffic, weapon, graphics and sound mods | Should work | They don't touch the same things |

"No" means: not made for each other. We have not tried every pair, and a save can end up with homes that neither mod
closes again. Changing from one to the other? Get the save back to normal with the first one before you install the next:
[Getting a save back to normal](INSTALL.md#getting-a-save-back-to-normal).

## For mod authors

- The mod's own changes to Key Lento are ordered under the name `epiloguevi`, so they can be told apart from yours.
- It listens to one VISE event, `epilogue_vi:config`, with a table: `enabled`, `early`, `free`, `all`, `partner`, `extended` and `cars` (true or
  false) and `home` (a home's key). `house`, `bed` and `library` are for its library only. It emits one event for the library, whether
  that is there or not: `epilogue_vi:partner` with `on` and `bed`, once a second, and more often while the picture is dark.
- Its notes are in the savegame under a name of their own, through `vise.gameui.save_set`.
