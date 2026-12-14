-- ~/dotfiles/aide/extraire-raccourcis.lua
-- Exécute la vraie config Hyprland (hyprland.lua → keybinds.lua, états Quickshell…)
-- avec un faux objet « hl » qui ne fait que noter les raccourcis.
-- Sortie : une ligne par raccourci, champs séparés par des tabulations :
--   fichier  ligne  touches  type_action  argument  options
-- Utilisé par ~/dotfiles/bin/raccourcis (ne rien afficher d'autre sur stdout).

local home = os.getenv("HOME")
local hypr = home .. "/.config/hypr"
package.path = hypr .. "/?.lua;" .. package.path

local function clean(s)
    return (tostring(s):gsub("[\t\r\n]+", " "))
end

-- Sérialise une table d'arguments : {workspace = 3} → "workspace=3"
local function ser(t)
    if type(t) ~= "table" then return clean(t == nil and "" or t) end
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. clean(t[k]) end
    return table.concat(parts, ",")
end

-- hl.dsp.window.close() → { kind = "window.close", arg = "" }
local function dsp_proxy(path)
    return setmetatable({}, {
        __index = function(_, k) return dsp_proxy(path == "" and k or (path .. "." .. k)) end,
        __call = function(_, arg) return { kind = path, arg = ser(arg) } end,
    })
end

local function noop() end
local function where()
    -- Premier bloc principal (« main chunk ») au-dessus de hl.bind : la ligne du bind().
    for level = 3, 30 do
        local info = debug.getinfo(level, "Sl")
        if not info then break end
        if info.what == "main" and info.currentline and info.currentline > 0 then
            return info.short_src, info.currentline
        end
    end
    return "?", 0
end

hl = setmetatable({
    dsp = dsp_proxy(""),
    bind = function(keys, action, opts)
        local file, line = where()
        local kind, arg
        if type(action) == "function" then
            kind, arg = "fonction", ""
        elseif type(action) == "table" then
            kind, arg = action.kind, action.arg
        else
            kind, arg = "?", clean(action)
        end
        io.write(table.concat({ file, line, clean(keys), kind, arg, ser(opts or {}) }, "\t"), "\n")
    end,
    get_config = function() return 1.0 end,
}, { __index = function() return noop end })

-- Les messages des configs (print) ne doivent pas polluer la sortie.
print = function(...) io.stderr:write(table.concat({ ... }, " "), "\n") end

local ok, err = pcall(dofile, hypr .. "/hyprland.lua")
if not ok then
    io.stderr:write("extraire-raccourcis : " .. tostring(err) .. "\n")
    os.exit(1)
end
