-- Original Galactic MMO
-- Server-authoritative prototype contract board.
-- Acceptance is session-only. No objective completion or rewards are granted.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")
local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local Catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MissionCatalog"))

local MissionService = {}
local MAX_ACTIVE, REQUEST_COOLDOWN = 3, 0.75
local activeByPlayer, lastRequest = {}, {}
local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"; remotes.Parent = ReplicatedStorage
local request = remotes:FindFirstChild("MissionBoardRequest") or Instance.new("RemoteFunction")
request.Name = "MissionBoardRequest"; request.Parent = remotes
local opened = remotes:FindFirstChild("OpenMissionBoard") or Instance.new("RemoteEvent")
opened.Name = "OpenMissionBoard"; opened.Parent = remotes

local byId = {}
for _, mission in ipairs(Catalog) do byId[mission.id] = mission end

local function hasCharacter(player)
 local profile = PlayerDataService.GetProfile(player)
 return profile ~= nil and profile.progression ~= nil
  and profile.progression.factionId ~= "UNAFFILIATED"
  and profile.progression.careerId ~= nil
end

local function boardFor(player)
 local active = activeByPlayer[player] or {}
 local set, result = {}, {ok=true,missions={},activeCount=#active,maxActive=MAX_ACTIVE}
 for _, id in ipairs(active) do set[id] = true end
 for _, mission in ipairs(Catalog) do
  table.insert(result.missions, {
   id=mission.id,title=mission.title,issuer=mission.issuer,description=mission.description,
   objective=mission.objective,reward=mission.reward,difficulty=mission.difficulty,
   status=set[mission.id] and "Accepted" or "Available",
  })
 end
 return result
end

request.OnServerInvoke = function(player, action, missionId)
 local now = os.clock()
 if action ~= "Get" then
  if lastRequest[player] and now-lastRequest[player] < REQUEST_COOLDOWN then
   return {ok=false,error="Please wait before changing your contracts again."}
  end
  lastRequest[player] = now
 end
 if not hasCharacter(player) then return {ok=false,error="Create your character before accepting contracts."} end
 if action == "Get" then return boardFor(player) end
 if typeof(missionId) ~= "string" or not byId[missionId] then return {ok=false,error="That contract is not available."} end
 local active = activeByPlayer[player] or {}
 activeByPlayer[player] = active
 local index
 for i,id in ipairs(active) do if id == missionId then index=i break end end
 if action == "Accept" then
  if index then return {ok=false,error="You have already accepted this contract."} end
  if #active >= MAX_ACTIVE then return {ok=false,error="You have reached the active contract limit."} end
  table.insert(active,missionId)
  return boardFor(player)
 elseif action == "Abandon" then
  if not index then return {ok=false,error="That contract is not active."} end
  table.remove(active,index)
  return boardFor(player)
 end
 return {ok=false,error="Unknown contract action."}
end

local hub = Workspace:FindFirstChild("OGMM_StarterHub")
local terminal = hub and hub:FindFirstChild("MissionTerminal")
local prompt = terminal and terminal:FindFirstChildWhichIsA("ProximityPrompt",true)
if prompt then
 prompt.Triggered:Connect(function(player)
  if hasCharacter(player) then opened:FireClient(player) end
 end)
else
 warn("[OGMM] Mission terminal prompt missing; verify the starter hub builder has been run.")
end

Players.PlayerRemoving:Connect(function(player)
 activeByPlayer[player]=nil
 lastRequest[player]=nil
end)
return MissionService
