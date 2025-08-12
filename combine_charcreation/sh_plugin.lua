-- plugins/combine_charcreation/sh_plugin.lua
-- Enhanced Character Creation Plugin - Depends on Traits Plugin

PLUGIN.name = "Enhanced Character Creation"
PLUGIN.author = "YourName" 
PLUGIN.description = "Enhanced character creation interface with trait integration"

print("[COMBINE] Loading Enhanced Character Creation...")

-- Handle plugin dependencies properly
function PLUGIN:InitializedPlugins()
    -- Get reference to the traits plugin
    self.traitsPlugin = ix.plugin.Get("traits")
    
    -- Get reference to the enhanced_attributes plugin
    self.enhancedAttributesPlugin = ix.plugin.Get("enhanced_attributes")
    
    if self.traitsPlugin then
        print("[COMBINE] Successfully connected to traits plugin")
        
        -- Set up delegation properties
        self.traits = self.traitsPlugin.traits
        self.maxTraitPoints = self.traitsPlugin.maxTraitPoints
        
        print("[COMBINE] Traits available:", self.traits and table.Count(self.traits) or 0)
    else
        print("[COMBINE] WARNING: Traits plugin not found! Character creation will work but without traits.")
    end
    
    if self.enhancedAttributesPlugin then
        print("[COMBINE] Successfully connected to enhanced attributes plugin")
        self.hasEnhancedAttributes = true
    else
        print("[COMBINE] WARNING: Enhanced attributes plugin not found! Using standard attributes.")
        self.hasEnhancedAttributes = false
    end
end

-- CLIENT SIDE
if CLIENT then
    print("[COMBINE] Loading client...")
    
    -- Include character creation panel
    ix.util.Include("derma/cl_charcreate.lua")
    
    -- Fix the "Skills" tab to say "Attributes"
    timer.Simple(1, function()
        ix.lang.AddTable("english", {
            skills = "Attributes"
        })
        print("[COMBINE] Language override applied: Skills -> Attributes")
    end)
    
    -- Debug command to test plugin functionality
    concommand.Add("test_combine_working", function()
        print("✅ Plugin working!")
        local plugin = ix.plugin.Get("combine_charcreation")
        print("Found plugin:", plugin and plugin.name or "NO")
        
        local traitsPlugin = ix.plugin.Get("traits")
        print("Traits plugin:", traitsPlugin and traitsPlugin.name or "NOT LOADED")
        
        if ix.char and ix.char.vars then
            print("Traits var:", ix.char.vars["traits"] and "✅" or "❌")
        end
    end)
    
    print("[COMBINE] Client loaded!")
end

