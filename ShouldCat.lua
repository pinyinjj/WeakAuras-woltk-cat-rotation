function()
    -- 从全局变量读取buff状态
    local isCatForm = _G.WA_IsCatForm or false
    local hasWildBlessing = _G.WA_HasWildBlessing or false
    local hasWildMark = _G.WA_HasWildMark or false
    
    -- 条件：当前形态不是猫形态，且具备野性赐福或野性印记任意一个buff
    if not isCatForm and (hasWildBlessing or hasWildMark) then
        return true
    end
    
    return false
end
