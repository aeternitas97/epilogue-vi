-- Tomas at Key Lento (experimental): the second script of Epilogue VI. Runs beside epilogue_vi.luau and does nothing without it.
-- Made by tomas/join.sh: this head, and below the line the script he was tried out with, unchanged. That one has a menu page, a switch
-- of its own and its own idea of whether the free play runs. Here Epilogue VI has the switch and the say, so the head stands in
-- between: no page, nothing stored, and whether he is there comes with the message "epilogue_vi:tomas", once a second.
-- After twenty faults the script below switches itself off. He is back once his switch in the menu is turned off and on again.
local require, vise = (function(title_require: any, real: any): (any, any)
    local press: { [string]: (boolean) -> () } = {} -- its two switches, "on" and "feeding"; both are off as it starts
    local is: { [string]: boolean } = { on = false, feeding = false }
    local free_play: ((any) -> ())? = nil
    local page = {
        add_toggle = function(_: any, id: string, _: any, _: any, _: any, act: (boolean) -> ()) press[id] = act end,
        set_toggle = function() end,
    }
    local bridge = { add_menu = function() return page end, poll = function() end, is_dirty = function() return false end, sync = function() end }
    real.events.on("epilogue_vi:tomas", function(what: any)
        if type(what) ~= "table" then
            return
        end
        if free_play then
            free_play({ place = if what.on == true then "keylento" else "" })
        end
        for _, id in { "feeding", "on" } do
            local now = what[id] == true
            if press[id] and is[id] ~= now then
                is[id] = now
                press[id](now)
            end
        end
        if what.leaving ~= true then
            real.events.emit("epilogue_vi:tomas_here", { here = true })
        end
    end)
    local events = setmetatable({ on = function(name: string, act: (any) -> ())
        if name == "epilogue_vi:partner" then
            free_play = act
        else
            real.events.on(name, act)
        end
    end }, { __index = real.events })
    local storage = { get = function(id: string) return if id == "on" then false else nil end, set = function() end }
    return function(name: string) return if name == "menu_bridge" then { new = function() return bridge end } else title_require(name) end,
        setmetatable({ events = events, storage = storage }, { __index = real })
end)(require, vise)
-- ---------------------------------------------------------------- from here on tomas/tomas.luau as it is
