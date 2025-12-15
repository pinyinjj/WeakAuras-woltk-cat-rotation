function()
    -- 中英文翻译 / Chinese and English translations
    local translations = {
        unableToRetrieveGUID = {
            zh = "无法获取目标的 GUID",
            en = "Unable to retrieve target GUID"
        },
        unableToRetrieveHealth = {
            zh = "无法获取目标生命值",
            en = "Unable to retrieve target health"
        },
        healthHasNotDecreased = {
            zh = "生命值未减少",
            en = "health has not decreased"
        },
        estimatedTimeFormat = {
            zh = "%s : %d分%d秒",
            en = "%s : %dm%ds"
        }
    }
    
    local locale = GetLocale()
    local isChinese = (locale == "zhCN" or locale == "zhTW")
    local lang = isChinese and "zh" or "en"
    
    aura_env.healthData = aura_env.healthData or {
        healthRecords = {},
        estimatedTimeToLive = isChinese and "正在计算..." or "Calculating...",
        lastTargetGUID = nil
    }
    
    local target = "target"
    local currentGUID = UnitGUID(target)
    if not currentGUID then
        aura_env.healthData.estimatedTimeToLive = translations.unableToRetrieveGUID[lang]
        return aura_env.healthData.estimatedTimeToLive
    end
    
    local _, _, _, _, _, npcID = strsplit("-", currentGUID)
    local targetID = tonumber(npcID)
    
    local currentTime = GetTime()
    local currentHealth = UnitHealth(target)
    local maxHealth = UnitHealthMax(target)
    local targetName = UnitName(target)
    
    if not currentHealth or not maxHealth or not targetName then
        aura_env.healthData.estimatedTimeToLive = translations.unableToRetrieveHealth[lang]
        return aura_env.healthData.estimatedTimeToLive
    end
    
    if aura_env.healthData.lastTargetGUID ~= currentGUID or currentHealth == maxHealth then
        aura_env.healthData.healthRecords = {}
        aura_env.healthData.lastTargetGUID = currentGUID
    end
    
    table.insert(aura_env.healthData.healthRecords, {
            time = currentTime,
            health = currentHealth
    })
    
    local function calculateEstimatedTimeToThreshold(healthThreshold, useDPS)
        local timeToThreshold = 0
        
        if useDPS then
            local segment = 0
            local totalDamage = Details.SegmentTotalDamage(segment)
            local elapsedTime = Details.SegmentElapsedTime(segment)
            local totalDPS = (elapsedTime > 0) and (totalDamage / elapsedTime) or 0
            
            if totalDPS > 0 and currentHealth > healthThreshold then
                timeToThreshold = (currentHealth - healthThreshold) / totalDPS
            end
        else
            if #aura_env.healthData.healthRecords > 1 then
                local initialHealth = aura_env.healthData.healthRecords[1].health
                local totalHealthLost = initialHealth - currentHealth
                local totalTimeElapsed = currentTime - aura_env.healthData.healthRecords[1].time
                
                if totalTimeElapsed > 0 then
                    local averageLossPerSecond = totalHealthLost / totalTimeElapsed
                    if averageLossPerSecond > 0 then
                        timeToThreshold = (currentHealth - healthThreshold) / averageLossPerSecond
                    end
                end
            end
        end
        
        return timeToThreshold
    end
    
    -- 主显示用的阈值
    local estimatedTimeToThreshold
    if targetID == 213937 then
        estimatedTimeToThreshold = calculateEstimatedTimeToThreshold(maxHealth * 0.6, true)
    elseif targetID == 40320 then
        estimatedTimeToThreshold = calculateEstimatedTimeToThreshold(maxHealth * 0.5, false)
    else
        estimatedTimeToThreshold = calculateEstimatedTimeToThreshold(0, false)
    end
    
    -- 🆕 存储：到20%的时间（不显示，只做计算）
    aura_env.healthData.timeToTwentyPercent = calculateEstimatedTimeToThreshold(maxHealth * 0.2, false)
    
    -- 判断是否为战士 + 血量高于20%
    local isWarrior = select(2, UnitClass("player")) == "WARRIOR"
    local currentPercent = currentHealth / maxHealth
    
    if isWarrior and currentPercent > 0.2 then
        aura_env.healthData.estimatedTimeToLive = string.format(
            translations.estimatedTimeFormat[lang],
            "斩杀",
            math.floor(aura_env.healthData.timeToTwentyPercent / 60),
            math.floor(aura_env.healthData.timeToTwentyPercent % 60)
        )
    else
        if estimatedTimeToThreshold > 0 then
            aura_env.healthData.estimatedTimeToLive = string.format(
                translations.estimatedTimeFormat[lang],
                "TTD",
                math.floor(estimatedTimeToThreshold / 60),
                math.floor(estimatedTimeToThreshold % 60)
            )
        else
            aura_env.healthData.estimatedTimeToLive = string.format(
                "TTD: %s",
                translations.healthHasNotDecreased[lang]
            )
        end
    end
    
    _G.WA_HealthTimeToLive = aura_env.healthData.estimatedTimeToLive
    _G.WA_HealthTimeToTwenty = aura_env.healthData.timeToTwentyPercent
    
    return aura_env.healthData.estimatedTimeToLive
end
