# Contributing to Epilogue VI

Pull requests, ideas and bug reports are all welcome, and so are first-timers.

## Being good to each other

- Be kind and patient. People here have different experience, languages and setups.
- Criticize the code or the idea, not the person.
- Insults, harassment and discrimination have no place here. Such comments are removed.

## Opening a good issue

1. Check that you have the newest version, and whether [somebody has reported it already](https://github.com/aeternitas97/epilogue-vi/issues?q=is%3Aissue).
2. Open an [issue](https://github.com/aeternitas97/epilogue-vi/issues/new/choose) and pick **Something doesn't work**. The form asks for what we need.
   One problem per issue, please.
3. Add `vise.log`, copied right after the problem. Look through it first: folder names can contain your user name.

**Have an idea?** Open an issue too, and describe what you'd like to see in the game.

Please keep story spoilers out of titles.

## Before you build something

- **Small fix:** just send the pull request.
- **Something bigger**, such as a new feature: open an issue first, so we can talk it over before you put the work in. You can also reach me on
  Discord: `calebmaestro`.
- [How it works](docs/HOW-IT-WORKS.md) explains the mod, and the [README](README.md#for-developers) shows which folder holds what.

## What to keep in mind

- **It runs on every launcher.** The script needs only VISE. Extras for one launcher are fine as optional files.
- **The script works alone.** The library in `library` adds to it. It is one source for Windows and Linux.
- **It can be undone.** With the epilogue switched off, the save is back where the story left it. No mission is completed, skipped or deleted.
- **Give credit.** If you build on somebody else's mod, name it in the pull request, so it gets into the README.
- **Mind the size.** VISE refuses a script over 262,144 bytes. `epilogue_vi.luau` is at 261,653, so something new needs room made first.

## Making the change

1. Fork the repository and make a branch from `main`.
2. Change `scripts/epilogue_vi.luau`, then copy it to `pengvin/scripts/`. Both have to be the same. The same goes for the files in `library` and
   `pengvin/library`. The experimental feature's script is changed in another place: see the fold below this list.
3. Changed the library? [Its README](library/README.md) shows how to build it. Leave the ready-made files in `optional` as they are; they are
   built for each release.
4. Try it in the game, on a **copy** of your save. Load, save, load again, and switch the epilogue off once.
5. If you can, add a check to `test`. We run those before merging. Tests for contributors: see [Testing](docs/TESTING.md). Some of the test files tell how the story ends; each says
   so in its first line.
6. Open the pull request and fill in the form. Not everything has to be tested; just say what you tried and what you didn't.

<details>
<summary>⚠️ <b>Spoiler: changing the experimental feature's script</b> (click to show)</summary>

For Tomas, change `pengvin/tomas/tomas.luau` and run `pengvin/tomas/join.sh`, then copy `epilogue_vi_tomas.luau` to `scripts/`.

</details>

Version numbers and the changelog are done at release.

## Useful links

- [How it works](docs/HOW-IT-WORKS.md): the mod from the inside
- [Compatibility](docs/COMPATIBILITY.md): other mods and launchers
- [VISE](https://github.com/letilav0/VISE): the script loader the mod runs on
- [Luau](https://luau.org): the language of the script
- [Creating a pull request from a fork](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request-from-a-fork): GitHub's own guide
