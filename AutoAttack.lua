function()
    -- 只在猫形态 / 熊形态下才进行自动攻击提示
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

    local isCatForm  = HasBuff("player", "猎豹形态")
    local isBearForm = HasBuff("player", "熊形态") or HasBuff("player", "巨熊形态")

    if not (isCatForm or isBearForm) then
        -- 非猫/熊形态时不提示自动攻击
        return false
    end

    local hasEnemyInRange = (_G.WA_NearbyEnemies or 0) > 0
    local autoAttacking   = IsCurrentSpell(6603)  -- 6603是普通攻击
    local hasTarget       = UnitExists("target")
                          and UnitCanAttack("player", "target")
                          and not UnitIsDead("target")

    -- 条件1：猫/熊形态，没有有效目标，但附近有可攻击敌人 → 提示自动攻击（自动选最近目标）
    if not hasTarget and hasEnemyInRange then
        return true
    end

    -- 条件2：猫/熊形态，有目标但当前没有自动攻击 → 提示自动攻击
    if hasTarget and not autoAttacking then
        return true
    end

    return false
end