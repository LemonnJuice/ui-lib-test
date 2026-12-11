-- Nexus UI / Crimson Edition
-- Client-side Luau UI library. No external UI dependencies.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Library = {}
local Colors = {
    Background = Color3.fromRGB(16, 13, 14),
    Panel = Color3.fromRGB(27, 21, 23),
    Control = Color3.fromRGB(37, 29, 32),
    Text = Color3.fromRGB(232, 225, 227),
    Muted = Color3.fromRGB(148, 124, 128),
    Accent = Color3.fromRGB(238, 83, 97),
}

local function create(class, parent, properties)
    local object = Instance.new(class)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", object, {CornerRadius = UDim.new(0, radius or 2)})
    return object
end

local function outline(object, color)
    return create("UIStroke", object, {
        Color = color or Color3.fromRGB(57, 35, 41),
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function animate(object, properties)
    TweenService:Create(object, TweenInfo.new(0.16, Enum.EasingStyle.Quad), properties):Play()
end

local function invoke(callback, ...)
    if callback then
        local ok, err = pcall(callback, ...)
        if not ok then
            warn("[Nexus UI] " .. tostring(err))
        end
    end
end

local function text(parent, value, position, size, color)
    return create("TextLabel", parent, {
        BackgroundTransparency = 1,
        Position = position,
        Size = size,
        Text = tostring(value or ""),
        TextColor3 = color or Colors.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
end

local function button(parent, value, position, size, color)
    return round(create("TextButton", parent, {
        Position = position,
        Size = size,
        BackgroundColor3 = color or Colors.Control,
        BorderSizePixel = 0,
        Text = value,
        TextColor3 = Colors.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = true,
    }))
end

local function stack(parent, padding)
    return create("UIListLayout", parent, {
        Padding = UDim.new(0, padding or 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

function Library:CreateWindow(config)
    config = config or {}
    local accent = config.Accent or Colors.Accent
    local window = {Connections = {}, Tabs = {}, Destroyed = false}
    local gui = create("ScreenGui", config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"), {
        Name = "NexusUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 20,
    })
    window.Gui = gui

    function window:Connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(self.Connections, connection)
        return connection
    end

    local main = round(create("Frame", gui, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.92, 0, 0.78, 0),
        BackgroundColor3 = Colors.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }), 2)
    create("UISizeConstraint", main, {MaxSize = config.MaxSize or Vector2.new(640, 420)})
    outline(main)
    local header = create("Frame", main, {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Colors.Panel,
        BorderSizePixel = 0,
        Active = true,
    })
    create("Frame", header, {
        Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
    })
    local title = text(header, config.Title or "NEXUS / CRIMSON", UDim2.fromOffset(16, 0), UDim2.new(1, -110, 1, 0))
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    local minimize = button(header, "-", UDim2.new(1, -80, 0, 9), UDim2.fromOffset(32, 30))
    local close = button(header, "X", UDim2.new(1, -40, 0, 9), UDim2.fromOffset(32, 30))
    local body = create("Frame", main, {
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.new(1, 0, 1, -40),
        BackgroundTransparency = 1,
    })
    local sidebar = create("ScrollingFrame", body, {
        Position = UDim2.fromOffset(10, 27),
        Size = UDim2.new(0.23, -10, 1, -37),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
    })
    local navigation = text(body, "NAVIGATION", UDim2.fromOffset(12, 4), UDim2.new(0.23, -12, 0, 20), Colors.Muted)
    navigation.TextSize = 10
    stack(sidebar)
    local content = create("Frame", body, {
        Position = UDim2.new(0.23, 10, 0, 10),
        Size = UDim2.new(0.77, -20, 1, -20),
        BackgroundTransparency = 1,
    })

    function window:SetVisible(visible)
        main.Visible = visible == true
    end

    function window:Destroy()
        if self.Destroyed then
            return
        end
        self.Destroyed = true
        for _, connection in ipairs(self.Connections) do
            connection:Disconnect()
        end
        table.clear(self.Connections)
        gui:Destroy()
    end

    local minimized = false
    window:Connect(minimize.Activated, function()
        minimized = not minimized
        body.Visible = not minimized
        minimize.Text = minimized and "+" or "-"
        animate(main, {Size = minimized and UDim2.new(0.92, 0, 0, 40) or UDim2.new(0.92, 0, 0.78, 0)})
    end)
    window:Connect(close.Activated, function()
        window:Destroy()
    end)
    window:Connect(UserInputService.InputBegan, function(input, processed)
        if not processed and input.KeyCode == (config.ToggleKey or Enum.KeyCode.RightShift) then
            window:SetVisible(not main.Visible)
        end
    end)

    local dragInput, dragStart, startPosition
    window:Connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPosition = main.Position
        end
    end)
    window:Connect(UserInputService.InputChanged, function(input)
        if dragInput and (input == dragInput or (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            local delta = input.Position - dragStart
            main.Position = startPosition + UDim2.fromOffset(delta.X, delta.Y)
        end
    end)
    window:Connect(UserInputService.InputEnded, function(input)
        if input == dragInput then
            dragInput = nil
        end
    end)

    local notifications = create("Frame", gui, {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12),
        Size = UDim2.new(0.8, 0, 1, -24),
        BackgroundTransparency = 1,
    })
    create("UISizeConstraint", notifications, {MaxSize = Vector2.new(300, 1000)})
    local notificationLayout = stack(notifications)
    notificationLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

    function window:Notify(options)
        if self.Destroyed then return end
        options = options or {}
        local item = round(create("Frame", notifications, {
            Size = UDim2.new(1, 0, 0, 76),
            BackgroundColor3 = Colors.Panel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        }))
        local heading = text(item, options.Title or "Notification", UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 20), accent)
        heading.Font = Enum.Font.GothamBold
        local message = text(item, options.Content or "", UDim2.fromOffset(12, 30), UDim2.new(1, -24, 0, 32))
        message.TextWrapped = true
        animate(item, {BackgroundTransparency = 0})
        task.delay(math.max(0.1, tonumber(options.Duration) or 3), function()
            if item.Parent and not self.Destroyed then
                animate(item, {BackgroundTransparency = 1})
                animate(heading, {TextTransparency = 1})
                animate(message, {TextTransparency = 1})
                task.wait(0.18)
                if item.Parent then item:Destroy() end
            end
        end)
    end

    function window:CreateTab(name, logo)
        if type(name) == "table" then
            logo = name.Logo or name.Icon
            name = name.Name or "Tab"
        end
        local tab = {}
        local nav = button(sidebar, "", UDim2.new(), UDim2.new(1, -5, 0, 32))
        nav.AutoButtonColor = false
        local marker = create("Frame", nav, {
            Size = UDim2.new(0, 3, 1, 0),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            Visible = false,
        })
        local icon = create("ImageLabel", nav, {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 7),
            Size = UDim2.fromOffset(18, 18),
            ScaleType = Enum.ScaleType.Fit,
            ImageColor3 = Colors.Muted,
            Visible = false,
        })
        local navLabel = text(nav, name, UDim2.fromOffset(10, 0), UDim2.new(1, -14, 1, 0), Colors.Muted)

        function tab:SetLogo(value)
            local image = value and tostring(value) or ""
            if image:match("^%d+$") then
                image = "rbxassetid://" .. image
            end
            icon.Image = image
            icon.Visible = image ~= ""
            local offset = icon.Visible and 36 or 10
            navLabel.Position = UDim2.fromOffset(offset, 0)
            navLabel.Size = UDim2.new(1, -offset - 4, 1, 0)
        end
        tab:SetLogo(logo)
        tab.Icon = icon
        local page = create("ScrollingFrame", content, {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        })
        stack(page, 7)
        tab.Page = page
        tab.Button = nav
        tab.Marker = marker
        tab.Label = navLabel
        table.insert(self.Tabs, tab)

        function tab:Select()
            for _, other in ipairs(window.Tabs) do
                other.Page.Visible = other == self
                local selected = other == self
                other.Marker.Visible = selected
                animate(other.Button, {BackgroundColor3 = selected and Colors.Control or Colors.Panel})
                animate(other.Label, {TextColor3 = selected and Colors.Text or Colors.Muted})
                animate(other.Icon, {ImageColor3 = selected and accent or Colors.Muted})
            end
        end
        window:Connect(nav.Activated, function() tab:Select() end)
        if #self.Tabs == 1 then tab:Select() end

        function tab:CreateSection(name)
            local section = {}
            local panel = round(create("Frame", page, {
                Size = UDim2.new(1, -8, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Colors.Panel,
                BorderSizePixel = 0,
            }))
            outline(panel)
            create("UIPadding", panel, {
                PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
            })
            stack(panel)
            local heading = text(panel, string.upper(tostring(name or "Section")), UDim2.new(), UDim2.new(1, 0, 0, 24), accent)
            heading.Font = Enum.Font.GothamBold

            local function row(height)
                return round(create("Frame", panel, {
                    Size = UDim2.new(1, 0, 0, height or 35),
                    BackgroundColor3 = Colors.Control,
                    BorderSizePixel = 0,
                }))
            end

            function section:AddLabel(value)
                local label = text(row(), value, UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0))
                return {Set = function(_, newValue) label.Text = tostring(newValue) end}
            end

            function section:AddParagraph(options)
                local frame = row(0)
                frame.AutomaticSize = Enum.AutomaticSize.Y
                create("UIPadding", frame, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})
                stack(frame, 4)
                local headingLabel = text(frame, options.Title, UDim2.new(), UDim2.new(1, 0, 0, 22))
                headingLabel.Font = Enum.Font.GothamBold
                local description = text(frame, options.Content, UDim2.new(), UDim2.new(1, 0, 0, 0), Colors.Muted)
                description.TextWrapped = true
                description.TextTruncate = Enum.TextTruncate.None
                description.AutomaticSize = Enum.AutomaticSize.Y
                return {Set = function(_, value) description.Text = tostring(value) end}
            end

            function section:AddButton(options)
                local control = button(panel, options.Name or "Button", UDim2.new(), UDim2.new(1, 0, 0, 34))
                window:Connect(control.Activated, function() invoke(options.Callback) end)
                return {SetText = function(_, value) control.Text = tostring(value) end}
            end

            -- Outlined checkbox: the entire row is clickable.
            function section:AddToggle(options)
                options = options or {}
                local control = button(panel, "", UDim2.new(), UDim2.new(1, 0, 0, 35))
                control.AutoButtonColor = false
                local checkbox = round(create("Frame", control, {
                    Position = UDim2.new(0, 11, 0.5, -9),
                    Size = UDim2.fromOffset(18, 18),
                    BackgroundColor3 = Colors.Background,
                    BorderSizePixel = 0,
                }), 1)
                local border = outline(checkbox, Colors.Muted)
                -- Two rotated strokes form a checkmark without image assets.
                local short = create("Frame", checkbox, {
                    Position = UDim2.fromOffset(3, 10),
                    Size = UDim2.fromOffset(6, 2),
                    Rotation = 45,
                    BackgroundColor3 = accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                })
                local long = create("Frame", checkbox, {
                    Position = UDim2.fromOffset(6, 8),
                    Size = UDim2.fromOffset(10, 2),
                    Rotation = -48,
                    BackgroundColor3 = accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                })
                text(control, options.Name or "Toggle", UDim2.fromOffset(39, 0), UDim2.new(1, -130, 1, 0))
                local status = text(control, "", UDim2.new(1, -85, 0, 0), UDim2.fromOffset(74, 35), Colors.Muted)
                status.TextXAlignment = Enum.TextXAlignment.Right
                status.TextSize = 10
                local value = options.Default == true
                local api = {}

                function api:Set(nextValue, silent)
                    value = nextValue == true
                    status.Text = value and "ENABLED" or "DISABLED"
                    local color = value and accent or Color3.fromRGB(81, 66, 71)
                    animate(border, {Color = color})
                    animate(status, {TextColor3 = value and accent or Colors.Muted})
                    animate(short, {BackgroundTransparency = value and 0 or 1})
                    animate(long, {BackgroundTransparency = value and 0 or 1})
                    if not silent then invoke(options.Callback, value) end
                end

                function api:Get()
                    return value
                end

                window:Connect(control.Activated, function()
                    api:Set(not value)
                end)
                window:Connect(control.MouseEnter, function()
                    animate(control, {BackgroundColor3 = Colors.Control:Lerp(accent, 0.09)})
                end)
                window:Connect(control.MouseLeave, function()
                    animate(control, {BackgroundColor3 = Colors.Control})
                end)
                api:Set(value, true)
                return api
            end

            function section:AddSlider(options)
                local minimum = tonumber(options.Min) or 0
                local maximum = tonumber(options.Max) or 100
                local step = tonumber(options.Step) or 1
                assert(maximum > minimum and step > 0, "Invalid slider range")
                local frame = row(54)
                text(frame, options.Name or "Slider", UDim2.fromOffset(10, 4), UDim2.new(1, -100, 0, 25))
                local readout = text(frame, "", UDim2.new(1, -90, 0, 4), UDim2.fromOffset(80, 25), Colors.Muted)
                readout.TextXAlignment = Enum.TextXAlignment.Right
                readout.TextColor3 = accent
                local track = button(frame, "", UDim2.fromOffset(12, 32), UDim2.new(1, -24, 0, 8), Colors.Panel)
                local fill = create("Frame", track, {BackgroundColor3 = accent, BorderSizePixel = 0})
                local value, activeInput
                local api = {}
                function api:Set(nextValue, silent)
                    local raw = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
                    value = raw == maximum and maximum or math.clamp(minimum + math.round((raw - minimum) / step) * step, minimum, maximum)
                    readout.Text = string.format("%.6g", value)
                    fill.Size = UDim2.fromScale((value - minimum) / (maximum - minimum), 1)
                    if not silent then invoke(options.Callback, value) end
                end
                function api:Get() return value end
                local function update(input)
                    if track.AbsoluteSize.X > 0 then
                        local fraction = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                        api:Set(minimum + fraction * (maximum - minimum))
                    end
                end
                window:Connect(track.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        activeInput = input
                        update(input)
                    end
                end)
                window:Connect(UserInputService.InputChanged, function(input)
                    if activeInput and (input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then update(input) end
                end)
                window:Connect(UserInputService.InputEnded, function(input)
                    if input == activeInput then activeInput = nil end
                end)
                api:Set(options.Default or minimum, true)
                return api
            end

            function section:AddDropdown(options)
                local values = table.clone(options.Options or {})
                local frame = row(0)
                frame.AutomaticSize = Enum.AutomaticSize.Y
                stack(frame, 4)
                local control = button(frame, options.Name or "Dropdown", UDim2.new(), UDim2.new(1, 0, 0, 34))
                local choices = create("Frame", frame, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false})
                stack(choices, 4)
                local value
                local api = {}
                function api:Set(nextValue, silent)
                    if not table.find(values, nextValue) then return false end
                    value = nextValue
                    control.Text = (options.Name or "Dropdown") .. ": " .. tostring(value)
                    choices.Visible = false
                    if not silent then invoke(options.Callback, value) end
                    return true
                end
                function api:Get() return value end
                for _, choice in ipairs(values) do
                    local option = button(choices, tostring(choice), UDim2.new(), UDim2.new(1, 0, 0, 32), Colors.Panel)
                    window:Connect(option.Activated, function() api:Set(choice) end)
                end
                window:Connect(control.Activated, function() choices.Visible = not choices.Visible end)
                if options.Default ~= nil then api:Set(options.Default, true) end
                return api
            end

            function section:AddInput(options)
                local frame = row(62)
                text(frame, options.Name or "Input", UDim2.fromOffset(10, 3), UDim2.new(1, -20, 0, 22))
                local field = round(create("TextBox", frame, {
                    Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 32),
                    BackgroundColor3 = Colors.Panel, BorderSizePixel = 0,
                    Text = tostring(options.Default or ""), PlaceholderText = options.Placeholder or "Type here...",
                    TextColor3 = Colors.Text, PlaceholderColor3 = Colors.Muted,
                    TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false,
                }))
                window:Connect(field.FocusLost, function(enterPressed)
                    if not options.EnterOnly or enterPressed then invoke(options.Callback, field.Text, enterPressed) end
                end)
                return {
                    Get = function() return field.Text end,
                    Set = function(_, value, silent)
                        field.Text = tostring(value)
                        if not silent then invoke(options.Callback, field.Text, false) end
                    end,
                }
            end
            return section
        end
        return tab
    end
    return window
end

return Library
