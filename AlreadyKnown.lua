-- WindTools' Already Known colours known items in the auction house by taking every row's second
-- cell for the item cell with an icon. That holds for the browse list (price, item, ...) but not
-- for every layout the same ScrollBox can show, where the second cell is a price cell and WindTools
-- errors. The guard runs WindTools' handler only on lists where the second cell has the icon.
--
-- WindTools hooks with AceHook's SecureHook and the method name "AuctionHouse", which AceHook
-- looks up on the module at every call, so replacing the method here is enough.

local select = select

---Whether every row with an item has the icon cell where WindTools expects it.
---@param frame AuctionHouseItemListScrollBox
---@return boolean
local function SecondCellIsItem(frame)
    local target = frame.ScrollTarget
    for i = 1, target:GetNumChildren() do
        local cells = select(i, target:GetChildren()).cells
        local cell = cells and cells[2]
        if cell and not (cell.Icon and cell.IconBorder) then
            local itemKey = cell.rowData and cell.rowData.itemKey
            if itemKey and itemKey.itemID then return false end
        end
    end
    return true
end

local AK = WindTools[1]:GetModule("AlreadyKnown", true)
if not AK then return end

local original = AK.AuctionHouse
---@param frame AuctionHouseItemListScrollBox
function AK:AuctionHouse(frame)
    if SecondCellIsItem(frame) then original(self, frame) end
end
