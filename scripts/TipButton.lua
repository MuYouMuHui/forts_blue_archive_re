-- Blue Archive 本地攻略提示按钮系统
local TIP_CONFIG = {button_pos=Vec3(530,30,0),button_style="Normal",button_anchor=ANCHOR_CENTER_CENTER,sprite_name="BA_Tips",sprite_size=Vec3(595,300,0),sprite_pos=Vec3(200,100,0),sprite_anchor=ANCHOR_TOP_LEFT,close_button_size=Vec3(40,40,0),close_button_style="Normal",control_prefix="TipBtn_"} -- 攻略提示按钮与图片布局配置
local TipOpen = false -- 攻略提示图片当前是否打开
local TipLanguage = "English" -- 攻略提示当前本地语言
local TipMainButtonName = TIP_CONFIG.control_prefix .. "Main" -- 攻略主按钮控件名
local TipSpriteName = TIP_CONFIG.control_prefix .. "Sprite" -- 攻略图片控件名
local TipCloseButtonName = TIP_CONFIG.control_prefix .. "Close" -- 攻略关闭按钮控件名
function TipButton_GetText(key, fallback) -- 安全读取攻略按钮本地化文本
    local languageTable = BA_STRINGS and BA_STRINGS.Language and BA_STRINGS.Language[TipLanguage] -- 当前攻略语言字符串表
    local scriptsTable = languageTable and languageTable.scripts -- 当前攻略脚本字符串表
    if scriptsTable and scriptsTable[key] then return scriptsTable[key] end
    return fallback
end
function TipButton_CreateMainButton() -- 创建攻略入口主按钮
    if ControlExists("HUD", TipMainButtonName) then return end
    AddTextButtonControl("HUD", TipMainButtonName, TipButton_GetText("BA_TIPS", "Tips"), TIP_CONFIG.button_anchor, TIP_CONFIG.button_pos, false, TIP_CONFIG.button_style)
end
function TipButton_Show() -- 打开攻略图片并隐藏主按钮
    if TipOpen then return end
    if ControlExists("HUD", TipMainButtonName) then ShowControl("HUD", TipMainButtonName, false) end
    if not ControlExists("HUD", TipSpriteName) then AddSpriteControl("HUD", TipSpriteName, TIP_CONFIG.sprite_name, TIP_CONFIG.sprite_anchor, TIP_CONFIG.sprite_size, TIP_CONFIG.sprite_pos, false) end
    ShowControl("HUD", TipSpriteName, true)
    local closePosition = Vec3(TIP_CONFIG.sprite_size.x - TIP_CONFIG.close_button_size.x - 5, -TIP_CONFIG.close_button_size.y + 5, 0) -- 关闭按钮相对攻略图片的位置
    if not ControlExists(TipSpriteName, TipCloseButtonName) then AddTextButtonControl(TipSpriteName, TipCloseButtonName, TipButton_GetText("BA_TIPS_CLOSE", "Close"), ANCHOR_TOP_LEFT, closePosition, false, TIP_CONFIG.close_button_style) end
    ShowControl(TipSpriteName, TipCloseButtonName, true)
    TipOpen = true
end
function TipButton_Hide() -- 关闭攻略图片并重新显示主按钮
    if not TipOpen then return end
    if ControlExists("HUD", TipSpriteName) then ShowControl("HUD", TipSpriteName, false) end
    if ControlExists(TipSpriteName, TipCloseButtonName) then ShowControl(TipSpriteName, TipCloseButtonName, false) end
    if ControlExists("HUD", TipMainButtonName) then ShowControl("HUD", TipMainButtonName, true) end
    TipOpen = false
end
function TipButton_Cleanup() -- 删除攻略系统创建的全部本地控件
    if ControlExists(TipSpriteName, TipCloseButtonName) then DeleteControl(TipSpriteName, TipCloseButtonName) end
    if ControlExists("HUD", TipSpriteName) then DeleteControl("HUD", TipSpriteName) end
    if ControlExists("HUD", TipMainButtonName) then DeleteControl("HUD", TipMainButtonName) end
    TipOpen = false
end
function TipButton_Load(gameStart) -- 每次进入战斗脚本实例时按本地语言创建攻略入口
    TipLanguage = Language()
    if TipLanguage ~= "Chinese" then TipLanguage = "English" end
    TipButton_CreateMainButton()
end
function TipButton_Restart() -- 真正重开战斗时重建攻略本地控件
    TipButton_Cleanup()
    TipButton_CreateMainButton()
end
function TipButton_OnControlActivated(name, code, doubleClick) -- 处理攻略主按钮与关闭按钮点击事件
    if name == TipMainButtonName then TipButton_Show() elseif name == TipCloseButtonName then TipButton_Hide() end
end
RegisterEventHandler("Load", TipButton_Load)
RegisterEventHandler("OnRestart", TipButton_Restart)
RegisterEventHandler("OnControlActivated", TipButton_OnControlActivated)
Log("Blue Archive:RegisterTipButton")
