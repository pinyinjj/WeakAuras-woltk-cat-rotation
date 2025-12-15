function()
    -- 所有角色相关状态，统一从 group-wa.lua 维护的全局变量中读取
    local energy = _G.WA_Energy or 0
    local comboPoints = _G.WA_ComboPoints or 0
    local hasClearcasting = _G.WA_HasClearcasting or false

    local tigerFuryCD = _G.WA_TigerFuryCD or 0
    local tigerFuryReady = _G.WA_TigerFuryReady or false

    local berserkCD = _G.WA_BerserkCD or 0
    local berserkReady = _G.WA_BerserkReady or false

    local savageRoarRemaining = _G.WA_SavageRoarRemaining or 0
    local hasRip = _G.WA_HasRipDebuff or false
    local hasRake = _G.WA_HasRakeDebuff or false
    local hasMangleCat = _G.WA_HasMangleCatDebuff or false

    -------------------------------------------------------------------------
    -- 1. 如果上一次普攻触发了“节能施法”（清晰预兆），则优先用撕碎消耗这个免费效果
    -------------------------------------------------------------------------
    if hasClearcasting then
        return true
    end

    -------------------------------------------------------------------------
    -- 2. 能量不足时不撕碎（非节能施法的免费技能）
    -------------------------------------------------------------------------
    if energy < 40 then
        return false
    end

    -------------------------------------------------------------------------
    -- 3. 如果猛虎之怒可用，本来应先猛虎之怒；
    --    这里按照优先级：有猛虎之怒就不撕碎，交给猛虎之怒的触发条件去处理
    -------------------------------------------------------------------------
    if tigerFuryReady then
        return false
    end

    -------------------------------------------------------------------------
    -- 4. 如果狂暴可用且猛虎之怒冷却 >= 15 秒，则应该优先狂暴
    -------------------------------------------------------------------------
    if berserkReady and tigerFuryCD >= 15 then
        return false
    end

    -------------------------------------------------------------------------
    -- 5. 如果有连击点且野蛮咆哮已过期，应先野蛮咆哮而不是撕碎
    -------------------------------------------------------------------------
    local hasSavageRoar = savageRoarRemaining > 0
    if (not hasSavageRoar) and comboPoints >= 1 then
        return false
    end

    -------------------------------------------------------------------------
    -- 6. 如果 5 连击点且割裂已过期，应先割裂
    -------------------------------------------------------------------------
    if comboPoints >= 5 and (not hasRip) then
        return false
    end

    -------------------------------------------------------------------------
    -- 7. 如果斜掠或裂伤（豹）已过期，应先补这些 DOT / Debuff
    -------------------------------------------------------------------------
    if not hasRake then
        return false
    end

    if not hasMangleCat then
        return false
    end

    -------------------------------------------------------------------------
    -- 8. 能量储备逻辑简化：如果以上更高优先级情况都不成立，
    --    且当前能量足以施放一次撕碎，则认为可以撕碎
    -------------------------------------------------------------------------
    return true
end
