-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("says whether Already Known is fixed", function()
        NewClient()
        assert.are.same({ "WindToolsFixes: start~Already Known fixed" }, lines)
        lines = {}
        NewClient({ noModule = true })
        assert.are.same({ "WindToolsFixes: WARN~start~not in WindTools: Already Known" }, lines)
    end)

    it("has the item cell's column, when that changes", function()
        local extra = { columns = { "extra", "price", "item" } }
        local client = NewClient({ rows = { extra, extra } })
        lines = {}
        client:UpdateList()
        client:UpdateList()
        assert.are.same({ "WindToolsFixes: list~item in column 3" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "WindToolsFixes: skin~a || b ≈8 100%" }, lines)
    end)
end)
