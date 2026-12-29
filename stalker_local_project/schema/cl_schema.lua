-- Local Project: PDA-style faction selector enhancement for Helix.
-- Keeps Helix's original payload/network character creation pipeline.
if (CLIENT) then
    local original = vgui.GetControlTable("ixCharMenuNew")
    if (original and original.Init and original.Populate) then
        local PANEL = {}
        for k, v in pairs(original) do PANEL[k] = v end
        local originalInit = original.Init
        local originalPopulate = original.Populate
        local originalOnSlideUp = original.OnSlideUp

        local function GetFaction(panel, index)
            return ix.faction.indices[index]
        end

        function PANEL:Init()
            originalInit(self)
            if (IsValid(self.factionModel)) then
                local info = self.factionModel:GetParent():Add("DPanel")
                info:Dock(TOP)
                info:SetTall(142)
                info:DockMargin(8, 8, 8, 6)
                info.Paint = function(pnl, w, h)
                    surface.SetDrawColor(15, 23, 18, 245)
                    surface.DrawRect(0, 0, w, h)
                    surface.SetDrawColor(91, 112, 78, 220)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                    surface.SetDrawColor(95, 125, 78, 100)
                    surface.DrawRect(0, 0, 3, h)
                end
                self.stalkerFactionInfo = info
                self.stalkerFactionTitle = info:Add("DLabel")
                self.stalkerFactionTitle:SetPos(14, 10)
                self.stalkerFactionTitle:SetSize(400, 30)
                self.stalkerFactionTitle:SetFont("ixMediumFont")
                self.stalkerFactionTitle:SetTextColor(Color(190, 207, 165))
                self.stalkerFactionTag = info:Add("DLabel")
                self.stalkerFactionTag:SetPos(14, 42)
                self.stalkerFactionTag:SetSize(430, 20)
                self.stalkerFactionTag:SetFont("ixSmallFont")
                self.stalkerFactionTag:SetTextColor(Color(132, 157, 117))
                self.stalkerFactionDesc = info:Add("DLabel")
                self.stalkerFactionDesc:SetPos(14, 66)
                self.stalkerFactionDesc:SetSize(430, 66)
                self.stalkerFactionDesc:SetFont("ixSmallFont")
                self.stalkerFactionDesc:SetTextColor(Color(190, 198, 175))
                self.stalkerFactionDesc:SetWrap(true)
                self.stalkerFactionDesc:SetAutoStretchVertical(false)
            end
        end

        function PANEL:UpdateStalkerFactionInfo(index)
            local faction = GetFaction(self, index)
            if (!faction or !IsValid(self.stalkerFactionInfo)) then return end
            self.stalkerFactionTitle:SetText(string.upper(faction.name or "UNKNOWN"))
            self.stalkerFactionTitle:SetTextColor(faction.color or Color(190, 207, 165))
            self.stalkerFactionTag:SetText(faction.stalkerTagline or "ДАННЫЕ ГРУППИРОВКИ")
            self.stalkerFactionDesc:SetText(faction.description or "Информация отсутствует.")
            self.stalkerFactionInfo.Paint = function(pnl, w, h)
                surface.SetDrawColor(15, 23, 18, 245); surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(faction.color or Color(91,112,78)); surface.DrawOutlinedRect(0,0,w,h,1)
                surface.SetDrawColor(faction.color or Color(91,112,78)); surface.DrawRect(0,0,3,h)
            end
            self.stalkerFactionInfo:InvalidateLayout(true)
        end

        function PANEL:Populate()
            originalPopulate(self)
            if (self.factionButtons) then
                for _, button in ipairs(self.factionButtons) do
                    if (IsValid(button) and !button.stalkerWrapped) then
                        button.stalkerWrapped = true
                        local oldSelected = button.OnSelected
                        button.OnSelected = function(panel)
                            if (oldSelected) then oldSelected(panel) end
                            self:UpdateStalkerFactionInfo(panel.faction)
                        end
                        local faction = GetFaction(self, button.faction)
                        if (faction) then
                            button:SetText(string.upper(faction.name or "UNKNOWN"))
                            button:SetTextColor(faction.color or Color(210,210,190))
                            button:SetBackgroundColor(Color(24, 32, 25, 235))
                            button:SetTall(math.max(button:GetTall(), 42))
                        end
                    end
                end
            end
            if (self.payload and self.payload.faction) then
                self:UpdateStalkerFactionInfo(self.payload.faction)
            elseif (self.factionButtons) then
                for _, button in ipairs(self.factionButtons) do
                    if (IsValid(button) and button:GetSelected()) then
                        self:UpdateStalkerFactionInfo(button.faction)
                        break
                    end
                end
            end
        end

        function PANEL:OnSlideUp()
            if (originalOnSlideUp) then originalOnSlideUp(self) end
            self:Populate()
        end

        vgui.Register("ixCharMenuNew", PANEL, "ixCharMenuPanel")
    else
        ErrorNoHalt("[Local Project] Helix character creation panel was not found; PDA faction UI was not applied.\n")
    end
end
