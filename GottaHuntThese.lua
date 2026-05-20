local addonName, ns = ...
local f = CreateFrame("Frame")
GottaHunt_DB = {}

--Constants
ns.quest_ids = {
    [1] = {91095, 91210, 91211},
    [2] = {91096, 91212, 91213},
    [3] = {91097, 91214, 91215},
    [4] = {91098, 91216, 91217},
    [5] = {91099, 91218, 91219},
    [6] = {91100, 91220, 91221},
    [7] = {91101, 91222, 91223},
    [8] = {91102, 91224, 91225},
    [9] = {91103, 91226, 91227},
    [10] = {91104, 91228, 91229},
    [11] = {91105, 91230, 91231},
    [12] = {91106, 91232, 91233},
    [13] = {91107, 91234, 91235},
    [14] = {91108, 91236, 91237},
    [15] = {91109, 91238, 91239},
    [16] = {91110, 91240, 91241},
    [17] = {91111, 91242, 91256},
    [18] = {91112, 91243, 91257},
    [19] = {91113, 91244, 91258},
    [20] = {91114, 91245, 91259},
    [21] = {91115, 91246, 91260},
    [22] = {91116, 91247, 91261},
    [23] = {91117, 91248, 91262},
    [24] = {91118, 91249, 91263},
    [25] = {91119, 91250, 91264},
    [26] = {91120, 91251, 91265},
    [27] = {91121, 91252, 91266},
    [28] = {91122, 91253, 91267},
    [29] = {91123, 91254, 91268},
    [30] = {91124, 91255, 91269}
}

--Utilities

ns.EventHandlers = {}

local function OnEvent(self, event, ...)
	if ns.EventHandlers[event] ~= nil then
		for i, func in ipairs(ns.EventHandlers[event]) do
			func(...)
		end
	end
end

local function Register(event, func)
	if ns.EventHandlers[event] == nil then
		f:RegisterEvent(event)
		ns.EventHandlers[event] = {}
	end
	table.insert(ns.EventHandlers[event], func)
end

f:SetScript("OnEvent", OnEvent)

-- function to concat table b into table a (returns table a with table b on end)
local function ConcatTables(a, b)
	if not b then
		return a
	end
	for i = 1, #b do
		a[#a+1] = b[i]
	end
	return a
end

local function contains(list, e)
	if not list then
		return false
	end
	for _, element in ipairs(list) do	
		if element == e then
			return true
		end
	end
	return false
end

-- Addon Logic
local function PinAdded()
	for pin in CovenantMissionFrame.MapTab.ScrollContainer:GetMap():EnumeratePinsByTemplate("AdventureMap_QuestOfferPinTemplate") do
	   if contains(ns.quests_to_update, pin.questID) then
              pin.Icon:SetAtlas("UI-QuestPoiWrapper-QuestBang")
       end
    end
end

Register('ADDON_LOADED', function(addOnName, containsBindings)
	if addOnName == "Blizzard_GarrisonUI" then
		hooksecurefunc(CovenantMissionFrame.MapTab.ScrollContainer:GetMap(), "AcquirePin", PinAdded)
	end
end)


local function GetAvailableQuests()
	local quests_available = {}
	for choice = 1, C_AdventureMap.GetNumQuestOffers() do
		local questID, _, _, _, title, description = C_AdventureMap.GetQuestOfferInfo(choice)
		if not questID then
			break
		end
		quests_available[questID] = title	
	end
	
	return quests_available
end

local function GetRequiredQuestIDs()
	local quests_required = {}
	for criteria_index = 1, GetAchievementNumCriteria(62383) do
		local _, _, ghta_completed = GetAchievementCriteriaInfo(62383, criteria_index)
		local _, _, pnm_completed = GetAchievementCriteriaInfo(42703, criteria_index)
		if (not ghta_completed) and Settings.GetValue("GottaHunt_GottaHuntThemAll") then
			quests_required = ConcatTables(quests_required, ns.quest_ids[criteria_index])
		elseif (not pnm_completed) and Settings.GetValue("GottaHunt_NightmareMode") then
			--index 3 used because only nightmare quests can complete this achievement
			table.insert(quests_required, ns.quest_ids[criteria_index][3])	
		end
	end
	return quests_required
end

local function AdventureMapUpdate()
	quests_available = GetAvailableQuests()
	quests_required = GetRequiredQuestIDs()
	quests_to_do = {}

	for id, title in pairs(quests_available) do
		if contains(quests_required, id) then
			table.insert(quests_to_do, id)
		end
	end
    ns.quests_to_update = quests_to_do
end

Register("ADVENTURE_MAP_QUEST_UPDATE", AdventureMapUpdate)
Register("ADVENTURE_MAP_UPDATE_POIS", AdventureMapUpdate)

--Settings Panel
local function CreateSettingsPanel()
	category = Settings.RegisterVerticalLayoutCategory(addonName)

	local gottaHuntCheck = Settings.RegisterAddOnSetting(category,
		"GottaHunt_GottaHuntThemAll",
		"GottaHunt_GottaHuntThemAll",
		GottaHunt_DB,
		type(false),
		"Gotta Hunt Them All",
		true
	)
	Settings.CreateCheckbox(category, gottaHuntCheck, "Highlights quests needed for the Gotta Hunt Them All achievement")
 
	local nightmareModeCheck = Settings.RegisterAddOnSetting(category,
		"GottaHunt_NightmareMode",
		"GottaHunt_NightmareMode",
		GottaHunt_DB,
		type(false),
		"Prey: Nightmare Mode III",
		false
	)
	Settings.CreateCheckbox(category, nightmareModeCheck, "Highlights quests needed for the Prey: Nightmare Mode III achievement")

	Settings.RegisterAddOnCategory(category)
end

local function OnLoad()
	CreateSettingsPanel()
end

Register("ADDON_LOADED", function(loaded) if loaded == addonName then OnLoad() end end)
