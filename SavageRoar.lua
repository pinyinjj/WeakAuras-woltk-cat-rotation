function()
    -- 从全局变量读取状态
    local timeToDie = _G.WA_HealthTimeToLive or 9999
    local savageRoarRemaining = _G.WA_SavageRoarRemaining or 0
    local comboPoints = _G.WA_ComboPoints or 0
    
    -- 情况2：当目标ttd小于4.5秒，返回F
    if timeToDie < 4.5 then
        return false
    end
    
    -- 情况1：当自身的野蛮咆哮buff小于3秒，且连击点>=1，返回T
    if savageRoarRemaining < 3 and comboPoints >= 1 then
        return true
    end
    
    return false
end
