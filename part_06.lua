                    for player, connections in pairs(player_monitor_connections) do
                        for _, conn in pairs(connections) do
                            if conn and conn.Connected then
                                conn:Disconnect()
                            end
                        end
                    end
                    table.clear(player_monitor_connections)
                end

                if playerLabels then
                    for label, player in pairs(playerLabels) do
                        pcall(function()
                            local spbButton = FindFirstChild(label, "SPB")
                            if spbButton then
                                spbButton:Destroy()
                            end

                            if player then
                                local hasMaxEdict = player:GetAttribute("MaxEdict") == true
                                local hasLeaderstat = is_khei and FindFirstChild(player, "leaderstats") and FindFirstChild(player.leaderstats, "MaxEdict") and player.leaderstats.MaxEdict.Value == true

                                label.TextColor3 = (hasMaxEdict or hasLeaderstat) and Color3.fromRGB(255, 214, 81) or Color3.new(1, 1, 1)
                            end
                        end)
                    end
                    table.clear(playerLabels)
                end

                pcall(function() collectgarbage("collect") end)
            end)
        end
    
        do
            utility:Connection(uis.WindowFocused, function() 
                cheat_client.window_active = true
            end)
        
            utility:Connection(uis.WindowFocusReleased, function() 
                cheat_client.window_active = false
            end)
        end
    
        do
            local notification_connection = nil
            local last_check = 0
            local check_interval = 1

            local function start_notification_updater()
                if notification_connection then return end

                notification_connection = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    if #shared.notifications == 0 then
                        if notification_connection then
                            notification_connection:Disconnect()
                            notification_connection = nil
                        end
                        return
                    end

                    local count = #shared.notifications
                    local removed_first = false

                    for i = 1, count do
                        local current_tick = tick()
                        local notification = shared.notifications[i]
                        if notification then
                            if current_tick - notification.start_tick > notification.lifetime then
                                task.spawn(notification.destruct, notification)
                                table.remove(shared.notifications, i)
                            elseif count > 35 and not removed_first then
                                removed_first = true
                                local first = table.remove(shared.notifications, 1)
                                task.spawn(first.destruct, first)
                            else
                                local previous_notification = shared.notifications[i - 1]
                                local basePosition
                                if previous_notification then
                                    basePosition = Vector2.new(16, previous_notification.drawings.main_text.Position.y + previous_notification.drawings.main_text.TextBounds.y + 1)
                                else
                                    basePosition = Vector2.new(16, 40)
                                end

                                notification.drawings.shadow_text.Position = basePosition + Vector2.new(1, 1)
                                notification.drawings.main_text.Position = basePosition
                                notification.drawings.shadow_text.Visible = true
                                notification.drawings.main_text.Visible = true
                            end
                        end
                    end
                end))
            end

            utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                local current_time = tick()
                if current_time - last_check >= check_interval then
                    last_check = current_time
                    if shared.notifications and #shared.notifications > 0 and not notification_connection then
                        start_notification_updater()
                    end
                end
            end))

            if shared.notifications and #shared.notifications > 0 then
                start_notification_updater()
            end
        end
    
        do
            local function is_moderator_check(player)
                if cheat_client and cheat_client.mod_list and table.find(cheat_client.mod_list, player.UserId) then
                    return true
                end

                local success, isInGroup = pcall(function()
                    return player:IsInGroup(4556484)
                end)

                if success and isInGroup then
                    return true
                end

                return false
            end

            utility:Connection(plrs.PlayerAdded, function(player)
                if is_moderator_check(player) then
                    if Toggles and Toggles.auto_panic and Toggles.auto_panic.Value and
                       Options and Options.auto_panic_options and Options.auto_panic_options.Value and
                       Options.auto_panic_options.Value["Unload on mod join"] then
                        utility:plain_webhook(string.format("**AUTO PANIC** Unloading because a moderator joined - %s (%s)", player.Name, player.UserId))
                        task.wait(0.05)
                        utility:Unload()
                    end
                end
            end)
        end

        do
            local detected_illusionists = {}

            local function handle_illusionist(player)
                if detected_illusionists[player.UserId] then return end
                detected_illusionists[player.UserId] = true

                if (library ~= nil and library.Notify) then
                    utility:sound("rbxassetid://2865227039",2)
                    library:Notify({
                        Title = "⚠️ ILLUSIONIST DETECTED",
                        Description = cheat_client:get_name(player).." ["..player.Name.."] is an illusionist",
                        Time = 10
                    })
                end

                if Toggles and Toggles.auto_panic and Toggles.auto_panic.Value and
                   Options and Options.auto_panic_options and Options.auto_panic_options.Value and
                   Options.auto_panic_options.Value["Unload on Illusionist join"] then
                    utility:plain_webhook(string.format("**AUTO PANIC** Unloading because an Illusionist joined - %s (%s)", player.Name, player.UserId))
                    task.wait(0.05)
                    utility:Unload()
                end
            end

            local function setup_illu_player(player)
                if player == plr then return end

                local function check_and_handle(character)
                    local backpack = FindFirstChild(player, "Backpack")
                    if not backpack then return false end
                    local observe_tool = FindFirstChild(backpack, "Observe") or (character and FindFirstChild(character, "Observe"))
                    if observe_tool then
                        handle_illusionist(player)
                        return true
                    end
                    return false
                end

                local function setup_backpack_listener()
                    local backpack = FindFirstChild(player, "Backpack")
                    if not backpack then return end
                    if detected_illusionists[player.UserId] then return end

                    if shared and shared.is_unloading then return end
                    if not utility or not utility.Connection then return end

                    local waiting_connection
                    waiting_connection = utility:Connection(backpack.ChildAdded, function(child)
                        if child.Name == "Observe" then
                            handle_illusionist(player)
                            if waiting_connection then
                                waiting_connection:Disconnect()
                                waiting_connection = nil
                            end
                        end
                    end)
                end

                task.spawn(function()
                    local backpack = FindFirstChild(player, "Backpack")
                    if not backpack then
                        backpack = player:WaitForChild("Backpack", 10)
                    end
                    if not backpack then return end

                    if player.Character then
                        if not check_and_handle(player.Character) then
                            setup_backpack_listener()
                        end
                    else
                        setup_backpack_listener()
                    end
                end)

                utility:Connection(player.CharacterAdded, function(character)
                    task.wait(0.5)
                    detected_illusionists[player.UserId] = nil
                    if not check_and_handle(character) then
                        setup_backpack_listener()
                    end
                end)
            end

            for _, player in next, plrs:GetPlayers() do
                setup_illu_player(player)
            end

            utility:Connection(plrs.PlayerAdded, setup_illu_player)

            utility:Connection(plrs.PlayerRemoving, function(player)
                detected_illusionists[player.UserId] = nil
            end)
        end
        
        do
            utility:Connection(plrs.PlayerRemoving, function(player)
                if player.Character and cs:HasTag(player.Character,'Danger') then
                    if (library ~= nil and library.Notify) then
                        library:Notify(cheat_client:get_name(player).." ["..player.Name.."] combat logged, what a retard LOL", Color3.fromRGB(5,139,252))
                    end
                end
            end)
        end
        

        do
            utility:Connection(plrs.PlayerAdded, function(player)
                task.spawn(cheat_client.detect_mod, cheat_client, player)

                if player.Character then
                    task.spawn(cheat_client.detect_specs, cheat_client, player)
                end

                utility:Connection(player.CharacterAdded, function(character)
                    task.wait(1)
                    if not cheat_client or not cheat_client.detect_specs then return end
                    if shared and shared.is_unloading then return end
                    task.spawn(cheat_client.detect_specs, cheat_client, player)
                end)
            end)
        end

        do
            local function readCSG(union)
                local result = gethiddenproperty(union, "PhysicalConfigData")
                local unionData
                
                if type(result) == "table" and #result >= 2 then
                    unionData = result[2]
                else
                    unionData = select(2, pcall(function() return gethiddenproperty(union, "PhysicalConfigData") end))
                    
                    if type(unionData) ~= "string" then
                        warn("DEBUG - PhysicalConfigData type:", type(result))
                        
                        for _, prop in pairs({"BinaryData", "MeshData", "RawData", "ConfigData"}) do
                            local success, data = pcall(function() return gethiddenproperty(union, prop) end)
                            if success and type(data) == "string" and #data > 100 then
                                warn("Found usable data in property:", prop)
                                unionData = data
                                break
                            end
                        end
                        
                        if type(unionData) ~= "string" then
                            warn("WARNING: Could not get valid CSG data. Captcha bypass may fail.")
                            return {}
                        end
                    end
                end
                
                local unionDataStream = tostring(unionData)
                if type(unionDataStream) ~= "string" then
                    warn("ERROR: Failed to convert union data to string")
                    return {}
                end

                local function readByte(n)
                    if #unionDataStream < n then
                        return ""
                    end
                    local returnData = unionDataStream:sub(1, n)
                    unionDataStream = unionDataStream:sub(n+1, #unionDataStream)
                    return returnData
                end;

                readByte(51);

                local points = {};

                while #unionDataStream > 0 do
                    readByte(20)
                    readByte(20)

                    local vertSize = string.unpack('ii', readByte(8));

                    for i = 1, (vertSize/3) do
                        local x, y, z = string.unpack('fff', readByte(12))
                        points[#points + 1] = union.CFrame:ToWorldSpace(CFrame.new(x, y, z)).Position;
                    end;

                    local faceSize = string.unpack('I', readByte(4));
                    readByte(faceSize * 4);
                end;

                return points;
            end;

            function solveCaptcha(union)
                local worldModel = Instance.new('WorldModel');
                worldModel.Parent = cg;

                local newUnion = union:Clone()
                newUnion.Parent = worldModel;

                local cameraCFrame = gethiddenproperty(union.Parent, "CameraCFrame");
                local points = readCSG(union);

                local rangePart = Instance.new('Part');
                rangePart.Parent = worldModel;
                rangePart.CFrame = cameraCFrame:ToWorldSpace(CFrame.new(-8, 0, 0))
                rangePart.Size = Vector3.new(1, 100, 100);

                local model = Instance.new('Model', worldModel);
                local baseModel = Instance.new('Model', worldModel);

                baseModel.Name = 'Base';
                model.Name = 'Final';

                for i, v in next, points do
                    local part = Instance.new('Part', baseModel);
                    part.CFrame = CFrame.new(v);
                    part.Size = Vector3.new(0.1, 0.1, 0.1);
                end;

                local seen = false;
                for i = 0, 100 do
                    rangePart.CFrame = rangePart.CFrame * CFrame.new(1, 0, 0)

                    local overlapParams = OverlapParams.new();
                    overlapParams.FilterType = Enum.RaycastFilterType.Whitelist;
                    overlapParams.FilterDescendantsInstances = {baseModel};

                    local bob = worldModel:GetPartsInPart(rangePart, overlapParams);
                    if(seen and #bob <= 0) then break end;

                    for i, v in next, bob do
                        seen = true;

                        local new = v:Clone();

                        new.Parent = model;
                        new.CFrame = CFrame.new(new.Position);
                    end;
                end;

                for i, v in next, model:GetChildren() do
                    v.CFrame = v.CFrame * CFrame.Angles(0, math.rad(union.Orientation.Y), 0);
                end;

                local shorter, found = math.huge, '';
                local result = model:GetExtentsSize();

                local values = {
                    ['Arocknid'] = Vector3.new(11.963972091675, 6.2284870147705, 12.341609954834),
                    ['Howler'] = Vector3.new(2.904595375061, 7.5143890380859, 6.4855442047119),
                    ['Evil Eye'] = Vector3.new(6.7253036499023, 6.2872190475464, 11.757738113403),
                    ['Zombie Scroom'] = Vector3.new(4.71413230896, 4.400146484375, 4.7931442260742),
                    ['Golem'] = Vector3.new(17.123439788818, 21.224365234375, 6.9429664611816),
                };

                for i, v in next, values do
                    if((result - v).Magnitude < shorter) then
                        found = i;
                        shorter = (result - v).Magnitude;
                    end;
                end;

                worldModel:Destroy();
                worldModel = nil;

                return found;
            end

            local time_elapsed = 0
            local playerDays = 0

            local function no_kick()
                if Toggles and Toggles.no_kick and Toggles.no_kick.Value then
                    return true
                end
                return false
            end
            
            local function kickPlayer(message)
                if cs:HasTag(plr.Character, "Danger") then
                    repeat task.wait() until not cs:HasTag(plr.Character, "Danger")
                end

                utility:plain_webhook(message)
                rps.Requests.ReturnToMenu:InvokeServer()
                plr:Kick(message)
                utility:Unload()
            end

            local function Get(value)
                local success, result = pcall(function()
                    return rps.Requests.Get:InvokeServer(utf8.char(65532) .. "\240\159\152\131", value)[value]
                end)
                return success and result or nil
            end

            local function check_silver()
                local silver = Get("Silver")

                if not silver then
                    return true
                end

                local has_enough = silver >= 250
                if not has_enough and no_kick() then
                    utility:plain_webhook(string.format("@here %s (%s) tried gacha without enough silver (250 needed, has %d)", plr.Name, plr.UserId, silver))
                    return true
                end

                return has_enough
            end

            local function gacha()
                if not (Toggles and Toggles.day_farm and Toggles.day_farm.Value) and plr.Name ~= "Tharxifen" then return false end
                if not plr.Character then return end

                local npc = FindFirstChild(workspace.NPCs, "Xenyari")
                local npcHead = FindFirstChild(npc, "Head")
                local clickDetector = FindFirstChildWhichIsA(npc, "ClickDetector")
                
                if not workspace.NPCs or not FindFirstChild(workspace.NPCs, "Xenyari") or 
                not FindFirstChild(workspace.NPCs.Xenyari, "Head") or
                not FindFirstChildWhichIsA(workspace.NPCs.Xenyari, "ClickDetector") then
                    return false
                end

                local distanceFromNPC = plr:DistanceFromCharacter(npcHead.Position)
                if distanceFromNPC > 20 then
                    return false
                end

                if not check_silver() then
                    kickPlayer(string.format("%s (%s) tried gacha without enough silver (250 needed)", plr.Name, plr.UserId))
                    return false
                end
                
                if not playerDays then
                    playerDays = utility:getPlayerDays() or 0
                    if not playerDays then
                        repeat
                            playerDays = utility:getPlayerDays()
                            task.wait(0.1)
                        until playerDays
                    end
                end
                
                if dialogue_remote then
                    local dialogConnection
                    dialogConnection = utility:Connection(dialogue_remote.OnClientEvent, function(dialogData)
                        task.wait(1)
                        
                        if not dialogData.choices then
                            dialogue_remote:FireServer({exit = true})
                            task.wait(1)
                            dialogConnection:Disconnect()
                        else
                            dialogue_remote:FireServer({choice = dialogData.choices[1]})
                        end
                    end)
                end

                repeat
                    fireclickdetector(clickDetector)
                task.wait(0.25);
                until FindFirstChild(plr.PlayerGui, 'CaptchaLoad') or FindFirstChild(plr.PlayerGui, 'Captcha');
                
                repeat task.wait(0.05) until FindFirstChild(plr.PlayerGui, 'Captcha');
                repeat
                    local captchaGUI = FindFirstChild(plr.PlayerGui, 'Captcha');
                    local choices = captchaGUI and captchaGUI.MainFrame.Options:GetChildren();
                    local union = captchaGUI and captchaGUI.MainFrame.Viewport.Union;

                    utility:random_wait(true);

                    if(choices and union) then
                        local captchaAnswer = solveCaptcha(union);

                        for i, v in next, choices do
                            if(v.Name == captchaAnswer) then
                                local objVector = v.AbsolutePosition;
                                vim:SendMouseButtonEvent(objVector.X + 65, objVector.Y + 65, 0, true, game, 0);
                                utility:random_wait(true);
                                vim:SendMouseButtonEvent(objVector.X + 65, objVector.Y + 65, 0, false, game, 0);
                                break
                            end
                        end
                    end

                    task.wait(1);
                until not FindFirstChild(plr.PlayerGui, 'Captcha');
                
                return true
            end

            local function day_goal()
                local day_goal_value = (Options and Options.day_goal and Options.day_goal.Value) or "1"
                local day_goal = tonumber(day_goal_value) or 1

                if playerDays >= day_goal then
                    if Toggles and Toggles.day_goal_kick and Toggles.day_goal_kick.Value then
                        if no_kick() then
                            utility:plain_webhook(string.format("@here %s (%s) reached day goal: %d (no_kick enabled, not kicking)", plr.Name, plr.UserId, playerDays))
                        else
                            kickPlayer(string.format("%s reached day goal: %d", plr.Name, plr.UserId, playerDays))
                        end
                    end
                    return true
                end
                return false
            end

            utility:Connection(rps.Requests.DaysSurvivedChanged.OnClientEvent, function(days)
                if not (Toggles and Toggles.day_farm and Toggles.day_farm.Value) then return end
                
                playerDays = days
                utility:sound("rbxassetid://6729922069",4)
                utility:plain_webhook(plr.Name .. " is now at " .. playerDays .. " days")

                if day_goal() then
                    return
                end
                
                if gacha() then
                    warn("Successfully interacted with Xenyari!")
                else
                    warn("Not near Xenyari, continuing with normal day farm")
                end
            end)
        end
    
        do
            local function get_inventory_value()
                local inventory_value = 0

                if not plr:FindFirstChild("Backpack") then return 0 end
                local backpack_children = plr.Backpack:GetChildren()

                for index = 1, #backpack_children do
                    local backpack_child = backpack_children[index]
                    local silver_value = FindFirstChild(backpack_child, "SilverValue")

                    if silver_value then
                        inventory_value = inventory_value + silver_value.Value
                    end
                end
                
                return inventory_value
            end 
    
            local time_elapsed = 0
            utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                time_elapsed += delta_time
                if time_elapsed >= 1 then
                    time_elapsed = 0
                    if Labels and Labels.InventoryValue then
                        Labels.InventoryValue:SetText("Inventory Value: " .. get_inventory_value())
                    end
                end
            end))
        end

        do
            if game.PlaceId == 5208655184 then
                local function last_looted(where)
                    if where == "cr" then
                        return math.floor((os.time() - WaitForChild(workspace, "MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("CastleRockSnake"):WaitForChild("LastSpawned").Value) / 60).."m"
                    elseif where == "deepsunken" then
                            return math.floor((os.time() - WaitForChild(workspace, "MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("evileye2"):WaitForChild("LastSpawned").Value) / 60).."m"
                    elseif where == "crypt" then
                        return math.floor((os.time() - WaitForChild(workspace, "MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("CryptTrigger"):WaitForChild("LastSpawned").Value) / 60).."m"
                    elseif where == "temple" then
                        return math.floor((os.time() - WaitForChild(workspace, "MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("MazeSnakes"):WaitForChild("LastSpawned").Value) / 60).."m"
                    end
                end

                local time_elapsed_cr = 0
                utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                    time_elapsed_cr += delta_time
                    if time_elapsed_cr >= 1 then
                        time_elapsed_cr = 0
                        if Labels and Labels.CrLastLooted then
                            Labels.CrLastLooted:SetText("Castle Rock: " .. last_looted("cr"))
                        end
                        if Labels and Labels.TempleLastLooted then
                            Labels.TempleLastLooted:SetText("Temple of Fire: " .. last_looted("temple"))
                        end
                        if Labels and Labels.DeepLastLooted then
                            Labels.DeepLastLooted:SetText("Deep Sunken: " .. last_looted("deepsunken"))
                        end
                        if Labels and Labels.CryptLastLooted then
                            Labels.CryptLastLooted:SetText("Crypt of Kings: " .. last_looted("crypt"))
                        end
                    end
                end))
            elseif game.PlaceId == 3541987450 then
                local time_elapsed_blessings = 0
                utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                    time_elapsed_blessings += delta_time
                    if time_elapsed_blessings >= 1 then
                        time_elapsed_blessings = 0
                        if Labels and Labels.PlayerBlessings and plr.Character then
                            local blessings_folder = FindFirstChild(plr.Character, "Blessings")
                            if blessings_folder then
                                local blessing_names = {}
                                for _, blessing in pairs(blessings_folder:GetChildren()) do
                                    table.insert(blessing_names, blessing.Name)
                                end
                                if #blessing_names > 0 then
                                    Labels.PlayerBlessings:SetText("Blessings:\n" .. table.concat(blessing_names, "\n"))
                                else
                                    Labels.PlayerBlessings:SetText("Blessings: None")
                                end
                            else
                                Labels.PlayerBlessings:SetText("Blessings: None")
                            end
                        end
                    end
                end))
            end
        end
    
        do
            local function update_count()
                if Labels and Labels.PlrsServer then
                    Labels.PlrsServer:SetText("Players: " .. #plrs:GetPlayers())
                end
            end

            task.spawn(function()
                while shared and not shared.is_unloading and cheat_client do
                    update_count()
                    task.wait(1)
                end
            end)

            utility:Connection(plrs.PlayerAdded, update_count)
            utility:Connection(plrs.PlayerRemoving, update_count)
        end
        
        do
            local is_updating_ambient = false
            utility:Connection(lit:GetPropertyChangedSignal("Ambient"), function()
                if is_updating_ambient then return end
                is_updating_ambient = true

                if Toggles and Toggles.fullbright and Toggles.fullbright.Value then
                    local brightness_multiplier = (cheat_client.config.brightness_level or 80) / 100
                    local color = Color3.new(brightness_multiplier, brightness_multiplier, brightness_multiplier)
                    lit.Ambient = color
                    lit.OutdoorAmbient = color
                else
                    cheat_client:restore_ambience()
                end

                task.defer(function() is_updating_ambient = false end)
            end)

            local is_updating_brightness = false
            utility:Connection(lit:GetPropertyChangedSignal("Brightness"), function()
                if is_updating_brightness then return end
                is_updating_brightness = true

                if Toggles and Toggles.fullbright and Toggles.fullbright.Value then
                    local brightness_multiplier = (cheat_client.config.brightness_level or 80) / 100
                    local target_brightness = 1 + (brightness_multiplier * 2)

                    if lit.Brightness ~= target_brightness then
                        lit.Brightness = target_brightness
                    end
                end

                task.defer(function() is_updating_brightness = false end)
            end)

            local is_updating_fog = false
            utility:Connection(lit:GetPropertyChangedSignal("FogEnd"), function()
                if is_updating_fog then return end
                is_updating_fog = true

                if Toggles and Toggles.no_fog and Toggles.no_fog.Value then
                    lit.FogColor = Color3.fromRGB(254, 254, 254)
                    lit.FogEnd = 100000
                    lit.FogStart = 50
                else
                    cheat_client:restore_ambience()
                end

                task.defer(function() is_updating_fog = false end)
            end)

            local is_updating_fog_start = false
            utility:Connection(lit:GetPropertyChangedSignal("FogStart"), function()
                if is_updating_fog_start then return end
                is_updating_fog_start = true

                if Toggles and Toggles.no_fog and Toggles.no_fog.Value then
                    if lit.FogStart ~= 50 then
                        lit.FogStart = 50
                    end
                else
                    cheat_client:restore_ambience()
                end

                task.defer(function() is_updating_fog_start = false end)
            end)

            local is_updating_fog_color = false
            utility:Connection(lit:GetPropertyChangedSignal("FogColor"), function()
                if is_updating_fog_color then return end
                is_updating_fog_color = true

                if Toggles and Toggles.no_fog and Toggles.no_fog.Value then
                    local target_color = Color3.fromRGB(254, 254, 254)
                    if lit.FogColor ~= target_color then
                        lit.FogColor = target_color
                    end
                else
                    cheat_client:restore_ambience()
                end

                task.defer(function() is_updating_fog_color = false end)
            end)
        end
    
        do
            utility:Connection(lit:GetPropertyChangedSignal("ClockTime"), function()
                if Toggles and Toggles.change_time and Toggles.change_time.Value then
                    local target_time = (Options and Options.clock_time and Options.clock_time.Value) or 12
                    if lit.ClockTime ~= target_time then
                        lit.ClockTime = target_time
                    end
                end
            end)
        end


        do
            local can_mine = true
            utility:Connection(uis.InputBegan, function(input, chatcheck)
                if chatcheck then return end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                if not (shared and Toggles and Toggles.instant_mine and Toggles.instant_mine.Value) then return end
                if not (plr.Character and FindFirstChild(plr.Character, "Pickaxe")) then return end
                if not can_mine then return end

                can_mine = false
                plr.Character.Humanoid:UnequipTools()
                for _,v in pairs(plr.Backpack:GetChildren()) do
                     if v.Name == "Pickaxe" then
                        plr.Character.Humanoid:EquipTool(v)
                        for i = 1, 8 do
                            v:Activate();
                            plr.Character.Humanoid:UnequipTools()
                        end
                        plr.Character.Humanoid:EquipTool(v)
                    end
                end

                task.wait(0.05)
                can_mine = true
            end)
        end

        do
            local key_code_g = Enum.KeyCode.G

            local function getPing()
                local success, ping = pcall(function()
                    return Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping'):GetValue()
                end)
                return success and ping or 0
            end

            utility:Connection(uis.InputBegan, function(input, chatcheck)
                if chatcheck then return end
                if input.KeyCode ~= key_code_g then return end
                if not plr.Character then return end
                if not (shared and Toggles and Toggles.better_mana and Toggles.better_mana.Value) then return end
                if not mana_remote then return end

                task.spawn(function()
                    if not mana_remote or not utility then return end

                    utility:charge_mana()
                    task.wait(0.1 + ((utility and getPing() or 0) / 900))

                    repeat
                        task.wait()
                        if not utility or not mana_remote then return end
                        local character = plr.Character
                        if character and not FindFirstChild(character, "Charge") then
                            utility:charge_mana()
                            task.wait(0.1 + ((utility and getPing() or 0) / 900))
                        end
                    until not uis:IsKeyDown(key_code_g)

                    if utility and mana_remote then
                        utility:decharge_mana()
                    end
                end)
            end)
        end

do
    local better_unequip_conn = nil

    local function find_bypass_tool(removed_name)
        if not plr.Backpack then return nil end

        local target
        if removed_name == "Dagger" then
            target = "Owl Slash"
        elseif removed_name == "Rapier" then
            target = "Dagger Throw" -- Rapier now uses Dagger Throw
        else
            target = "Action Surge"
        end

        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.Name == target then
                return t
            end
        end
    end

    local function setup_better_unequip(character)
        if better_unequip_conn then
            better_unequip_conn:Disconnect()
            better_unequip_conn = nil
        end

        if not character then return end

        better_unequip_conn = utility:Connection(character.ChildRemoved, function(child)
            if not (Toggles.BetterUnequip and Toggles.BetterUnequip.Value) then return end
            if not child:IsA("Tool") then return end

            local valid_weapons = {
                ["Dagger"] = true,
                ["Sword"] = true,
                ["Rapier"] = true
            }

            if not valid_weapons[child.Name] then return end

            local char = plr.Character
            if not char then return end

            local dagger_skills = {
                ["Lethality"] = true,
                ["Triple Dagger Throw"] = true,
                ["Dagger Throw"] = true
            }

            local rapier_skills = {
                ["Elegant Slash"] = true,
                ["Needle's Eye"] = true,
                ["Dagger Throw"] = true
            }

            task.defer(function()
                local current_tool = char:FindFirstChildOfClass("Tool")

                local is_dagger_skill =
                    current_tool and child.Name == "Dagger" and dagger_skills[current_tool.Name]

                local is_rapier_skill =
                    current_tool and child.Name == "Rapier" and rapier_skills[current_tool.Name]

                -- If another random tool equipped, don't interfere
                if current_tool and not (is_dagger_skill or is_rapier_skill) then
                    return
                end

                local hum = char:FindFirstChildOfClass("Humanoid")
                if not hum then return end

                local reequip_tool_name = (is_dagger_skill or is_rapier_skill) and current_tool and current_tool.Name or nil

                local bypass = find_bypass_tool(child.Name)
                if bypass then
                    hum:EquipTool(bypass)
                    task.wait(0.04)
                end

                hum:UnequipTools()

                if reequip_tool_name then
                    task.wait(0.01)
                    for _, t in ipairs(plr.Backpack:GetChildren()) do
                        if t:IsA("Tool") and t.Name == reequip_tool_name then
                            hum:EquipTool(t)
                            break
                        end
                    end
                end
            end)
        end)
    end

    if plr.Character then
        setup_better_unequip(plr.Character)
    end

    utility:Connection(plr.CharacterAdded, setup_better_unequip)
end

        do
            local AUTO_DIALOGUE_SPEAKERS = {
                ["Doctor"] = true,
                ["Engineer"] = true,
                ["Miner John"] = true,
                ["Mysterious Stranger"] = true,
                ["Vinifera"] = true,
                ["Gary"] = true,
                ["Yeti"] = true,
                ["Inn Keeper"] = true,
                ["Fallion"] = true,
                ["Kyley"] = true,
            }
            
            local dialogConnection
            local function auto_dialogue_handler(dialogData)
                if not (Toggles and Toggles.auto_dialogue and Toggles.auto_dialogue.Value) then
                    return
                end
                
                if not plr.Character or not FindFirstChild(plr.Character, "InDialogue") then
                    return
                end
                
                local speaker = dialogData.speaker
                local msg = dialogData.msg

                if msg and msg == "_The Obelisk radiates a great power._" then
                elseif not speaker or speaker == "" or speaker:match("^%s*$") then
                    return
                elseif speaker == "..." then
                    local choices = dialogData.choices
                    if msg and msg:find("drop back to your inn") and choices and choices[1] == "Take me away." then
                    else
                        return
                    end
                elseif not AUTO_DIALOGUE_SPEAKERS[speaker] then
                    return
                end
                
                task.wait(0.1)
                
                if not dialogData.choices or #dialogData.choices == 0 then
                    if dialogue_remote then
                        dialogue_remote:FireServer({exit = true})
                    end
                else
                    if dialogue_remote then
                        dialogue_remote:FireServer({choice = dialogData.choices[1]})
                    end
                end
            end
            
            local function setupAutoDialogue()
                if not dialogue_remote then
                    return
                end
                
                if dialogConnection then
                    return
                end
                
                dialogConnection = utility:Connection(dialogue_remote.OnClientEvent, auto_dialogue_handler)
            end
            
            shared.setupAutoDialogue = setupAutoDialogue
            shared.auto_dialogue_handler = auto_dialogue_handler
        end

        do
            local thrown_folder = WaitForChild(ws, "Thrown")

            utility:Connection(thrown_folder.ChildAdded, function(weapon)
                task.wait(1)
                local pickup = FindFirstChild(weapon, "ClickDetector")

                if FindFirstChild(weapon, "Prop") and pickup then
                    local main_part = weapon:IsA("Model") and FindFirstChildWhichIsA(weapon, "BasePart") or weapon
                    local activation_distance = pickup.MaxActivationDistance - 2

                    task.spawn(function()
                        while
                            (not shared)
                            or (not Toggles)
                            or (not Toggles.auto_weapon)
                            or (not Toggles.auto_weapon.Value)
                            or (not plr.Character)
                            or (not FindFirstChild(plr.Character, "Head"))
                            or (plr:DistanceFromCharacter(main_part.Position) > activation_distance)
                        do
                            task.wait(0.1)
                        end

                        repeat
                            local character = plr.Character
                            if
                                character
                                and FindFirstChild(character, "Head")
                                and plr:DistanceFromCharacter(main_part.Position) <= activation_distance
                            then
                                fireclickdetector(pickup)
                            end

                            task.wait(0.1)
                        until not weapon or not weapon:IsDescendantOf(thrown_folder)
                    end)
                end
            end)
        end


        do
            local thrown_folder = WaitForChild(ws, "Thrown")
            utility:Connection(thrown_folder.ChildAdded, function(child)
                if not shared or not (Toggles and Toggles.anti_globus and Toggles.anti_globus.Value) then return end

                if child.Name == 'OrderBubble' then
                    task.defer(function()
                        child.CanTouch = false
                    end)
                end
            end)
        end

        do
            local trinkets = {}
            local auto_trinket_enabled = false

            local artifact_batch = {}
            local batch_timer = nil
            local BATCH_DELAY = 0.25

            utility:Connection(ws.ChildAdded, function(object)
                if object.Name == "Part" and FindFirstChild(object, "ID") then
                    if auto_trinket_enabled then
                        trinkets[#trinkets + 1] = object
                    end

                    local trinket_name, trinket_color, trinket_zindex = cheat_client:identify_trinket(object)
                    if trinket_color == cheat_client.trinket_colors.artifact.Color or trinket_color == cheat_client.trinket_colors.mythic.Color then
                        table.insert(artifact_batch, {
                            name = trinket_name,
                            object = object
                        })

                        if not batch_timer then
                            utility:sound("rbxassetid://6432593850", 2)
                        end

                        if batch_timer then
                            task.cancel(batch_timer)
                        end

                        batch_timer = task.delay(BATCH_DELAY, function()
                            if #artifact_batch == 0 then return end

                            local valid_artifacts = {}
                            for _, artifact in ipairs(artifact_batch) do
                                if artifact.object and artifact.object.Parent then
                                    table.insert(valid_artifacts, artifact)
                                end
                            end

                            artifact_batch = {}
                            if #valid_artifacts == 0 then return end

                            local artifact_names = {}
                            local artifact_objects = {}
                            local artifact_ids = {}
                            for _, artifact in ipairs(valid_artifacts) do
                                table.insert(artifact_names, artifact.name)
                                table.insert(artifact_objects, artifact.object)
                                local id_value = FindFirstChild(artifact.object, "ID")
                                table.insert(artifact_ids, id_value and id_value.Value or "")
                            end

                            local unpicked_artifact_names = {}
                            local unpicked_artifact_ids = {}
                            for idx, artifact_obj in ipairs(artifact_objects) do
                                if artifact_obj and artifact_obj.Parent then
                                    table.insert(unpicked_artifact_names, artifact_names[idx])
                                    table.insert(unpicked_artifact_ids, artifact_ids[idx])
                                end
                            end

                            local first_object = artifact_objects[1]
                            local function detectArtifactArea()
                                if not FindFirstChild(ws, "AreaMarkers") then return "None" end

                                local LocationName = "None"
                                local LocationNumSq = math.huge
                                local Area = ws.AreaMarkers
                                local artifactPos = first_object.Position

                                for i,v in pairs(Area:GetChildren()) do
                                    local diff = artifactPos - v.Position
                                    local distSq = diff.X * diff.X + diff.Y * diff.Y + diff.Z * diff.Z
                                    if distSq < LocationNumSq then
                                        LocationName = v.Name
                                        LocationNumSq = distSq
                                    end
                                end

                                return LocationName
                            end

                            local area = detectArtifactArea()
                            local area_text = area ~= "None" and " ("..area..")" or ""

                            local artifact_list = table.concat(artifact_names, ", ")
                            local msg = string.format("✨ Artifact%s Spawned: %s%s",
                                #artifact_names > 1 and "s" or "",
                                artifact_list,
                                area_text
                            )
                            library:Notify(msg, 10)

                            local bot_running = (cheat_client.trinket_bot and cheat_client.trinket_bot.path_running) or (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true")
                            local path_name = cheat_client.trinket_bot and cheat_client.trinket_bot.current_path_name or "None"
                            local nearest_point_index = nil
                            local nearest_point_distance = math.huge

                            if bot_running and cheat_client.trinket_bot.path_points and #cheat_client.trinket_bot.path_points > 0 then
                                local artifact_pos = first_object.Position
                                for i, point in ipairs(cheat_client.trinket_bot.path_points) do
                                    local distance = (point.position - artifact_pos).Magnitude
                                    if distance < nearest_point_distance then
                                        nearest_point_distance = distance
                                        nearest_point_index = i
                                    end
                                end
                            end

                            local function get_last_looted(where)
                                if game.PlaceId ~= 5208655184 then return "N/A" end
                                local success, result = pcall(function()
                                    if where == "cr" then
                                        return math.floor((os.time() - workspace.MonsterSpawns.Triggers.CastleRockSnake.LastSpawned.Value) / 60) .. "m"
                                    elseif where == "deepsunken" then
                                        return math.floor((os.time() - workspace.MonsterSpawns.Triggers.evileye2.LastSpawned.Value) / 60) .. "m"
                                    elseif where == "temple" then
                                        return math.floor((os.time() - workspace.MonsterSpawns.Triggers.MazeSnakes.LastSpawned.Value) / 60) .. "m"
                                    end
                                end)
                                return success and result or "N/A"
                            end

                            local player_count = #plrs:GetPlayers()

                            local server_name, server_region = get_server_info()
                            local webhook_msg = string.format("@here")

                            local description = string.format("**Artifact%s:** %s\n",
                                #artifact_names > 1 and "s" or "",
                                artifact_list
                            )

                            if bot_running and nearest_point_index then
                                description = description .. string.format("**Path:** %s\n", path_name)
                                description = description .. string.format("**Point:** %d (%.0f studs)\n", nearest_point_index, nearest_point_distance)
                            end

                            description = description .. string.format("**Server:** `%s (%s)`\n\n",
                                server_name ~= "" and server_name or "Unknown",
                                server_region ~= "" and server_region or "Unknown"
                            )

                            description = description .. string.format("> Castle Rock: %s\n", get_last_looted("cr"))
                            description = description .. string.format("> Sunken: %s\n", get_last_looted("deepsunken"))
                            description = description .. string.format("> Temple of Fire: %s", get_last_looted("temple"))

                            local footer_text
                            if cheat_client.config.webhook_show_username ~= false then
                                footer_text = string.format("Players: %d/23 | %s | Job: %s", player_count, plr.Name, game.JobId)
                            else
                                footer_text = string.format("Players: %d/23 | Job: %s", player_count, game.JobId)
                            end

                            local embed = {
                                title = string.format("%s%s | ARTIFACT FOUND", artifact_list, area_text),
                                description = description,
                                color = 0xff3679,
                                thumbnail = {
                                    url = "https://static.wikia.nocookie.net/rogue-lineage/images/d/d8/PhiloRender.png/revision/latest?cb=20251012003300"
                                },
                                footer = {
                                    text = footer_text
                                },
                                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                            }

                            if cheat_client.config.webhook and cheat_client.config.webhook ~= "" then
                                pcall(function()
                                    HXD_SEND_WEBHOOK(cheat_client.config.webhook, {
                                        username = cheat_client.config.webhook_username or "bladee",
                                        content = webhook_msg,
                                        embeds = {embed}
                                    })
                                end)
                            end

                            local secondary_webhook_url = "WEBHOOK_URL_HERE"
                            local should_send_secondary = cheat_client.config.webhook ~= secondary_webhook_url

                            local player_has_artifact = #unpicked_artifact_names == 0

                            local should_show_in_stream = false
                            local httpService = Services.HttpService

                            if mem:HasItem("trinket_bot_settings") then
                                local success, bot_settings = pcall(function()
                                    return httpService:JSONDecode(mem:GetItem("trinket_bot_settings"))
                                end)
                                if success and bot_settings and bot_settings.show_in_artifact_stream then
                                    should_show_in_stream = true
                                end
                            end

                            if not should_show_in_stream and mem:HasItem("shared_settings") then
                                local success, shared_settings = pcall(function()
                                    return httpService:JSONDecode(mem:GetItem("shared_settings"))
                                end)
                                if success and shared_settings and shared_settings.show_in_artifact_stream then
                                    should_show_in_stream = true
                                end
                            end

                            if not should_show_in_stream and Toggles.show_in_artifact_stream and Toggles.show_in_artifact_stream.Value then
                                should_show_in_stream = true
                            end

                            if not player_has_artifact and should_show_in_stream and not (Toggles.StayInServer and Toggles.StayInServer.Value) then
                                local unpicked_list = table.concat(unpicked_artifact_names, ", ")
                                local stream_embed = {
                                    title = string.format("%s%s | ARTIFACT FOUND", unpicked_list, area_text),
                                    description = description,
                                    color = 0xff3679,
                                    thumbnail = {
                                        url = "https://static.wikia.nocookie.net/rogue-lineage/images/d/d8/PhiloRender.png/revision/latest?cb=20251012003300"
                                    },
                                    footer = {
                                        text = string.format("Players: %d/23 | Job: %s", player_count, game.JobId)
                                    },
                                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                                }

                                if cheat_client.trinket_bot and cheat_client.trinket_bot.pending_artifact_logs then
                                    table.insert(cheat_client.trinket_bot.pending_artifact_logs, {
                                        webhook_url = "WEBHOOK_URL_HERE",
                                        username = "Jew",
                                        embed = stream_embed,
                                        artifact_names = unpicked_artifact_names,
                                        artifact_ids = unpicked_artifact_ids
                                    })
                                    if #cheat_client.trinket_bot.pending_artifact_logs > 50 then
                                        warn("Artifact log queue exceeded 50, removing oldest")
                                        table.remove(cheat_client.trinket_bot.pending_artifact_logs, 1)
                                    end
                                    library:Notify(string.format("Artifact log queued: %s (%d total)", unpicked_list, #cheat_client.trinket_bot.pending_artifact_logs))
                                end
                            elseif not player_has_artifact and should_send_secondary and bot_running and not (Toggles.StayInServer and Toggles.StayInServer.Value) then
                                pcall(function()
                                    local log_description = string.format("**User:** %s (%d)\n<@%DISCORD_ID%>\n\n", plr.Name, plr.UserId) .. description

                                    local log_embed = {
                                        title = string.format("%s%s | ARTIFACT FOUND", artifact_list, area_text),
                                        description = log_description,
                                        color = 0xff3679,
                                        thumbnail = {
                                            url = "https://static.wikia.nocookie.net/rogue-lineage/images/d/d8/PhiloRender.png/revision/latest?cb=20251012003300"
                                        },
                                        footer = {
                                            text = string.format("Players: %d/23 | %s | Job: %s", player_count, plr.Name, game.JobId)
                                        },
                                        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                                    }

                                    HXD_SEND_WEBHOOK(secondary_webhook_url, {
                                        username = "Jew",
                                        content = "<@&1454862161015734455>",
                                        embeds = {log_embed}
                                    })
                                end)
                            end

                            batch_timer = nil
                        end)
                    end
                end
            end)

            local function start_auto_trinket_rendering()
                if cheat_client.feature_connections.auto_trinket then return end

                auto_trinket_enabled = true

                trinkets = {}
                for _,object in next, ws:GetChildren() do
                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        trinkets[#trinkets + 1] = object
                    end
                end

                cheat_client.feature_connections.auto_trinket = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                    if not plr.Character then return end
                    if not cheat_client
                        or not cheat_client.identify_trinket then return end
                    if shared and shared.is_unloading then return end

                    for i = #trinkets, 1, -1 do
                        if not trinkets[i] or not trinkets[i].Parent then
                            table.remove(trinkets, i)
                        end
                    end

                    for _, object in next, trinkets do
                        local trinket_name = cheat_client:identify_trinket(object)
                        if trinket_name == "Azael Horn" then
                            continue
                        end

                        local click_detector = FindFirstChild(object, "ClickDetector", true)
                        local distance = plr:DistanceFromCharacter(object.CFrame.Position)
                        local dist = 9e9

                        if click_detector then
                            dist = click_detector.MaxActivationDistance
                        end

                        if click_detector and distance > 0 and distance < dist then
                            local trinket_id = FindFirstChild(object, "ID")
                            if trinket_id and trinket_id:IsA("StringValue") and cheat_client.trinket_bot and cheat_client.trinket_bot.pending_pickup_ids then
                                table.insert(cheat_client.trinket_bot.pending_pickup_ids, trinket_id.Value)
                                while #cheat_client.trinket_bot.pending_pickup_ids > 100 do
                                    table.remove(cheat_client.trinket_bot.pending_pickup_ids, 1)
                                end
                            end
                            fireclickdetector(click_detector)
                        end
                    end
                end), true)
            end

            local function stop_auto_trinket_rendering()
                if cheat_client.feature_connections.auto_trinket then
                    cheat_client.feature_connections.auto_trinket:Disconnect()
                    cheat_client.feature_connections.auto_trinket = nil
                end

                auto_trinket_enabled = false
                trinkets = {}
            end

            cheat_client.start_auto_trinket_rendering = start_auto_trinket_rendering
            cheat_client.stop_auto_trinket_rendering = stop_auto_trinket_rendering

            if Toggles and Toggles.auto_trinket and Toggles.auto_trinket.Value then
                start_auto_trinket_rendering()
            end
        end

        do
            if game.PlaceId ~= 3541987450 then
                if ingredient_folder then
                    local ingredients = {}
                    local last_check_time = 0
                    local check_interval = 0.2
                    local active_ingredients = {}
                    local player_position = nil
                    local max_distance = 0
                    
                    local function update_active_ingredients()
                        if not plr.Character then return end
                        player_position = plr.Character.HumanoidRootPart.Position
                        active_ingredients = {}
                        
                        for _, object in next, ingredients do
                            if object and object.Parent then
                                local click_detector = FindFirstChild(object, "ClickDetector")
                                if click_detector then
                                    max_distance = click_detector.MaxActivationDistance - 2
                                    local distance = (object.Position - player_position).Magnitude
                                    
                                    if distance > 0 and distance < max_distance then
                                        active_ingredients[#active_ingredients + 1] = {
                                            object = object,
                                            detector = click_detector
                                        }
                                    end
                                end
                            end
                        end
                    end
        
                    for _, object in next, ingredient_folder:GetChildren() do
                        if not cheat_client.blacklisted_ingredients[object.Position] then
                            ingredients[#ingredients + 1] = object
                        end
                    end
                    
                    utility:Connection(ingredient_folder.ChildAdded, function(object)
                        if not cheat_client.blacklisted_ingredients[object.Position] then
                            ingredients[#ingredients + 1] = object
                            if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") and cheat_client.feature_connections.auto_ingredient then
                                local click_detector = FindFirstChild(object, "ClickDetector")
                                if click_detector then
                                    local distance = (object.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                                    if distance > 0 and distance < click_detector.MaxActivationDistance - 2 then
                                        active_ingredients[#active_ingredients + 1] = {
                                            object = object,
                                            detector = click_detector
                                        }
                                    end
                                end
                            end
                        end
                    end)
                    
                    utility:Connection(ingredient_folder.ChildRemoved, function(object)
                        for i, ingredient in ipairs(ingredients) do
                            if ingredient == object then
                                table.remove(ingredients, i)
                                break
                            end
                        end
                    end)
                    
                    local last_position = nil

                    local function start_auto_ingredient_rendering()
                        if cheat_client.feature_connections.auto_ingredient then return end

                        cheat_client.feature_connections.auto_ingredient = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                            if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then return end

                            local current_time = tick()
                            local current_position = plr.Character.HumanoidRootPart.Position

                            if last_position == nil or
                               current_time - last_check_time > check_interval or
                               (current_time - last_check_time > 0.1 and (current_position - last_position).Magnitude > 2) then

                                last_check_time = current_time
                                last_position = current_position
                                update_active_ingredients()
                            end

                            for _, data in ipairs(active_ingredients) do
                                fireclickdetector(data.detector)
                            end
                        end))
                    end

                    local function stop_auto_ingredient_rendering()
                        if cheat_client.feature_connections.auto_ingredient then
                            cheat_client.feature_connections.auto_ingredient:Disconnect()
                            cheat_client.feature_connections.auto_ingredient = nil
                        end
                    end

                    cheat_client.start_auto_ingredient_rendering = start_auto_ingredient_rendering
                    cheat_client.stop_auto_ingredient_rendering = stop_auto_ingredient_rendering

                    if Toggles and Toggles.auto_ingredient and Toggles.auto_ingredient.Value then
                        start_auto_ingredient_rendering()
                    end
                end
            end
        end

        do
            local holdingF = false
            local last_block_time = 0

            local function start_hold_block()
                if cheat_client.feature_connections.hold_block then return end

                cheat_client.feature_connections.hold_block_input_began = utility:Connection(uis.InputBegan, function(input, processed)
                    if not processed and input.KeyCode == Enum.KeyCode.F then
                        holdingF = true
                    end
                end)

                cheat_client.feature_connections.hold_block_input_ended = utility:Connection(uis.InputEnded, function(input, processed)
                    if input.KeyCode == Enum.KeyCode.F then
                        holdingF = false
                    end
                end)

                cheat_client.feature_connections.hold_block = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    if holdingF and plr.Character then
                        local delay = ((Options and Options.HoldBlockDelay and Options.HoldBlockDelay.Value) or 0) / 1000
                        local now = tick()

                        if now - last_block_time >= delay then
                            local remote = plr.Character:FindFirstChild("CharacterHandler")
                                and plr.Character.CharacterHandler:FindFirstChild("Remotes")
                                and plr.Character.CharacterHandler.Remotes:FindFirstChild("Block")

                            if remote then
                                pcall(function()
                                    remote:FireServer(false)
                                end)
                                last_block_time = now
                            end
                        end
                    end
                end))
            end

            local function stop_hold_block()
                holdingF = false

                if cheat_client.feature_connections.hold_block then
                    cheat_client.feature_connections.hold_block:Disconnect()
                    cheat_client.feature_connections.hold_block = nil
                end

                if cheat_client.feature_connections.hold_block_input_began then
                    cheat_client.feature_connections.hold_block_input_began:Disconnect()
                    cheat_client.feature_connections.hold_block_input_began = nil
                end

                if cheat_client.feature_connections.hold_block_input_ended then
                    cheat_client.feature_connections.hold_block_input_ended:Disconnect()
                    cheat_client.feature_connections.hold_block_input_ended = nil
                end
            end

            cheat_client.start_hold_block = start_hold_block
            cheat_client.stop_hold_block = stop_hold_block

                if Toggles and Toggles.HoldBlock and Toggles.HoldBlock.Value then
                    start_hold_block()
                end
        end

        do
            local bags = {}

            local function isValidBag(object)
                return object:IsA("BasePart") and object.Name:find("Bag")
            end

            local function start_auto_bag()
                if cheat_client.feature_connections.auto_bag then return end

                bags = {}
                for _, object in ipairs(ws.Thrown:GetChildren()) do
                    if isValidBag(object) then
                        bags[#bags + 1] = object
                    end
                end

                cheat_client.feature_connections.auto_bag_child_added = utility:Connection(ws.Thrown.ChildAdded, function(object)
                    if isValidBag(object) then
                        bags[#bags + 1] = object
                    end
                end)

                cheat_client.feature_connections.auto_bag_child_removed = utility:Connection(ws.Thrown.ChildRemoved, function(object)
                    for i = #bags, 1, -1 do
                        if bags[i] == object then
                            table.remove(bags, i)
                            break
                        end
                    end
                end)

                cheat_client.feature_connections.auto_bag = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    local character = plr.Character
                    local rootPart = character and FindFirstChild(character, "HumanoidRootPart")
                    if not rootPart then return end

                    local range = (Options and Options.bag_range and Options.bag_range.Value) or 20
                    for i = #bags, 1, -1 do
                        local object = bags[i]
                        if not object:IsDescendantOf(ws) then
                            table.remove(bags, i)
                        elseif (object.Position - rootPart.Position).Magnitude <= range then
                            firetouchinterest(object, rootPart, 0)
                            firetouchinterest(object, rootPart, 1)
                        end
                    end
                end))
            end

            local function stop_auto_bag()
                if cheat_client.feature_connections.auto_bag then
                    cheat_client.feature_connections.auto_bag:Disconnect()
                    cheat_client.feature_connections.auto_bag = nil
                end

                if cheat_client.feature_connections.auto_bag_child_added then
                    cheat_client.feature_connections.auto_bag_child_added:Disconnect()
                    cheat_client.feature_connections.auto_bag_child_added = nil
                end

                if cheat_client.feature_connections.auto_bag_child_removed then
                    cheat_client.feature_connections.auto_bag_child_removed:Disconnect()
                    cheat_client.feature_connections.auto_bag_child_removed = nil
                end

                bags = {}
            end

            cheat_client.start_auto_bag = start_auto_bag
            cheat_client.stop_auto_bag = stop_auto_bag

            if Toggles and Toggles.auto_bag and Toggles.auto_bag.Value then
                start_auto_bag()
            end
        end
        
        
    
        do
            local function IsTargetValid(Target)
                if (plr.Character and Target ~= nil and Target.Name == 'Humanoid' and FindFirstChild(Target.Parent, 'HumanoidRootPart') and Target.Parent ~= plr.Character) then
                    return true
                end
                return false
            end

            local function IsValidProjectile(Projectile)
                for i,v in pairs(cheat_client.valid_projectiles) do
                    if (string.match(v, Projectile)) then return true; end
                end
                return false
            end

            local active_projectiles = {}

            local function start_perflora_teleport()
                if cheat_client.feature_connections.perflora_teleport then return end

                active_projectiles = {}
                for _, child in ipairs(ws.Thrown:GetChildren()) do
                    if typeof(child) == 'Instance' and IsValidProjectile(child.Name) then
                        active_projectiles[child] = true
                    end
                end

                cheat_client.feature_connections.perflora_child_added = utility:Connection(ws.Thrown.ChildAdded, function(Child)
                    if typeof(Child) == 'Instance' and IsValidProjectile(Child.Name) then
                        active_projectiles[Child] = true
                    end
                end)

                cheat_client.feature_connections.perflora_child_removed = utility:Connection(ws.Thrown.ChildRemoved, function(Child)
                    active_projectiles[Child] = nil
                end)

                cheat_client.feature_connections.perflora_teleport = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    if not IsTargetValid(workspace.CurrentCamera.CameraSubject) then
                        return
                    end

                    local target_pos = workspace.CurrentCamera.CameraSubject.Parent.HumanoidRootPart.Position

                    for projectile in pairs(active_projectiles) do
                        if projectile and projectile.Parent then
                            projectile.Position = target_pos
                        else
                            active_projectiles[projectile] = nil
                        end
                    end
                end))
            end

            local function stop_perflora_teleport()
                if cheat_client.feature_connections.perflora_teleport then
                    cheat_client.feature_connections.perflora_teleport:Disconnect()
                    cheat_client.feature_connections.perflora_teleport = nil
                end

                if cheat_client.feature_connections.perflora_child_added then
                    cheat_client.feature_connections.perflora_child_added:Disconnect()
                    cheat_client.feature_connections.perflora_child_added = nil
                end

                if cheat_client.feature_connections.perflora_child_removed then
                    cheat_client.feature_connections.perflora_child_removed:Disconnect()
                    cheat_client.feature_connections.perflora_child_removed = nil
                end

                active_projectiles = {}
            end

            cheat_client.start_perflora_teleport = start_perflora_teleport
            cheat_client.stop_perflora_teleport = stop_perflora_teleport

            if Toggles and Toggles.PerfloraTeleport and Toggles.PerfloraTeleport.Value then
                start_perflora_teleport()
            end

            local attach_victim = nil
            local attach_connection = nil
            local attach_notified = false
            local camera = utility:GetCamera()

            local function get_nearby_player()
                if not plr.Character then return nil end
                local plr_hrp = FindFirstChild(plr.Character, "HumanoidRootPart")
                if not plr_hrp then return nil end

                local closest_plr = nil
                local min_dist = 350

                for _, target_player in ipairs(plrs:GetPlayers()) do
                    if target_player ~= plr and target_player.Character then
                        local target_hrp = FindFirstChild(target_player.Character, "HumanoidRootPart")
                        local target_humanoid = FindFirstChild(target_player.Character, "Humanoid")

                        if target_hrp and target_humanoid and target_humanoid.Health > 0 then
                            local screen_pos, on_screen = camera:WorldToViewportPoint(target_hrp.Position)
                            if on_screen then
                                local screen_distance = (Vector2.new(screen_pos.X, screen_pos.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                                local world_distance = (plr_hrp.Position - target_hrp.Position).Magnitude

                                if screen_distance < min_dist and world_distance < 130 then
                                    min_dist = screen_distance
                                    closest_plr = target_player
                                end
                            end
                        end
                    end
                end

                return closest_plr
            end

            local function start_attach()
                if attach_connection then return end

                attach_connection = utility:Connection(rs.Stepped, function()
                    if not (Toggles and Toggles.blatant_mode and Toggles.blatant_mode.Value) then
                        attach_victim = nil
                        return
                    end

                    if not attach_victim then
                        attach_victim = get_nearby_player()
                        if not attach_victim then return end
                    end

                    if not attach_victim.Character or not plr.Character then
                        attach_victim = nil
                        return
                    end

                    local victim_hrp = FindFirstChild(attach_victim.Character, "HumanoidRootPart")
                    local victim_humanoid = FindFirstChild(attach_victim.Character, "Humanoid")
                    local plr_hrp = FindFirstChild(plr.Character, "HumanoidRootPart")

                    if not victim_hrp or not plr_hrp then
                        attach_victim = nil
                        return
                    end

                    if not victim_humanoid or victim_humanoid.Health <= 0 then
                        attach_victim = nil
                        return
                    end

                    local distance_check = (plr_hrp.Position - victim_hrp.Position).Magnitude
                    if distance_check > 130 then
                        attach_victim = nil
                        return
                    end

                    plr_hrp.Velocity = Vector3.new(0, 0, 0)

                    local torso = FindFirstChild(plr.Character, "Torso")
                    local head = FindFirstChild(plr.Character, "Head")
                    if torso then torso.CanCollide = false end
                    if head then head.CanCollide = false end

                    local is_flinging = Toggles and Toggles.fling and Toggles.fling.Value
                    if is_flinging then
                        plr_hrp.CFrame = victim_hrp.CFrame * CFrame.new(0, -2, 0)
                    else
                        local offset = 2
                        if uis:IsKeyDown(Enum.KeyCode.W) then
                            offset = -1
                        elseif uis:IsKeyDown(Enum.KeyCode.S) then
                            offset = 6.5
                        end

                        if uis:IsKeyDown(Enum.KeyCode.A) then
                            plr_hrp.CFrame = victim_hrp.CFrame + victim_hrp.CFrame:vectorToWorldSpace(Vector3.new(1, 0, 0) * -3) + (victim_hrp.CFrame.lookVector * -offset)
                        elseif uis:IsKeyDown(Enum.KeyCode.D) then
                            plr_hrp.CFrame = victim_hrp.CFrame + victim_hrp.CFrame:vectorToWorldSpace(Vector3.new(-1, 0, 0) * -3) + (victim_hrp.CFrame.lookVector * -offset)
                        else
                            plr_hrp.CFrame = victim_hrp.CFrame + (victim_hrp.CFrame.lookVector * -offset)
                        end
                    end
                end)
            end

            local function stop_attach()
                if attach_connection then
                    attach_connection:Disconnect()
                    attach_connection = nil
                end
                attach_victim = nil
            end

            utility:Connection(uis.InputBegan, function(input, chat)
                if chat or not Options.AttachToBackKeybind then return end
                if Options.AttachToBackKeybind.Value == "None" then return end
                if input.KeyCode == Enum.KeyCode[Options.AttachToBackKeybind.Value] then
                    if not (Toggles and Toggles.blatant_mode and Toggles.blatant_mode.Value) then
                        library:Notify("Attach to Back requires Blatant Mode enabled!", 3)
                        return
                    end

                    if attach_victim ~= nil then
                        stop_attach()
                    else
                        local nearby = get_nearby_player()
                        if nearby ~= nil then
                            if nearby ~= attach_victim then
                                attach_victim = nearby
                                start_attach()
                            else
                                stop_attach()
                            end
                        else
                            stop_attach()
                        end
                    end
                end
            end)
        end

        do
            local misogi_connections = {}

            local function handleAutoMisogi(obj)
                if not (Toggles and Toggles.AutoMisogi and Toggles.AutoMisogi.Value) then return end

                if obj.Name == "LandedShoryuExcept" then
                    task.wait(0.02)
                    if not plr.Backpack then return end
                    local tool = FindFirstChild(plr.Backpack, "Rising Dragon")
                    if tool then
                        plr.Character.Humanoid:EquipTool(tool)

                        task.spawn(function()
                            while shared and not shared.is_unloading and obj.Parent == plr.Character and not FindFirstChild(plr.Character, "TPSafe") do
                                if not FindFirstChild(plr.Character, "Rising Dragon") and plr.Backpack then
                                    local backpackTool = FindFirstChild(plr.Backpack, "Rising Dragon")
                                    if backpackTool then
                                        plr.Character.Humanoid:EquipTool(backpackTool)
                                    end
                                end

                                utility:RightClick()
                                task.wait(0.1)
                            end
                        end)
                    end
                end
            end

            local function setupMisogi(character)
                for _, conn in pairs(misogi_connections) do
                    conn:Disconnect()
                end
                misogi_connections = {}
                misogi_connections[#misogi_connections + 1] = utility:Connection(character.ChildAdded, handleAutoMisogi)
            end

            if plr.Character then
                setupMisogi(plr.Character)
            end

            utility:Connection(plr.CharacterAdded, setupMisogi)
        end

        do
            local DETECTION_RANGE = 30
            local AUTO_PARRY_COOLDOWN = 0.1
            local LAST_PARRY = 0
            local EARTH_PILLAR_PARRY_DISTANCE = 10
            local EARTH_PILLAR_BLOCK_DURATION = 0.45
            local INPUT_BLOCKED = false
            local BLOCKED_KEYS = {Enum.KeyCode.F, Enum.KeyCode.G}

            local function getPing()
                local success, ping = pcall(function()
                    return Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping'):GetValue()
                end)
                return success and ping or 0
            end

            local AUTO_PARRY_SOUNDS = {
                ["OwlSlash"] = {delay = 0.1, blockDuration = 0.7, requiresVisibility = false},
                ["Shadowrush"] = {delay = 0.05, blockDuration = 0.3, requiresVisibility = true},
                ["ShadowrushCharge"] = {delay = 0.05, blockDuration = 0.3, requiresVisibility = true},
                ["PerfectCast"] = {delay = 0, blockDuration = 0.25, requiresVisibility = true}
            }
            
            local function blockInputs()
                INPUT_BLOCKED = true

                cas:BindAction("BlockAutoParryInputs", function()
                    return Enum.ContextActionResult.Sink
                end, false, unpack(BLOCKED_KEYS))

                cas:BindAction("BlockAutoParryMouse", function()
                    if INPUT_BLOCKED then
                        return Enum.ContextActionResult.Sink
                    end
                end, false, Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2)
            end

            local function unblockInputs()
                INPUT_BLOCKED = false
                cas:UnbindAction("BlockAutoParryInputs")
                cas:UnbindAction("BlockAutoParryMouse")
            end

            local function is_on_screen_visible(characterHRP)
                local vector, on_screen = ws.CurrentCamera:WorldToScreenPoint(characterHRP.Position)

                if not on_screen then
                    return false
                end

                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                    return false
                end

                local playerHRP = plr.Character.HumanoidRootPart
                local directionToCharacter = (characterHRP.Position - playerHRP.Position).Unit

                local rayParams = RaycastParams.new()
                rayParams.FilterDescendantsInstances = {plr.Character}
                rayParams.FilterType = Enum.RaycastFilterType.Blacklist

                local rayResult = workspace:Raycast(
                    playerHRP.Position,
                    directionToCharacter * (playerHRP.Position - characterHRP.Position).Magnitude,
                    rayParams
                )

                return not rayResult or rayResult.Instance:IsDescendantOf(characterHRP.Parent)
            end

            local function is_visible(characterHRP)
                local vector, on_screen = ws.CurrentCamera:WorldToScreenPoint(characterHRP.Position)

                if not on_screen then
                    return false
                end

                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                    return false
                end

                local playerHRP = plr.Character.HumanoidRootPart
                local playerLookVector = playerHRP.CFrame.LookVector
                local directionToCharacter = (characterHRP.Position - playerHRP.Position).Unit

                local dotProduct = playerLookVector:Dot(directionToCharacter)
                local fovAngle = Options.ParryFovAngle.Value
                local angleThreshold = math.cos(math.rad(fovAngle / 2))

                if dotProduct > angleThreshold then
                    local rayParams = RaycastParams.new()
                    rayParams.FilterDescendantsInstances = {plr.Character}
                    rayParams.FilterType = Enum.RaycastFilterType.Blacklist

                    local rayResult = workspace:Raycast(
                        playerHRP.Position,
                        directionToCharacter * (playerHRP.Position - characterHRP.Position).Magnitude,
                        rayParams
                    )

                    if rayResult and rayResult.Instance:IsDescendantOf(characterHRP.Parent) then
                        return true
                    end
                end

                return false
            end

            local function on_cooldown()
                if not plr.Character then return true end
                
                if FindFirstChild(plr.Character, "ParryCool") then
                    return true
                end
                
                return false
            end

            local function performAutoParry(delay, blockDuration, useVim, attackingPlayer)
                if attackingPlayer and cheat_client:is_friendly(attackingPlayer) then
                    return
                end

                local disableWhenUnfocused = Toggles.ParryDisableWhenUnfocused.Value
                if disableWhenUnfocused then
                    if not cheat_client.window_active or uis:GetFocusedTextBox() then
                        return
                    end
                end
                
                local currentTime = tick()
                if currentTime - LAST_PARRY < AUTO_PARRY_COOLDOWN then return end

                local semiBlatantBlock = Toggles.ParrySemiBlatantBlock and Toggles.ParrySemiBlatantBlock.Value
                if not semiBlatantBlock and FindFirstChild(plr.Character, "NoDash") then return end

                if FindFirstChildOfClass(plr.Character, "ForceField") then return end
                if on_cooldown() then return end

                LAST_PARRY = currentTime
                blockDuration = blockDuration or 0.3
                
                local adjustedDelay = delay or 0
                if Toggles and Toggles.ParryCustomDelay and Toggles.ParryCustomDelay.Value then
                    local customDelayMs = Options.ParryCustomDelayMs.Value
                    adjustedDelay = adjustedDelay + (customDelayMs / 1000)
                elseif Toggles.ParryPingAdjust.Value then
                    local ping = getPing()
                    local pingCompensation = ping / 2000
                    adjustedDelay = adjustedDelay - pingCompensation
                end
                
                adjustedDelay = math.max(0, adjustedDelay)

                if not useVim then
                    blockInputs()
                end

                if adjustedDelay > 0 then
                    task.wait(adjustedDelay)
                    if on_cooldown() then
                        if not useVim then
                            unblockInputs()
                        end
                        return
                    end
                end

                local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                local mana = FindFirstChild(plr.Character, "Mana")
                if humanoid and mana and mana.Value > 0 then
                    humanoid:UnequipTools()
                end

                local blockRemote, unblockRemote
                if plr.Character then
                    local remotes = FindFirstChild(plr.Character, "CharacterHandler", true) and
                                FindFirstChild(plr.Character.CharacterHandler, "Remotes")

                    if remotes then
                        blockRemote = FindFirstChild(remotes, "Block")
                        unblockRemote = FindFirstChild(remotes, "Unblock")
                    end
                end

                local semiBlatantBlock = Toggles.ParrySemiBlatantBlock and Toggles.ParrySemiBlatantBlock.Value
                if semiBlatantBlock and blockRemote and unblockRemote then
                    task.spawn(function()
                        local endTime = tick() + blockDuration
                        while tick() < endTime do
                            blockRemote:FireServer(false)
                            task.wait()
                        end

                        local inputObject = {}
                        unblockRemote:FireServer(inputObject)
                        unblockInputs()
                    end)
                elseif useVim or not (blockRemote and unblockRemote) then
                    task.spawn(function()
                        vim:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                        task.wait(blockDuration)
                        vim:SendKeyEvent(false, Enum.KeyCode.F, false, game)
                    end)
                else
                    blockRemote:FireServer(false)

                    task.delay(blockDuration, function()
                        local inputObject = {}
                        unblockRemote:FireServer(inputObject)
                        unblockInputs()
                    end)
                end
            end

            local connectedSounds = {}
            local characterConnections = {}
            
            local function disconnect_character_sounds(player)
                if characterConnections[player] then
                    for _, connection in pairs(characterConnections[player]) do
                        if connection and connection.Connected then
                            connection:Disconnect();
                        end
                    end
                    characterConnections[player] = nil
                end
                connectedSounds[player] = nil
            end
            
            local function connect_sounds(character)
                local player = plrs:GetPlayerFromCharacter(character)
                if not player or player == plr then
                    return
                end

                disconnect_character_sounds(player)
                characterConnections[player] = {}
                connectedSounds[player] = true

                local characterHRP = WaitForChild(character, "HumanoidRootPart", 3)
                if not characterHRP then
                    return
                end
                
                local function handleSound(sound)
                    if not utility then return end
                    return utility:Connection(sound.Played, function()
                        if not shared or not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                            return
                        end
                        local playerHRP = plr.Character.HumanoidRootPart
                        local distance = (playerHRP.Position - characterHRP.Position).Magnitude
                        if distance <= DETECTION_RANGE then
                            if sound.Name == "OwlSlash" and shared and Toggles and Toggles.AutoPerfectBlock and Toggles.AutoPerfectBlock.Value and Options.ParryAbilities.Value["Owlslash"] then
                                if plr.Character and FindFirstChild(plr.Character, "AIRSLASH") then
                                    local soundInfo = AUTO_PARRY_SOUNDS[sound.Name]
                                    local ignoreVisibility = shared and Toggles.ParryIgnoreVisibility and Toggles.ParryIgnoreVisibility.Value
                                    local should_parry = ignoreVisibility or not soundInfo.requiresVisibility or is_visible(characterHRP)
                                    if should_parry then
                                        task.spawn(function()
                                            if shared then
                                                performAutoParry(soundInfo.delay, soundInfo.blockDuration, false, player)
                                            end
                                        end)
                                    end
                                end
                            elseif (sound.Name == "Shadowrush" or sound.Name == "ShadowrushCharge") and shared and Toggles and Toggles.AutoPerfectBlock and Toggles.AutoPerfectBlock.Value and Options.ParryAbilities.Value["Shadowrush"] then
                                local attackerLookDirection = characterHRP.CFrame.LookVector
                                local directionToPlayer = (playerHRP.Position - characterHRP.Position).Unit
                                local facingDotProduct = attackerLookDirection:Dot(directionToPlayer)

                                if facingDotProduct > -0.17 then
                                    local soundInfo = AUTO_PARRY_SOUNDS[sound.Name]
                                    local ignoreVisibility = shared and Toggles.ParryIgnoreVisibility and Toggles.ParryIgnoreVisibility.Value
                                    local should_parry = ignoreVisibility or not soundInfo.requiresVisibility or is_visible(characterHRP)
                                    if should_parry then
                                        local actualDelay = soundInfo.delay
                                        if (sound.Name == "Shadowrush" or sound.Name == "ShadowrushCharge") and distance <= 9 then
                                            actualDelay = 0
                                        end
                                        task.defer(function()
                                            if shared then
                                                performAutoParry(actualDelay, soundInfo.blockDuration, false, player)
                                            end
                                        end)
                                    end
                                end
                            elseif sound.Name == "PerfectCast" and shared and Toggles and Toggles.AutoPerfectBlock and Toggles.AutoPerfectBlock.Value and Options.ParryAbilities.Value["Verdien"] then
                                local soundInfo = AUTO_PARRY_SOUNDS[sound.Name]
                                local hasVerdien = FindFirstChild(character, "Verdien") or FindFirstChild(character, "New Verdien")

                                if hasVerdien then
                                    local ignoreVisibility = shared and Toggles.ParryIgnoreVisibility and Toggles.ParryIgnoreVisibility.Value
                                    local should_parry = ignoreVisibility or not soundInfo.requiresVisibility or is_visible(characterHRP)
                                    if should_parry then
                                        task.spawn(function()
                                            if shared then
                                                performAutoParry(soundInfo.delay, soundInfo.blockDuration, true, player)
                                            end
                                        end)
                                    end
                                end
                            end
                        end
                    end)
                end

                for _, sound in ipairs(characterHRP:GetChildren()) do
                    if sound:IsA("Sound") then
                        local soundConnection = handleSound(sound)
                        if soundConnection then
                            table.insert(characterConnections[player], soundConnection)
                        end
                    end
                end

                if utility and utility.Connection then
                    local childAddedConnection = utility:Connection(characterHRP.ChildAdded, function(child)
                        if child:IsA("Sound") then
                            task.wait(0.1)
                            local soundConnection = handleSound(child)
                            if soundConnection then
                                characterConnections[player] = characterConnections[player] or {}
                                table.insert(characterConnections[player], soundConnection)
                            end
                        end
                    end)
                    table.insert(characterConnections[player], childAddedConnection)
                end
            end

            local playerConnections = {}
            local function connect_player(player)
                if player == plr or playerConnections[player] then
                    return
                end

                playerConnections[player] = {}

                if player.Character then
                    connect_sounds(player.Character)
                end

                playerConnections[player].characterAdded = utility:Connection(player.CharacterAdded, function(character)
                    task.wait(0.5)
                    connect_sounds(character)
                end)

                playerConnections[player].characterRemoving = utility:Connection(player.CharacterRemoving, function()
                    disconnect_character_sounds(player)
                end)
            end

            local function disconnect_player(player)
                if playerConnections[player] then
                    for _, connection in pairs(playerConnections[player]) do
                        if connection and connection.Connected then
                            connection:Disconnect()
                        end
                    end
                    playerConnections[player] = nil
                end
                disconnect_character_sounds(player)
            end

            local function connect_players()
                for _, player in ipairs(plrs:GetPlayers()) do
                    if player ~= plr then
                        connect_player(player)
                    end
                end

                utility:Connection(plrs.PlayerAdded, function(player)
                    if player ~= plr then
                        connect_player(player)
                    end
                end)

                utility:Connection(plrs.PlayerRemoving, function(player)
                    disconnect_player(player)
                end)
            end


            utility:Connection(workspace.Thrown.ChildAdded, function(model)
                if not (Toggles and Toggles.AutoPerfectBlock and Toggles.AutoPerfectBlock.Value and Options.ParryAbilities.Value["Viribus"]) then return end
                if not model:IsA("Model") then return end

                local crater = WaitForChild(model, "Crater", 1)
                if not crater then return end

                if crater:IsA("Model") then
                    crater = crater.PrimaryPart or FindFirstChildWhichIsA(crater, "BasePart")
                    if not crater then return end
                end

                if not crater:IsA("BasePart") then return end
                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then return end

                local playerHRP = plr.Character.HumanoidRootPart
                if FindFirstChild(model, "EarthSpear" .. plr.Name) then return end

                local distance = (crater.Position - playerHRP.Position).Magnitude
                if distance > EARTH_PILLAR_PARRY_DISTANCE then return end

                local closestCaster, closestDistance = nil, math.huge

                for _, player in ipairs(plrs:GetPlayers()) do
                    if player ~= plr and player.Character then
                        local casterHRP = FindFirstChild(player.Character, "HumanoidRootPart")
                        if casterHRP then
                            local casterToEarthPillar = (casterHRP.Position - crater.Position).Magnitude
                            if casterToEarthPillar < 50 and casterToEarthPillar < closestDistance then
                                closestCaster, closestDistance = player.Character, casterToEarthPillar
                            end
                        end
                    end
                end

                local function isInFov(direction)
                    local playerLookVector = playerHRP.CFrame.LookVector
                    local dotProduct = playerLookVector:Dot(direction)
                    local fovAngle = Options.ParryFovAngle.Value
                    local angleThreshold = math.cos(math.rad(fovAngle / 2))
                    return dotProduct > angleThreshold
                end

                if closestCaster then
                    local casterHRP = FindFirstChild(closestCaster, "HumanoidRootPart")
                    if casterHRP and isInFov((casterHRP.Position - playerHRP.Position).Unit) then
                        local attackingPlayer = plrs:GetPlayerFromCharacter(closestCaster)
                        performAutoParry(0, EARTH_PILLAR_BLOCK_DURATION, false, attackingPlayer)
                    end
                else
                    if isInFov((crater.Position - playerHRP.Position).Unit) then
                        performAutoParry(0, EARTH_PILLAR_BLOCK_DURATION, false, nil)
                    end
                end
            end)


            local function setup_grapple_parry()
                if not plr.Character then return end

                utility:Connection(plr.Character.DescendantAdded, function(child)
                    if not (Toggles and Toggles.AutoPerfectBlock and Toggles.AutoPerfectBlock.Value and Options.ParryAbilities.Value["Grapple"]) then return end
                    if not (child:IsA("Attachment") and child.Name == "Attachment2") then return end

                    local enemyPlayer = nil
                    local should_parry = true

                    task.wait(0.05)

                    for _, player in ipairs(plrs:GetPlayers()) do
                        if player == plr or not player.Character then continue end

                        local leftArm = FindFirstChild(player.Character, "Left Arm")
                        if not leftArm then continue end

                        local cord = FindFirstChild(leftArm, "Cord")
                        if not cord or not cord:IsA("Beam") or cord.Attachment1 ~= child then continue end
                        enemyPlayer = player

                        local ignoreVisibility = Toggles.ParryIgnoreVisibility and Toggles.ParryIgnoreVisibility.Value
                        if not ignoreVisibility then
                            local enemyHRP = FindFirstChild(player.Character, "HumanoidRootPart")
                            if enemyHRP then
                                should_parry = is_on_screen_visible(enemyHRP)
                            end
                        end
                        break
                    end

                    if not enemyPlayer then return end
                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") and enemyPlayer.Character then
                        local playerHRP = plr.Character.HumanoidRootPart
                        local enemyHRP = FindFirstChild(enemyPlayer.Character, "HumanoidRootPart")

                        if enemyHRP then
                            local distance = (playerHRP.Position - enemyHRP.Position).Magnitude
                            local semiBlatantBlock = Toggles.ParrySemiBlatantBlock and Toggles.ParrySemiBlatantBlock.Value
                            if not semiBlatantBlock and distance > 60 then
                                return
                            end
                        end
                    end

                    if should_parry then
                        performAutoParry(0, 0.25, true, enemyPlayer)
                    end
                end)
            end

            if plr.Character then
                setup_grapple_parry()
            end

            utility:Connection(plr.CharacterAdded, function()
                task.wait(0.5)
                setup_grapple_parry()
            end)

            connect_players()
        end

        do
            local valid_tools = { Celeritas = true, Armis = true, Vulnere = true, ["Dagger Throw"] = true, Arguere = true, Grapple = true, ["Autumn Rain"] = true, Ignis = true, Percutiens = true }

            local get_nearest_player = LPH_NO_VIRTUALIZE(function()
                local players_list = plrs:GetPlayers()
                local camera = ws.CurrentCamera
                local smallest_distance = math.huge
                local nearest
            
                local plr_humanoid_root_part = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")
                local mouse_position = Vector2.new(mouse.X, mouse.Y)
            
                if not plr_humanoid_root_part then
                    return nil
                end
            
                local fov_radius = (Options and Options.SilentAimFov and Options.SilentAimFov.Value) or 100
                local hitparts = {
                    ["Head"] = true
                }
            
                local function is_visible_from_camera(part, target_character)
                    local camera_position = camera.CFrame.Position
                    local direction = (part.Position - camera_position).Unit
                    local distance = (part.Position - camera_position).Magnitude

                    local raycast_params = RaycastParams.new()
                    raycast_params.FilterDescendantsInstances = {plr.Character, target_character}
                    raycast_params.FilterType = Enum.RaycastFilterType.Blacklist

                    local result = workspace:Raycast(camera_position, direction * distance, raycast_params)

                    if not result then
                        return true
                    end

                    if result.Instance == part then
                        return true
                    end

                    if result.Instance.Transparency > 0.9 and not result.Instance.CanCollide then
                        return true
                    end

                    local hit_distance = (result.Position - camera_position).Magnitude
                    local target_distance = (part.Position - camera_position).Magnitude

                    return math.abs(hit_distance - target_distance) < 1
                end
            
                for _, target_player in ipairs(players_list) do
                    if target_player ~= plr and not cheat_client:is_friendly(target_player) then
                        local target_character = target_player.Character
                        if target_character then
                            if FindFirstChild(target_character, "Carried") then
                                continue
                            end

                            local ignore_blocking = Toggles and Toggles.IgnoreBlocking and Toggles.IgnoreBlocking.Value
                            if ignore_blocking and FindFirstChild(target_character, "Blocking") then
                                continue
                            end

                            local closest_part = nil
                            local closest_part_distance = math.huge
                            
                            for part_name, _ in next, hitparts do
                                local part = FindFirstChild(target_character, part_name)
                                if part then
                                    local screen_position, on_screen = camera:WorldToScreenPoint(part.Position)
                                    
                                    if on_screen then
                                        local target_screen_position = Vector2.new(screen_position.X, screen_position.Y)
                                        local distance_to_mouse = (mouse_position - target_screen_position).Magnitude
                                        
                                        if distance_to_mouse <= fov_radius and distance_to_mouse < closest_part_distance then
                                            if not cheat_client.config.visible_check or is_visible_from_camera(part, target_character) then
                                                closest_part = part
                                                closest_part_distance = distance_to_mouse
                                            end
                                        end
                                    end
                                end
                            end
                            
                            if closest_part and closest_part_distance <= fov_radius and closest_part_distance < smallest_distance then
                                smallest_distance = closest_part_distance
                                nearest = target_player
                                cheat_client.aimbot.silent_vector = closest_part.Position
                                cheat_client.aimbot.current_target_part = closest_part
                            end
                        end
                    end
                end
                return nearest
            end)
            
            function is_valid_tool_equipped()
                local equipped_tool = plr.Character and FindFirstChildOfClass(plr.Character, "Tool")
                return equipped_tool and valid_tools[equipped_tool.Name]
            end

            local function start_silent_aim_rendering()
                if cheat_client.feature_connections.silent_aim then return end

                cheat_client.feature_connections.silent_aim = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    local isHideFovCircleEnabled = Toggles and Toggles.HideFovCircle and Toggles.HideFovCircle.Value or false
                    local mouse_pos = Vector2.new(uis:GetMouseLocation().X, uis:GetMouseLocation().Y)
                    aimbot_fov_circle.Position = mouse_pos
                    aimbot_fov_circle.Radius = (Options and Options.SilentAimFov and Options.SilentAimFov.Value) or 100
                    aimbot_fov_circle.Visible = cheat_client.window_active and not isHideFovCircleEnabled

                    local nearest_player = get_nearest_player()
                    if cheat_client and cheat_client.aimbot then
                        cheat_client.aimbot.current_target = nearest_player
                    end

                    if game.PlaceId ~= 14341521240 and get_mouse_remote then
                        get_mouse_remote.OnClientInvoke = function()
                            if not is_valid_tool_equipped() then
                                return {
                                    Hit = mouse.Hit,
                                    Target = mouse.Target,
                                    UnitRay = mouse.UnitRay,
                                    X = mouse.X,
                                    Y = mouse.Y
                                }
                            end

                            if cheat_client and cheat_client.aimbot and cheat_client.aimbot.current_target and cheat_client.aimbot.silent_vector and cheat_client.aimbot.current_target_part then
                                local camera = ws.CurrentCamera
                                local target_screen_point = camera:WorldToScreenPoint(cheat_client.aimbot.silent_vector)
                                local target_cframe = CFrame.new(cheat_client.aimbot.silent_vector)

                                return {
                                    Hit = target_cframe,
                                    Target = cheat_client.aimbot.current_target_part,
                                    X = target_screen_point.X,
                                    Y = target_screen_point.Y,
                                    UnitRay = Ray.new(camera.CFrame.Position, (cheat_client.aimbot.silent_vector - camera.CFrame.Position).Unit)
                                }
                            end

                            return {
                                Hit = mouse.Hit,
                                Target = mouse.Target,
                                UnitRay = mouse.UnitRay,
                                X = mouse.X,
                                Y = mouse.Y
                            }
                        end
                    end
                end))
            end

            local function stop_silent_aim_rendering()
                if cheat_client.feature_connections.silent_aim then
                    cheat_client.feature_connections.silent_aim:Disconnect()
                    cheat_client.feature_connections.silent_aim = nil

                    cheat_client.aimbot.silent_vector = nil
                    cheat_client.aimbot.current_target = nil
                    cheat_client.aimbot.current_target_part = nil
                    aimbot_fov_circle.Visible = false
                    silent_circle.Visible = false
                end
            end

            cheat_client.start_silent_aim_rendering = start_silent_aim_rendering
            cheat_client.stop_silent_aim_rendering = stop_silent_aim_rendering

            if Toggles and Toggles.SilentAim and Toggles.SilentAim.Value then
                start_silent_aim_rendering()
            end
        end

        do
            local direction = Vector3.new()
            local interpolated_dir = direction
            local tilt = 0
            local interpolated_tilt = tilt
            local sprinting = false
            local camera_pos = ws.CurrentCamera.CFrame.Position
            local cached_parts = {}
            local last_character = nil
            local death_connection

            local function lerp(a, b, t)
                return a + (b - a) * t
            end

            local function cache_character_parts(character)
                cached_parts = {}
                for _, v in pairs(character:GetDescendants()) do
                    if v:IsA("BasePart") then
                        table.insert(cached_parts, v)
                    end
                end
            end

            local function start_better_flight()
                if cheat_client.feature_connections.better_flight then return end

                local character = plr.Character
                if character then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        death_connection = utility:Connection(humanoid.Died, function()
                            if Toggles.better_flight then
                                Toggles.better_flight:SetValue(false)
                            end
                        end)
                    end
                end

                cheat_client.feature_connections.better_flight_input_began = utility:Connection(uis.InputBegan, function(input, processed)
                    if processed then return end
                    if input.KeyCode == nil then return end

                    local key = tostring(input.KeyCode):gsub("Enum.KeyCode.", "")

                    if key == "LeftControl" then
                        sprinting = true
                    elseif key == "W" then
                        tilt = -20
                        direction = Vector3.new(direction.X, direction.Y, -1)
                    elseif key == "A" then
                        direction = Vector3.new(-1, direction.Y, direction.Z)
                    elseif key == "S" then
                        tilt = 20
                        direction = Vector3.new(direction.X, direction.Y, 1)
                    elseif key == "D" then
                        direction = Vector3.new(1, direction.Y, direction.Z)
                    end
                end)

                cheat_client.feature_connections.better_flight_input_ended = utility:Connection(uis.InputEnded, function(input, processed)
                    if processed then return end
                    if input.KeyCode == nil then return end

                    local key = tostring(input.KeyCode):gsub("Enum.KeyCode.", "")

                    if key == "LeftControl" then
                        sprinting = false
                    elseif key == "W" then
                        tilt = 0
                        direction = Vector3.new(direction.X, direction.Y, 0)
                    elseif key == "A" then
                        direction = Vector3.new(0, direction.Y, direction.Z)
                    elseif key == "S" then
                        tilt = 0
                        direction = Vector3.new(direction.X, direction.Y, 0)
                    elseif key == "D" then
                        direction = Vector3.new(0, direction.Y, direction.Z)
                    end
                end)

                cheat_client.feature_connections.better_flight = utility:Connection(rs.Stepped, LPH_NO_VIRTUALIZE(function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then return end

                    if last_character ~= plr.Character then
                        last_character = plr.Character
                        cache_character_parts(plr.Character)
                    end

                    for _, v in ipairs(cached_parts) do
                        if v and v.Parent then
                            v.Velocity = Vector3.new()
                            v.CanCollide = false
                        end
                    end

                    local root_part = plr.Character.HumanoidRootPart

                    interpolated_dir = interpolated_dir:Lerp((direction * (sprinting and 15 or 5)), 0.2)
                    interpolated_tilt = lerp(interpolated_tilt, tilt * (sprinting and 2 or 1), tilt == 0 and 0.2 or 0.1)

                    root_part.CFrame = root_part.CFrame:Lerp(
                        CFrame.new(root_part.Position, root_part.Position + mouse.UnitRay.Direction) *
                        CFrame.Angles(0, math.rad(0), 0) *
                        CFrame.new(interpolated_dir) *
                        CFrame.Angles(math.rad(interpolated_tilt), 0, 0),
                        0.2
                    )
                end))
            end

            local function stop_better_flight()
                direction = Vector3.new()
                interpolated_dir = direction
                tilt = 0
                interpolated_tilt = tilt
                sprinting = false

                if cheat_client.feature_connections.better_flight then
                    cheat_client.feature_connections.better_flight:Disconnect()
                    cheat_client.feature_connections.better_flight = nil
                end

                if cheat_client.feature_connections.better_flight_input_began then
                    cheat_client.feature_connections.better_flight_input_began:Disconnect()
                    cheat_client.feature_connections.better_flight_input_began = nil
                end

                if cheat_client.feature_connections.better_flight_input_ended then
                    cheat_client.feature_connections.better_flight_input_ended:Disconnect()
                    cheat_client.feature_connections.better_flight_input_ended = nil
                end

                if death_connection then
                    death_connection:Disconnect()
                    death_connection = nil
                end
            end

            cheat_client.start_better_flight = start_better_flight
            cheat_client.stop_better_flight = stop_better_flight
        end

        do
            local flingEnabled = false
            local Y_VELOCITY = 9e9
            local death_connection
            local FLING_FLIGHT_SPEED = 50
            local was_noclip_enabled_fling = false

            local function start_fling()
                if cheat_client.feature_connections.fling then return end

                flingEnabled = true

                local character = plr.Character
                if character then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        death_connection = utility:Connection(humanoid.Died, function()
                            if Toggles.fling then
                                Toggles.fling:SetValue(false)
                            end
                        end)
                    end
                end

                cheat_client.feature_connections.fling = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    local character = plr.Character
                    if not character or not flingEnabled then return end

                    local rootPart = FindFirstChild(character, "HumanoidRootPart")
                    if not rootPart then return end

                    local camCFrame = workspace.CurrentCamera.CFrame
                    local huma = FindFirstChildOfClass(character, "Humanoid")

                    for i, v in next, character:GetDescendants() do
                        if v:IsA("BasePart") then
                            v.Velocity = Vector3.new()
                            v.CanCollide = false
                            if v ~= rootPart then
                                v.RotVelocity = Vector3.new(0, 0, 0)
                            end
                        end
                    end

                    if not was_noclip_enabled_fling and huma then
                        huma:SetStateEnabled(5, false)
                        huma:ChangeState(3)
                    end

                    if rootPart then
                        local lookVector = camCFrame.LookVector
                        local flatLook = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
                        if flatLook.Magnitude > 0.01 then
                            rootPart.CFrame = CFrame.new(rootPart.Position, rootPart.Position + flatLook)
                        end
                    end

                    was_noclip_enabled_fling = true

                    if not cheat_client.custom_flight_functions["GetFocusedTextBox"](uis) then
                        local eVector = Vector3.new()
                        local rVector, lVector, uVector = camCFrame.RightVector, camCFrame.LookVector, camCFrame.UpVector

                        if cheat_client.custom_flight_functions["IsKeyDown"](uis, "W") then eVector += lVector end
                        if cheat_client.custom_flight_functions["IsKeyDown"](uis, "S") then eVector -= lVector end
                        if cheat_client.custom_flight_functions["IsKeyDown"](uis, "D") then eVector += rVector end
                        if cheat_client.custom_flight_functions["IsKeyDown"](uis, "A") then eVector -= rVector end

                        local isHoldingSpace = cheat_client.custom_flight_functions["IsKeyDown"](uis, "Space")
                        if isHoldingSpace then eVector += uVector end
                        if cheat_client.custom_flight_functions["IsKeyDown"](uis, "LeftShift") then eVector -= uVector end

                        local isMovingDown = cheat_client.custom_flight_functions["IsKeyDown"](uis, "LeftShift")
                        if not isMovingDown and rootPart.AssemblyLinearVelocity.Y < 0 then
                            local currentVelocity = rootPart.AssemblyLinearVelocity
                            rootPart.AssemblyLinearVelocity = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
                        end

                        if eVector.Unit.X == eVector.Unit.X then
                            local flight_speed = Options.fling_flight_speed and Options.fling_flight_speed.Value or 50
                            rootPart.AssemblyLinearVelocity = eVector.Unit * flight_speed
                        else
                            local currentVel = rootPart.AssemblyLinearVelocity
                            rootPart.AssemblyLinearVelocity = currentVel * 0.85
                        end

                        local shouldAnchor = eVector == Vector3.new() or rootPart.AssemblyLinearVelocity.Magnitude < 1
                        rootPart.Anchored = shouldAnchor
                    end
                end))

                cheat_client.feature_connections.fling_heartbeat = utility:Connection(rs.Heartbeat, function()
                    if not flingEnabled then return end

                    local character = plr.Character
                    if not character then return end

                    local originalVelocities = {}
                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            originalVelocities[part] = part.AssemblyLinearVelocity
                            part.AssemblyLinearVelocity = Vector3.new(0, Y_VELOCITY, 0)
                        end
                    end

                    rs.RenderStepped:Wait()

                    if not flingEnabled then
                        for part, _ in pairs(originalVelocities) do
                            if part and part.Parent then
                                part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                            end
                        end
                        return
                    end

                    for part, velocity in pairs(originalVelocities) do
                        if part and part.Parent then
                            part.AssemblyLinearVelocity = velocity
                        end
                    end
                end)
            end

            local function stop_fling()
                flingEnabled = false

                rs.Heartbeat:Wait()
                rs.RenderStepped:Wait()

                if cheat_client.feature_connections.fling then
                    cheat_client.feature_connections.fling:Disconnect()
                    cheat_client.feature_connections.fling = nil
                end

                if cheat_client.feature_connections.fling_heartbeat then
                    cheat_client.feature_connections.fling_heartbeat:Disconnect()
                    cheat_client.feature_connections.fling_heartbeat = nil
                end

                if death_connection then
                    death_connection:Disconnect()
                    death_connection = nil
                end

                if plr and plr.Character then
                    local character = plr.Character
                    local huma = FindFirstChildOfClass(character, "Humanoid")
                    local rootPart = FindFirstChild(character, "HumanoidRootPart")

                    if rootPart then
                        rootPart.Anchored = false
                    end

                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                            part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                            part.Velocity = Vector3.new(0, 0, 0)

                            if part.Name ~= "HumanoidRootPart" then
                                if part.Name == "Head" or part.Name == "Torso" then
                                    part.CanCollide = true
                                else
                                    part.CanCollide = false
                                end
                            end
                        end
                    end

                    if huma then
                        huma:SetStateEnabled(5, true)
                        huma:ChangeState(Enum.HumanoidStateType.Physics)
                        task.wait()
                        huma:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end
                end

                was_noclip_enabled_fling = false
            end

            cheat_client.start_fling = start_fling
            cheat_client.stop_fling = stop_fling
        end

        do
            local empty_vector = Vector3.new(0, 0, 0)
    
            local move_position = Vector2.new(0, 0)
            local move_direction = empty_vector
    
            local last_right_button_down = Vector2.new(0, 0)
            local right_mouse_button_down = false
    
            local keys_down = {}
            
            local enum_keycode = Enum.KeyCode
            local zoom_keycode = enum_keycode.Z
    
            local mouse_movement = Enum.UserInputType.MouseMovement
            local mouse_button_2 = Enum.UserInputType.MouseButton2
            
            local begin_state = Enum.UserInputState.Begin
            local end_state = Enum.UserInputState.End
    
            local lock_current_position = Enum.MouseBehavior.LockCurrentPosition
            local default_mouse = Enum.MouseBehavior.Default
    
            local camera = utility:GetCamera()
            local camera_scriptable = Enum.CameraType.Scriptable
            local camera_custom = Enum.CameraType.Custom
    
            local move_keys = {
                [enum_keycode.D] = Vector3.new(1, 0, 0),
                [enum_keycode.A] = Vector3.new(-1, 0, 0),
                [enum_keycode.S] = Vector3.new(0, 0, 1),
                [enum_keycode.W] = Vector3.new(0, 0, -1),
                [enum_keycode.E] = Vector3.new(0, 1, 0),
                [enum_keycode.Q] = Vector3.new(0, -1, 0)
            }
    
            utility:Connection(uis.InputChanged, LPH_NO_VIRTUALIZE(function(input)
                if input.UserInputType == mouse_movement then
                    move_position = move_position + Vector2.new(input.Delta.X, input.Delta.Y)
                end
            end))
    
            local keyboard = {
        		W = 0,
        		A = 0,
        		S = 0,
        		D = 0,
        		E = 0,
        		Q = 0,
        		U = 0,
        		H = 0,
        		J = 0,
        		K = 0,
        		I = 0,
        		Y = 0,
        		Up = 0,
        		Down = 0,
        		LeftShift = 0,
        		RightShift = 0,
    	   }
            
            local function Keypress(action, state, input)
                local freecam_keybind_string = Options.FreecamKeybind and Options.FreecamKeybind.Value
                local freecam_keybind_enum = freecam_keybind_string and Enum.KeyCode[freecam_keybind_string]

                if freecam_keybind_enum and input.KeyCode == freecam_keybind_enum then
                    return Enum.ContextActionResult.Pass
                end

                keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
                return Enum.ContextActionResult.Sink
            end
    
            function StartCapture()
    		    cas:BindActionAtPriority("FreecamKeyboard", Keypress, false, Enum.ContextActionPriority.High.Value,
        			Enum.KeyCode.W, Enum.KeyCode.U,
        			Enum.KeyCode.A, Enum.KeyCode.H,
        			Enum.KeyCode.S, Enum.KeyCode.J,
        			Enum.KeyCode.D, Enum.KeyCode.K,
        			Enum.KeyCode.E, Enum.KeyCode.I,
        			Enum.KeyCode.Q, Enum.KeyCode.Y,
        			Enum.KeyCode.Up, Enum.KeyCode.Down
        		)
    	    end
    
            local function Zero(t)
    			for k, v in pairs(t) do
    				t[k] = v*0
    			end
            end
    	
    		function StopCapture()
    			navSpeed = 1
    			Zero(keyboard)
    			cas:UnbindAction("FreecamKeyboard")
    		end
    
            local calculate_movement = LPH_NO_VIRTUALIZE(function()
                local new_movement = empty_vector
                
                for index, value in next, keys_down do
                    new_movement = new_movement + (move_keys[index] or empty_vector)
                end
                
                return new_movement
            end)
    
            local function input_register(input)
                local key_code = input.KeyCode
    
                if move_keys[key_code] then
                    if input.UserInputState == begin_state then
                        keys_down[key_code] = true
                    elseif input.UserInputState == end_state then
                        keys_down[key_code] = nil
                    end
                else
                    if input.UserInputState == begin_state and shared and Toggles and Toggles.freecam and Toggles.freecam.Value then
                        if input.UserInputType == mouse_button_2 then
                            right_mouse_button_down = true
                            last_right_button_down = Vector2.new(mouse.X, mouse.Y)
                            uis.MouseBehavior = lock_current_position
                        end
                    else
                        if input.UserInputType == mouse_button_2 and shared and Toggles and Toggles.freecam and Toggles.freecam.Value then
                            right_mouse_button_down = false
                            uis.MouseBehavior = default_mouse
                        end
                    end
                end
            end
    
            utility:Connection(mouse.WheelForward, function()
                camera.CoordinateFrame = camera.CoordinateFrame * CFrame.new(0, 0, -5)
            end)
    
            utility:Connection(mouse.WheelBackward, function()
                camera.CoordinateFrame = camera.CoordinateFrame * CFrame.new(0, 0, 5)
            end)
    
            utility:Connection(uis.InputBegan, input_register)
            utility:Connection(uis.InputEnded, input_register)
    
            local function start_freecam_rendering()
                if cheat_client.feature_connections.freecam then return end

                cheat_client.feature_connections.freecam = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    local freecamSpeed = (Options and Options.freecam_speed and Options.freecam_speed.Value) or 16
                    camera.CoordinateFrame = CFrame.new(camera.CoordinateFrame.Position) * CFrame.fromEulerAnglesYXZ(-move_position.Y / 300, -move_position.X / 300, 0) * CFrame.new(calculate_movement() * freecamSpeed)

                    if right_mouse_button_down then
                        local mouse_position = Vector2.new(mouse.X, mouse.Y)

                        uis.MouseBehavior = lock_current_position
                        move_position = move_position - (last_right_button_down - mouse_position)
                        last_right_button_down = mouse_position
                    end
                end))
            end

            local function stop_freecam_rendering()
                if cheat_client.feature_connections.freecam then
                    cheat_client.feature_connections.freecam:Disconnect()
                    cheat_client.feature_connections.freecam = nil
                end
            end

            cheat_client.start_freecam_rendering = start_freecam_rendering
            cheat_client.stop_freecam_rendering = stop_freecam_rendering
        end


        do
            local teleport_debounce = false

            utility:Connection(plr.OnTeleport, function(State)
                if teleport_debounce then
                    return
                end
                teleport_debounce = true

                if cheat_client.config.execute_on_serverhop then
                    local queue_func = queueteleport or queue_on_teleport
                    if queue_func then
                        local success, err = pcall(function()
                            local load = loader_script
                            if readfile and isfile and isfile("bazaar_loader.lua") then
                                load = [[local code=readfile("bazaar_loader.lua") local fn,compileErr=loadstring(code) if not fn then print("[QUEUE ERROR] Compile failed:",compileErr) print("[QUEUE DEBUG] Code preview:",code:sub(1,200)) return end local s,runErr=pcall(fn) if not s then print("[QUEUE ERROR] Runtime failed:",runErr) print("[QUEUE DEBUG] Traceback:",debug.traceback()) end]]
                            end
                            queue_func(load)
                        end)
                    end
                end
            end)
        end
    
        do
            local stats = Services.Stats
            local pingStat = WaitForChild(stats, "PerformanceStats"):WaitForChild("Ping")
            local smoothed_ping = 0

            task.spawn(function()
                while shared and not shared.is_unloading do
                    local raw = pingStat and pingStat:GetValue() or 0
                    smoothed_ping = math.clamp((smoothed_ping * 0.3) + (raw * 0.7), 0, 300)
                    task.wait(0.25)
                end
            end)

            local function adjusted_wait(base, mult)
                mult = mult or 1
                task.wait(base + (math.min(smoothed_ping, 150) / 2000) * mult)
            end

            local chargeThread;
            local function apply_auto_charge(character)
                local mana = WaitForChild(character, "Mana")
                local cached_tool = nil

                pcall(task.cancel, chargeThread)
                chargeThread = task.spawn(function()
                    while shared and not shared.is_unloading do
                        if Toggles.SnapTrain and Toggles.SnapTrain.Value then
                            task.wait(0.01)
                        else
                            if not utility then break end
                            task.wait(utility:random_wait(true))
                        end

                        if not plr.Character or plr.Character ~= character or not utility or not Toggles or not Options then
                            break
                        end

                        local char = plr.Character
                        local mana_val = mana.Value

                        if Toggles.SnapTrain and Toggles.SnapTrain.Value and utility then
                            if Toggles.AutoCharge and Toggles.AutoCharge.Value then
                                Toggles.AutoCharge:SetValue(false)
                            end

                            local tool = FindFirstChildOfClass(char, "Tool")
                            if tool and FindFirstChild(tool, "Spell") and not cached_tool then
                                cached_tool = tool
                            end

                            if cached_tool and cheat_client.spell_cost[cached_tool.Name] then
                                local spell_data = cheat_client.spell_cost[cached_tool.Name][1]
                                local min_cost, max_cost = spell_data[1], spell_data[2]
                                local mid_cost = (min_cost + max_cost) / 2
                                local range = max_cost - min_cost
                                
                                local buffer = math.min(3, math.floor(range / 3))
                                if buffer < 1 then buffer = 0 end

                                if mana_val < (mid_cost - 1) then
                                    utility:charge_mana_until(mid_cost)
                                end

                                if mana_val >= (min_cost + buffer)
                                    and mana_val <= (max_cost - buffer)
                                    and not cs:HasTag(char, "Casting")
                                then
                                    if FindFirstChildOfClass(char, "Tool") ~= cached_tool then
                                        if cached_tool.Parent == plr.Backpack then
                                            char.Humanoid:EquipTool(cached_tool)
                                            adjusted_wait(0.01)
                                        end
                                    end

                                    if utility then
                                        utility:LeftClick()
                                    end

                                    local timeout = 0
                                    repeat
                                        task.wait(0.005)
                                        timeout = timeout + 1
                                    until cs:HasTag(char, "Casting") or not utility or timeout > 20

                                    if cs:HasTag(char, "Casting") then
                                        char.Humanoid:UnequipTools()
                                        
                                        timeout = 0
                                        repeat 
                                            task.wait(0.01)
                                            timeout = timeout + 1
                                        until not cs:HasTag(char, "Casting") or not utility or timeout > 100
                                        
                                        if not utility then return end
                                        task.wait(utility:random_wait(true))

                                        if cached_tool.Parent == plr.Backpack then
                                            char.Humanoid:EquipTool(cached_tool)
                                        end
                                    end
                                end
                            end
                        else
                            cached_tool = nil
                        end

                        if Toggles.AutoCharge and Toggles.AutoCharge.Value
                            and mana_remote
                            and mana_val <= Options.AutoChargeThreshold.Value
                            and not cs:HasTag(char, "Casting")
                        then
                            if Toggles.train_climb and Toggles.train_climb.Value then
                                Toggles.train_climb:SetValue(false)
                            end

                            utility:charge_mana_until(Options.AutoChargeThreshold.Value)
                        end

                        if Toggles.train_climb and Toggles.train_climb.Value then
                            if Toggles.AutoCharge and Toggles.AutoCharge.Value then
                                Toggles.AutoCharge:SetValue(false)
                            end

                            utility:charge_mana_until(100)
                            repeat
                                vim:SendKeyEvent(true, "Space", false, game)
                                adjusted_wait(0.05)
                                vim:SendKeyEvent(false, "Space", false, game)
                                adjusted_wait(0.05)
                            until mana.Value == 0 or not Toggles.train_climb.Value
                        end
                    end
                end)
            end

            local character = plr.Character or plr.CharacterAdded:Wait()
            apply_auto_charge(character)
            utility:Connection(plr.CharacterAdded, apply_auto_charge)
        end


        do
            while shared and not shared.is_unloading and task.wait(0.6) do
                if plr.Backpack and plr.Character and not cs:HasTag(plr.Character, "Danger") and shared and Toggles and Toggles.loop_orderly and Toggles.loop_orderly.Value then
                    local elixir = FindFirstChild(plr.Backpack, "Tespian Elixir")
                    if elixir then
                        plr.Character.Humanoid:EquipTool(elixir)
                        task.wait(0.1)
        
                        local equippedElixir = FindFirstChild(plr.Character, "Tespian Elixir")
                        if equippedElixir and FindFirstChild(equippedElixir, "RemoteEvent") then
                            equippedElixir.RemoteEvent:FireServer(plr.Character.HumanoidRootPart.CFrame, "Part", "Self")
                            task.wait(1.5)
                            plr.Character:BreakJoints()
                            
                            repeat task.wait(0.5)
                            until FindFirstChild(plr.Character, "Immortal")
                        end
                    end
                end
            end
        end
    end
    end, function(err)
        return debug.traceback(err, 2)
    end)

    if not success then
        if key then
            getgenv()[key] = nil
        end
        warn("[hydroxide.sol] Script error:", err)
    end
end
