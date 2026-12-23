# Building Harmony Mod

The build sets `EnableRuntimeILPatching=true`. The normal wrapper uses standard .NET references.
The optional `HarmonyMod.RuntimeIL.dll` compiles against the installed runtime's custom core library.
On Waylith, the wrapper registers that adapter before mod patching. Ordinary runtimes keep the existing path.
The adapter declines unsupported signatures before selection. Installation failures stay loud.
Runtime calls and same-target rebuilds require serial, non-reentrant host use.

Run `env -u RIMWORLD_MOD_DIR ./scripts/build-quiet.sh` for the local Release build
and all checks. It uses the already downloaded packages and never deploys. Set
`RIMWORLD_MOD_DIR` to also deploy and create the sibling ZIP. The command prints
`ok`, or the failed step and the log path.
It rewrites the tracked `1.7/Assemblies` files, `Source/packages.lock.json` and
`Release-payload.json`. Restore them, unless you prepare a release.

For a release, run `./scripts/build-release.sh`. It downloads the latest official Harmony 3
NuGet version, including prereleases, then builds, runs smoke checks, packages
and installs the mod. No dependency version edits are needed for a new Harmony
release. The default package version is `3.*-*`; NuGet selects its `net10.0` asset.

Only `1.7/Assemblies` is rebuilt. The 1.4, 1.5 and 1.6 binaries are preserved and
hash-checked. RimWorld 1.6 uses official Harmony 2.4.3 for .NET Framework 4.7.2
with its existing released mod wrapper.

Set `RIMWORLD_ASSEMBLY_DIR` to the installed RimWorld assembly directory if it
is not at the default macOS Steam path. Set `RIMWORLD_MOD_DIR` to the game's
physical Mods directory. Quit RimWorld before deployment. The Release build
updates `HarmonyMod/` and sibling `HarmonyMod.zip` as part of building.

RimWorld 1.7.5036 on macOS loads local mods from `RimWorld.app/Mods`.
Verify the resolved mod root after launch. A copy in the older outer `Mods`
directory can leave the game loading Workshop Harmony instead.

Use `--no-deploy` to omit installation. `./scripts/build-offline.sh` builds with
already downloaded packages. Builds run offline after the explicit public
package download; missing dependencies fail instead of being downloaded by the
project. No build command publishes or uploads the mod.

`Directory.Build.props` owns the normal numeric mod version. About metadata and
assembly metadata use that version without temporary timestamps. The loaded
Harmony library retains its official NuGet version. Both versions appear in
the startup log and version tooltip.

`Source/packages.lock.json` records the resolved package version and content
hash; it does not lock future builds to that version. `Harmony-provenance.json`
records the staged library's version, framework and hash. `Release-payload.json`
records the completed payload's hashes for release verification.

Release CI packages and verifies the tracked payload rather than rebuilding
against game binaries. Publishing requires manually dispatching the workflow
with the intended release tag. Full in-game compatibility is tested separately
from the smoke checks.
