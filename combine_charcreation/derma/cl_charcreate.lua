-- plugins/combine_charcreation/derma/cl_charcreate.lua
-- Enhanced character creation with Combine terminal aesthetic

if not CLIENT then return end

local padding = ScreenScale(32)

-- Combine terminal colors
local COMBINE_COLORS = {
    bg_dark = Color(15, 15, 15, 240),
    bg_medium = Color(25, 25, 25, 200),
    bg_light = Color(35, 35, 35, 180),
    accent_orange = Color(255, 147, 41),
    accent_amber = Color(255, 191, 0),
    text_primary = Color(255, 147, 41),
    text_secondary = Color(200, 200, 200),
    text_dim = Color(120, 120, 120),
    success = Color(76, 175, 80),
    warning = Color(255, 193, 7),
    error = Color(244, 67, 54),
    scan_line = Color(255, 147, 41, 100)
}

-- Terminal command sequences for the scrolling text effect
local TERMINAL_COMMANDS = {
    "INITIALIZING PERSONNEL DATABASE...",
    "ACCESSING CITIZEN REGISTRY...",
    "VERIFYING BIOMETRIC DATA...",
    "SCANNING NEURAL PATTERNS...",
    "CROSS-REFERENCING LOYALTY INDEX...",
    "ANALYZING PSYCHOLOGICAL PROFILE...",
    "VALIDATING SECURITY CLEARANCE...",
    "UPDATING CIVIL PROTECTION RECORDS...",
    "SYNCHRONIZING WITH OVERWATCH...",
    "FINALIZING DATA COMPILATION...",
    "AWAITING ADMINISTRATOR APPROVAL...",
    "PROCESSING ASSIGNMENT PARAMETERS...",
    "ESTABLISHING CITIZEN IDENTIFICATION...",
    "CONFIGURING WORK ASSIGNMENT...",
    "GENERATING PERSONNEL FILE...",
    "COMPLETE. CITIZEN PROCESSED."
}

-- Store the background material reference
local combineTerminalMat = nil

-- Initialize the background material
local function InitCombineBackground()
    -- Replace "vgui/combine_terminal_bg" with the actual path to your background image
    combineTerminalMat = Material("vgui/combine_terminal_bg", "smooth noclamp")
    
    -- If the material fails to load, we'll use a fallback
    if combineTerminalMat:IsError() then
        print("[COMBINE] Warning: Could not load terminal background material")
        combineTerminalMat = nil
    end
end

