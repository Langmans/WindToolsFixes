# WindTools Fixes

Small fixes for [ElvUI_WindTools](https://github.com/wind-addons/ElvUI_WindTools) that live
outside it, so a WindTools update does not undo them. WoW: Forever (16001).

## Fixes

- **Already Known in the auction house.** WindTools colours known items by taking each row's
  second cell for the item cell with an icon. That holds for the browse list (price, item, ...),
  but the same ScrollBox can be redrawn with a layout whose second cell is a price cell, and
  WindTools then errors with `attempt to index field 'Icon' (a nil value)`. The addon runs
  WindTools' handler only when the second cell is the item cell.

## How it works

WindTools hooks the item list with AceHook's `SecureHook` and the method name `"AuctionHouse"`.
AceHook looks that method up on the module at every call, so replacing `AK.AuctionHouse` after
WindTools has loaded (`## RequiredDeps: ElvUI_WindTools`) wraps it without touching WindTools'
files. If WindTools drops the module, `GetModule(..., true)` returns nil and the addon does nothing.

## Development

```
..\Huntsworn\.lua\bin\lua.exe tests\check.lua
```

Lint (StyLua, WoW Lua LS) and the busted specs with 100% line coverage; `tests\setup-lua.ps1`
builds a local `.lua\` instead.
