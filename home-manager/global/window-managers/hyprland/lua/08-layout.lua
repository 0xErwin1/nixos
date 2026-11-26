-- "monocols": a tiled layout with two modes per workspace.
--
--   full  The focused window covers the whole work area (the default).
--   cols  Two half-width columns: the focused window and its neighbor.
--
-- Windows that are not shown are parked outside every monitor, so nothing is
-- ever left half on screen. The window order is kept here, per workspace,
-- because the layout API cannot reorder its targets from a layout message.
--
-- Layout messages (hl.dsp.layout):
--   focus l|r  Focus the previous/next window in order. Columns wrap around;
--              full screen stops at the first and last window.
--   move l|r   From full screen: split into columns with the focused window
--              on that side. In columns: swap with the neighbor, or, when
--              the window is already on that side, return to full screen.
--   toggle     Switch the workspace between full and columns.
--   refresh    Re-place windows (used after an outside focus change).

local LAYOUT = "monocols"

-- Parked windows go this many work-area widths to the right of their monitor.
local PARK_OFFSET = 10

-- [workspace key] = { mode = "full"|"cols", order = { address, ... }, start = n }
local states = {}

-- A workspace can report a nil id (for example while it is being torn down),
-- so fall back to its name; a nil table key would abort the layout.
local function workspaceKey(workspace)
    return workspace and (workspace.id or workspace.name) or nil
end

local function stateFor(workspace)
    local key = workspaceKey(workspace) or "unknown"
    local state = states[key]

    if not state then
        state = { mode = "full", order = {}, start = 1 }
        states[key] = state
    end

    return state
end

local function indexOf(list, value)
    for i, item in ipairs(list) do
        if item == value then
            return i
        end
    end

    return nil
end

-- Keep the stored order in sync with the live targets: drop closed windows,
-- append new ones in the order the layout received them.
local function syncOrder(state, ctx)
    local byAddress = {}

    for _, target in ipairs(ctx.targets) do
        if target.window then
            byAddress[target.window.address] = target
        end
    end

    local order = {}

    for _, address in ipairs(state.order) do
        if byAddress[address] then
            table.insert(order, address)
            byAddress[address] = nil
        end
    end

    for _, target in ipairs(ctx.targets) do
        if target.window and byAddress[target.window.address] then
            table.insert(order, target.window.address)
        end
    end

    state.order = order

    return order
end

local function workspaceOf(ctx)
    for _, target in ipairs(ctx.targets) do
        if target.window and target.window.workspace then
            return target.window.workspace
        end
    end

    local active = hl.get_active_window()

    return active and active.workspace or nil
end

-- Index of the window this workspace shows as focused.
local function focusedIndex(state, order)
    local active = hl.get_active_window()
    local index = active and indexOf(order, active.address)

    if index then
        state.focus = active.address
        return index
    end

    -- Focus is on another workspace or monitor: keep showing the window this
    -- workspace had focused instead of falling back to the first one.
    return (state.focus and indexOf(order, state.focus)) or 1
end

local function parkedBox(area)
    return { x = area.x + area.w * PARK_OFFSET, y = area.y, w = area.w, h = area.h }
end

local function recalculate(ctx)
    local workspace = workspaceOf(ctx)

    if not workspace then
        return
    end

    local state = stateFor(workspace)
    local order = syncOrder(state, ctx)
    local n = #order

    if n == 0 then
        return
    end

    local focused = focusedIndex(state, order)
    local boxes = {}

    if state.mode == "cols" and n >= 2 then
        -- Slide the two-column window only as far as needed to show the focus.
        if focused < state.start then
            state.start = focused
        elseif focused > state.start + 1 then
            state.start = focused - 1
        end

        state.start = math.max(1, math.min(state.start, n - 1))
        boxes[order[state.start]] = ctx:column(1, 2)
        boxes[order[state.start + 1]] = ctx:column(2, 2)
    else
        boxes[order[focused]] = ctx.area
    end

    for _, target in ipairs(ctx.targets) do
        local address = target.window and target.window.address
        target:place(boxes[address] or parkedBox(ctx.area))
    end
