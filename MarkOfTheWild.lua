function()
    -- 从全局变量读取状态（确保类型正确）
    local hasWildBlessing = _G.WA_HasWildBlessing
    local hasWildMark = _G.WA_HasWildMark
    local inCombat = _G.WA_InCombat
    
    -- 确保是布尔值类型
    if hasWildBlessing ~= true then hasWildBlessing = false end
    if hasWildMark ~= true then hasWildMark = false end
    if inCombat ~= true then inCombat = false end
    
    -- 检查是否有目标
    local hasTarget = UnitExists("target") or false
    
    -- 条件：两个buff都没有（没有野性印记且没有野性祝福），且不在战斗，且没有目标
    if not hasWildMark and not hasWildBlessing and not inCombat and not hasTarget then
        return true
    end
    
    return false
end
