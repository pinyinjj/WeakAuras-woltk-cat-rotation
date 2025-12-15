function()
    -- 按名称检查是否有指定 buff（只关心存在与否）
    local function HasBuff(unit, buffName)
        for i = 1, 40 do
            local name = UnitAura(unit, i)
            if not name then
                break
            end
            if name == buffName then
                return true
            end
        end
        return false
    end

    -- 按名称检查是否有指定 debuff（目标身上）
    local function HasDebuff(unit, debuffName)
        for i = 1, 40 do
            local name = UnitAura(unit, i, "HARMFUL")
            if not name then
                break
            end
            if name == debuffName then
                return true
            end
        end
        return false
    end

    -- 使用 spellId 精确查找 buff，并根据本服的 UnitAura 返回值计算“剩余时间”（秒）
    -- 通过调试：duration 是一个类似 4192.594 的大数字，expirationTime 为 false
    -- 这更像是“到期绝对时间”（同 GetTime 系），不是简单的总时长
    -- 同时 shouldConsolidate 字段等于真正的 spellId
    local function GetBuffRemainingById(unit, spellIdTarget)
        for i = 1, 40 do
            local name, rank, icon, count, debuffType, duration, unitCaster, expirationTime, isStealable, shouldConsolidate, spellId =
                UnitAura(unit, i)

            if not name then
                break
            end

            if shouldConsolidate == spellIdTarget then
                local exp = tonumber(duration)
                if not exp then
                    return 0
                end
                local now = GetTime()
                return math.max(0, exp - now)
            end
        end
        return 0
    end
    
    -- 检测玩家身上的 buff 状态
    local catFormName = "猎豹形态"      -- 猫形态
    local buffName1 = "野性赐福"        -- buff 1
    local buffName2 = "野性印记"        -- buff 2
    local savageRoarSpellId = 52610     -- 野蛮咆哮 buff spellId（来自网络资料）
    
    -- 使用封装的函数检测 buff 状态
    local isCatForm = HasBuff("player", catFormName)
    local hasWildBlessing = HasBuff("player", buffName1)
    local hasWildMark = HasBuff("player", buffName2)

    -- 使用 spellId + UnitAura 计算野蛮咆哮的剩余时间
    local savageRoarRemaining = GetBuffRemainingById("player", savageRoarSpellId)
    
    -- 获取连击点数量（经典服使用 GetComboPoints，避免读取当前形态资源）
    local comboPoints = (GetComboPoints and GetComboPoints("player", "target")) or 0

    -- 当前资源：区分 能量 / 法力 / 怒气 等
    local powerType, powerToken = UnitPowerType("player")
    local power = UnitPower("player") or 0
    local powerMax = (UnitPowerMax and UnitPowerMax("player")) or 0

    local powerName = "资源"
    if powerToken == "ENERGY" then
        powerName = "能量"
    elseif powerToken == "MANA" then
        powerName = "法力"
    elseif powerToken == "RAGE" then
        powerName = "怒气"
    elseif powerToken == "FOCUS" then
        powerName = "集中值"
    end

    -- 专门给猫德逻辑用的“能量”变量，仅在当前资源类型为能量时才等于真实能量
    local energy = 0
    if powerToken == "ENERGY" then
        energy = power
    end

    -- 清晰预兆（节能施法）
    local hasClearcasting = HasBuff("player", "节能施法")

    -- 猛虎之怒 / 狂暴 冷却
    local tfStart, tfDuration, tfEnabled = GetSpellCooldown("猛虎之怒")
    local berserkStart, berserkDuration, berserkEnabled = GetSpellCooldown("狂暴")

    local now = GetTime()
    local function GetRemainingCooldown(start, duration)
        if not start or not duration or start == 0 then
            return 0
        end
        return math.max(0, start + duration - now)
    end

    local tigerFuryCD = GetRemainingCooldown(tfStart, tfDuration)
    local berserkCD = GetRemainingCooldown(berserkStart, berserkDuration)
    local tigerFuryReady = (tfEnabled == 1 and tfStart == 0)
    local berserkReady = (berserkEnabled == 1 and berserkStart == 0)
    
    -- 获取战斗状态
    local inCombat = UnitAffectingCombat("player") or false
    
    -- 获取附近敌人数量
    local nearbyEnemies = 0
    for i = 1, 40 do
        local unit = "nameplate" .. i
        if UnitExists(unit) and not UnitIsDead(unit) and UnitCanAttack("player", unit) and CheckInteractDistance(unit, 3) then
            nearbyEnemies = nearbyEnemies + 1
        end
    end
    
    -- 设置全局变量
    _G.WA_IsCatForm = isCatForm
    _G.WA_HasWildBlessing = hasWildBlessing
    _G.WA_HasWildMark = hasWildMark
    _G.WA_SavageRoarRemaining = savageRoarRemaining
    _G.WA_ComboPoints = comboPoints

    -- 通用资源信息
    _G.WA_PowerType = powerType
    _G.WA_PowerToken = powerToken
    _G.WA_PowerName = powerName
    _G.WA_Power = power
    _G.WA_PowerMax = powerMax

    -- 仅在能量为当前资源时使用的“能量”
    _G.WA_Energy = energy
    _G.WA_InCombat = inCombat
    _G.WA_NearbyEnemies = nearbyEnemies
    _G.WA_HasClearcasting = hasClearcasting
    _G.WA_TigerFuryCD = tigerFuryCD
    _G.WA_TigerFuryReady = tigerFuryReady
    _G.WA_BerserkCD = berserkCD
    _G.WA_BerserkReady = berserkReady

    -- 目标身上的流血 / debuff
    _G.WA_HasRipDebuff = HasDebuff("target", "割裂")
    _G.WA_HasRakeDebuff = HasDebuff("target", "斜掠")
    _G.WA_HasMangleCatDebuff = HasDebuff("target", "裂伤（豹）")
    
    -- 组装状态文本
    local function GetGlobalStatusText()
        local function colorText(text, isTrue)
            if isTrue then
                return "|cff00ff00√ " .. text .. "|r"
            else
                return "|cffff0000× 非" .. text .. "|r"
            end
        end
        
        local lines = {}
        table.insert(lines, "|cffffcc00[全局状态] 当前变量：|r")
        -- 自身形态与基础 Buff
        table.insert(lines, "  猫形态: " .. colorText("猫形态", _G.WA_IsCatForm))
        table.insert(lines, "  野性赐福: " .. colorText("有野性赐福", _G.WA_HasWildBlessing))
        table.insert(lines, "  野性印记: " .. colorText("有野性印记", _G.WA_HasWildMark))

        -- 资源与野蛮咆哮
        local powerLine = string.format("  资源: %s (%s) %d / %d",
            tostring(_G.WA_PowerName or "资源"),
            tostring(_G.WA_PowerToken or "?"),
            tonumber(_G.WA_Power or 0),
            tonumber(_G.WA_PowerMax or 0)
        )
        table.insert(lines, powerLine)
        table.insert(lines, "  连击点: " .. tostring(_G.WA_ComboPoints or 0))
        table.insert(lines, "  野蛮咆哮剩余: " .. string.format("%.2f 秒", _G.WA_SavageRoarRemaining or 0))

        -- 关键 Buff / 触发
        table.insert(lines, "  清晰预兆(节能施法): " .. colorText("有清晰预兆", _G.WA_HasClearcasting))

        -- 猛虎之怒 / 狂暴 冷却与就绪
        table.insert(lines, "  猛虎之怒就绪: " .. colorText("猛虎之怒就绪", _G.WA_TigerFuryReady))
        table.insert(lines, "  猛虎之怒CD: " .. string.format("%.1f 秒", _G.WA_TigerFuryCD or 0))
        table.insert(lines, "  狂暴就绪: " .. colorText("狂暴就绪", _G.WA_BerserkReady))
        table.insert(lines, "  狂暴CD: " .. string.format("%.1f 秒", _G.WA_BerserkCD or 0))

        -- 目标身上的流血 / Debuff
        table.insert(lines, "  割裂: " .. colorText("目标有割裂", _G.WA_HasRipDebuff))
        table.insert(lines, "  斜掠: " .. colorText("目标有斜掠", _G.WA_HasRakeDebuff))
        table.insert(lines, "  裂伤（豹）: " .. colorText("目标有裂伤（豹）", _G.WA_HasMangleCatDebuff))

        -- 战斗与环境
        table.insert(lines, "  战斗状态: " .. colorText("战斗中", _G.WA_InCombat))
        table.insert(lines, "  附近敌人数量: " .. tostring(_G.WA_NearbyEnemies or 0))
        return table.concat(lines, "\n")
    end
    
    _G.WA_GlobalStatusText = GetGlobalStatusText()
    return GetGlobalStatusText()
end