end

local function focusWindow(ctx, address)
    for _, target in ipairs(ctx.targets) do
        if target.window and target.window.address == address then
            hl.dispatch(hl.dsp.focus({ window = target.window }))
            return
        end
    end
end

local function step(direction)
    if direction == "l" then
        return -1
    elseif direction == "r" then
        return 1
    end

    return nil
end

local function layoutMsg(ctx, msg)
    local workspace = workspaceOf(ctx)

    if not workspace then
        return nil
    end

    local state = stateFor(workspace)
    local order = syncOrder(state, ctx)
    local n = #order
    local command, argument = msg:match("^(%S+)%s*(%S*)$")

    if command == "refresh" then
        return nil
    end

    if command == "toggle" then
        state.mode = state.mode == "full" and "cols" or "full"
        return nil
    end

    local delta = step(argument)

    if not delta then
        return "monocols: unknown layout message '" .. msg .. "'"
    end

    if n < 2 then
        return nil
    end

    local from = focusedIndex(state, order)

    if command == "focus" then
        local to = from + delta

        if to < 1 or to > n then
            if state.mode ~= "cols" then
                return nil
            end

            to = (to - 1) % n + 1
        end

        focusWindow(ctx, order[to])
        return nil
    end

    if command == "move" then
        local function swap(i, j)
            order[i], order[j] = order[j], order[i]
        end

        if state.mode ~= "cols" then
            -- Split: pair the focused window with the one focused before it on
            -- this workspace, placing it on the side it was moved to.
            local last = hl.get_last_window()
            local partner = last and indexOf(order, last.address)

            if partner and partner ~= from then
                local address = table.remove(order, from)
                partner = indexOf(order, last.address)
                from = delta > 0 and partner + 1 or partner
                table.insert(order, from, address)
                state.start = delta > 0 and partner or from
            -- Otherwise pair it with its neighbor in the order.
            elseif delta > 0 then
                if from == 1 then
                    swap(1, 2)
                    from = 2
                end
                state.start = from - 1
            else
                if from == n then
                    swap(n - 1, n)
                    from = n - 1
                end
                state.start = from
            end

            state.mode = "cols"
            return nil
        end

        -- Columns: the focused window is one of the visible pair.
        if from ~= state.start and from ~= state.start + 1 then
            state.start = math.min(from, n - 1)
        end

        local onLeft = from == state.start

        if (delta > 0 and onLeft) or (delta < 0 and not onLeft) then
            swap(from, from + delta)
        else
            -- Already on that side: take the whole screen again.
            state.mode = "full"
        end

        return nil
    end

    return "monocols: unknown layout message '" .. msg .. "'"
end

hl.layout.register(LAYOUT, {
    recalculate = recalculate,
    layout_msg = layoutMsg,
})

-- A focus change from outside the layout (mouse click, window switcher, a new
-- window) can land on a parked window; re-place so it comes on screen.
hl.on("window.active", function(window)
    if not window or window.floating or not window.workspace then
        return
    end

    if window.workspace.tiled_layout ~= "lua:" .. LAYOUT then
        return
    end

    local key = workspaceKey(window.workspace)
    local state = key and states[key]

    if not state then
        return
    end

    local index = indexOf(state.order, window.address)

    if not index then
        return
    end

    local shown = state.mode == "cols" and #state.order >= 2
        and (index == state.start or index == state.start + 1)

    if state.mode == "full" or not shown then
        hl.dispatch(hl.dsp.layout("refresh"))
    end
end)

-- Forget the state of workspaces that no longer exist.
hl.on("workspace.removed", function(workspace)
    local key = workspaceKey(workspace)

    if key then
        states[key] = nil
    end
end)
