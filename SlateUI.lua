--!nonstrict
-- GameHub UI | v2.4.0
-- Client-side, dependency-free Roblox UI components.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Library = { Version = "2.4.0" }

local C = {
    Background = Color3.fromRGB(13, 16, 18),
    Panel = Color3.fromRGB(15, 20, 26),
    Field = Color3.fromRGB(19, 26, 33),
    Border = Color3.fromRGB(76, 96, 115),
    Text = Color3.fromRGB(237, 245, 249),
    Muted = Color3.fromRGB(150, 172, 179),
    Accent = Color3.fromRGB(0, 174, 239),
}

local function create(class, parent, props)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(object, radius)
    return create("UICorner", object, { CornerRadius = UDim.new(0, radius or 3) })
end

local function border(object, color)
    return create("UIStroke", object, {
        Color = color or C.Border,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function frame(parent, props)
    props = props or {}
    props.BorderSizePixel = 0
    return create("Frame", parent, props)
end

local function text(parent, value, props, class)
    local defaults = {
        Text = tostring(value or ""),
        Font = Enum.Font.Code,
        TextSize = 14,
        TextColor3 = C.Text,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.fromScale(1, 1),
    }
    for k, v in pairs(props or {}) do defaults[k] = v end
    return create(class or "TextLabel", parent, defaults)
end

local function stack(parent, spacing)
    return create("UIListLayout", parent, {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, spacing or 6),
    })
end

local function pad(parent, n)
    create("UIPadding", parent, {
        PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n),
        PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
    })
end