-- Enhanced background drawing function
local function DrawCombineTerminalBackground(x, y, w, h, alpha)
    alpha = alpha or 240
    
    -- Draw the terminal background image if available
    if combineTerminalMat and not combineTerminalMat:IsError() then
        surface.SetDrawColor(255, 255, 255, alpha * 0.8)
        surface.SetMaterial(combineTerminalMat)
        surface.DrawTexturedRect(x, y, w, h)
        
        -- Add a teal overlay to match Combine colors
        surface.SetDrawColor(0, 150, 150, alpha * 0.3)
        surface.DrawRect(x, y, w, h)
    else
        -- Fallback: Enhanced geometric background
        -- Main dark background
        surface.SetDrawColor(15, 15, 15, alpha)
        surface.DrawRect(x, y, w, h)
        
        -- Teal accent gradient overlay
        local gradientSteps = 20
        for i = 0, gradientSteps do
            local gradientAlpha = (1 - (i / gradientSteps)) * 60
            surface.SetDrawColor(0, 150, 150, gradientAlpha)
            surface.DrawRect(x, y + (i * h / gradientSteps), w, h / gradientSteps)
        end
        
        -- Geometric circuit patterns
        surface.SetDrawColor(0, 200, 200, 40)
        local circuitSize = 64
        for circuitX = 0, w, circuitSize do
            for circuitY = 0, h, circuitSize do
                -- Draw circuit-like lines
                surface.DrawLine(x + circuitX, y + circuitY, x + circuitX + 32, y + circuitY)
                surface.DrawLine(x + circuitX, y + circuitY, x + circuitX, y + circuitY + 32)
                
                -- Add small rectangles at intersections
                if (circuitX + circuitY) % 128 == 0 then
                    surface.DrawRect(x + circuitX - 2, y + circuitY - 2, 4, 4)
                end
            end
        end
    end
    
    -- Animated scan lines
    local scanlineCount = 3
    local time = CurTime()
    
    for i = 1, scanlineCount do
        local scanSpeed = 150 + (i * 50)
        local scanY = ((time * scanSpeed) + (i * h / scanlineCount)) % h
        local scanAlpha = math.sin(time * 2 + i) * 30 + 50
        
        -- Main scanline
        surface.SetDrawColor(0, 255, 255, scanAlpha)
        surface.DrawRect(x, y + scanY, w, 2)
        
        -- Scanline glow effect
        surface.SetDrawColor(0, 255, 255, scanAlpha * 0.3)
        surface.DrawRect(x, y + scanY - 1, w, 4)
    end
    
    -- Corner UI elements (like in the image)
    surface.SetDrawColor(0, 200, 200, 150)
    local cornerSize = 30
    local cornerThickness = 3
    
    -- Top-left corner
    surface.DrawRect(x + 10, y + 10, cornerSize, cornerThickness)
    surface.DrawRect(x + 10, y + 10, cornerThickness, cornerSize)
    
    -- Top-right corner
    surface.DrawRect(x + w - 10 - cornerSize, y + 10, cornerSize, cornerThickness)
    surface.DrawRect(x + w - 10 - cornerThickness, y + 10, cornerThickness, cornerSize)
    
    -- Bottom-left corner
    surface.DrawRect(x + 10, y + h - 10 - cornerThickness, cornerSize, cornerThickness)
    surface.DrawRect(x + 10, y + h - 10 - cornerSize, cornerThickness, cornerSize)
    
    -- Bottom-right corner
    surface.DrawRect(x + w - 10 - cornerSize, y + h - 10 - cornerThickness, cornerSize, cornerThickness)
    surface.DrawRect(x + w - 10 - cornerThickness, y + h - 10 - cornerSize, cornerThickness, cornerSize)
    
    -- Central glow effect (like the bright center in your image)
    local centerX = x + w * 0.7
    local centerY = y + h * 0.6
    local glowRadius = 150
    local glowSteps = 20
    
    -- Custom circle drawing since DrawOutlinedCircle doesn't exist
    for i = 0, glowSteps do
        local glowAlpha = (1 - (i / glowSteps)) * 30
        local currentRadius = (i / glowSteps) * glowRadius
        surface.SetDrawColor(0, 255, 255, glowAlpha)
        
        -- Draw circle using lines
        local segments = 32
        for j = 0, segments - 1 do
            local angle1 = (j / segments) * 2 * math.pi
            local angle2 = ((j + 1) / segments) * 2 * math.pi
            
            local x1 = centerX + math.cos(angle1) * currentRadius
            local y1 = centerY + math.sin(angle1) * currentRadius
            local x2 = centerX + math.cos(angle2) * currentRadius
            local y2 = centerY + math.sin(angle2) * currentRadius
            
            surface.DrawLine(x1, y1, x2, y2)
        end
    end
end

-- Scrolling terminal text overlay
local terminalTextTime = 0
local currentCommandIndex = 1
local commandDisplayTime = 2 -- seconds per command

