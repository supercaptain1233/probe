--[[ harbor havoc probe - read only ]]
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local SS = game:GetService("ServerScriptService")
local LP = Players.LocalPlayer
local out = {}
local function w(s) table.insert(out, tostring(s)) end
local function try(label, fn)
 local ok, res = pcall(fn)
 if ok then
  if res ~= nil then w(label .. " = " .. tostring(res)) end
 else
  w(label .. " ! " .. tostring(res))
 end
end
w("=== GAME ===")
try("PlaceId", function() return game.PlaceId end)
try("PlaceVersion", function() return game.PlaceVersion end)
try("JobId", function() return game.JobId end)
try("Name", function() return game.Name end)
try("Players", function() return #Players:GetPlayers() end)
try("MyName", function() return LP.Name end)
try("MyUserId", function() return LP.UserId end)
w("")
w("=== CURRENCY (leaderstats) ===")
try("leaderstats", function()
 local ls = LP:FindFirstChild("leaderstats")
 if not ls then return "none" end
 for _, d in ipairs(ls:GetChildren()) do
  w("  " .. d.ClassName .. " : " .. d.Name .. " = " .. tostring(d.Value))
 end
 return "listed"
end)
w("")
w("=== CURRENCY VALUE SCAN ===")
try("currency", function()
 local keys = {
  "coin", "cash", "money", "gold", "doubloon", "pearl", "crate",
  "cargo", "gem", "token", "buck", "score", "point", "xp", "level",
  "upgrade", "fish", "treasure", "reward", "bank",
 }
 local n = 0
 for _, root in ipairs({ RS, WS, LP }) do
  for _, d in ipairs(root:GetDescendants()) do
   if d:IsA("IntValue") or d:IsA("NumberValue") or d:IsA("StringValue") then
    local low = string.lower(d.Name)
    for _, k in ipairs(keys) do
     if string.find(low, k, 1, true) then
      w("  " .. d:GetFullName() .. " = " .. tostring(d.Value))
      n = n + 1
      break
     end
    end
    if n > 80 then break end
   end
  end
  if n > 80 then break end
 end
 return n .. " found"
end)
w("")
w("=== ATTRIBUTES ON ME ===")
try("attrs", function()
 local n = 0
 for k, v in pairs(LP:GetAttributes()) do
  w("  " .. k .. " = " .. tostring(v))
  n = n + 1
 end
 return n
end)
w("")
w("=== BOATS / VEHICLES ===")
try("boats", function()
 local n = 0
 for _, d in ipairs(WS:GetDescendants()) do
  if d:IsA("Model") then
   local low = string.lower(d.Name)
   if string.find(low, "boat", 1, true) or string.find(low, "ship", 1, true) or string.find(low, "sail", 1, true) or string.find(low, "vessel", 1, true) then
    w("  model : " .. d:GetFullName())
    n = n + 1
    if n > 40 then break end
   end
  end
 end
 return n
end)
w("")
w("=== PROMPTS AND CLICKERS ===")
try("prompts", function()
 local n = 0
 for _, d in ipairs(WS:GetDescendants()) do
  if d:IsA("ProximityPrompt") then
   w("  prompt : " .. d:GetFullName() .. " act=" .. tostring(d.ActionText))
   n = n + 1
   if n > 50 then break end
  elseif d:IsA("ClickDetector") then
   w("  click : " .. d:GetFullName())
   n = n + 1
   if n > 50 then break end
  end
 end
 return n
end)
w("")
w("=== REMOTES IN REPLICATEDSTORAGE ===")
try("rs remotes", function()
 local n = 0
 for _, d in ipairs(RS:GetDescendants()) do
  if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
   w("  " .. d.ClassName .. " : " .. d:GetFullName())
   n = n + 1
   if n > 200 then w("  ...cut"); break end
  end
 end
 return n
end)
w("")
w("=== REMOTES IN WORKSPACE ===")
try("ws remotes", function()
 local n = 0
 for _, d in ipairs(WS:GetDescendants()) do
  if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
   w("  " .. d.ClassName .. " : " .. d:GetFullName())
   n = n + 1
   if n > 100 then w("  ...cut"); break end
 end
 end
 return n
end)
w("")
w("=== RS CHILDREN ===")
try("rs kids", function()
 for _, d in ipairs(RS:GetChildren()) do
  w("  " .. d.ClassName .. " : " .. d.Name)
 end
 return "listed"
end)
w("")
w("=== TOOLS ===")
try("tools", function()
 local n = 0
 for _, root in ipairs({ RS, game:GetService("StarterPack") }) do
  for _, d in ipairs(root:GetDescendants()) do
   if d:IsA("Tool") then
    w("  tool : " .. d:GetFullName())
    n = n + 1
   end
  end
 end
 return n
end)
w("")
w("=== MY CHARACTER ===")
try("char", function()
 local ch = LP.Character
 if not ch then return "none" end
 for _, d in ipairs(ch:GetChildren()) do
  w("  " .. d.ClassName .. " : " .. d.Name)
 end
 return "listed"
end)
w("")
w("=== WORKSPACE CLASS SUMMARY ===")
try("classes", function()
 local tally = {}
 for _, d in ipairs(WS:GetDescendants()) do
  tally[d.ClassName] = (tally[d.ClassName] or 0) + 1
 end
 local keys = {}
 for k in pairs(tally) do table.insert(keys, k) end
 table.sort(keys)
 for _, k in ipairs(keys) do
  w("  " .. k .. " x" .. tally[k])
 end
 return #keys .. " classes"
end)
w("")
w("=== SS SCRIPTS ===")
try("ss", function()
 local n = 0
 for _, d in ipairs(SS:GetDescendants()) do
  if d:IsA("Script") then
   w("  script : " .. d.Name)
   n = n + 1
   if n > 80 then break end
  end
 end
 return n
end)
local gui = Instance.new("ScreenGui")
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
gui.ResetOnSpawn = false
local f = Instance.new("Frame")
f.Size = UDim2.new(0, 340, 0, 430)
f.Position = UDim2.new(0, 10, 0, 60)
f.BackgroundColor3 = Color3.fromRGB(10, 11, 14)
f.BorderSizePixel = 0
f.Parent = gui
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 10)
c.Parent = f
local top = Instance.new("TextLabel")
top.Size = UDim2.new(1, -70, 0, 26)
top.Position = UDim2.new(0, 6, 0, 4)
top.BackgroundTransparency = 1
top.Text = "HARBOR PROBE  " .. tostring(#out)
top.TextColor3 = Color3.fromRGB(120, 220, 255)
top.Font = Enum.Font.Code
top.TextSize = 13
top.TextXAlignment = Enum.TextXAlignment.Left
top.Parent = f
local copy = Instance.new("TextButton")
copy.Size = UDim2.new(0, 54, 0, 20)
copy.Position = UDim2.new(1, -60, 0, 6)
copy.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
copy.BorderSizePixel = 0
copy.Text = "copy"
copy.TextColor3 = Color3.fromRGB(220, 220, 230)
copy.TextSize = 11
copy.Font = Enum.Font.GothamBold
copy.Parent = f
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 6)
cc.Parent = copy
local box = Instance.new("ScrollingFrame")
box.Size = UDim2.new(1, -10, 1, -34)
box.Position = UDim2.new(0, 5, 0, 30)
box.BackgroundTransparency = 1
box.BorderSizePixel = 0
box.ScrollBarThickness = 3
box.CanvasSize = UDim2.new(0, 0, 0, 0)
box.AutomaticCanvasSize = Enum.AutomaticSize.Y
box.Parent = f
local text = Instance.new("TextLabel")
text.Size = UDim2.new(1, 0, 0, 0)
text.AutomaticSize = Enum.AutomaticSize.Y
text.BackgroundTransparency = 1
text.Text = table.concat(out, "\n")
text.TextColor3 = Color3.fromRGB(210, 215, 222)
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextYAlignment = Enum.TextYAlignment.Top
text.Font = Enum.Font.Code
text.TextSize = 10
text.TextWrapped = true
text.Parent = box
copy.MouseButton1Click:Connect(function()
 pcall(function() if setclipboard then setclipboard(table.concat(out, "\n")) end end)
 copy.Text = "copied"
end)
print(table.concat(out, "\n"))
