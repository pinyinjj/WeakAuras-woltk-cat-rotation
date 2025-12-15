function(a, b)
    -- 按截图从上到下的优先级
    local order = {
        ["爪子"]   = 1,
        ["变猫"]   = 2,
        ["自动攻击"] = 3,
        ["猫叫"]   = 4,
        ["豹裂"]   = 5,
        ["斜掠2"]  = 6,
        ["撕碎2"]  = 7,
    }

    -- 未在表中的光环排到最后
    local aIndex = order[a.displayName] or math.huge
    local bIndex = order[b.displayName] or math.huge

    return aIndex < bIndex
end