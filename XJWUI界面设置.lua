--[[
    __  __        _    __        __
    \ \/ /       | |   \ \      / /
     \  /     _  | |    \ \ /\ / / 
     /  \    | |_| |     \ V  V /  
    /_/\_\    \___/       \_/\_/   
]]

return function(Library, Window, ThemeManager, SaveManager)
    assert(type(Library) == "table", "Library 不能为空")
    assert(type(Window) == "table", "Window 不能为空")
    assert(type(ThemeManager) == "table", "ThemeManager 不能为空")
    assert(type(SaveManager) == "table", "SaveManager 不能为空")

    local unpackArgs = unpack or table.unpack

    local function noop() end

    local function notifyUser(fmt, ...)
        local args = {...}
        local count = select("#", ...)
        pcall(function()
            Library:Notify(string.format(fmt, unpackArgs(args, 1, count)))
        end)
    end

local function tabIcon(name)
    local ok, asset = pcall(function()
        return Library:GetIcon(name)
    end)
    if ok and asset ~= nil then
        return name
    end
    return nil
end

    local Settings = Window:AddTab("界面设置", tabIcon("settings"))
    local Tabs = { Settings = Settings }

local SIDEBAR_WIDTH = 150
local ICON_LEFT = 10
local ICON_SIZE = 16
local LABEL_LEFT = 32

local function applyTabLabels()
    pcall(function()
        if Window:GetSidebarWidth() < SIDEBAR_WIDTH then
            Window:SetSidebarWidth(SIDEBAR_WIDTH)
        end
    end)
    local buttons = Library.TabButtons
    if type(buttons) ~= "table" then
        return
    end
    for _, button in ipairs(buttons) do
        local label = button.Label
        local icon = button.Icon
        if icon then
            icon.AnchorPoint = Vector2.new(0, 0.5)
            icon.Position = UDim2.new(0, ICON_LEFT, 0.5, 0)
            icon.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
            icon.SizeConstraint = Enum.SizeConstraint.RelativeYY
        end
        if label then
            label.Visible = true
            label.Position = UDim2.new(0, LABEL_LEFT, 0, 0)
            label.Size = UDim2.new(1, -(LABEL_LEFT + 6), 1, 0)
            label.TextSize = 14
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.TextXAlignment = Enum.TextXAlignment.Left
        end
    end
end

applyTabLabels()
task.delay(0.1, applyTabLabels)
task.delay(0.5, applyTabLabels)
task.delay(1.2, applyTabLabels)

local RARITIES = {"普通", "罕见", "稀有", "史诗", "传说", "神话", "秘密", "神圣", "天界", "永恒", "宇宙", "至尊"}
local TRAVEL_MODES = {"步行", "补间飞行", "传送（有风险）"}
local THROW_METHODS = {"快速（远程调用，无动画）", "游戏内（走过投掷线）"}
local PLACES = {"我的地块", "投掷线", "训练点", "引体向上杆按钮", "食物商店", "出售商店", "地块升级牌", "大厅出生点"}
local AIM_MODES = {"最高收益", "新动物", "最远", "手动"}

local function noop() end

local function addToggle(group, id, text, default, tooltip)
    return group:AddToggle("helio_tfa_" .. id, {
        Text = text,
        Default = default,
        Tooltip = tooltip,
        Callback = noop
    })
end

local function addSlider(group, id, text, default, min, max, rounding, tooltip, suffix)
    return group:AddSlider("helio_tfa_" .. id, {
        Text = text,
        Default = default,
        Min = min,
        Max = max,
        Rounding = rounding,
        Tooltip = tooltip,
        Suffix = suffix,
        Callback = noop
    })
end

local function addDropdown(group, id, text, values, default, tooltip)
    return group:AddDropdown("helio_tfa_" .. id, {
        Text = text,
        Values = values,
        Default = default,
        Tooltip = tooltip,
        Callback = noop
    })
end

local function addButton(group, text, tooltip)
    return group:AddButton({
        Text = text,
        Tooltip = tooltip,
        Func = noop
    })
end

local unpackArgs = unpack or table.unpack

local function notifyUser(fmt, ...)
    local args = {...}
    local count = select("#", ...)
    pcall(function()
        Library:Notify(string.format(fmt, unpackArgs(args, 1, count)))
    end)
end

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()

local FOLDER = "helio_hub/universe_10766972131"
ThemeManager:SetFolder(FOLDER)
SaveManager:SetFolder(FOLDER)

