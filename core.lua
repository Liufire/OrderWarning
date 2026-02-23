local addonName, addonTable = ...
local L = addonTable.L
local frame = CreateFrame("Frame")
local warningFrame = nil
local warningAnimGroup = nil
local isHooked = false


local function UpdateWarning()
  
    if not ProfessionsFrame or not ProfessionsFrame.OrdersPage or not ProfessionsFrame.OrdersPage.OrderView 
    then return 
    end
    local orderView = ProfessionsFrame.OrdersPage.OrderView
    local order = orderView.order
    local shouldShowWarning = false
    
        if order and order.orderState == Enum.CraftingOrderState.Claimed and order.reagentState ~= 0 then
        shouldShowWarning = true
    end
    
    
    if warningFrame and warningAnimGroup then
        if shouldShowWarning then
            warningFrame:Show()
            warningAnimGroup:Play()
            orderView.CreateButton:SetPoint("BOTTOMRIGHT", -20, 600)
        else
            warningFrame:Hide()
            warningAnimGroup:Stop()
            orderView.CreateButton:SetPoint("BOTTOMRIGHT", -20, 7)
        end
    end
end


local function InitWarningUI()
    if warningFrame then return end
    local parent = ProfessionsFrame.OrdersPage.OrderView
    
    warningFrame = CreateFrame("Frame", nil, parent)
    warningFrame:SetFrameStrata("DIALOG") 
    warningFrame:SetFrameLevel(parent:GetFrameLevel() + 10)
    warningFrame:SetSize(300, 100)
    warningFrame:SetPoint("CENTER", parent, "CENTER", 80, -50)

    local warningText = warningFrame:CreateFontString(nil, "OVERLAY")
    warningText:SetFont(STANDARD_TEXT_FONT, 40, "OUTLINE")
    warningText:SetAllPoints(warningFrame)
    warningText:SetText(L["WARNING_TEXT"])

    warningAnimGroup = warningFrame:CreateAnimationGroup()
    warningAnimGroup:SetLooping("REPEAT")

    local moveUp = warningAnimGroup:CreateAnimation("Translation")
    moveUp:SetOffset(0, 15)
    moveUp:SetDuration(0.25)
    moveUp:SetSmoothing("OUT")
    moveUp:SetOrder(1)

    local moveDown = warningAnimGroup:CreateAnimation("Translation")
    moveDown:SetOffset(0, -15)
    moveDown:SetDuration(0.25)
    moveDown:SetSmoothing("IN")
    moveDown:SetOrder(2)

    warningFrame:Hide()
end


local function SetupHooks()
    if isHooked then return end
    local orderView = ProfessionsFrame.OrdersPage.OrderView
    
    
    hooksecurefunc(orderView, "SetOrder", function()
        UpdateWarning()
    end)
    
    
    orderView:HookScript("OnShow", function()
        C_Timer.After(0.1, UpdateWarning)
    end)
    
    
    orderView:HookScript("OnHide", function()
        if warningFrame then warningFrame:Hide() end
        if warningAnimGroup then warningAnimGroup:Stop() end
        orderView.CreateButton:SetPoint("BOTTOMRIGHT", -20, 7)
    end)
    
    isHooked = true
end


local function Initialize()
    InitWarningUI()
    SetupHooks()
    
    frame:RegisterEvent("CRAFTINGORDERS_CLAIM_ORDER_RESPONSE")
end


if C_AddOns.IsAddOnLoaded("Blizzard_Professions") then
    
    Initialize()
else
    
    frame:RegisterEvent("ADDON_LOADED")
end


frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "Blizzard_Professions" then
        Initialize()
        self:UnregisterEvent("ADDON_LOADED") 
    elseif event == "CRAFTINGORDERS_CLAIM_ORDER_RESPONSE" then
        
        C_Timer.After(0.1, UpdateWarning)
    end
end)