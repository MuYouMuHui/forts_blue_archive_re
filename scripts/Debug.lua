-- Blue Archive 调试工具
local DebugKeyProgress = 0 -- 本地D K L组合键输入进度
local DebugTargetModActive = false -- 本地目标辅助模组激活状态
local DebugTargetModId = "3776674378" -- 目标辅助模组发布ID
local DebugMode = false -- 本地数据表调试输出开关
function PrintTableContents(source, indent) -- 递归输出指定Lua表的内容用于调试
    local currentIndent = indent or "" -- 当前日志缩进字符串
    for key, value in pairs(source or {}) do -- 循环变量用于按确定范围遍历当前数据
        if type(value) == "table" then
            Log(currentIndent .. "[" .. tostring(key) .. "] = {")
            PrintTableContents(value, currentIndent .. "  ")
            Log(currentIndent .. "}")
        else
            Log(currentIndent .. "[" .. tostring(key) .. "] = " .. tostring(value))
        end
    end
end
function LogDataTableLengths(frame) -- 输出data中各表长度与内容用于人工检查同步状态
    local prefix = "[Frame " .. tostring(frame or 0) .. "] " -- 当前调试日志帧前缀
    Log(prefix .. "===== data table debug start =====")
    for key, value in pairs(data) do -- 循环变量用于按确定范围遍历当前数据
        if tostring(key) ~= "ScheduledCalls" and type(value) == "table" then
            local count = 0 -- 当前data子表键数量
            for _ in pairs(value) do count = count + 1 end
            Log(prefix .. "data[" .. tostring(key) .. "] count=" .. tostring(count))
            PrintTableContents(value, "    ")
        end
    end
    Log(prefix .. "===== data table debug end =====")
end
local function Debug_OnKey(key, down) -- 处理本地D K L组合键并切换调试模式
    if not down or not DebugTargetModActive then return end
    local oldProgress = DebugKeyProgress -- 本次按键前的组合键进度
    local correct = false -- 当前按键是否符合组合顺序
    if key == "d" and oldProgress == 0 then DebugKeyProgress = 1 correct = true elseif key == "k" and oldProgress == 1 then DebugKeyProgress = 2 correct = true elseif key == "l" and oldProgress == 2 then DebugKeyProgress = 3 correct = true end
    if not correct and oldProgress > 0 then DebugKeyProgress = 0 return end
    if DebugKeyProgress == 3 then
        DebugKeyProgress = 0
        DebugMode = not DebugMode
        if DebugMode then
            if not ControlExists("", "Btn_Desync") then AddTextButtonControl("", "Btn_Desync", "BA Debug", ANCHOR_TOP_LEFT, Vec3(20, 60, 0), false, "Normal") end
        elseif ControlExists("", "Btn_Desync") then
            DeleteControl("", "Btn_Desync")
        end
    end
end
local function Debug_Update(frame) -- 在调试模式开启时按固定帧间隔输出data状态
    if DebugMode and frame % 60 == 0 then LogDataTableLengths(frame) end
end
local function Debug_Load(gameStart) -- 初始化本地调试状态并检测辅助模组
    DebugKeyProgress = 0
    DebugMode = false
    DebugTargetModActive = ModActive(DebugTargetModId)
    if DebugTargetModActive then
        local currentLanguage = Language() -- 当前本地语言
        if currentLanguage ~= "Chinese" then currentLanguage = "English" end
        LogW(BA_STRINGS_UTF16.Language[currentLanguage].scripts.BA_DEBUG_TIPS)
    end
    if ControlExists("", "Btn_Desync") then DeleteControl("", "Btn_Desync") end
    if not ControlExists("", "UI_Status") then AddTextControl("", "UI_Status", "", ANCHOR_TOP_LEFT, Vec3(20, 100, 0), false, "Normal") end
    Log("Target mod " .. DebugTargetModId .. " active status: " .. tostring(DebugTargetModActive))
end
RegisterEventHandler("Load", Debug_Load)
RegisterEventHandler("OnKey", Debug_OnKey)
RegisterEventHandler("Update", Debug_Update)
Log("Blue Archive:RegisterDebug")
