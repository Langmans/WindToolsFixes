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

---A row of the item list.
---@class AuctionHouseItemListRow : Button
---@field cells AuctionHouseTableCell[]?

---The target frame inside the ScrollBox, its children the rows.
---@class AuctionHouseItemListScrollTarget : Frame
---@field GetChildren fun(self: AuctionHouseItemListScrollTarget): AuctionHouseItemListRow ...

---The item list's ScrollBox (Blizzard_AuctionHouseItemList.xml).
---@class AuctionHouseItemListScrollBox : Frame
---@field ScrollTarget AuctionHouseItemListScrollTarget
