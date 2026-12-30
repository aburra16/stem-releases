# Stem releases

The released files of Stem, a knowledge pack for a [Tapestry](https://github.com/TapestryProtocol/tapestry) instance, and the kit that connects an assistant to a brain that holds it. Each release is two files: a weft, and the text file that its weft names.

## Stem 1.2.0

| File | sha256 |
|---|---|
| `stem-1.2.0.weft` | `36b164a49747a930ce5287e9c63c10039f18f2d739588ab40d667e5733816339` |
| `stem-1.2.0.text` | `aa3cb9252e669a6177aad757d9487841925120a6a319d6d11fe288aaa15fc06a` |

The weft is named `stem` and is at version 4. It sits on `meaning` version 1, and on the firmware file whose sha256 is `620b30036b4bf970f56da0ba984ac0cae0117d2b2a2c11ea1ad7559fdf21c437`. That is `firmware-slim.warp` among Tapestry's first-install files.

To have a first install offer it, name the weft's address in the instance's environment: `TAPESTRY_SETUP_PACKS=stem=<the address of stem-1.2.0.weft>`. The entry's name has to be `stem`. Setup looks for the text file beside the weft, at the same address with `.text` for `.weft`, and checks its hash against the weft's header before it loads anything.

Use addresses that are pinned to a commit of this repo, so the files can't change under an install.

It loads only on a Tapestry build that takes a weft together with its text file.

## Connecting an assistant

`assistant-setup/` connects Claude Code on your machine to a brain that holds Stem 1.2.0. Get this repo, then follow the readme in that folder:

```bash
git clone https://github.com/aburra16/stem-releases.git
```

`assistant-setup/method.md` is the method of release 1.2.0 as one page, written from the release's own entries. Its sha256 is `4cfcb7c4c8deedb2f80447a1edb71bb8fa0fc8019a2a72b770385577797766d2`.

## Licence

Everything in this repo is under the GNU Affero General Public License, version 3, the licence Tapestry is under. The full text is in `LICENSE`.
