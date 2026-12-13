---@meta
-- Editor-only types: the parts of ElvUI_WindTools and of Blizzard's auction house item list the
-- addon touches. Not in the .toc, not in releases.

---ElvUI_WindTools' global: { W, F, E, L, V, P, G }; the addon uses the AceAddon (W).
---@class WindToolsGlobal
---@field [1] WindToolsAddon

---@type WindToolsGlobal
WindTools = nil

---@class WindToolsAddon
---@field GetModule fun(self: WindToolsAddon, name: "AlreadyKnown", silent: true): WindToolsAlreadyKnown?

---WindTools' Already Known module; AuctionHouse is the handler it hooks on the item list's Update.
---@class WindToolsAlreadyKnown
---@field AuctionHouse fun(self: WindToolsAlreadyKnown, frame: AuctionHouseItemListScrollBox)

---The item key on a cell's row data (C_AuctionHouse's ItemKey).
---@class AuctionHouseRowItemKey
---@field itemID number?

---@class AuctionHouseRowData
---@field itemKey AuctionHouseRowItemKey?

---A cell of a row, as the auction house's TableBuilder templates make them; only the item cell
---has Icon and IconBorder.
---@class AuctionHouseTableCell
---@field rowData AuctionHouseRowData?
---@field Icon Texture?
---@field IconBorder Texture?

---A row of the item list, as far as WindTools reads it; the addon's stand-in rows have this shape too.
---@class AuctionHouseItemListRow
---@field cells AuctionHouseTableCell[]?
---@field SelectedHighlight Texture?

---The addon's stand-in for a row: always has its cells table, only [2] filled.
---@class WindToolsFixesStandInRow : AuctionHouseItemListRow
---@field cells AuctionHouseTableCell[]

---The target frame inside the ScrollBox, its children the rows.
---@class AuctionHouseItemListScrollTarget
---@field GetNumChildren fun(self: AuctionHouseItemListScrollTarget): number
---@field GetChildren fun(self: AuctionHouseItemListScrollTarget): AuctionHouseItemListRow ...

---The item list's ScrollBox (Blizzard_AuctionHouseItemList.xml), as far as WindTools reads it; the
---addon's stand-in list has this shape too.
---@class AuctionHouseItemListScrollBox
---@field ScrollTarget AuctionHouseItemListScrollTarget

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The namespace the addon's files share.
---@class AddonNamespace
---@field Log fun(category: string, text: string, problem: string?)
