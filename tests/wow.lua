-- A simulated client: ElvUI_WindTools' Already Known module as far as the auction house goes, and
-- the auction house item list it hooks. NewClient() resets the globals, loads the .toc's files and
-- returns the client; client:UpdateList() is Blizzard updating the list's ScrollBox.

---A row of the item list: its cells in column order. Blizzard's browse list is price, item, ...;
---another addon can put a column of its own in front (seen on Forever: extra, price, item, extra,
---extra). Only the item cell has Icon and IconBorder.
---@alias TestColumn "price"|"item"|"extra"

---@class TestRow
---@field columns TestColumn[]? default { "price", "item" }
---@field itemID number|false|nil default 3041; false for a row without an item key

---@class TestClientOptions
---@field rows TestRow[]? the list's rows, default none
---@field noModule boolean? WindTools without an Already Known module

---A texture: records the colour set on it.
local function Texture()
    local t = {}
    function t:SetVertexColor(r, g, b)
        self.color = { r, g, b }
    end
    function t:SetDesaturated(v)
        self.desaturated = v
    end
    function t:Show() end
    function t:SetAlpha() end
    return t
end

---A row as Blizzard's TableBuilder makes it: cells in column order, the row data on each cell.
---@param spec TestRow
local function Row(spec)
    local itemID = spec.itemID == nil and 3041 or spec.itemID
    local rowData = { itemKey = itemID and { itemID = itemID, battlePetSpeciesID = 0 } or {} }
    local cells = {}
    for i, column in ipairs(spec.columns or { "price", "item" }) do
        if column == "item" then
            cells[i] = { rowData = rowData, Icon = Texture(), IconBorder = Texture() }
        elseif column == "price" then
            cells[i] = { rowData = rowData, MoneyDisplay = {}, Checkmark = Texture(), Text = {} }
        else
            cells[i] = { rowData = rowData }
        end
    end
    return { cells = cells, SelectedHighlight = Texture() }
end

---The row's item cell, for the specs to look at.
---@return table?
local function ItemCell(row)
    for _, cell in ipairs(row.cells) do
        if cell.Icon then return cell end
    end
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local client = { ns = {}, rows = {} }
    ---Replaces the list's rows, as the ScrollBox does when it shows other results.
    ---@param specs TestRow[]
    function client:SetRows(specs)
        for i = #self.rows, 1, -1 do
            self.rows[i] = nil
        end
        for i, spec in ipairs(specs) do
            self.rows[i] = Row(spec)
        end
    end
    client:SetRows(opts.rows or {})

    -- The item list's ScrollBox; GetChildren returns the rows as the client does, unpacked.
    local rows = client.rows
    client.list = {
        ScrollTarget = {
            GetNumChildren = function()
                return #rows
            end,
            GetChildren = function()
                return unpack(rows)
            end,
        },
    }

    -- WindTools' AuctionHouse handler (Modules\Item\AlreadyKnown.lua), reduced to what matters
    -- here: it takes every row's second cell for the item cell and colours its Icon and the row's
    -- SelectedHighlight, every item counted as known. It errors when that cell has no Icon.
    local AK = { db = { enable = true } }
    function AK:AuctionHouse(frame)
        if not self.db.enable then return end
        for i = 1, frame.ScrollTarget:GetNumChildren() do
            local child = select(i, frame.ScrollTarget:GetChildren())
            if child.cells then
                local button = child.cells[2]
                local itemKey = button and button.rowData and button.rowData.itemKey
                if itemKey and itemKey.itemID then
                    child.SelectedHighlight:SetVertexColor(0, 1, 0)
                    button.Icon:SetVertexColor(0, 1, 0)
                    button.IconBorder:SetVertexColor(0, 1, 0)
                end
            end
        end
    end
    client.AK = AK

    ---Whether row i's item icon got WindTools' colour.
    function client:Coloured(i)
        local cell = ItemCell(self.rows[i])
        return cell ~= nil and cell.Icon.color ~= nil
    end

    local W = {}
    ---AceAddon's GetModule with silent = true: nil for a module that does not exist.
    function W:GetModule(name, silent)
        assert(silent, "GetModule without silent errors on a missing module")
        if name == "AlreadyKnown" and not opts.noModule then return AK end
        return nil
    end
    WindTools = { W }

    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(ADDON_NAME, client.ns)
    end

    ---Blizzard updates the list. WindTools hooked it with AceHook's SecureHook and a method name,
    ---which AceHook looks up on the module at each call.
    function client:UpdateList()
        AK["AuctionHouse"](AK, self.list)
    end

    return client
end
