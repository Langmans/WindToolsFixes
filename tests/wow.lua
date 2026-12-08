-- A simulated client: ElvUI_WindTools' Already Known module as far as the auction house goes, and
-- the auction house item list it hooks. NewClient() resets the globals, loads the .toc's files and
-- returns the client; client:UpdateList() is Blizzard updating the list's ScrollBox.

---A row of the item list. icon: its second cell is the item cell with Icon and IconBorder (the
---browse list); false: the second cell is a price cell (the lists for one item).
---@class TestRow
---@field icon boolean
---@field itemID number? default 3041; false for a row without an item key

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

---A row as Blizzard's TableBuilder makes it: cells in column order, the item key on each cell.
---@param spec TestRow
local function Row(spec)
    local itemID = spec.itemID == nil and 3041 or spec.itemID
    local rowData = { itemKey = itemID and { itemID = itemID, battlePetSpeciesID = 0 } or {} }
    local price = { rowData = rowData, MoneyDisplay = {}, Checkmark = Texture(), Text = {} }
    local item = { rowData = rowData, Icon = Texture(), IconBorder = Texture() }
    local cells = spec.icon and { price, item } or { item, price }
    return { cells = cells, SelectedHighlight = Texture() }
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local client = { ns = {}, rows = {} }
    for i, spec in ipairs(opts.rows or {}) do
        client.rows[i] = Row(spec)
    end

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

    -- WindTools' AuctionHouse handler, reduced to what matters here: it takes every row's second
    -- cell for the item cell and colours its Icon, which errors when that cell has none.
    local AK = { db = { enable = true, mode = "COLOR", color = { r = 0, g = 1, b = 0 } }, coloured = 0 }
    function AK:AuctionHouse(frame)
        for i = 1, frame.ScrollTarget:GetNumChildren() do
            local child = select(i, frame.ScrollTarget:GetChildren())
            local button = child.cells[2]
            local itemKey = button.rowData.itemKey
            if itemKey.itemID then
                button.Icon:SetVertexColor(1, 1, 1)
                self.coloured = self.coloured + 1
            end
        end
    end
    client.AK = AK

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