pcall(function()
    local Themes = Settings:AddLeftGroupbox("主题", "paintbrush")
    local defaultLabel
    local function colorRow(text, id)
        Themes:AddLabel(text):AddColorPicker(id, {Default = Library.Scheme[id]})
        return Library.Options[id]
    end
    local bgOpt = colorRow("背景色", "BackgroundColor")
    local mainOpt = colorRow("主色调", "MainColor")
    local accentOpt = colorRow("强调色", "AccentColor")
    local outlineOpt = colorRow("描边色", "OutlineColor")
    local fontColorOpt = colorRow("文字颜色", "FontColor")
    ThemeManager.ContrastLabel = Themes:AddLabel("对比度检查：暂无")

    Themes:AddDropdown("FontFace", {
        Text = "字体",
        Default = "BuilderSans",
        Values = {"BuilderSans", "Code", "Fantasy", "Gotham", "Jura", "Roboto", "RobotoMono", "SourceSans"},
        AllowNull = false,
        Multi = false
    })
    Themes:AddInput("BackgroundImage", {
        Text = "背景图片地址",
        Default = "",
        Finished = true,
        ClearTextOnFocus = false,
        ClearTextOnBlur = false
    })
    Themes:AddDivider()

    local builtin = {}
    for name in pairs(ThemeManager.BuiltInThemes) do
        table.insert(builtin, name)
    end
    table.sort(builtin, function(a, b)
        return ThemeManager.BuiltInThemes[a][1] < ThemeManager.BuiltInThemes[b][1]
    end)

    local alias = {
        Helio = "原版",
        Default = "默认",
        BBot = "黑盒",
        Fatality = "宿命",
        Jester = "小丑",
        Mint = "薄荷",
        ["Tokyo Night"] = "东京夜",
        Ubuntu = "乌班图",
        Quartz = "石英",
        Nord = "极夜",
        Dracula = "德古拉",
        Monokai = "莫奈",
        Gruvbox = "复古",
        Solarized = "日光",
        Catppuccin = "卡布奇诺",
        ["One Dark"] = "暗黑",
        Cyberpunk = "赛博朋克",
        ["Oceanic Next"] = "海洋蓝",
        Material = "质感",
        Spotify = "声田",
        ChatGPT = "智能问答",
        Claude = "克劳德",
        Monochrome = "单色"
    }
    local function themeText(name)
        if type(name) ~= "string" then
            return name
        end
        local text = alias[name] and (alias[name] .. "（" .. name .. "）") or name
        if name == ThemeManager.DefaultThemeName then
            text = text .. " · 默认"
        end
        return text
    end

    local function themeListOption()
        return Library.Options.ThemeManager_ThemeList
    end
    local function customListOption()
        return Library.Options.ThemeManager_CustomThemeList
    end
    local function refreshCustom()
        pcall(function()
            local option = customListOption()
            if option then
                option:SetValues(ThemeManager:ReloadCustomThemes())
                option:SetValue(nil)
            end
        end)
    end
    local function refreshDefault()
        local name = "无"
        pcall(function()
            name = tostring(ThemeManager:GetDefaultTheme())
        end)
        if defaultLabel then
            pcall(function()
                defaultLabel:SetText("当前默认主题：" .. name)
            end)
        end
        refreshCustom()
    end
    local function chosenTheme()
        local name
        pcall(function()
            local option = customListOption()
            if option then
                name = option.Value
            end
        end)
        if type(name) ~= "string" then
            pcall(function()
                local option = themeListOption()
                if option then
                    name = option.Value
                end
            end)
        end
        return name
    end

    Themes:AddDropdown("ThemeManager_ThemeList", {
        Text = "内置主题（选中即应用）",
        Values = builtin,
        AllowNull = true,
        Multi = false,
        FormatDisplayValue = themeText,
        FormatListValue = themeText
    })
    Themes:AddButton("设为默认主题", function()
        local name = chosenTheme()
        if type(name) ~= "string" then
            notifyUser("请先选择一个主题。")
            return
        end
        local ok, err = ThemeManager:SaveDefault(name, true)
        if not ok then
            notifyUser("设为默认失败：%s", tostring(err))
            return
        end
        notifyUser("已把「%s」设为默认主题。", name)
        refreshDefault()
    end)
    Themes:AddDivider()
    Themes:AddInput("ThemeManager_CustomThemeName", {Text = "自定义主题名", Placeholder = "输入名称…"})
    Themes:AddButton("创建主题（保存当前配色）", function()
        local name = Library.Options.ThemeManager_CustomThemeName.Value
        if type(name) ~= "string" or name:gsub("%s", "") == "" then
            notifyUser("主题名不能为空。")
            return
        end
        if string.lower(name) == "default" then
            notifyUser("该主题名不可用。")
            return
        end
        local existed = false
        pcall(function()
            existed = ThemeManager:GetCustomTheme(name) ~= nil
        end)
        local ok, err = ThemeManager:SaveCustomTheme(name)
        if not ok then
            notifyUser("创建主题失败：%s", tostring(err))
            return
        end
        if existed then
            notifyUser("已用当前配色覆盖主题「%s」。", name)
        else
            notifyUser("已创建主题「%s」。", name)
        end
        refreshDefault()
    end)
    Themes:AddDivider()
    Themes:AddDropdown("ThemeManager_CustomThemeList", {
        Text = "自定义主题",
        Values = {},
        AllowNull = true,
        Multi = false,
        FormatDisplayValue = themeText,
        FormatListValue = themeText
    })
    Themes:AddButton("加载主题", function()
        local name = chosenTheme()
        if type(name) ~= "string" then
            notifyUser("请先选择一个主题。")
            return
        end
        local ok, err = pcall(function()
            ThemeManager:ApplyTheme(name)
        end)
        if not ok then
            notifyUser("加载主题失败：%s", tostring(err))
            return
        end
        notifyUser("已加载主题「%s」。", name)
    end)
    Themes:AddButton("覆盖所选主题", function()
        local name = customListOption() and customListOption().Value or nil
        if type(name) ~= "string" then
            notifyUser("请先在自定义主题里选择一项。")
            return
        end
        local ok, err = ThemeManager:SaveCustomTheme(name)
        if not ok then
            notifyUser("覆盖主题失败：%s", tostring(err))
            return
        end
        notifyUser("已覆盖主题「%s」。", name)
        refreshDefault()
    end)
    Themes:AddButton("删除所选主题", function()
        local name = customListOption() and customListOption().Value or nil
        if type(name) ~= "string" then
            notifyUser("请先在自定义主题里选择一项。")
            return
        end
        local ok, err = ThemeManager:Delete(name)
        if not ok then
            notifyUser("删除主题失败：%s", tostring(err))
            return
        end
        notifyUser("已删除主题「%s」。", name)
        refreshDefault()
    end)
    Themes:AddButton("把所选主题设为默认", function()
        local name = customListOption() and customListOption().Value or nil
        if type(name) ~= "string" then
            notifyUser("请先在自定义主题里选择一项。")
            return
        end
        local ok, err = ThemeManager:SaveDefault(name, true)
        if not ok then
            notifyUser("设为默认失败：%s", tostring(err))
            return
        end
        notifyUser("已把「%s」设为默认主题。", name)
        refreshDefault()
    end)
    Themes:AddButton("清除默认主题", function()
        local ok, err = ThemeManager:DeleteDefaultTheme()
        if not ok then
            notifyUser("清除默认主题失败：%s", tostring(err))
            return
        end
        notifyUser("已清除默认主题，下次启动用内置默认。")
        refreshDefault()
    end)
    Themes:AddButton("刷新主题列表", function()
        refreshDefault()
        notifyUser("主题列表已刷新。")
    end)
    Themes:AddDivider()
    Themes:AddInput("ThemeManager_ThemeJSON", {Text = "主题 JSON", Placeholder = "粘贴或导出主题数据…"})
    Themes:AddButton("导入主题", function()
        local data = Library.Options.ThemeManager_ThemeJSON.Value
        if type(data) ~= "string" or data:gsub("%s", "") == "" then
            notifyUser("请先粘贴主题 JSON。")
            return
        end
        local ok, err = ThemeManager:LoadJSON(data)
        if not ok then
            notifyUser("导入主题失败：%s", tostring(err))
            return
        end
        notifyUser("主题已导入。")
        refreshDefault()
    end)
    Themes:AddButton("导出当前主题", function()
        local data, ok, err = ThemeManager:SaveJSON()
        if not ok then
            notifyUser("导出主题失败：%s", tostring(err))
            return
        end
        pcall(function()
            Library.Options.ThemeManager_ThemeJSON:SetValue(data)
        end)
        if setclipboard then
            setclipboard(data)
            notifyUser("当前主题已导出并复制到剪贴板。")
        else
            notifyUser("当前主题已导出到输入框。")
        end
    end)
    defaultLabel = Themes:AddLabel("当前默认主题：无", true)

    pcall(function()
        themeListOption().OnChanged(function(value)
            if type(value) == "string" then
                pcall(function()
                    ThemeManager:ApplyTheme(value)
                end)
            end
        end)
    end)
    pcall(function()
        Library.Options.FontFace.OnChanged(function(value)
            pcall(function()
                Library:SetFont(Enum.Font[value])
            end)
        end)
    end)
    pcall(function()
        Library.Options.BackgroundImage.OnChanged(function(value)
            pcall(function()
                Library:SetBackgroundImage(value)
            end)
        end)
    end)
    for _, opt in ipairs({bgOpt, mainOpt, accentOpt, outlineOpt, fontColorOpt}) do
        if opt and opt.OnChanged then
            pcall(function()
                opt.OnChanged(function()
                    pcall(function()
                        ThemeManager:ThemeUpdate()
                    end)
                end)
            end)
        end
    end

    pcall(function()
        ThemeManager:LoadDefault()
    end)
    pcall(function()
        ThemeManager:UpdateContrastWarning()
    end)
    refreshDefault()
end)

