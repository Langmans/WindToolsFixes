# WindTools Fixes

Small fixes for [ElvUI_WindTools](https://github.com/wind-addons/ElvUI_WindTools) that live
outside it, so a WindTools update does not undo them. WoW: Forever (16001).

> [!NOTE]
> **Inspiration:** a Lua error in WindTools' Already Known module. Rather than patch WindTools, I
> put the fix in an addon of its own.

## Fixes

- **Already Known in the auction house.** WindTools colours known items by taking each row's
  second cell for the item cell with an icon. That holds for Blizzard's browse list (price, item,
  ...), but an addon that puts its own column in front (CaerdonWardrobe does) makes the second
  cell the price, and WindTools errors with `attempt to index field 'Icon' (a nil value)`.

## How it works

WindTools hooks the item list with AceHook's `SecureHook` and the method name `"AuctionHouse"`.
AceHook looks that method up on the module at every call, so replacing `AK.AuctionHouse` after
WindTools has loaded (`## RequiredDeps: ElvUI_WindTools`) wraps it without touching WindTools'
files. If WindTools drops the module, `GetModule(..., true)` returns nil and the addon does nothing.

The replacement hands WindTools a stand-in list: one stand-in row per real row, its second cell
the real row's item cell (the one with `Icon` and `IconBorder`) and its `SelectedHighlight` the
real one. WindTools' own known-item checks then colour the real textures. Blizzard's rows are only
read, never written, so they are not tainted. The stand-in rows are made once and reused.

With _DebugLog installed, `Debug.lua` logs whether WindTools' module was there and which column has
the item, in a tab of its own under `/dl`.

## Development

```
..\Huntsworn\.lua\bin\lua.exe tests\check.lua
```

Lint (StyLua, WoW Lua LS) and the busted specs with 100% line coverage; `tests\setup-lua.ps1`
builds a local `.lua\` instead.
