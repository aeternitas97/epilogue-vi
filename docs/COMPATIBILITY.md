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
| Tequila 1.0.0 (Windows 11), VISE 1.2.2 | Tested with 0.5.5+hotfix1 and the library (an earlier build in eight starts, the final one in one); with only the script in 0.5.2 |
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
| Load Where Saved | Yes, tested | It keeps your cars where you left them too, and it decides where you wake up. |
| Do Not Disturb and others that change calls, texts or the character wheel | Should work, not tested | With the library, Epilogue VI answers some of the same calls of the game. VISE gives each one to a single mod; what is taken already stays with the other mod, and that part of Epilogue VI is left out. Seen for waking up with Load Where Saved; for the rest it is how VISE works |
| Mods that give many things a new name, such as car names | Yes | They can use up the text labels VISE has for all mods together. Since 0.5.5+hotfix1, Epilogue VI's questions open all the same. To give VISE more room, see [Troubleshooting](INSTALL.md#troubleshooting) |
| Police, traffic, weapon, graphics and sound mods | Should work | They don't touch the same things |

"No" means: not made for each other. We have not tried every pair, and a save can end up with homes that neither mod
closes again. Changing from one to the other? Get the save back to normal with the first one before you install the next:
[Getting a save back to normal](INSTALL.md#getting-a-save-back-to-normal).

## For mod authors

- The mod's own changes to Key Lento are ordered under the name `epiloguevi`, so they can be told apart from yours.
- It listens to `epilogue_vi:config`, with a table: `enabled`, `early`, `free`, `all`, `partner`, `extended`, `cars` and
  `canon` (true or false), the experimental feature's two switches, and `home` (a home's key). All other fields are for its library only. It emits events for the library, whether that is there or
  not: `epilogue_vi:partner` once a second, and more often while the picture is dark, and now and then `epilogue_vi:saves`, `epilogue_vi:wake` and
  `epilogue_vi:look`. It also exchanges two messages with the experimental feature's script.
  Send only well-formed tables there. Since 0.5.5+hotfix1 the library takes only the exact messages of a real second copy for one, and rests then until the next start of the game.
  A script that sends exactly what the library of 0.5.0 or 0.5.1 sends still makes it rest: that can't be told apart from a real old copy.
- The library still reads its savegame note from two threads, while VISE's header keeps that call for the script's thread: VISE offers no other way to read a savegame's note at the
  moment the game decides where a loaded game starts. We are asking the catalog's reviewer for the supported way. VISE guards the store itself, and we have seen no fault from it.
- With **True Canon Endings** on, it changes a few map pieces. During missions and when it is switched off they are the game's.
- Two messages through `GameUI.hint` in the very same tick leave the pause menu without its buttons. A question of VISE's with a title posts such a message too.
  Epilogue VI keeps its own apart, but no script can see another's.
- Its notes are in the savegame under a name of their own, through `vise.gameui.save_set`.

<details>
<summary>⚠️ <b>Spoiler: the experimental feature's messages, for mod authors</b> (click to show)</summary>

- It listens to `epilogue_vi:config`, with a table: `enabled`, `early`, `free`, `all`, `partner`, `extended`, `cars`, `tomas`, `feeding` and
  `canon` (true or false) and `home` (a home's key). All other fields are for its library only. It emits events for the library, whether that is there or
  not: `epilogue_vi:partner` once a second, and more often while the picture is dark, and now and then `epilogue_vi:saves`, `epilogue_vi:wake` and
  `epilogue_vi:look`. To Tomas' script it sends `epilogue_vi:tomas` once a second, which answers with `epilogue_vi:tomas_here`.

</details>
