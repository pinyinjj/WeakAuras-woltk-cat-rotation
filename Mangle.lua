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
    -- 1. 目标已经有 裂伤（豹） 就不需要再打
    -------------------------------------------------------------------------
    if hasMangleCat then
        return false
    end

    -------------------------------------------------------------------------
    -- 2. 节能施法（清晰预兆）专门留给 撕碎，这里不抢用
    -------------------------------------------------------------------------
    if hasClearcasting then
        return false
    end

    -------------------------------------------------------------------------
    -- 3. 能量不足时不打裂伤（豹），先屯能量
    --    一般技能耗能 45，这里用 45 作为阈值（需要可自行改成 40 等）
    -------------------------------------------------------------------------
    local requiredEnergy = 45
    if energy < requiredEnergy then
        return false
    end

    -------------------------------------------------------------------------
    -- 4. 猛虎之怒：有猛虎之怒就不打裂伤，交给猛虎之怒脚本处理
    -------------------------------------------------------------------------
    if tigerFuryReady then
        return false
    end

    -------------------------------------------------------------------------
    -- 5. 狂暴：如果狂暴可用且猛虎之怒 CD ≥ 15 秒，优先狂暴
    -------------------------------------------------------------------------
    if berserkReady and tigerFuryCD >= 15 then
        return false
    end

    -------------------------------------------------------------------------
    -- 6. 野蛮咆哮：有连击点且咆哮已过期，应该先咆哮
    -------------------------------------------------------------------------
    local hasSavageRoar = savageRoarRem > 0
    if (not hasSavageRoar) and comboPoints >= 1 then
        return false
    end

    -------------------------------------------------------------------------
    -- 7. 割裂：5 连击点且割裂已过期，应先割裂
    -------------------------------------------------------------------------
    if comboPoints >= 5 and (not hasRip) then
        return false
    end

    -------------------------------------------------------------------------
    -- 8. 斜掠：如果斜掠已过期，应先斜掠，再考虑裂伤（豹）
    -------------------------------------------------------------------------
    if not hasRake then
        return false
    end

    -------------------------------------------------------------------------
    -- 9. 到这里说明：没有 裂伤（豹） Debuff，能量足够，且更高优先级都已满足，
    --    现在就应该用 裂伤（豹）
    -------------------------------------------------------------------------
    return true
end