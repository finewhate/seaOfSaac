local mod = RegisterMod("Hornet In Isaac", 1)
local sfx = SFXManager()

local barbedBracelet = Isaac.GetItemIdByName("Barbed Bracelet")
local magnetiteDice = Isaac.GetItemIdByName("Magnetite Dice")
local runeRage = Isaac.GetItemIdByName("Rune Rage")
local silkHeart = Isaac.GetItemIdByName("Silk Heart")
local everbloom = Isaac.GetItemIdByName("Everbloom")
local applyingExtraDamage = false
local MDLuck = 1
local MDChance = 0.25
__eidItemDescriptions = __eidItemDescriptions or {}
__eidItemDescriptions[barbedBracelet] = "↑ Damage x1.5 #↓ x2 Damage Taken"
__eidItemDescriptions[magnetiteDice] = "↑ +1 Luck #25% chance to block incoming attacks #Blocked attacks still trigger on-hit effects"
__eidItemDescriptions[runeRage] = "Summon 9 random runes that deal 3x your tear damage"
__eidItemDescriptions[silkHeart] = "↑ +1 Empty Heart container #↑ Heals 1 heart #Spider Webs and White Creep now grant +0.3 speed and +1 Tear Rate"
__eidItemDescriptions[everbloom] = "↑ +2 Soul Hearts #↑ +1 Eternal Heart #Grant immunity to slowing effects and curse of Darkness #Champions take 2x damage (Boss included)"

function mod:runeRageUse(item, rng, player, useFlags, activeSlot)
    
end
function mod:EvaluateCache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_DAMAGE and player:HasCollectible(barbedBracelet) then
        player.Damage = player.Damage * 1.5
    end
    if cacheFlag == CacheFlag.CACHE_LUCK then
        local MDCount = player:GetCollectibleNum(magnetiteDice, 1)
        local addedLuck = MDLuck * MDCount
        player.Luck = player.Luck + addedLuck
    end
end

function mod:OnPlayerTakeDmg(ent, amount, flags, source, countdown)
    if flags & DamageFlag.DAMAGE_FAKE ~= 0 then return nil end
    if applyingExtraDamage then return nil end
    local player = ent:ToPlayer()
        if player:HasCollectible(magnetiteDice) then 
        local rng = player:GetCollectibleRNG(magnetiteDice)
        if rng:RandomFloat() < MDChance then
            local newFlags = flags | DamageFlag.DAMAGE_FAKE
            sfx:Play(277)
            player:TakeDamage(amount, newFlags, source, countdown)
            return false
        end
        
    end
    if player:HasCollectible(barbedBracelet) then 
        applyingExtraDamage = true
        player:TakeDamage(amount * 2, flags, source, countdown)
        applyingExtraDamage = false
        return false
    end
    return nil
end


mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, mod.OnPlayerTakeDmg, EntityType.ENTITY_PLAYER)

mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, mod.EvaluateCache)

