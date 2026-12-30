-- Equip Fists v8 (uses Signal.InvokeServer)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local function equipFists()
    local success = false
    local msg = ""

    pcall(function()
        local devv = ReplicatedStorage:FindFirstChild("devv")
        if not devv then msg = "no devv"; return end
        local load = require(devv).load
        local v3item = load("v3item")
        local Signal = load("Signal")
        if not v3item or not v3item.inventory or not Signal then
            msg = "modules missing"
            return
        end

        local inv = v3item.inventory
        local fistsItem = inv.getFromName("Fists")
        if not fistsItem or not fistsItem.guid then
            msg = "Fists not found"
            return
        end

        if fistsItem.equipped then
            msg = "Already equipped"
            success = true
            return
        end

        local pos = inv.getPos and inv.getPos(fistsItem.guid)
        local inHotbar = pos and pos <= (inv.numSlots or 9)

        if not inHotbar then
            local itemsData = inv.getItemsData() or {}
            local guids = {}
            for _, item in ipairs(itemsData) do
                if item.guid and not item.isStashed then
                    table.insert(guids, item.guid)
                end
            end

            if #guids == 0 then
                msg = "No items"
                return
            end

            local fistsGuid = fistsItem.guid
            local newOrder = {fistsGuid}
            for _, g in ipairs(guids) do
                if g ~= fistsGuid then
                    table.insert(newOrder, g)
                end
            end

            local ok, result = pcall(function()
                return Signal.InvokeServer("reorderItems", guids, newOrder)
            end)

            if not ok or not result then
                msg = "Reorder failed"
                return
            end
            task.wait(0.4)
        end

        if inv.setEquipped then
            inv.setEquipped(fistsItem.guid)
            success = true
            msg = "Equipped"
        end
    end)

    if _G.LumaHubNotify then
        _G.LumaHubNotify(msg ~= "" and msg or (success and "Done" or "Failed"))
    end
    print("[EquipFists] " .. (msg ~= "" and msg or tostring(success)))
    return success
end

_G.equipFists = equipFists
equipFists()

print("[EquipFists] v8 loaded")
