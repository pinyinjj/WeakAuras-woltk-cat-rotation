function()
    -- 所有角色相关状态，从 group-wa.lua 的全局变量读取
    local energy          = _G.WA_Energy or 0
    local comboPoints     = _G.WA_ComboPoints or 0
    local hasClearcasting = _G.WA_HasClearcasting or false

    local tigerFuryCD     = _G.WA_TigerFuryCD or 0
    local tigerFuryReady  = _G.WA_TigerFuryReady or false

    local berserkCD       = _G.WA_BerserkCD or 0
    local berserkReady    = _G.WA_BerserkReady or false

    local savageRoarRem   = _G.WA_SavageRoarRemaining or 0
    local hasRip          = _G.WA_HasRipDebuff or false
    local hasRake         = _G.WA_HasRakeDebuff or false
    local hasMangleCat    = _G.WA_HasMangleCatDebuff or false

    -------------------------------------------------------------------------
    -- 斜掠（Rake）优先级判断：
    -- 按你的说明，这里只决定当前 GCD 是否应该用“斜掠”，返回 true/false（T/F）。
    -------------------------------------------------------------------------

    -------------------------------------------------------------------------
    -- 1. 如果目标已经有 斜掠 Debuff，就不需要再补
    -------------------------------------------------------------------------
    if hasRake then
        return false
    end

    -------------------------------------------------------------------------
    -- 2. 首先处理猛虎之怒 / 狂暴 / 野蛮咆哮 / 割裂 / 裂伤（豹）这些更高优先级逻辑
    -------------------------------------------------------------------------

    -- 2.1 猛虎之怒：低能量时优先猛虎之怒
    if energy < 40 and tigerFuryReady then
        return false
    end

    -- 2.2 狂暴：如果狂暴可用且猛虎之怒冷却 >= 15 秒，则优先狂暴
    if berserkReady and tigerFuryCD >= 15 then
        return false
    end

    -- 2.3 野蛮咆哮：如果有连击点且咆哮已过期，应先野蛮咆哮
    local hasSavageRoar = savageRoarRem > 0
    if (not hasSavageRoar) and comboPoints >= 1 then
        return false
    end

    -- 2.4 割裂：如果 5 连击点且割裂已过期，应先割裂
    if comboPoints >= 5 and (not hasRip) then
        return false
    end

    -- 2.5 裂伤（豹）：如果缺少裂伤（豹），优先级高于斜掠，
    --     这里直接让出给 Mangle（裂伤（豹））去处理。
    if not hasMangleCat then
        return false
    end

    -------------------------------------------------------------------------
    -- 3. 清晰预兆（节能施法）专门留给 撕碎 消耗，这里不抢用
    -------------------------------------------------------------------------
    if hasClearcasting then
        return false
    end

    -------------------------------------------------------------------------
    -- 4. 能量池逻辑（pooling Energy）
    --    如果能量不足以安全补 DOT（这里简单用 35 作为斜掠门槛），则先屯能量
    -------------------------------------------------------------------------
    local requiredEnergy = 35
    if energy < requiredEnergy then
        return false
    end

    -------------------------------------------------------------------------
    -- 5. 到这里说明：
    --    - 目标没有斜掠
    --    - 更高优先级技能都已经处理 / 不满足
    --    - 能量也足够施放斜掠
    --    因此当前 GCD 应该用斜掠
    -------------------------------------------------------------------------
    return true
end