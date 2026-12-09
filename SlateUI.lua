-- Slate UI | Roblox client-side UI library
local Slate = {Version = "1.0.0"}
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local C = Color3.fromRGB
local function new(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r or 8)}) end
local function stroke(o,color) return new("UIStroke",o,{Color=color,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function text(parent,s,size,pos,dim,color)
    return new("TextLabel",parent,{BackgroundTransparency=1,Text=s,TextSize=size,Font=Enum.Font.Gotham,TextColor3=color or C(240,240,245),TextXAlignment=Enum.TextXAlignment.Left,Position=pos,Size=dim,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,s,pos,dim,color)
    local b=new("TextButton",parent,{AutoButtonColor=true,Text=s,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=C(245,245,250),BackgroundColor3=color,Position=pos,Size=dim,BorderSizePixel=0})
    round(b); return b
end
local function call(fn,...)
    if type(fn)=="function" then local ok,err=pcall(fn,...); if not ok then warn("Slate UI: "..tostring(err)) end end
end
local function anim(o,props) Tween:Create(o,TweenInfo.new(.15,Enum.EasingStyle.Quad),props):Play() end
function Slate:CreateWindow(opts)
    opts=opts or {}
    local w={Accent=opts.Accent or C(139,117,235),Connections={},Tabs={},AccentObjects={},Flags={},Alive=true}
    local bg, rowColor, field, muted, border=C(30,31,35),C(38,39,44),C(30,31,36),C(170,171,182),C(60,61,69)
    local function connect(sig,fn) local c=sig:Connect(fn); table.insert(w.Connections,c); return c end
    local function accent(o,prop) table.insert(w.AccentObjects,{o,prop}); o[prop]=w.Accent end
    local player=Players.LocalPlayer
    assert(player,"Slate UI must run on the client")
    local gui=new("ScreenGui",opts.Parent or player:WaitForChild("PlayerGui"),{Name=opts.Name or "SlateUI",ResetOnSpawn=false,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local root=new("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(660,470),BackgroundColor3=bg,BorderSizePixel=0,ClipsDescendants=true}); round(root,12); stroke(root,border)
    local scale=new("UIScale",root,{Scale=1})
    local function resize() local s=gui.AbsoluteSize; scale.Scale=math.min(1,math.max(.2,math.min((s.X-20)/660,(s.Y-20)/470))) end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"),resize); resize()
    local header=new("Frame",root,{Size=UDim2.new(1,0,0,60),BackgroundColor3=C(33,34,39),BorderSizePixel=0,Active=true})
    local logo=new("Frame",header,{Position=UDim2.fromOffset(21,20),Size=UDim2.fromOffset(23,23),Rotation=15,BorderSizePixel=0}); round(logo,3); accent(logo,"BackgroundColor3")
    local hole=new("Frame",logo,{Position=UDim2.fromScale(.35,.35),Size=UDim2.fromScale(.3,.3),BackgroundColor3=bg,BorderSizePixel=0}); round(hole,1)
    local title=text(header,opts.Title or "Slate UI",18,UDim2.fromOffset(60,9),UDim2.new(1,-150,0,24)); title.Font=Enum.Font.GothamBold
    text(header,opts.Subtitle or "Example Interface",12,UDim2.fromOffset(60,34),UDim2.new(1,-150,0,18),muted)
    local close=button(header,"×",UDim2.new(1,-39,0,14),UDim2.fromOffset(30,30),bg)
    local minimize=button(header,"−",UDim2.new(1,-74,0,14),UDim2.fromOffset(30,30),bg)
    local sidebar=new("ScrollingFrame",root,{Position=UDim2.fromOffset(0,60),Size=UDim2.new(0,165,1,-60),BackgroundColor3=bg,BorderSizePixel=0,ScrollBarThickness=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
    new("UIPadding",sidebar,{PaddingTop=UDim.new(0,16),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
    new("UIListLayout",sidebar,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
    new("Frame",root,{Position=UDim2.fromOffset(165,60),Size=UDim2.new(0,1,1,-60),BackgroundColor3=border,BorderSizePixel=0})
    local content=new("Frame",root,{Position=UDim2.fromOffset(166,60),Size=UDim2.new(1,-166,1,-60),BackgroundTransparency=1})
    local drag, start, initial, finger
    connect(header.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true; start=i.Position; initial=root.Position; finger=i end end)
    connect(UIS.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i==finger) then local d=i.Position-start; root.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y) end end)
    connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i==finger then drag=false end end)
    local open=true; local hotkey=opts.ToggleKey or Enum.KeyCode.RightShift; local collapsed=false; local capture=nil
    function w:SetVisible(v) open=not not v; root.Visible=open end
    function w:Toggle() self:SetVisible(not open) end
    function w:SetTitle(s) title.Text=tostring(s) end
    function w:SetAccent(color) self.Accent=color; for _,a in ipairs(self.AccentObjects) do if a[1].Parent then a[1][a[2]]=color end end; for _,t in ipairs(self.Tabs) do t.Refresh() end; for _,f in ipairs(self.Refreshers or {}) do f() end end
    function w:SetToggleKey(k) hotkey=k end
    function w:Destroy() if not self.Alive then return end; self.Alive=false; for _,c in ipairs(self.Connections) do c:Disconnect() end; gui:Destroy() end
    connect(close.Activated,function() w:Destroy() end)
    connect(minimize.Activated,function() collapsed=not collapsed; root.Size=UDim2.fromOffset(660,collapsed and 60 or 470); sidebar.Visible=not collapsed; content.Visible=not collapsed; minimize.Text=collapsed and "+" or "−" end)
    connect(UIS.InputBegan,function(i,gp) if capture and i.UserInputType==Enum.UserInputType.Keyboard then local f=capture; capture=nil; f(i.KeyCode); return end; if not gp and not UIS:GetFocusedTextBox() and i.KeyCode==hotkey then w:Toggle() end end)
    local toasts=new("Frame",gui,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),Size=UDim2.fromOffset(290,250),BackgroundTransparency=1})
    new("UIListLayout",toasts,{VerticalAlignment=Enum.VerticalAlignment.Bottom,Padding=UDim.new(0,8)})
    function w:Notify(o) o=o or {}; local t=new("Frame",toasts,{Size=UDim2.new(1,0,0,66),BackgroundColor3=rowColor,BorderSizePixel=0}); round(t); stroke(t,border); local bar=new("Frame",t,{Size=UDim2.new(0,4,1,0),BorderSizePixel=0}); accent(bar,"BackgroundColor3"); round(bar,2); text(t,o.Title or "Slate UI",14,UDim2.fromOffset(14,8),UDim2.new(1,-28,0,20)); local msg=text(t,o.Content or "Notification",12,UDim2.fromOffset(14,30),UDim2.new(1,-28,0,29),muted); msg.TextWrapped=true; task.delay(o.Duration or 3,function() if t.Parent then t:Destroy() end end) end
    function w:CreateTab(o)
        if type(o)=="string" then o={Name=o} end; o=o or {}
        local tab={}; local name=o.Name or "Tab"
        local nav=button(sidebar,(o.Icon and o.Icon.."  " or "")..name,UDim2.new(),UDim2.new(1,0,0,39),bg); nav.TextXAlignment=Enum.TextXAlignment.Left; new("UIPadding",nav,{PaddingLeft=UDim.new(0,12)})
        local page=new("ScrollingFrame",content,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=muted,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false})
        new("UIPadding",page,{PaddingTop=UDim.new(0,14),PaddingBottom=UDim.new(0,14),PaddingLeft=UDim.new(0,16),PaddingRight=UDim.new(0,16)})
        new("UIListLayout",page,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
        local heading=text(page,name,20,UDim2.new(),UDim2.new(1,0,0,26)); heading.Font=Enum.Font.GothamBold
        if o.Description then text(page,o.Description,12,UDim2.new(),UDim2.new(1,0,0,20),muted) end
        function tab.Refresh() nav.BackgroundColor3=page.Visible and w.Accent:Lerp(bg,.55) or bg; nav.TextColor3=page.Visible and C(255,255,255) or muted end
        function tab:Select() for _,t in ipairs(w.Tabs) do t.Page.Visible=(t==self); t.Refresh() end end
        tab.Page=page; table.insert(w.Tabs,tab); connect(nav.Activated,function() tab:Select() end); if #w.Tabs==1 then tab:Select() else tab.Refresh() end
        local function row(p,h)
            p=p or {}; local r=new("Frame",page,{Size=UDim2.new(1,0,0,h or 50),BackgroundColor3=rowColor,BorderSizePixel=0}); round(r,9); stroke(r,border)
            local title=text(r,p.Name or "Control",13,UDim2.fromOffset(12,p.Description and 6 or 0),UDim2.new(.48,-12,0,p.Description and 20 or 50)); title.Font=Enum.Font.GothamMedium
            if p.Description then text(r,p.Description,11,UDim2.fromOffset(12,25),UDim2.new(.48,-12,0,18),muted) end
            return r,title
        end
        local function handle(p,r,default,render)
            local a={Value=default,Instance=r}; if p.Flag then w.Flags[p.Flag]=default end
            function a:Set(v,silent) self.Value=v; if p.Flag then w.Flags[p.Flag]=v end; render(v); if not silent then call(p.Callback,v) end end
            function a:Get() return self.Value end
            function a:Destroy() r:Destroy() end
            return a
        end
        function tab:CreateSection(name) local l=text(page,tostring(name),13,UDim2.new(),UDim2.new(1,0,0,25),muted); l.Font=Enum.Font.GothamBold; return l end
        function tab:CreateLabel(p) if type(p)=="string" then p={Name=p} end; local r,l=row(p); l.Size=UDim2.new(1,-24,0,p.Description and 20 or 50); return {Set=function(_,s) l.Text=tostring(s) end,Destroy=function() r:Destroy() end,Instance=r} end
        function tab:CreateButton(p) local r=row(p); local b=button(r,p.ButtonText or "Click",UDim2.new(1,-132,0,9),UDim2.fromOffset(120,32),w.Accent); accent(b,"BackgroundColor3"); connect(b.Activated,function() call(p.Callback) end); return {Fire=function() call(p.Callback) end,Destroy=function() r:Destroy() end,Instance=r} end
        function tab:CreateToggle(p)
            local r=row(p); local b=button(r,"",UDim2.new(1,-62,0,14),UDim2.fromOffset(48,24),border); round(b,12)
            local knob=new("Frame",b,{Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(3,3),BackgroundColor3=C(245,245,250),BorderSizePixel=0}); round(knob,9)
            local function render(v) anim(b,{BackgroundColor3=v and w.Accent or border}); anim(knob,{Position=UDim2.fromOffset(v and 27 or 3,3)}) end
            local a=handle(p,r,p.Default==true,render); render(a.Value); connect(b.Activated,function() a:Set(not a.Value) end); w.Refreshers=w.Refreshers or {}; table.insert(w.Refreshers,function() if r.Parent then render(a.Value) end end); return a
        end
        function tab:CreateSlider(p)
            local r=row(p); local lo,hi=p.Min or 0,p.Max or 100; assert(hi>lo,"Max must exceed Min"); local step=p.Increment or 1; assert(step>0,"Increment must be positive")
            local track=new("Frame",r,{Position=UDim2.new(.50,0,0,22),Size=UDim2.new(.5,-64,0,7),BackgroundColor3=border,BorderSizePixel=0,Active=true}); round(track,4)
            local fill=new("Frame",track,{Size=UDim2.fromScale(0,1),BorderSizePixel=0}); round(fill,4); accent(fill,"BackgroundColor3")
            local knob=new("Frame",track,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.fromOffset(14,14),BackgroundColor3=C(245,245,250),BorderSizePixel=0}); round(knob,7)
            local val=button(r,"",UDim2.new(1,-54,0,11),UDim2.fromOffset(43,28),field)
            local function normalize(v) v=math.clamp(tonumber(v) or lo,lo,hi); if v==hi then return hi end; return math.clamp(lo+math.floor((v-lo)/step+.5)*step,lo,hi) end
            local function render(v) local f=(v-lo)/(hi-lo); fill.Size=UDim2.fromScale(f,1); knob.Position=UDim2.fromScale(f,.5); val.Text=string.format("%.6g",v) end
            local a=handle(p,r,normalize(p.Default or lo),render); local set=a.Set; function a:Set(v,silent) set(self,normalize(v),silent) end; render(a.Value)
            local active=nil; local function update(i) if track.AbsoluteSize.X>0 then a:Set(lo+math.clamp((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)*(hi-lo)) end end
            connect(track.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then active=i; update(i) end end)
            connect(UIS.InputChanged,function(i) if active and r.Parent and (i==active or i.UserInputType==Enum.UserInputType.MouseMovement) then update(i) end end)
            connect(UIS.InputEnded,function(i) if i==active or i.UserInputType==Enum.UserInputType.MouseButton1 then active=nil end end); return a
        end
        function tab:CreateInput(p)
            local r=row(p); local b=new("TextBox",r,{Position=UDim2.new(.49,0,0,9),Size=UDim2.new(.51,-12,0,32),BackgroundColor3=field,BorderSizePixel=0,TextColor3=C(240,240,245),PlaceholderColor3=muted,PlaceholderText=p.Placeholder or "Enter text...",Text=tostring(p.Default or ""),ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left}); round(b); stroke(b,border); new("UIPadding",b,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
            local a=handle(p,r,b.Text,function(v) b.Text=tostring(v) end); connect(b.FocusLost,function() a:Set(b.Text) end); return a
        end
        function tab:CreateDropdown(p)
            local r=row(p); local options=p.Options or {}; local b=button(r,"",UDim2.new(.51,0,0,9),UDim2.new(.49,-12,0,32),field); stroke(b,border)
            local list=new("Frame",r,{Position=UDim2.new(.51,0,0,45),Size=UDim2.new(.49,-12,0,0),BackgroundTransparency=1,Visible=false}); new("UIListLayout",list,{Padding=UDim.new(0,3)})
            local expanded=false; local function render(v) b.Text=tostring(v or "Select")..(expanded and "  ▴" or "  ▾") end
            local a=handle(p,r,p.Default or options[1],render)
            local function expand(v) expanded=v; list.Visible=v; r.Size=UDim2.new(1,0,0,v and (50+#options*30) or 50); render(a.Value) end
            local function rebuild() for _,child in ipairs(list:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end; for _,v in ipairs(options) do local item=button(list,tostring(v),UDim2.new(),UDim2.new(1,0,0,27),field); connect(item.Activated,function() a:Set(v); expand(false) end) end; list.Size=UDim2.new(.49,-12,0,#options*30); expand(false) end
            function a:Refresh(values) options=values or {}; rebuild(); if not table.find(options,self.Value) then self:Set(options[1],true) end end
            connect(b.Activated,function() expand(not expanded) end); rebuild(); return a
        end
        function tab:CreateKeybind(p)
            local r=row(p); local b=button(r,"",UDim2.new(1,-102,0,9),UDim2.fromOffset(90,32),field); stroke(b,border)
            local a=handle(p,r,p.Default or Enum.KeyCode.F,function(v) b.Text=v.Name end); b.Text=a.Value.Name
            connect(b.Activated,function() b.Text="Press key..."; capture=function(k) a:Set(k) end end)
            connect(UIS.InputBegan,function(i,gp) if r.Parent and not gp and not UIS:GetFocusedTextBox() and not capture and i.KeyCode==a.Value then call(p.OnPressed) end end); return a
        end
        function tab:CreateColorPicker(p)
            local r=row(p); local b=button(r,"",UDim2.new(1,-57,0,9),UDim2.fromOffset(44,32),p.Default or w.Accent); stroke(b,border)
            local panel=new("Frame",r,{Position=UDim2.fromOffset(12,52),Size=UDim2.new(1,-24,0,100),BackgroundTransparency=1,Visible=false})
            local a=handle(p,r,p.Default or w.Accent,function(v) b.BackgroundColor3=v end)
            local hex=new("TextBox",panel,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,30),BackgroundColor3=field,TextColor3=C(245,245,250),Font=Enum.Font.Gotham,TextSize=13,Text="#"..a.Value:ToHex(),ClearTextOnFocus=false,BorderSizePixel=0}); round(hex)
            local old=a.Set; function a:Set(v,silent) old(self,v,silent); hex.Text="#"..v:ToHex() end
            connect(hex.FocusLost,function() local s=hex.Text:gsub("#",""); if #s==6 and s:match("^%x+$") then a:Set(Color3.fromHex(s)) else hex.Text="#"..a.Value:ToHex() end end)
            local colors={C(139,117,235),C(80,155,245),C(70,200,170),C(240,105,125),C(245,185,75),C(245,245,245)}
            for j,v in ipairs(colors) do local sw=button(panel,"",UDim2.new((j-1)/6,2,0,40),UDim2.new(1/6,-5,0,30),v); connect(sw.Activated,function() a:Set(v) end) end
            connect(b.Activated,function() panel.Visible=not panel.Visible; r.Size=UDim2.new(1,0,0,panel.Visible and 135 or 50) end); return a
        end
        return tab
    end
    return w
end
return Slate