-- SERVER SIDE
if SERVER then
    print("[COMBINE] Loading server...")
    
    -- Increase default attribute points to work with enhanced attributes
    function PLUGIN:GetDefaultAttributePoints(client, payload)
        -- Check if enhanced_attributes plugin is loaded through our dependency system
        if self.hasEnhancedAttributes then
            return 30 -- More points for the additional attributes (str, agi, end, per, int, cha)
        else
            return 20 -- Standard points for basic attributes
        end
    end
    
    -- Validate character creation (delegate traits validation to traits plugin)
    function PLUGIN:CanPlayerCreateCharacter(client, payload)
        print("[COMBINE] Plugin CanPlayerCreateCharacter called")
        
        -- Fix skills data to prevent "invalid skill data" errors
        if not payload.skills or payload.skills == "" then
            payload.skills = "{}"
        end
        
        -- Let the traits plugin handle trait validation
        -- The traits plugin will validate through its own character variable validation
        
        return true
    end
    
    -- Enhanced character info command that shows both traits and enhanced attributes
    ix.command.Add("CharInfo", {
        description = "Shows your character's traits and attribute information with enhanced details.",
        OnRun = function(self, client)
            local character = client:GetCharacter()
            if not character then
                client:Notify("No character loaded.")
                return
            end
            
            local info = "=== CHARACTER INFO ===\n"
            
            -- Show traits (if traits plugin is loaded)
            local plugin = ix.plugin.Get("combine_charcreation")
            if plugin and plugin.traitsPlugin then
                local traitsData = character:GetData("traits", "{}")
                local success, selectedTraits = pcall(util.JSONToTable, traitsData)
                if success and selectedTraits then
                    info = info .. "=== TRAITS ===\n"
                    local hasTraits = false
                    
                    for traitId, _ in pairs(selectedTraits) do
                        local trait = plugin.traits and plugin.traits[traitId]
                        if trait then
                            local typeText = ""
                            if trait.type == "positive" then
                                typeText = " [POSITIVE]"
                            elseif trait.type == "negative" then
                                typeText = " [NEGATIVE]"
                            else
                                typeText = " [NEUTRAL]"
                            end
                            info = info .. "• " .. trait.name .. typeText .. ": " .. trait.description .. "\n"
                            hasTraits = true
                        end
                    end
                    
                    if not hasTraits then
                        info = info .. "No traits selected\n"
                    end
                    info = info .. "\n"
                end
            end
            
            -- Show attributes with enhanced details if available
            info = info .. "=== ATTRIBUTES ===\n"
            if plugin and plugin.hasEnhancedAttributes then
                -- Enhanced attribute display with effects
                local str = character:GetAttribute("str", 0)
                local agi = character:GetAttribute("agi", 0)
                local endurance = character:GetAttribute("end", 0)
                local per = character:GetAttribute("per", 0)
                local int = character:GetAttribute("int", 0)
                local cha = character:GetAttribute("cha", 0)
                
                info = info .. string.format("Strength: %d (+%d%% melee damage)\n", str, str * 2)
                info = info .. string.format("Agility: %d (+%d%% sprint speed, -%d%% fall damage)\n", agi, agi * 1.5, agi * 2)
                info = info .. string.format("Endurance: %d (+%d health, -%d%% damage taken)\n", endurance, endurance, endurance)
                info = info .. string.format("Perception: %d (+%d%% weapon accuracy)\n", per, per * 1.5)
                info = info .. string.format("Intelligence: %d (+%d%% experience gain)\n", int, int)
                info = info .. string.format("Charisma: %d (-%d%% NPC vendor prices)\n", cha, cha * 1.5)
            else
                -- Standard attribute display
                for uniqueID, attribute in pairs(ix.attributes.list) do
                    local value = character:GetAttribute(uniqueID, 0)
                    info = info .. (attribute.name or uniqueID) .. ": " .. value .. "\n"
                end
            end
            
            client:ChatPrint(info)
        end
    })
    
    print("[COMBINE] Server loaded!")
end

-- Helper functions for trait system (get data from traits plugin)
function PLUGIN:GetTraitsByCategory(category)
    if self.traitsPlugin and self.traitsPlugin.GetTraitsByCategory then
        return self.traitsPlugin:GetTraitsByCategory(category)
    elseif self.traits then
        -- Fallback if GetTraitsByCategory doesn't exist
        local traits = {}
        for id, trait in pairs(self.traits) do
            if trait.category == category then
                traits[id] = trait
            end
        end
        return traits
    end
    return {}
end

function PLUGIN:GetTraitsByType(traitType)
    if self.traitsPlugin and self.traitsPlugin.GetTraitsByType then
        return self.traitsPlugin:GetTraitsByType(traitType)
    elseif self.traits then
        -- Fallback if GetTraitsByType doesn't exist
        local traits = {}
        for id, trait in pairs(self.traits) do
            if trait.type == traitType then
                traits[id] = trait
            end
        end
        return traits
    end
    return {}
end

function PLUGIN:ValidateTraitSelection(selectedTraits)
    if self.traitsPlugin and self.traitsPlugin.ValidateTraitSelection then
        return self.traitsPlugin:ValidateTraitSelection(selectedTraits)
    end
    return true, 0, {}
end

-- Get traits data from traits plugin
function PLUGIN:GetTraits()
    return self.traits or {}
end

-- Get max trait points from traits plugin
function PLUGIN:GetMaxTraitPoints()
    return self.maxTraitPoints or 10
end

-- Check if enhanced attributes are available
function PLUGIN:HasEnhancedAttributes()
    return self.hasEnhancedAttributes or false
end

-- Get enhanced attributes info
function PLUGIN:GetEnhancedAttributesPlugin()
    return self.enhancedAttributesPlugin
end

print("[COMBINE] Enhanced Character Creation loaded successfully!")