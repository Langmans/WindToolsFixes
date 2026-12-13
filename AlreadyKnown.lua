-- WindTools' Already Known colours known items in the auction house by taking every row's second
-- cell for the item cell with an icon. That holds for Blizzard's browse list (price, item, ...),
-- but another addon can put columns of its own in front (CaerdonWardrobe does), and then the
-- second cell is the price and WindTools errors.
--
-- The addon hands WindTools a stand-in list instead: one stand-in row per real row, its second
-- cell the real row's item cell, whatever column that is in, and its highlight the real one.
-- WindTools does the rest with its own known-item checks. Blizzard's rows are only read, never
-- written, so nothing on them is tainted.
--
-- WindTools hooks with AceHook's SecureHook and the method name "AuctionHouse", which AceHook
-- looks up on the module at every call, so replacing the method here is enough.

local _, ns = ... ---@type string, AddonNamespace

local ipairs = ipairs
local select = select
local unpack = unpack

local AK = WindTools[1]:GetModule("AlreadyKnown", true)
if not AK then
    ns.Log("start", "Already Known", "not in WindTools")
    return
end
ns.Log("start", "Already Known fixed")

---The stand-in rows, in list order; each is reused from update to update.
---@type WindToolsFixesStandInRow[]
local standIns = {}
local count = 0

---The list WindTools is handed: the stand-in rows as its ScrollTarget's children.
---@type AuctionHouseItemListScrollBox
local standInList = {
    ScrollTarget = {
        GetNumChildren = function()
            return count
        end,
        GetChildren = function()
            return unpack(standIns, 1, count)
        end,
    },
}

-- The item cell's column as the log has it last.
local column ---@type number?

---The row's item cell: the one with the icon WindTools colours. The log has its column when that
---changed.
---@param cells AuctionHouseTableCell[]
---@return AuctionHouseTableCell?
local function ItemCell(cells)
    for i, cell in ipairs(cells) do
        if cell.Icon and cell.IconBorder then
            if i ~= column then
                column = i
                ns.Log("list", "item in column " .. i)
            end
            return cell
        end
    end
end

local original = AK.AuctionHouse
---@param frame AuctionHouseItemListScrollBox
function AK:AuctionHouse(frame)
    local target = frame.ScrollTarget
    count = target:GetNumChildren()
    for i = 1, count do
        local row = select(i, target:GetChildren())
        local standIn = standIns[i]
        if not standIn then
            standIn = { cells = {} }
            standIns[i] = standIn
        end
        standIn.cells[2] = row.cells and ItemCell(row.cells)
        standIn.SelectedHighlight = row.SelectedHighlight
    end
    original(self, standInList)
end
