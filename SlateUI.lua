                    open = false; menu.Visible = false; r.Size = UDim2.new(1, 0, 0, 45)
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
                    menu.Size = UDim2.new(1, 0, 0, height)
                    if open then r.Size = UDim2.new(1, 0, 0, 46 + height) end
                end
                selectButton = button(r, "None", { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 24) }, function()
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
                    if not r.Parent or i.KeyCode == Enum.KeyCode.Unknown then return end
                    if W.Capturing == h then
                        W.Capturing = nil; h:Set(i.KeyCode); return
                    end
                    if not W.Capturing and not processed and not UIS:GetFocusedTextBox() and i.KeyCode == h:Get() then invoke(o.OnPressed) end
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
            function group:Destroy() panel:Destroy() end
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