local function DrawTerminalTextOverlay(x, y, w, h)
    -- Update command cycling
    if CurTime() - terminalTextTime > commandDisplayTime then
        terminalTextTime = CurTime()
        currentCommandIndex = currentCommandIndex + 1
        if currentCommandIndex > #TERMINAL_COMMANDS then
            currentCommandIndex = 1
        end
    end
    
    -- Draw terminal text area (top-right corner) - made more visible
    local textAreaX = x + w - 400
    local textAreaY = y + 30
    local textAreaW = 370
    local textAreaH = 180
    
    -- Text area background - more opaque
    surface.SetDrawColor(0, 0, 0, 220)
    surface.DrawRect(textAreaX, textAreaY, textAreaW, textAreaH)
    
    -- Glowing border effect
    surface.SetDrawColor(0, 255, 255, 180)
    surface.DrawOutlinedRect(textAreaX, textAreaY, textAreaW, textAreaH, 2)
    surface.SetDrawColor(0, 255, 255, 80)
    surface.DrawOutlinedRect(textAreaX - 1, textAreaY - 1, textAreaW + 2, textAreaH + 2, 1)
    
    -- Header text
    surface.SetFont("ixMenuButtonLabelFont")
    surface.SetTextColor(0, 255, 255, 255)
    surface.SetTextPos(textAreaX + 10, textAreaY + 5)
    surface.DrawText("SYSTEM STATUS")
    
    -- Draw scrolling commands
    surface.SetFont("ixSmallFont")
    local lineHeight = 16
    local maxLines = math.floor((textAreaH - 35) / lineHeight)
    local startY = textAreaY + 35
    
    for i = 0, maxLines - 1 do
        local commandIdx = ((currentCommandIndex - maxLines + i - 1) % #TERMINAL_COMMANDS) + 1
        if commandIdx <= 0 then commandIdx = #TERMINAL_COMMANDS end
        
        local command = TERMINAL_COMMANDS[commandIdx]
        local textY = startY + (i * lineHeight)
        
        -- Fade older commands
        local fadeAlpha = 255
        if i < maxLines - 3 then
            fadeAlpha = 120 + (i * 40)
        end
        
        surface.SetTextColor(0, 255, 255, fadeAlpha)
        surface.SetTextPos(textAreaX + 15, textY)
        surface.DrawText("> " .. command)
    end
    
    -- Typing cursor effect on current command
    local cursorAlpha = math.abs(math.sin(CurTime() * 4)) * 255
    local currentCommandText = "> " .. TERMINAL_COMMANDS[currentCommandIndex]
    local cursorX = textAreaX + 15 + surface.GetTextSize(currentCommandText)
    local cursorY = startY + ((maxLines - 1) * lineHeight)
    
    surface.SetTextColor(0, 255, 255, cursorAlpha)
    surface.SetTextPos(cursorX, cursorY)
    surface.DrawText("_")
end

-- Updated main drawing functions - make panels semi-transparent
local function DrawTerminalPanel(panel, w, h)
    -- Semi-transparent panel background
    surface.SetDrawColor(0, 0, 0, 100)
    surface.DrawRect(0, 0, w, h)
    
    -- Teal border
    surface.SetDrawColor(0, 200, 200, 150)
    surface.DrawOutlinedRect(0, 0, w, h, 2)
    
    -- Corner details
    local cornerSize = 20
    local cornerThickness = 2
    
    -- Top-left corner
    surface.DrawRect(5, 5, cornerSize, cornerThickness)
    surface.DrawRect(5, 5, cornerThickness, cornerSize)
    
    -- Top-right corner
    surface.DrawRect(w - 5 - cornerSize, 5, cornerSize, cornerThickness)
    surface.DrawRect(w - 5 - cornerThickness, 5, cornerThickness, cornerSize)
    
    -- Bottom-left corner
    surface.DrawRect(5, h - 5 - cornerThickness, cornerSize, cornerThickness)
    surface.DrawRect(5, h - 5 - cornerSize, cornerThickness, cornerSize)
    
    -- Bottom-right corner
    surface.DrawRect(w - 5 - cornerSize, h - 5 - cornerThickness, cornerSize, cornerThickness)
    surface.DrawRect(w - 5 - cornerThickness, h - 5 - cornerSize, cornerThickness, cornerSize)
end

local function DrawTerminalButton(btn, w, h, isSelected, isHovered)
    local baseColor = COMBINE_COLORS.bg_medium
    local textColor = COMBINE_COLORS.text_secondary
    
    if isSelected then
        baseColor = COMBINE_COLORS.accent_orange
        textColor = Color(0, 0, 0)
    elseif isHovered then
        baseColor = COMBINE_COLORS.bg_light
        textColor = COMBINE_COLORS.accent_orange
    end
    
    -- Main button background
    surface.SetDrawColor(baseColor.r, baseColor.g, baseColor.b, baseColor.a)
    surface.DrawRect(0, 0, w, h)
    
    -- Glowing border
    if isSelected or isHovered then
        surface.SetDrawColor(255, 147, 41, isSelected and 200 or 100)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        -- Inner glow
        surface.SetDrawColor(255, 147, 41, isSelected and 40 or 20)
        surface.DrawRect(2, 2, w - 4, h - 4)
    end
    
    return textColor
end

-- create character panel
DEFINE_BASECLASS("ixCharMenuPanel")
local PANEL = {}

function PANEL:Init()
    print("[COMBINE] === ENHANCED CHARACTER CREATION INIT ===")
    
    -- Set panel to cover full screen
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    
    -- Initialize the enhanced terminal background
    InitCombineBackground()
    
    local parent = self:GetParent()
    local halfWidth = parent:GetWide() * 0.5 - (padding * 2)
    local halfHeight = parent:GetTall() * 0.5 - (padding * 2)
    local modelFOV = (ScrW() > ScrH() * 1.8) and 100 or 78

    self:ResetPayload(true)

    self.factionButtons = {}
    self.repopulatePanels = {}

    -- faction selection subpanel
    self.factionPanel = self:AddSubpanel("faction", true)
    self.factionPanel:SetTitle("PERSONNEL CLASSIFICATION")
    self.factionPanel.OnSetActive = function()
        if (#self.factionButtons == 1) then
            self:SetActiveSubpanel("description", 0)
        end
    end

    local modelList = self.factionPanel:Add("DPanel")
    modelList:Dock(RIGHT)
    modelList:SetSize(halfWidth + padding * 2, halfHeight)
    modelList.Paint = DrawTerminalPanel

    local proceed = modelList:Add("DButton")
    proceed:SetText("INITIALIZE PERSONNEL RECORD")
    proceed:SetFont("ixMenuButtonFont")
    proceed:SetTextColor(COMBINE_COLORS.text_primary)
    proceed:Dock(BOTTOM)
    proceed:SetTall(50)
    proceed.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    proceed.DoClick = function()
        self.progress:IncrementProgress()
        self:Populate()
        self:SetActiveSubpanel("description")
    end

    self.factionModel = modelList:Add("ixModelPanel")
    self.factionModel:Dock(FILL)
    self.factionModel:DockMargin(10, 10, 10, 10)
    self.factionModel:SetModel("models/error.mdl")
    self.factionModel:SetFOV(modelFOV)
    self.factionModel.PaintModel = self.factionModel.Paint

    self.factionButtonsPanel = self.factionPanel:Add("ixCharMenuButtonList")
    self.factionButtonsPanel:SetWide(halfWidth)
    self.factionButtonsPanel:Dock(FILL)
    self.factionButtonsPanel.Paint = DrawTerminalPanel

    local factionBack = self.factionPanel:Add("DButton")
    factionBack:SetText("ABORT PROCESS")
    factionBack:SetFont("ixMenuButtonFont")
    factionBack:SetTextColor(COMBINE_COLORS.error)
    factionBack:SetTall(50)
    factionBack:Dock(BOTTOM)
    factionBack.Paint = function(btn, w, h)
        local bgColor = btn:IsHovered() and COMBINE_COLORS.error or COMBINE_COLORS.bg_medium
        surface.SetDrawColor(bgColor.r, bgColor.g, bgColor.b, bgColor.a)
        surface.DrawRect(0, 0, w, h)
        
        if btn:IsHovered() then
            surface.SetDrawColor(244, 67, 54, 100)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
        end
    end
    factionBack.DoClick = function()
        self.progress:DecrementProgress()
        self:SetActiveSubpanel("faction", 0)
        self:SlideDown()
        parent.mainPanel:Undim()
    end

    -- character customization subpanel
    self.description = self:AddSubpanel("description")
    self.description:SetTitle("BIOMETRIC CONFIGURATION")

    local descriptionModelList = self.description:Add("DPanel")
    descriptionModelList:Dock(LEFT)
    descriptionModelList:SetSize(halfWidth, halfHeight)
    descriptionModelList.Paint = DrawTerminalPanel

    local descriptionBack = descriptionModelList:Add("DButton")
    descriptionBack:SetText("PREVIOUS SECTION")
    descriptionBack:SetFont("ixMenuButtonFont")
    descriptionBack:SetTextColor(COMBINE_COLORS.text_secondary)
    descriptionBack:SetTall(50)
    descriptionBack:Dock(BOTTOM)
    descriptionBack.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    descriptionBack.DoClick = function()
        self.progress:DecrementProgress()
        if (#self.factionButtons == 1) then
            factionBack:DoClick()
        else
            self:SetActiveSubpanel("faction")
        end
    end

    self.descriptionModel = descriptionModelList:Add("ixModelPanel")
    self.descriptionModel:Dock(FILL)
    self.descriptionModel:DockMargin(10, 10, 10, 10)
    self.descriptionModel:SetModel(self.factionModel:GetModel())
    self.descriptionModel:SetFOV(modelFOV - 13)
    self.descriptionModel.PaintModel = self.descriptionModel.Paint

    self.descriptionPanel = self.description:Add("DPanel")
    self.descriptionPanel:SetWide(halfWidth + padding * 2)
    self.descriptionPanel:Dock(RIGHT)
    self.descriptionPanel.Paint = DrawTerminalPanel

    local descriptionProceed = self.descriptionPanel:Add("DButton")
    descriptionProceed:SetText("CONTINUE TO TRAITS ANALYSIS")
    descriptionProceed:SetFont("ixMenuButtonFont")
    descriptionProceed:SetTextColor(COMBINE_COLORS.text_primary)
    descriptionProceed:SetTall(50)
    descriptionProceed:Dock(BOTTOM)
    descriptionProceed.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    descriptionProceed.DoClick = function()
        if (self:VerifyProgression("description")) then
            self.progress:IncrementProgress()
            self:SetActiveSubpanel("traits")
        end
    end

    -- traits subpanel
    self.traits = self:AddSubpanel("traits")
    self.traits:SetTitle("PSYCHOLOGICAL PROFILE ANALYSIS")

    local traitsModelList = self.traits:Add("DPanel")
    traitsModelList:Dock(LEFT)
    traitsModelList:SetSize(halfWidth, halfHeight)
    traitsModelList.Paint = DrawTerminalPanel

    local traitsBack = traitsModelList:Add("DButton")
    traitsBack:SetText("PREVIOUS SECTION")
    traitsBack:SetFont("ixMenuButtonFont")
    traitsBack:SetTextColor(COMBINE_COLORS.text_secondary)
    traitsBack:SetTall(50)
    traitsBack:Dock(BOTTOM)
    traitsBack.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    traitsBack.DoClick = function()
        self.progress:DecrementProgress()
        self:SetActiveSubpanel("description")
    end

    self.traitsModel = traitsModelList:Add("ixModelPanel")
    self.traitsModel:Dock(FILL)
    self.traitsModel:DockMargin(10, 10, 10, 10)
    self.traitsModel:SetModel(self.factionModel:GetModel())
    self.traitsModel:SetFOV(modelFOV - 13)
    self.traitsModel.PaintModel = self.traitsModel.Paint

    self.traitsPanel = self.traits:Add("DPanel")
    self.traitsPanel:SetWide(halfWidth + padding * 2)
    self.traitsPanel:Dock(RIGHT)
    self.traitsPanel.Paint = DrawTerminalPanel

    local traitsProceed = self.traitsPanel:Add("DButton")
    traitsProceed:SetText("PROCEED TO APTITUDE EVALUATION")
    traitsProceed:SetFont("ixMenuButtonFont")
    traitsProceed:SetTextColor(COMBINE_COLORS.text_primary)
    traitsProceed:SetTall(50)
    traitsProceed:Dock(BOTTOM)
    traitsProceed.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    traitsProceed.DoClick = function()
        if (self:VerifyProgression("traits")) then
            if (#self.attributesPanel:GetChildren() < 2) then
                self:SendPayload()
                return
            end
            self.progress:IncrementProgress()
            self:SetActiveSubpanel("attributes")
        end
    end

    -- Add traits content to the traits panel
    self:CreateTraitsInterface()

    -- attributes subpanel
    self.attributes = self:AddSubpanel("attributes")
    self.attributes:SetTitle("APTITUDE DISTRIBUTION")

    local attributesModelList = self.attributes:Add("DPanel")
    attributesModelList:Dock(LEFT)
    attributesModelList:SetSize(halfWidth, halfHeight)
    attributesModelList.Paint = DrawTerminalPanel

    local attributesBack = attributesModelList:Add("DButton")
    attributesBack:SetText("PREVIOUS SECTION")
    attributesBack:SetFont("ixMenuButtonFont")
    attributesBack:SetTextColor(COMBINE_COLORS.text_secondary)
    attributesBack:SetTall(50)
    attributesBack:Dock(BOTTOM)
    attributesBack.Paint = function(btn, w, h)
        DrawTerminalButton(btn, w, h, false, btn:IsHovered())
    end
    attributesBack.DoClick = function()
        self.progress:DecrementProgress()
        self:SetActiveSubpanel("traits")
    end

    self.attributesModel = attributesModelList:Add("ixModelPanel")
    self.attributesModel:Dock(FILL)
    self.attributesModel:DockMargin(10, 10, 10, 10)
    self.attributesModel:SetModel(self.factionModel:GetModel())
    self.attributesModel:SetFOV(modelFOV - 13)
    self.attributesModel.PaintModel = self.attributesModel.Paint

    self.attributesPanel = self.attributes:Add("DPanel")
    self.attributesPanel:SetWide(halfWidth + padding * 2)
    self.attributesPanel:Dock(RIGHT)
    self.attributesPanel.Paint = DrawTerminalPanel

    local create = self.attributesPanel:Add("DButton")
    create:SetText("FINALIZE PERSONNEL RECORD")
    create:SetFont("ixMenuButtonHugeFont")
    create:SetTextColor(COMBINE_COLORS.success)
    create:SetTall(60)
    create:Dock(BOTTOM)
    create.Paint = function(btn, w, h)
        local bgColor = btn:IsHovered() and COMBINE_COLORS.success or COMBINE_COLORS.bg_medium
        surface.SetDrawColor(bgColor.r, bgColor.g, bgColor.b, bgColor.a)
        surface.DrawRect(0, 0, w, h)
        
        if btn:IsHovered() then
            surface.SetDrawColor(76, 175, 80, 100)
            surface.DrawOutlinedRect(0, 0, w, h, 3)
            -- Pulsing effect
            local pulse = math.sin(CurTime() * 5) * 20 + 30
            surface.SetDrawColor(76, 175, 80, pulse)
            surface.DrawRect(3, 3, w - 6, h - 6)
        end
    end
    create.DoClick = function()
        self:SendPayload()
    end

    -- creation progress panel with Combine styling
    self.progress = self:Add("ixSegmentedProgress")
    self.progress:SetBarColor(COMBINE_COLORS.accent_orange)
    self.progress:SetSize(parent:GetWide(), 0)
    self.progress:SizeToContents()
    self.progress:SetPos(0, parent:GetTall() - self.progress:GetTall())

    -- Rest of initialization code (payload hooks, net receivers, etc.)
    self:SetupPayloadHooks()
    self:SetupNetworkHandlers()

    print("[COMBINE] Combine terminal character creation panel initialized")
end

-- Combine-themed traits interface for character creation
function PANEL:CreateTraitsInterface()
    -- Simple traits placeholder for now
    local traitsPlaceholder = self.traitsPanel:Add("DLabel")
    traitsPlaceholder:SetText("PSYCHOLOGICAL PROFILE CONFIGURATION\n\nTRAITS SYSTEM ONLINE")
    traitsPlaceholder:SetFont("ixMenuButtonLabelFont")
    traitsPlaceholder:SetTextColor(COMBINE_COLORS.text_primary)
    traitsPlaceholder:Dock(FILL)
    traitsPlaceholder:SetContentAlignment(5)
    traitsPlaceholder:SetWrap(true)
end

function PANEL:SetupPayloadHooks()
    -- setup payload hooks
    self:AddPayloadHook("model", function(value)
        if not value then 
            print("[COMBINE] ERROR: Model value is nil")
            return 
        end
        
        local faction = ix.faction.indices[self.payload.faction]

        if (faction and value) then
            local models = faction:GetModels(LocalPlayer())
            
            if models and models[value] then
                local model = models[value]
                print("[COMBINE] Setting model:", model)

                -- assuming bodygroups
                if (istable(model)) then
                    local modelPath = model[1]
                    local skin = model[2] or 0
                    local bodygroups = model[3]
                    
                    if modelPath and modelPath ~= "" then
                        self.factionModel:SetModel(modelPath, skin, bodygroups)
                        self.descriptionModel:SetModel(modelPath, skin, bodygroups)
                        self.traitsModel:SetModel(modelPath, skin, bodygroups)
                        self.attributesModel:SetModel(modelPath, skin, bodygroups)
                    else
                        print("[COMBINE] ERROR: Model path is empty or nil")
                    end
                elseif isstring(model) and model ~= "" then
                    self.factionModel:SetModel(model)
                    self.descriptionModel:SetModel(model)
                    self.traitsModel:SetModel(model)
                    self.attributesModel:SetModel(model)
                else
                    print("[COMBINE] ERROR: Invalid model type or empty string:", type(model), model)
                end
            else
                print("[COMBINE] ERROR: Model index", value, "not found in faction models")
            end
        else
            print("[COMBINE] ERROR: No faction found for payload.faction:", self.payload.faction)
        end
    end)
    
    self:AddPayloadHook("faction", function(value)
        if not value then
            print("[COMBINE] ERROR: Faction value is nil")
            return
        end
        
        local faction = ix.faction.indices[value]
        print("[COMBINE] Faction hook called with:", value, faction and "found" or "not found")
        
        if faction then
            local models = faction:GetModels(LocalPlayer())
            
            if models and #models > 0 then
                print("[COMBINE] Faction has", #models, "models")
                -- Set default model if no model is currently set
                if not self.payload.model then
                    self:SetPayload("model", 1)
                end
            else
                print("[COMBINE] ERROR: Faction has no models")
            end
        end
    end)
end

function PANEL:SetupNetworkHandlers()
    -- setup character creation hooks
    net.Receive("ixCharacterAuthed", function()
        timer.Remove("ixCharacterCreateTimeout")
        self.awaitingResponse = false

        local id = net.ReadUInt(32)
        local indices = net.ReadUInt(6)
        local charList = {}

        for _ = 1, indices do
            charList[#charList + 1] = net.ReadUInt(32)
        end

        ix.characters = charList
        self:SlideDown()

        if (!IsValid(self) or !IsValid(parent)) then
            return
        end

        if (LocalPlayer():GetCharacter()) then
            parent.mainPanel:Undim()
            parent:ShowNotice(2, L("charCreated"))
        elseif (id) then
            self.bMenuShouldClose = true
            net.Start("ixCharacterChoose")
                net.WriteUInt(id, 32)
            net.SendToServer()
        else
            self:SlideDown()
        end
    end)

    net.Receive("ixCharacterAuthFailed", function()
        timer.Remove("ixCharacterCreateTimeout")
        self.awaitingResponse = false

        local fault = net.ReadString()
        local args = net.ReadTable()

        self:SlideDown()
        parent.mainPanel:Undim()
        parent:ShowNotice(3, L(fault, unpack(args)))
    end)
end

function PANEL:Populate()
    print("[COMBINE] === NEW POPULATE FUNCTION CALLED ===")
    if (!self.bInitialPopulate) then
        print("[COMBINE] === POPULATING FACTIONS (FIRST TIME) ===")
        -- setup buttons for the faction panel
        local lastSelected

        for _, v in pairs(self.factionButtons) do
            if (v:GetSelected()) then
                lastSelected = v.faction
            end

            if (IsValid(v)) then
                v:Remove()
            end
        end

        self.factionButtons = {}

        -- CORRECTED FACTION FILTERING LOGIC
        for _, v in SortedPairs(ix.faction.teams) do
            local shouldShow = false
            
            -- Show faction if:
            -- 1. It's a default faction (like Citizen)
            -- 2. Player has whitelist access to it
            if v.isDefault then
                shouldShow = true
                print("[COMBINE] NEW CODE - Default faction accessible:", v.name)
            elseif LocalPlayer():HasWhitelist(v.index) then
                shouldShow = true
                print("[COMBINE] NEW CODE - Player has whitelist for:", v.name)
            else
                print("[COMBINE] NEW CODE - Skipping faction:", v.name, "(not default, no whitelist)")
            end
            
            if shouldShow then
                print("[COMBINE] NEW CODE -> Adding faction button for:", v.name)
                local button = self.factionButtonsPanel:Add("ixMenuSelectionButton")
                button:SetBackgroundColor(v.color or color_white)
                button:SetText(L(v.name):utf8upper())
                button:SizeToContents()
                button:SetButtonList(self.factionButtons)
                button.faction = v.index
                button.OnSelected = function(panel)
                    local faction = ix.faction.indices[panel.faction]
                    local models = faction:GetModels(LocalPlayer())

                    self.payload:Set("faction", panel.faction)
                    self.payload:Set("model", math.random(1, #models))
                end

                if ((lastSelected and lastSelected == v.index) or (!lastSelected and v.isDefault)) then
                    button:SetSelected(true)
                    lastSelected = v.index
                end
                
                self.factionButtons[v.index] = button
            end
        end
        
        self.factionButtonsPanel:SizeToContents()
    else
        print("[COMBINE] === POPULATE CALLED (NOT FIRST TIME) ===")
    end

    -- remove panels created for character vars
    for i = 1, #self.repopulatePanels do
        if (IsValid(self.repopulatePanels[i])) then
            self.repopulatePanels[i]:Remove()
        end
    end

    self.repopulatePanels = {}

    -- payload is empty because we attempted to send it - for whatever reason we're back here again so we need to repopulate
    if (!self.payload.faction) then
        for _, v in pairs(self.factionButtons) do
            if (v:GetSelected()) then
                v:SetSelected(true)
                break
            end
        end
    end

    local zPos = 1

    -- set up character vars
    for k, v in SortedPairsByMemberValue(ix.char.vars, "index") do
        if (!v.bNoDisplay and k != "__SortedIndex") then
            local container = self:GetContainerPanel(v.category or "description")

            if (v.ShouldDisplay and v:ShouldDisplay(container, self.payload) == false) then
                continue
            end

            local panel

            -- if the var has a custom way of displaying, we'll use that instead
            if (v.OnDisplay) then
                panel = v:OnDisplay(container, self.payload)
            elseif (isstring(v.default)) then
                panel = container:Add("ixTextEntry")
                panel:Dock(TOP)
                panel:SetFont("ixMenuButtonHugeFont")
                panel:SetUpdateOnType(true)
                panel.OnValueChange = function(this, text)
                    self.payload:Set(k, text)
                end
            end

            if (IsValid(panel)) then
                -- add label for entry
                local label = container:Add("DLabel")
                label:SetFont("ixMenuButtonLabelFont")
                label:SetText(L(k):utf8upper())
                label:SizeToContents()
                label:DockMargin(0, 16, 0, 2)
                label:Dock(TOP)

                -- we need to set the docking order so the label is above the panel
                label:SetZPos(zPos - 1)
                panel:SetZPos(zPos)

                self.repopulatePanels[#self.repopulatePanels + 1] = label
                self.repopulatePanels[#self.repopulatePanels + 1] = panel

                if (v.OnPostSetup) then
                    v:OnPostSetup(panel, self.payload)
                end

                zPos = zPos + 2
            end

            container.zPos = zPos
        end
    end

    if (!self.bInitialPopulate) then
        -- setup progress bar segments
        if (#self.factionButtons > 1) then
            self.progress:AddSegment("@faction")
        end

        self.progress:AddSegment("@description")
        self.progress:AddSegment("TRAITS ANALYSIS")

        if (#self.attributesPanel:GetChildren() > 1) then
            self.progress:AddSegment("@skills")
        end

        -- we don't need to show the progress bar if there's only one segment
        if (#self.progress:GetSegments() == 1) then
            self.progress:SetVisible(false)
        end
    end

    self.bInitialPopulate = true
    print("[COMBINE] === POPULATE FUNCTION FINISHED ===")
end

function PANEL:SendPayload()
    if (self.awaitingResponse or !self:VerifyProgression()) then
        return
    end

    self.awaitingResponse = true

    timer.Create("ixCharacterCreateTimeout", 10, 1, function()
        if (IsValid(self) and self.awaitingResponse) then
            local parent = self:GetParent()

            self.awaitingResponse = false
            self:SlideDown()

            parent.mainPanel:Undim()
            parent:ShowNotice(3, L("unknownError"))
        end
    end)

    self.payload:Prepare()

    net.Start("ixCharacterCreate")
    net.WriteUInt(table.Count(self.payload), 8)

    for k, v in pairs(self.payload) do
        net.WriteString(k)
        net.WriteType(v)
    end

    net.SendToServer()
end

function PANEL:OnSlideUp()
    self:ResetPayload()
    self:Populate()
    self.progress:SetProgress(1)

    -- the faction subpanel will skip to next subpanel if there is only one faction to choose from,
    -- so we don't have to worry about it here
    self:SetActiveSubpanel("faction", 0)
end

function PANEL:OnSlideDown()
end

function PANEL:ResetPayload(bWithHooks)
    if (bWithHooks) then
        self.hooks = {}
    end

    self.payload = {}

    -- TODO: eh..
    function self.payload.Set(payload, key, value)
        self:SetPayload(key, value)
    end

    function self.payload.AddHook(payload, key, callback)
        self:AddPayloadHook(key, callback)
    end

    function self.payload.Prepare(payload)
        self.payload.Set = nil
        self.payload.AddHook = nil
        self.payload.Prepare = nil
    end
end

function PANEL:SetPayload(key, value)
    self.payload[key] = value
    self:RunPayloadHook(key, value)
end

function PANEL:AddPayloadHook(key, callback)
    if (!self.hooks[key]) then
        self.hooks[key] = {}
    end

    self.hooks[key][#self.hooks[key] + 1] = callback
end

function PANEL:RunPayloadHook(key, value)
    local hooks = self.hooks[key] or {}

    for _, v in ipairs(hooks) do
        v(value)
    end
end

function PANEL:GetContainerPanel(name)
    -- TODO: yuck
    if (name == "description") then
        return self.descriptionPanel
    elseif (name == "attributes") then
        return self.attributesPanel
    elseif (name == "traits") then
        return self.traitsPanel
    end
end

function PANEL:VerifyProgression(name)
    for k, v in SortedPairsByMemberValue(ix.char.vars, "index") do
        if (name ~= nil and (v.category or "description") != name) then
            continue
        end

        local value = self.payload[k]

        if (!v.bNoDisplay or v.OnValidate) then
            if (v.OnValidate) then
                local result = {v:OnValidate(value, self.payload, LocalPlayer())}

                if (result[1] == false) then
                    self:GetParent():ShowNotice(3, L(unpack(result, 2)))
                    return false
                end
            end

            self.payload[k] = value
        end
    end
    
    -- Additional traits validation if on traits step
    if name == "traits" then
        local plugin = ix.plugin.Get("combine_charcreation") or ix.plugin.Get("traits")
        if plugin and plugin.ValidateTraitSelection then
            local selectedTraits = util.JSONToTable(self.payload.traits or "{}") or {}
            local isValid, points, errors = plugin:ValidateTraitSelection(selectedTraits)
            
            if not isValid and #errors > 0 then
                self:GetParent():ShowNotice(3, errors[1])
                return false
            end
        end
    end

    return true
end

function PANEL:Paint(width, height)
    -- Draw the fullscreen terminal background FIRST
    DrawCombineTerminalBackground(0, 0, width, height, 255)
    DrawTerminalTextOverlay(0, 0, width, height)
    
    -- Call the base paint function
    BaseClass.Paint(self, width, height)
end

vgui.Register("ixCharMenuNew", PANEL, "ixCharMenuPanel")