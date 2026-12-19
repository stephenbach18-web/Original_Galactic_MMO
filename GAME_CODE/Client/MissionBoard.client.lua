-- Original Galactic MMO — contract board client UI.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local request = remotes:WaitForChild("MissionBoardRequest")
local opened = remotes:WaitForChild("OpenMissionBoard")

local gui = Instance.new("ScreenGui")
gui.Name="OGMM_MissionBoard"; gui.ResetOnSpawn=false; gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(0.5,0.5); panel.Position=UDim2.fromScale(0.5,0.5)
panel.Size=UDim2.fromOffset(620,460); panel.BackgroundColor3=Color3.fromRGB(13,24,35)
panel.BorderSizePixel=0; panel.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,12); corner.Parent=panel
local title=Instance.new("TextLabel")
title.Position=UDim2.fromOffset(20,8); title.Size=UDim2.new(1,-70,0,48)
title.BackgroundTransparency=1; title.Text="CONTRACT NETWORK"; title.TextColor3=Color3.fromRGB(125,220,245)
title.Font=Enum.Font.GothamBold; title.TextSize=22; title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=panel
local close=Instance.new("TextButton")
close.Position=UDim2.new(1,-50,0,12); close.Size=UDim2.fromOffset(38,34); close.Text="X"
close.Font=Enum.Font.GothamBold; close.TextSize=16; close.TextColor3=Color3.new(1,1,1)
close.BackgroundColor3=Color3.fromRGB(95,48,55); close.Parent=panel
close.Activated:Connect(function() gui.Enabled=false end)
local status=Instance.new("TextLabel")
status.Position=UDim2.fromOffset(20,54); status.Size=UDim2.new(1,-40,0,28)
status.BackgroundTransparency=1; status.Text="Connecting..."; status.TextColor3=Color3.fromRGB(180,195,205)
status.Font=Enum.Font.Gotham; status.TextSize=13; status.TextXAlignment=Enum.TextXAlignment.Left; status.Parent=panel
local list=Instance.new("ScrollingFrame")
list.Position=UDim2.fromOffset(20,88); list.Size=UDim2.new(1,-40,1,-108)
list.BackgroundTransparency=1; list.BorderSizePixel=0; list.ScrollBarThickness=6
list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.Parent=panel
local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,10); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=list

local function refresh()
 status.Text="Loading contracts..."
 local ok,data=pcall(function() return request:InvokeServer("Get") end)
 if not ok or typeof(data)~="table" or not data.ok then
  status.Text=(typeof(data)=="table" and data.error) or "Unable to contact the contract network."
  return
 end
 for _,child in ipairs(list:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
 status.Text=string.format("Active contracts: %d / %d  •  Progress and rewards are not active yet",data.activeCount,data.maxActive)
 for index,mission in ipairs(data.missions) do
  local card=Instance.new("Frame"); card.LayoutOrder=index; card.Size=UDim2.new(1,-8,0,126)
  card.BackgroundColor3=Color3.fromRGB(25,42,56); card.BorderSizePixel=0; card.Parent=list
  local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(0,8); cc.Parent=card
  local heading=Instance.new("TextLabel"); heading.Position=UDim2.fromOffset(12,8)
  heading.Size=UDim2.new(1,-150,0,24); heading.BackgroundTransparency=1
  heading.Text=mission.title.."  •  "..mission.difficulty; heading.TextColor3=Color3.fromRGB(225,240,247)
  heading.Font=Enum.Font.GothamBold; heading.TextSize=15; heading.TextXAlignment=Enum.TextXAlignment.Left; heading.Parent=card
  local detail=Instance.new("TextLabel"); detail.Position=UDim2.fromOffset(12,34)
  detail.Size=UDim2.new(1,-150,0,80); detail.BackgroundTransparency=1
  detail.Text=mission.issuer.."\n"..mission.description.."\nObjective: "..mission.objective.."\n"..mission.reward
  detail.TextColor3=Color3.fromRGB(175,195,207); detail.Font=Enum.Font.Gotham; detail.TextSize=12
  detail.TextWrapped=true; detail.TextXAlignment=Enum.TextXAlignment.Left; detail.TextYAlignment=Enum.TextYAlignment.Top; detail.Parent=card
  local button=Instance.new("TextButton"); button.AnchorPoint=Vector2.new(1,0.5)
  button.Position=UDim2.new(1,-12,0.5,0); button.Size=UDim2.fromOffset(112,36)
  button.BackgroundColor3=mission.status=="Accepted" and Color3.fromRGB(105,65,65) or Color3.fromRGB(35,135,155)
  button.Text=mission.status=="Accepted" and "ABANDON" or "ACCEPT"; button.TextColor3=Color3.new(1,1,1)
  button.Font=Enum.Font.GothamBold; button.TextSize=12; button.Parent=card
  button.Activated:Connect(function()
   button.Active=false
   local action=mission.status=="Accepted" and "Abandon" or "Accept"
   local callOk,result=pcall(function() return request:InvokeServer(action,mission.id) end)
   if callOk and typeof(result)=="table" and result.ok then refresh()
   else status.Text=(typeof(result)=="table" and result.error) or "Request failed. Try again."; button.Active=true end
  end)
 end
end
opened.OnClientEvent:Connect(function() gui.Enabled=true; refresh() end)
