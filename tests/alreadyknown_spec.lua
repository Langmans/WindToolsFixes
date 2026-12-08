-- WindTools' Already Known in the auction house, with the addon in between.

-- The layout seen on Forever: another addon's column in front of Price, two more after the item.
local EXTRA_COLUMN = { "extra", "price", "item", "extra", "extra" }

describe("Already Known in the auction house", function()
    it("colours the item on Blizzard's browse list, where the second cell is the item", function()
        local client = NewClient({ rows = { {}, {} } })
        client:UpdateList()
        assert.is_true(client:Coloured(1))
        assert.is_true(client:Coloured(2))
    end)

    it("colours the item when another addon's column comes first, instead of erroring", function()
        local client = NewClient({ rows = { { columns = EXTRA_COLUMN }, { columns = EXTRA_COLUMN } } })
        assert.has_no.errors(function()
            client:UpdateList()
        end)
        assert.is_true(client:Coloured(1))
        assert.is_true(client:Coloured(2))
    end)

    it("colours the row's highlight, not a copy of it", function()
        local client = NewClient({ rows = { { columns = EXTRA_COLUMN } } })
        client:UpdateList()
        assert.same({ 0, 1, 0 }, client.rows[1].SelectedHighlight.color)
    end)

    it("skips a row without an item cell", function()
        local client = NewClient({ rows = { { columns = { "extra", "price" } }, {} } })
        assert.has_no.errors(function()
            client:UpdateList()
        end)
        assert.is_true(client:Coloured(2))
    end)

    it("ignores rows without an item, as WindTools does", function()
        local client = NewClient({ rows = { { itemID = false }, {} } })
        client:UpdateList()
        assert.is_false(client:Coloured(1))
        assert.is_true(client:Coloured(2))
    end)

    it("follows the list as it changes between updates", function()
        local client = NewClient({ rows = { { columns = EXTRA_COLUMN }, { columns = EXTRA_COLUMN } } })
        client:UpdateList()
        client:SetRows({ {} })
        client:UpdateList()
        assert.is_true(client:Coloured(1))
    end)

    it("handles an empty list", function()
        local client = NewClient()
        assert.has_no.errors(function()
            client:UpdateList()
        end)
    end)

    it("does nothing when WindTools has no Already Known module", function()
        assert.has_no.errors(function()
            NewClient({ noModule = true })
        end)
    end)
end)
