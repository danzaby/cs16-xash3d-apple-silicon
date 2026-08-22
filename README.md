# Counter-Strike 1.6 + Xash3D FWGS on Apple Silicon

A reproducible guide for running a local Counter-Strike 1.6 installation through Xash3D FWGS on Apple Silicon Macs.

This repository **does not include** game assets, `cstrike` or `valve` directories, Steam files, or prebuilt game binaries. Obtain the game legally and place its files next to the engine yourself.

## Verified setup

- macOS on Apple Silicon (`arm64`)
- Xash3D FWGS: build 4156, `af9108e3`, `apple-arm64`
- Main installation directory: `~/Games/CS16/xash-build`
- Launch command: `./xash3d -game cstrike`

## Quick start

1. Prepare an Xash3D directory together with legally obtained `cstrike` and `valve` game directories.
2. Use ARM64 variants of the client, server, and menu libraries.
3. Install FreeType, required by the VGUI menu library:

   ```bash
   brew install freetype
   ```

4. Verify the installation:

   ```bash
   bash ./scripts/verify.sh ~/Games/CS16/xash-build
   ```

5. Start the game:

   ```bash
   cd ~/Games/CS16/xash-build
   ./xash3d -game cstrike
   ```

## `native object "MenuFactory" is unavailable`

This is not a menu-layout issue. The required module, `cstrike/cl_dlls/menu_arm64.dylib`, fails to load, so Xash3D falls back to the root `libmenu.dylib`. That fallback library does not export `CreateInterface`, so the client module cannot obtain `MenuFactory`.

In the diagnosed setup, loading was blocked by a missing dependency:

```text
/opt/homebrew/opt/freetype/lib/libfreetype.6.dylib
```

Install FreeType through Homebrew, then verify that `menu_arm64.dylib` loads and exports `CreateInterface`:

```bash
brew install freetype
bash ./scripts/verify.sh ~/Games/CS16/xash-build
```

## Expected layout

```text
xash-build/
├── xash3d
├── libmenu.dylib
├── libref_gl.dylib
├── libxash.dylib
├── filesystem_stdio.dylib
├── cstrike/
│   ├── cl_dlls/client_arm64.dylib
│   ├── cl_dlls/menu_arm64.dylib
│   └── dlls/cs_arm64.dylib
└── valve/
```

## Before publishing a release

Complete [`manifest.example.json`](manifest.example.json) with the source URLs, exact commits, and SHA-256 checksums of every library you built or obtained. Do not upload game files or copies of game binaries to GitHub.

## Licenses and sources

- [Xash3D FWGS](https://github.com/FWGS/xash3d-fwgs) — engine source and documentation.
- [FWGS HLSDK Portable](https://github.com/FWGS/hlsdk-portable) — SDK source and portable modules.
- Counter-Strike 1.6 and its assets are not included in this repository.

This is a technical setup guide, not a way to obtain the game.
