-- icon-rank.lua

-- 假设外部会实时更新这些全局分数（比如不同技能的优先级）
_G.WA_IconScores = {
    Shred   = 0,
    Rip     = 0,
    Rake    = 0,
    Mangle  = 0,
}

-- 图标列表：id 可以是 spellId / 名字 / 自定义标识
local ICONS = {
    { id = "Shred",  name = "撕碎"       },
    { id = "Rip",    name = "割裂"       },
    { id = "Rake",   name = "斜掠"       },
    { id = "Mangle", name = "裂伤（豹）" },
}

-- 返回：按“当前分数”从高到低排序后的图标列表
local function GetSortedIcons()
    -- 拷贝一份，避免修改原始表
    local list = {}
    for i, icon in ipairs(ICONS) do
        list[i] = icon
    end

    table.sort(list, function(a, b)
        local sa = _G.WA_IconScores[a.id] or 0
        local sb = _G.WA_IconScores[b.id] or 0
        if sa == sb then
            -- 分数相同，按固定顺序稳定排序
            return a.id < b.id
        end
        return sa > sb  -- 分数高的排前面
    end)

    return list
end

-- 示例：供外部调用，返回排序后前 N 个图标 id（比如给图标组用）
function GetTopIconIds(count)
    count = count or #ICONS
    local sorted = GetSortedIcons()
    local result = {}

    for i = 1, math.min(count, #sorted) do
        result[i] = sorted[i].id
    end

    return result
end