local function invoke(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[GameHub] " .. tostring(err)) end
end

local function options(value)
    if type(value) == "string" then return { Name = value } end
    return value or {}
end

function Library:CreateWindow(config)
    config = config or {}
    local player = Players.LocalPlayer
    assert(player, "GameHub requires a client context")
    local parent = config.Parent or player:WaitForChild("PlayerGui")
    local W = {
        Alive = true, Accent = config.Accent or C.Accent,
        Flags = {}, Tabs = {}, Connections = {}, Accents = {},
        ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift,
    }
    local function connect(signal, fn)
        local connection = signal:Connect(fn)
        table.insert(W.Connections, connection)
        return connection
    end
    local function accent(object, property)
        table.insert(W.Accents, { object, property })
        object[property] = W.Accent
        return object
    end
    local gui = create("ScreenGui", parent, {
        Name = "GameHubBlue", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100, IgnoreGuiInset = true,
    })
    W.Gui = gui
    local root = frame(gui, {
        Name = "Window", BackgroundColor3 = C.Background,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(config.Width or 760, config.Height or 490),
    })
    W.Frame = root
    accent(border(root), "Color")
    local scale = create("UIScale", root, { Scale = 1 })
    local requestedScale = 1
    local fullSize = root.Size
    local function fit()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        scale.Scale = math.min(requestedScale,
            math.max(0.1, (viewport.X - 24) / fullSize.X.Offset),
            math.max(0.1, (viewport.Y - 24) / fullSize.Y.Offset))
    end
    if workspace.CurrentCamera then
        connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)
    end
    fit()
    accent(frame(root, { Size = UDim2.new(1, 0, 0, 2) }), "BackgroundColor3")
    local header = frame(root, {
        Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = C.Background, Active = true,
    })
    local logo = text(header, "//", {
        Size = UDim2.fromOffset(52, 40), TextSize = 26,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    accent(logo, "TextColor3")
    local title = text(header, (config.Title or "GameHub") .. "  |  v" .. Library.Version, {
        Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -150, 1, 0), TextSize = 18,
    })
    local function button(parentObject, caption, props, callback)
        props = props or {}
        props.BackgroundTransparency = 0
        props.BackgroundColor3 = C.Field
        props.TextXAlignment = Enum.TextXAlignment.Center
        props.AutoButtonColor = false
        local b = text(parentObject, caption, props, "TextButton")
        corner(b, 3)
        local stroke = border(b)
        connect(b.MouseEnter, function() stroke.Color = W.Accent end)
        connect(b.MouseLeave, function() stroke.Color = C.Border end)
        connect(b.Activated, function() invoke(callback) end)
        return b
    end
    button(header, "−", { Size = UDim2.fromOffset(32, 26), Position = UDim2.new(1, -76, 0, 7) }, function() W:Minimize() end)
    button(header, "×", { Size = UDim2.fromOffset(32, 26), Position = UDim2.new(1, -38, 0, 7) }, function() W:Destroy() end)
    local body = frame(root, {
        Position = UDim2.fromOffset(0, 43), Size = UDim2.new(1, 0, 1, -43),
        BackgroundColor3 = C.Background,
    })
    border(body)
    local sidebar = frame(body, { Size = UDim2.new(0, 120, 1, 0), BackgroundColor3 = C.Panel })
    border(sidebar)
    pad(sidebar, 4)
    stack(sidebar, 5)
    local content = frame(body, {
        Position = UDim2.fromOffset(121, 0), Size = UDim2.new(1, -121, 1, 0),
        BackgroundTransparency = 1,
    })
    local dragging, origin, start = false, nil, nil
    connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, origin, start = true, input.Position, root.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - origin
            root.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    function W:SetAccent(color)
        self.Accent = color
        for _, entry in ipairs(self.Accents) do
            if entry[1].Parent then entry[1][entry[2]] = color end
        end
        for _, tab in ipairs(self.Tabs) do tab:_paint() end
    end
    function W:SetTransparency(value)
        local transparency = math.clamp(value, 0, 0.8)
        root.BackgroundTransparency = transparency
        header.BackgroundTransparency = transparency
        body.BackgroundTransparency = transparency
        sidebar.BackgroundTransparency = transparency
        for _, descendant in ipairs(content:GetDescendants()) do
            if descendant:IsA("Frame") and descendant.Name == "GroupPanel" then
                descendant.BackgroundTransparency = transparency
            end
        end
        self.Transparency = transparency
    end

    function W:SetTitle(value)
        title.Text = tostring(value)
    end
    function W:SetScale(value)
        requestedScale = math.clamp(value, 0.5, 2)
        fit()
    end
    function W:SetVisible(value) gui.Enabled = value == true end
    function W:Toggle() self:SetVisible(not gui.Enabled) end
    function W:SetToggleKey(key) self.ToggleKey = key end
    function W:Minimize()
        body.Visible = not body.Visible
        root.Size = body.Visible and fullSize or UDim2.fromOffset(fullSize.X.Offset, 42)
    end
    function W:Destroy()
        if not self.Alive then return end
        self.Alive = false
        for _, connection in ipairs(self.Connections) do connection:Disconnect() end
        table.clear(self.Connections)
        gui:Destroy()
    end
    connect(UIS.InputBegan, function(input, processed)
        if not processed and not UIS:GetFocusedTextBox() and not W.Capturing and input.KeyCode == W.ToggleKey then W:Toggle() end
    end)
    local notices = frame(gui, {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    stack(notices, 6)
    function W:Notify(o)
        o = options(o)
        local box = frame(notices, { Size = UDim2.new(1, 0, 0, 66), BackgroundColor3 = C.Panel })
        border(box)
        accent(frame(box, { Size = UDim2.new(0, 3, 1, 0) }), "BackgroundColor3")
        text(box, o.Title or "GameHub", { Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 19) })
        text(box, o.Content or o.Name or "", { Position = UDim2.fromOffset(10, 25), Size = UDim2.new(1, -20, 0, 35), TextWrapped = true, TextColor3 = C.Muted })
        task.delay(o.Duration or 3, function() box:Destroy() end)
    end

    function W:CreateTab(o)
        o = options(o)
        local tab = { Name = o.Name or "Tab" }
        local page = frame(content, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
        local nav = text(sidebar, "", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundTransparency = 0,
            BackgroundColor3 = C.Panel,
            AutoButtonColor = false,
        }, "TextButton")
        corner(nav, 4)
        local navLabel = text(nav, (o.Icon or "▪") .. "  " .. tab.Name, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -12, 1, 0),
        })
        connect(nav.Activated, function()
            tab:Select()
        end)
        local indicator = accent(frame(nav, {
            Size = UDim2.new(0, 3, 1, 0),
            Visible = false,
        }), "BackgroundColor3")
        local columns = {}
        for i = 1, 2 do
            local column = create("ScrollingFrame", page, {
                Position = UDim2.new(i == 1 and 0 or 0.45, 0, 0, 0),
                Size = UDim2.new(i == 1 and 0.45 or 0.55, 0, 1, 0), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 5,
                CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            })
            accent(column, "ScrollBarImageColor3")
            pad(column, 10)
            stack(column, 10)
            columns[i] = column
        end
        function tab:_paint()
            local selected = W.Selected == self
            navLabel.TextColor3 = selected and C.Text or C.Muted
            nav.BackgroundColor3 = selected and C.Panel:Lerp(W.Accent, 0.25) or C.Panel
            indicator.Visible = selected
            page.Visible = selected
        end
        function tab:Select()
            W.Selected = self
            for _, t in ipairs(W.Tabs) do t:_paint() end
        end
        function tab:CreateGroup(g)
            g = options(g)
            local group = {}
            local panel = frame(columns[g.Side == "Right" and 2 or 1], {
                Name = "GroupPanel",
                BackgroundColor3 = C.Panel,
                BackgroundTransparency = W.Transparency or 0,
                Size = UDim2.new(1, -2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
            })
            corner(panel, 3)
            border(panel)
            stack(panel, 0)
            local heading = frame(panel, { LayoutOrder = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) })
            accent(frame(heading, {
                Position = UDim2.fromOffset(10, 10),
                Size = UDim2.fromOffset(9, 9),
            }), "BackgroundColor3")
            text(heading, g.Name or "Group", {
                Position = UDim2.fromOffset(27, 0),
                Size = UDim2.new(1, -55, 1, 0),
                TextSize = 17,
            })
            frame(heading, { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Border })
            local items = frame(panel, { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
            pad(items, 9)
            stack(items, 4)
            local collapsed = false
            local collapseButton = text(heading, "^", {
                Position = UDim2.new(1, -28, 0, 0),
                Size = UDim2.fromOffset(26, 30),
                TextXAlignment = Enum.TextXAlignment.Center,
                TextSize = 20,
            }, "TextButton")
            accent(collapseButton, "TextColor3")
            collapseButton.AutoButtonColor = false

            function group:SetCollapsed(value)
                collapsed = value == true
                items.Visible = not collapsed
                collapseButton.Text = collapsed and "v" or "^"
            end

            function group:IsCollapsed()
                return collapsed
            end

            connect(collapseButton.Activated, function()
                group:SetCollapsed(not collapsed)
            end)
            group:SetCollapsed(g.Collapsed == true)

            local function row(height)
                local r = frame(items, {
                    Size = UDim2.new(1, 0, 0, height or 23),
                    BackgroundTransparency = 1,
                })
                frame(r, {
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = C.Border,
                    BackgroundTransparency = 0.45,
                })
                return r
            end
            local function handle(r, o, initial, render)
                local h = { Value = initial, Instance = r }
                function h:Get() return self.Value end
                function h:Set(v, silent)
                    self.Value = v
                    render(v)
                    if o.Flag then W.Flags[o.Flag] = v end
                    if not silent then invoke(o.Callback, v) end
                end
                function h:Destroy()
                    if W.Capturing == self then W.Capturing = nil end
                    r:Destroy()
                end
                return h
            end
            function group:CreateLabel(o)
                o = options(o)
                local r = row(22)
                local label = text(r, o.Name or "Label", { TextColor3 = o.Color or C.Muted })
                local h = handle(r, o, label.Text, function(v) label.Text = tostring(v) end)
                return h
            end
            function group:CreateButton(o)
                o = options(o)
                local r = row(26)
                local h = {}
                button(r, o.Name or "Button", {}, function() h:Fire() end)
                function h:Fire() invoke(o.Callback) end
                function h:Destroy() r:Destroy() end
                return h
            end
            function group:CreateButtonRow(left, right)
                left = options(left)
                right = options(right)
                local r = row(24)
                local handles = {}
                for index, definition in ipairs({ left, right }) do
                    local h = {}
                    button(r, definition.Name or "Button", {
                        Position = UDim2.new((index - 1) * 0.5, index == 2 and 3 or 0, 0, 0),
                        Size = UDim2.new(0.5, -3, 1, 0),
                    }, function()
                        h:Fire()
                    end)
                    function h:Fire()
                        invoke(definition.Callback)
                    end
                    function h:Destroy()
                        r:Destroy()
                    end
                    handles[index] = h
                end
                return handles[1], handles[2]
            end

            function group:CreateCheckbox(o)
                o = options(o)
                local r = row(22)
                local mark = button(r, "", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(1, 3) }, function() end)
                local label = text(r, o.Name or "Toggle", { Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -27, 1, 0) }, "TextButton")
                label.AutoButtonColor = false
                local h = handle(r, o, false, function(v)
                    mark.Text = v and "✓" or ""
                    mark.BackgroundColor3 = v and W.Accent or C.Field
                    mark.TextColor3 = C.Background
                end)
                -- Active marks track theme changes.
                local function click() h:Set(not h:Get()) end
                connect(mark.Activated, click)
                connect(label.Activated, click)
                h:Set(o.Default == true, true)
                table.insert(W.ThemeRefresh, function() if r.Parent then h:Set(h:Get(), true) end end)
                return h
            end
            function group:CreateToggle(o)
                o = options(o)
                local r = row(25)
                local label = text(r, o.Name or "Toggle", {
                    Size = UDim2.new(1, -48, 1, 0),
                }, "TextButton")
                label.AutoButtonColor = false
                local track = text(r, "", {
                    Position = UDim2.new(1, -38, 0, 2),
                    Size = UDim2.fromOffset(38, 21),
                    BackgroundTransparency = 0,
                    AutoButtonColor = false,
                }, "TextButton")
                corner(track, 12)
                local knob = frame(track, {
                    Size = UDim2.fromOffset(17, 17),
                    BackgroundColor3 = C.Text,
                })
                corner(knob, 10)
                local h = handle(r, o, false, function(v)
                    track.BackgroundColor3 = v and W.Accent or Color3.fromRGB(53, 61, 67)
                    knob.Position = UDim2.fromOffset(v and 19 or 2, 2)
                end)
                local function click()
                    h:Set(not h:Get())
                end
                connect(track.Activated, click)
                connect(label.Activated, click)
                h:Set(o.Default == true, true)
                table.insert(W.ThemeRefresh, function()
                    if r.Parent then
                        h:Set(h:Get(), true)
                    end
                end)
                return h
            end

            function group:CreateSlider(o)
                o = options(o)
                local lo, hi = o.Min or 0, o.Max or 100
                assert(hi > lo, "Slider Max must exceed Min")
                local step = o.Increment or 1
                assert(step > 0, "Slider Increment must be positive")
                local r = row(o.Inline and 30 or 39)
                text(r, o.Name or "Slider", { Size = UDim2.new(o.Inline and 0.45 or 1, o.Inline and 0 or -65, 0, 23) })
                local value = text(r, "", { Position = UDim2.new(1, -58, 0, 0), Size = UDim2.fromOffset(58, 22), TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = C.Field })
                border(value)
                local bar = frame(r, { Position = o.Inline and UDim2.new(0.45, 0, 0, 10) or UDim2.fromOffset(0, 29), Size = o.Inline and UDim2.new(0.55, -68, 0, 6) or UDim2.new(1, 0, 0, 6), BackgroundColor3 = C.Field, Active = true })
                corner(bar, 4)
                local fill = accent(frame(bar, { Size = UDim2.fromScale(0, 1) }), "BackgroundColor3")
                corner(fill, 4)
                local knob = frame(bar, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = C.Text })
                corner(knob, 2)
                border(knob, C.Text)
                local h = handle(r, o, lo, function(v)
                    local fraction = (v - lo) / (hi - lo)
                    fill.Size = UDim2.fromScale(fraction, 1)
                    knob.Position = UDim2.fromScale(fraction, 0.5)
                    value.Text = string.format("%.6g", v)
                end)
                local baseSet = h.Set
                function h:Set(v, silent)
                    v = math.clamp(lo + math.round((tonumber(v) - lo) / step) * step, lo, hi)
                    baseSet(self, v, silent)
                end
                local held = false
                local function update(x)
                    if bar.AbsoluteSize.X > 0 then h:Set(lo + math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1) * (hi - lo)) end
                end
                connect(bar.InputBegan, function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then held = true; update(i.Position.X) end
                end)
                connect(UIS.InputChanged, function(i)
                    if r.Parent and held and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i.Position.X) end
                end)
                connect(UIS.InputEnded, function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then held = false end
                end)
                h:Set(o.Default or lo, true)
                return h
            end
            function group:CreateInput(o)
                o = options(o)
                local r = row(44)
                text(r, o.Name or "Input", { Size = UDim2.new(1, 0, 0, 18) })
                local field = text(r, o.Default or "", { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 0, BackgroundColor3 = C.Field, PlaceholderText = o.Placeholder or "Enter text...", ClearTextOnFocus = false }, "TextBox")
                border(field)
                local h = handle(r, o, "", function(v) field.Text = tostring(v) end)
                connect(field.FocusLost, function() h:Set(field.Text) end)
                h:Set(o.Default or "", true)
                return h
            end
            function group:CreateDropdown(o)
                o = options(o)
                local r = row(27)
                text(r, o.Name or "Dropdown", { Size = UDim2.new(0.5, 0, 0, 25) })
                local list = table.clone(o.Options or {})
                local open = false
                local menu = frame(r, { Position = UDim2.new(0.5, 0, 0, 28), Size = UDim2.new(0.5, 0, 0, 0), BackgroundColor3 = C.Field, Visible = false })
                stack(menu, 2)
                local selectButton, h
                local function close()
                    open = false; menu.Visible = false; r.Size = UDim2.new(1, 0, 0, 27)
                end
                local function caption(v)
                    return (type(v) == "table" and table.concat(v, ", ") or tostring(v or "None")) .. "  ▾"
                end
                local function rebuild()
                    for _, child in ipairs(menu:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
                    for _, item in ipairs(list) do
                        button(menu, tostring(item), { Size = UDim2.new(1, 0, 0, 23) }, function()
                            if o.Multi then
                                local values = table.clone(h:Get())
                                local index = table.find(values, item)
                                if index then table.remove(values, index) else table.insert(values, item) end
                                h:Set(values)
                            else h:Set(item); close() end
                        end)
                    end
                    local height = #list * 25
                    menu.Size = UDim2.new(0.5, 0, 0, height)
                    if open then r.Size = UDim2.new(1, 0, 0, 28 + height) end
                end
                selectButton = button(r, "None", { Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, 0, 0, 24) }, function()
                    if open then close() else open = true; menu.Visible = true; rebuild() end
                end)
                h = handle(r, o, nil, function(v) selectButton.Text = caption(v) end)
                function h:Refresh(values)
                    list = table.clone(values)
                    self:Set(o.Multi and {} or list[1])
                    rebuild()
                end
                h:Set(o.Default or (o.Multi and {} or list[1]), true)
                return h
            end
            function group:CreateKeybind(o)
                o = options(o)
                local r = row(25)
                text(r, o.Name or "Keybind", { Size = UDim2.new(1, -110, 1, 0) })
                local b, h
                b = button(r, "", { Position = UDim2.new(1, -105, 0, 0), Size = UDim2.fromOffset(105, 25) }, function()
                    W.Capturing = h; b.Text = "Press key..."
                end)
                h = handle(r, o, Enum.KeyCode.Unknown, function(v) b.Text = v.Name end)
                connect(UIS.InputBegan, function(i, processed)
                    if not r:IsDescendantOf(gui) or i.KeyCode == Enum.KeyCode.Unknown then return end
                    if W.Capturing == h then
                        W.Capturing = nil
                        W.LastCapturedInput = i
                        h:Set(i.KeyCode)
                        return
                    end
                    if not W.Capturing and W.LastCapturedInput ~= i and not processed and not UIS:GetFocusedTextBox() and i.KeyCode == h:Get() then invoke(o.OnPressed) end
                end)
                h:Set(o.Default or Enum.KeyCode.F, true)
                return h
            end
            function group:CreateColorPicker(o)
                o = options(o)
                local r = row(25)
                text(r, o.Name or "Color", { Size = UDim2.new(1, -85, 0, 25) })
                local b, h
                local editor = text(r, "", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 0, BackgroundColor3 = C.Field, ClearTextOnFocus = false, PlaceholderText = "#19EBF0", Visible = false }, "TextBox")
                border(editor)
                b = button(r, "", { Position = UDim2.new(1, -72, 0, 0), Size = UDim2.fromOffset(72, 25) }, function()
                    editor.Visible = not editor.Visible
                    r.Size = UDim2.new(1, 0, 0, editor.Visible and 55 or 25)
                end)
                h = handle(r, o, C.Accent, function(v)
                    b.BackgroundColor3 = v
                    editor.Text = "#" .. v:ToHex()
                end)
                connect(editor.FocusLost, function()
                    local hex = editor.Text:gsub("#", "")
                    if #hex == 6 and hex:match("^%x+$") then h:Set(Color3.fromHex(hex)) else editor.Text = "#" .. h:Get():ToHex() end
                end)
                h:Set(o.Default or W.Accent, true)
                return h
            end
            function group:Destroy()
                if W.Capturing and W.Capturing.Instance:IsDescendantOf(panel) then
                    W.Capturing = nil
                end
                panel:Destroy()
            end
            return group
        end
        table.insert(W.Tabs, tab)
        if #W.Tabs == 1 then tab:Select() else tab:_paint() end
        return tab
    end
    W.ThemeRefresh = {}
    local setAccent = W.SetAccent
    function W:SetAccent(color)
        setAccent(self, color)
        for _, refresh in ipairs(self.ThemeRefresh) do refresh() end
    end
    return W
end

return Library
