-- Switch normal foot, Luma Music, and Zed windows between dark smoked glass
-- and white glass based on the current workspace's Nucleus wallpaper luminance.

local helper = os.getenv("HOME") .. "/.local/bin/foot-workspace-glass"

local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function is_signal_app(win)
    return win ~= nil
        and (win.class == "foot" or win.class == "io.github.luma-music")
        and win.pid ~= nil
        and win.pid > 0
end

local function is_zed(win)
    return win ~= nil and win.class == "dev.zed.Zed"
end

local function sync_window(win, ws_override)
    if not win then
        return
    end
    local ws = ws_override or win.workspace
    local ws_name = ws and ws.name or nil
    if not ws_name or ws_name == "" then
        return
    end
    if is_signal_app(win) then
        hl.exec_cmd(
            shell_quote(helper)
                .. " --pid "
                .. tostring(win.pid)
                .. " --workspace "
                .. shell_quote(ws_name)
        )
    elseif is_zed(win) then
        hl.exec_cmd(
            shell_quote(helper)
                .. " --zed --workspace "
                .. shell_quote(ws_name)
        )
    end
end

hl.on("window.open", function(win)
    sync_window(win, nil)
end)

hl.on("window.active", function(win)
    if is_zed(win) then
        sync_window(win, nil)
    end
end)

hl.on("window.move_to_workspace", function(first, second)
    local win = nil
    local ws = nil
    if type(first) == "userdata" or type(first) == "table" then
        if first.class ~= nil then
            win = first
        elseif first.name ~= nil then
            ws = first
        end
    end
    if type(second) == "userdata" or type(second) == "table" then
        if second.class ~= nil then
            win = second
        elseif second.name ~= nil then
            ws = second
        end
    end
    if win then
        sync_window(win, ws)
    end
end)

hl.on("workspace.active", function(ws)
    local target_ws = (ws and ws.name) and ws or hl.get_active_workspace()
    if not target_ws or not target_ws.name or target_ws.name == "" then
        return
    end
    local windows = hl.get_workspace_windows(target_ws)
    if not windows then
        return
    end
    local pids = {}
    local has_zed = false
    for _, win in ipairs(windows) do
        if is_signal_app(win) then
            pids[#pids + 1] = tostring(win.pid)
        elseif is_zed(win) then
            has_zed = true
        end
    end
    if #pids == 0 and not has_zed then
        return
    end
    local cmd = shell_quote(helper) .. " --workspace " .. shell_quote(target_ws.name)
    if #pids > 0 then
        cmd = cmd .. " --pids " .. table.concat(pids, ",")
    end
    if has_zed then
        cmd = cmd .. " --zed"
    end
    hl.exec_cmd(cmd)
end)