pcall(function()
    SaveManager:LoadManagerSettings()
    local Configs = Settings:AddRightGroupbox("配置", "folder-cog")
    local autoloadLabel

    local function configOption()
        return Library.Options.SaveManager_ConfigList
    end
    local function autoloadBase()
        local path
        pcall(function()
            path = SaveManager:GetAutoloadConfig()
        end)
        if type(path) ~= "string" or path == "" or path == "none" then
            return nil
        end
        local base = path:match("([^/]+)$") or path
        return (base:gsub("%.json$", ""))
    end
    local function configText(name)
        if type(name) ~= "string" then
            return name
        end
        if name == autoloadBase() then
            return name .. " · 启动时"
        end
        return name
    end
    local function refreshConfigs()
        pcall(function()
            local option = configOption()
            if option then
                option:SetValues(SaveManager:RefreshConfigList())
                option:SetValue(nil)
            end
        end)
    end
    local function refreshAutoload()
        local name = autoloadBase()
        if autoloadLabel then
            pcall(function()
                autoloadLabel:SetText("启动时加载：" .. (name or "未设置"))
            end)
        end
    end
    local function pickConfig()
        local name
        pcall(function()
            local option = configOption()
            if option then
                name = option.Value
            end
        end)
        if type(name) ~= "string" then
            notifyUser("请先选择一个配置。")
            return nil
        end
        return name
    end

    Configs:AddInput("SaveManager_ConfigName", {Text = "配置名称", Placeholder = "输入名称…"})
    Configs:AddButton("保存为新配置", function()
        local name = Library.Options.SaveManager_ConfigName.Value
        if type(name) ~= "string" or name:gsub("%s", "") == "" then
            notifyUser("请先输入配置名称。")
            return
        end
        if string.lower(name) == "autoload" then
            notifyUser("该名称为保留字，请换一个。")
            return
        end
        local ok, err = SaveManager:Save(name)
        if not ok then
            notifyUser("保存失败：%s", tostring(err))
            return
        end
        notifyUser("已保存配置「%s」。", name)
        refreshConfigs()
    end)
    Configs:AddDivider()
    Configs:AddDropdown("SaveManager_ConfigList", {
        Text = "已保存配置",
        Values = {},
        AllowNull = true,
        Multi = false,
        FormatDisplayValue = configText,
        FormatListValue = configText
    })
    Configs:AddButton("加载", function()
        local name = pickConfig()
        if not name then
            return
        end
        local ok, err = SaveManager:Load(name)
        if not ok then
            notifyUser("加载失败：%s", tostring(err))
            return
        end
        notifyUser("已加载配置「%s」。", name)
    end)
    Configs:AddButton("覆盖更新", function()
        local name = pickConfig()
        if not name then
            return
        end
        local ok, err = SaveManager:Save(name)
        if not ok then
            notifyUser("更新失败：%s", tostring(err))
            return
        end
        notifyUser("已更新配置「%s」。", name)
    end)
    Configs:AddButton("设为启动加载", function()
        local name = pickConfig()
        if not name then
            return
        end
        local ok, err = SaveManager:SaveAutoloadConfig(name)
        if not ok then
            notifyUser("设置失败：%s", tostring(err))
            return
        end
        notifyUser("「%s」将在启动时自动加载。", name)
        refreshAutoload()
        refreshConfigs()
    end)
    Configs:AddButton({Text = "删除", DoubleClick = false, Risky = true, Func = function()
        local name = pickConfig()
        if not name then
            return
        end
        local ok, err = SaveManager:Delete(name)
        if not ok then
            notifyUser("删除失败：%s", tostring(err))
            return
        end
        notifyUser("已删除配置「%s」。", name)
        refreshAutoload()
        refreshConfigs()
    end})
    Configs:AddDivider()
    autoloadLabel = Configs:AddLabel("启动时加载：未设置", true)
    Configs:AddButton({Text = "取消启动加载", DoubleClick = false, Func = function()
        local ok, err = SaveManager:DeleteAutoLoadConfig()
        if not ok then
            notifyUser("取消失败：%s", tostring(err))
            return
        end
        notifyUser("已取消启动自动加载。")
        refreshAutoload()
        refreshConfigs()
    end})
    Configs:AddButton("刷新配置列表", function()
        refreshAutoload()
        refreshConfigs()
        notifyUser("配置列表已刷新。")
    end)
    Configs:AddDropdown("SaveManager_AutoloadMode", {
        Text = "启动加载范围",
        Values = {"所有账号", "仅本账号"},
        Default = SaveManager.AutoloadPerAccount and "仅本账号" or "所有账号",
        Callback = function(value)
            pcall(function()
                SaveManager:SetAutoloadPerAccount(value == "仅本账号")
            end)
        end
    })
    Configs:AddToggle("SaveManager_Autosave", {
        Text = "自动保存改动",
        Tooltip = "设置改动后自动更新当前已加载的配置",
        Default = SaveManager.Autosave,
        Callback = function(value)
            pcall(function()
                SaveManager:SetAutosave(value)
            end)
        end
    })
    Configs:AddDivider()
    Configs:AddInput("SaveManager_JSON", {Text = "分享代码", Placeholder = "粘贴代码…"})
    Configs:AddInput("SaveManager_ShareName", {Text = "另存为", Placeholder = "新配置名…"})
    Configs:AddButton("复制我的代码", function()
        local code, ok, err, info = SaveManager:ExportShareCode()
        if not ok then
            notifyUser("导出失败：%s", tostring(err))
            return
        end
        pcall(function()
            Library.Options.SaveManager_JSON:SetValue(code)
        end)
        local left = 0
        if type(info) == "table" and type(info.Excluded) == "table" then
            left = #info.Excluded
        end
        if setclipboard then
            setclipboard(code)
            if left > 0 then
                notifyUser("代码已复制（省略了 %d 项个人设置）。", left)
            else
                notifyUser("代码已复制到剪贴板。")
            end
        else
            notifyUser("代码已生成到输入框。")
        end
    end)
    Configs:AddButton("使用代码", function()
        local code = Library.Options.SaveManager_JSON.Value
        if type(code) ~= "string" or code:gsub("%s", "") == "" then
            notifyUser("请先粘贴分享代码。")
            return
        end
        local name = Library.Options.SaveManager_ShareName.Value
        if type(name) ~= "string" or name:gsub("%s", "") == "" then
            notifyUser("请先填写新配置名。")
            return
        end
        if string.lower(name) == "autoload" then
            notifyUser("该名称为保留字，请换一个。")
            return
        end
        local ok, err = SaveManager:ImportShareCode(code, name)
        if not ok then
            notifyUser("使用代码失败：%s", tostring(err))
            return
        end
        pcall(function()
            Library.Options.SaveManager_JSON:SetValue("")
            Library.Options.SaveManager_ShareName:SetValue("")
        end)
        notifyUser("代码已应用并保存为「%s」。", name)
        refreshConfigs()
    end)
    Configs:AddDivider()
    Configs:AddButton({Text = "重置全部设置", DoubleClick = false, Risky = true, Func = function()
        local ok, err = SaveManager:ResetAll()
        if not ok then
            notifyUser("重置未完成：%s", tostring(err))
            return
        end
        notifyUser("已重置全部设置。")
    end})

    refreshAutoload()
    refreshConfigs()

    SaveManager:SetIgnoreIndexes({
        "helio_tfa_pause",
        "helio_tfa_plotPlayer",
        "MenuKeybind",
        "SaveManager_ConfigList",
        "SaveManager_ConfigName",
        "SaveManager_JSON",
        "SaveManager_ShareName",
        "SaveManager_AutoloadMode",
        "SaveManager_Autosave"
    })
end)

local scriptGroup = Settings:AddRightGroupbox("脚本", "power")
scriptGroup:AddLabel("菜单按键"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "菜单按键"
})
Library.ToggleKeybind = Library.Options.MenuKeybind
scriptGroup:AddButton("卸载脚本", noop)
scriptGroup:AddButton("重置配置", noop)

    return Settings
end
