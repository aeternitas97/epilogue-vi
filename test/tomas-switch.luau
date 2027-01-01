-- Between the script and the checks: Epilogue VI's part, as cases written for tomas.luau alone expect it (its switches, and a word a second).
local W = TW
local feeding, on, free = false, true, true
local hear = W.heard["epilogue_vi:tomas"]
local function say() hear({ on = on and free, feeding = feeding }) end
W.menu = { on = function(now) on = now say() end, feeding = function(now) feeding = now say() end }
W.heard["epilogue_vi:partner"] = function(what) free = (what.lives or "") ~= "" or (what.starts or "") ~= "" or (what.place or "") ~= "" say() end
say()
