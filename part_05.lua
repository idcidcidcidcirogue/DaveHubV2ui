                        print("\n[Player Info]")
                        print(string.format("  Players in Game: %d", #plrs:GetPlayers()))
                        print(string.format("  Local Player: %s", plr.Name))
                        print(string.format("  Character Exists: %s", tostring(plr.Character ~= nil)))

                        print("\n[Memory Items]")
                        if mem then
                            local items = {"botstarted", "current_path", "current_point"}
                            for _, item in ipairs(items) do
                                if mem:HasItem(item) then
                                    print(string.format("  %s: %s", item, tostring(mem:GetItem(item))))
                                else
                                    print(string.format("  %s: Not Set", item))
                                end
                            end
                        end

                        print("\n[Active Toggles]")
                        if Toggles then
                            local active_toggles = {}
                            for name, toggle in pairs(Toggles) do
                                if toggle.Value then
                                    table.insert(active_toggles, name)
                                end
                            end
                            print(string.format("  Active: %s", table.concat(active_toggles, ", ")))
                        end
                        library:Notify("Debug info printed to console (F9)")
                    end,
                    DoubleClick = false,
                    Tooltip = "Print debug information to console"
                })
            end
        end

        local status_window

        do
            local group_ui_right = Tabs.Interface:AddRightGroupbox("UI Settings")

            group_ui_right:AddLabel("Ally System")

            group_ui_right:AddToggle("auto_housemate_ally", {
                Text = "Auto Housemate Ally",
                Default = cheat_client.config.auto_housemate_ally,
                Callback = function(state)
                    cheat_client.config.auto_housemate_ally = state
                end
            })

            group_ui_right:AddToggle("auto_friend_ally", {
                Text = "Auto Friend Ally",
                Default = cheat_client.config.auto_friend_ally,
                Callback = function(state)
                    cheat_client.config.auto_friend_ally = state
                end
            })

            group_ui_right:AddToggle("ignore_friendly", {
                Text = "Ignore Friendly",
                Default = cheat_client.config.ignore_friendly,
                Callback = function(state)
                    cheat_client.config.ignore_friendly = state
                end
            })

            group_ui_right:AddLabel("Set Friendly Keybind"):AddKeyPicker("SetFriendlyKeybind", {
                Default = cheat_client.config.friendly_keybind,
                Text = "Set Friendly",
                Mode = "Press",
                Callback = function(Value)
                    local Model = mouse.Target and mouse.Target:FindFirstAncestorOfClass("Model")

                    local clickedPlayer = nil
                    if Model then
                        clickedPlayer = plrs:GetPlayerFromCharacter(Model)
                    end

                    if not clickedPlayer then
                        local currentCamera = workspace.CurrentCamera
                        if currentCamera and currentCamera.CameraSubject then
                            local subject = currentCamera.CameraSubject
                            if subject:IsA("Humanoid") then
                                local character = subject.Parent
                                if character then
                                    clickedPlayer = plrs:GetPlayerFromCharacter(character)
                                end
                            elseif subject:IsA("BasePart") then
                                local character = subject.Parent
                                if character and character:IsA("Model") then
                                    clickedPlayer = plrs:GetPlayerFromCharacter(character)
                                end
                            end
                        end
                    end

                    if clickedPlayer then
                        if cheat_client and cheat_client.friends then
                            local isAlreadyFriend = false
                            local friendIndex = nil

                            for i, v in pairs(cheat_client.friends) do
                                if v == clickedPlayer.UserId then
                                    isAlreadyFriend = true
                                    friendIndex = i
                                    break
                                end
                            end

                            if isAlreadyFriend then
                                table.remove(cheat_client.friends, friendIndex)
                            else
                                cheat_client.friends[#cheat_client.friends + 1] = clickedPlayer.UserId
                            end

                            if cheat_client.save_friends then
                                cheat_client:save_friends()
                            end
                        end
                    end
                end
            })

            group_ui_right:AddDivider()

            group_ui_right:AddButton({
                Text = "Clear Friendly List",
                Func = function()
                    if cheat_client and cheat_client.friends then
                        cheat_client.friends = {}
                        if cheat_client.save_friends then
                            cheat_client:save_friends()
                        end
                        library:Notify("Friendly list cleared", 2)
                    end
                end
            })

            group_ui_right:AddDivider()

            group_ui_right:AddLabel("UI Windows")

            status_window = library:StatusWindow({
                name = "Status Effects"
            })

            group_ui_right:AddToggle("StatusEffects", {
                Text = "Status Effects",
                Default = cheat_client.config.status_effects
            })

            group_ui_right:AddToggle("StatusAutoHide", {
                Text = "Auto Hide When Empty",
                Default = true
            })

            library.StatusFrameEnabled = cheat_client.config.status_effects or false
            library.HideInactiveStatus = true
            library:UpdateStatusFrame()

            local status_pos_file = "HYDROXIDE/bin/status_frame_position.json"
            if library.StatusFrame and isfile and readfile and isfile(status_pos_file) then
                local success, pos_data = pcall(function()
                    return Services.HttpService:JSONDecode(readfile(status_pos_file))
                end)
                if success and pos_data and #pos_data == 4 then
                    library.StatusFrame.Position = UDim2.new(pos_data[1], pos_data[2], pos_data[3], pos_data[4])
                    cheat_client.config.status_frame_position = pos_data
                end
            end

            if library.StatusFrame then
                local status_save_debounce = false
                utility:Connection(library.StatusFrame:GetPropertyChangedSignal("Position"), function()
                    if status_save_debounce then return end
                    status_save_debounce = true

                    task.spawn(function()
                        task.wait(0.05)
                        status_save_debounce = false

                        local pos = library.StatusFrame.Position
                        local posTable = {pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset}
                        cheat_client.config.status_frame_position = posTable

                        if writefile and Services.HttpService then
                            pcall(function()
                                if not isfolder("HYDROXIDE") then makefolder("HYDROXIDE") end
                                if not isfolder("HYDROXIDE/bin") then makefolder("HYDROXIDE/bin") end
                                writefile(status_pos_file, Services.HttpService:JSONEncode(posTable))
                            end)
                        end
                    end)
                end)
            end

            local keybinds_window = library.KeybindFrame

            group_ui_right:AddToggle("KeybindsUi", {
                Text = "Keybinds",
                Default = cheat_client.config.keybinds_ui
            })

            group_ui_right:AddToggle("KeybindsAutoHide", {
                Text = "Hide Inactive Keybinds",
                Default = false
            })

            library.KeybindFrameEnabled = cheat_client.config.keybinds_ui or false
            library:UpdateKeybindFrame()

            local keybind_pos_file = "HYDROXIDE/bin/keybind_frame_position.json"
            if library.KeybindFrame and isfile and readfile and isfile(keybind_pos_file) then
                local success, pos_data = pcall(function()
                    return Services.HttpService:JSONDecode(readfile(keybind_pos_file))
                end)
                if success and pos_data and #pos_data == 4 then
                    library.KeybindFrame.Position = UDim2.new(pos_data[1], pos_data[2], pos_data[3], pos_data[4])
                    cheat_client.config.keybind_frame_position = pos_data
                end
            end

            if library.KeybindFrame then
                local keybind_save_debounce = false
                utility:Connection(library.KeybindFrame:GetPropertyChangedSignal("Position"), function()
                    if keybind_save_debounce then return end
                    keybind_save_debounce = true

                    task.spawn(function()
                        task.wait(0.05)
                        keybind_save_debounce = false

                        local pos = library.KeybindFrame.Position
                        local posTable = {pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset}
                        cheat_client.config.keybind_frame_position = posTable

                        if writefile and Services.HttpService then
                            pcall(function()
                                if not isfolder("HYDROXIDE") then makefolder("HYDROXIDE") end
                                if not isfolder("HYDROXIDE/bin") then makefolder("HYDROXIDE/bin") end
                                writefile(keybind_pos_file, Services.HttpService:JSONEncode(posTable))
                            end)
                        end
                    end)
                end)
            end

            shared.keybinds_window = keybinds_window
        end

        do
            local status_colors = {
                parry_cooldown = Color3.fromRGB(255, 255, 0),
                frostbite = Color3.fromRGB(150, 200, 255),
                burned = Color3.fromRGB(255, 100, 0),
                fire_protection = Color3.fromRGB(255, 150, 0),
                grindstone = Color3.fromRGB(150, 150, 255),
                danger = Color3.fromRGB(255, 0, 0),
                unconscious = Color3.fromRGB(150, 0, 0),
                knocked = Color3.fromRGB(200, 100, 0),
                curse = Color3.fromRGB(150, 0, 150),
                kingsbane = Color3.fromRGB(255, 0, 255),
                lordsbane = Color3.fromRGB(255, 0, 255),
                lanncool = Color3.fromRGB(255, 0, 255),
                snapcool = Color3.fromRGB(255, 0, 255),
                flockcool = Color3.fromRGB(128, 100, 255),
                verto = Color3.fromRGB(100, 255, 100),
                spin_kick = Color3.fromRGB(255, 200, 100),
                feather_feet = Color3.fromRGB(200, 255, 200)
            }

            local verto_cooldown_active = false
            local verto_cooldown_end_time = 0

            local fire_protection_active = false
            local fire_protection_end_time = 0

            local feather_feet_active = false
            local feather_feet_end_time = 0

            local kingsbane_active = false
            local kingsbane_end_time = 0

            local lordsbane_active = false
            local lordsbane_end_time = 0

            local lanncool_active = false
            local lanncool_end_time = 0

            local snapcool_active = false
            local snapcool_end_time = 0

            local gate_feather_active = false
            local gate_feather_end_time = 0

            local flockcool_active = false
            local flockcool_end_time = 0

            local function formatTimer(name, remaining_time)
                local minutes = math.floor(remaining_time / 60)
                local seconds = math.floor(remaining_time % 60)
                if minutes > 0 then
                    return ("%s (%dm %ds)"):format(name, minutes, seconds)
                else
                    return ("%s (%ds)"):format(name, seconds)
                end
            end

            local function update_status()
                if not (Toggles and Toggles.StatusEffects and Toggles.StatusEffects.Value) then
                    return
                end
                
                local character = plr.Character
                if not character then 
                    return 
                end
                
                if status_window then
                    status_window:Clear()
                end
                
                if FindFirstChild(character, "ParryCool") then
                    status_window:AddItem("Parry Cooldown", status_colors.parry_cooldown)
                end
                
                local frost = FindFirstChild(character, "Frostbitten")
                if frost then
                    local frostType = FindFirstChild(frost, "Lesser") and "Frostbite (Lesser)" or "Frostbite"
                    status_window:AddItem(frostType, status_colors.frostbite)
                end
                
                if FindFirstChild(character, "Burned") then
                    status_window:AddItem("Burned", status_colors.burned)
                end
                
                if FindFirstChild(character, "ArmorPolished") then
                    status_window:AddItem("Grindstone", status_colors.grindstone)
                end
                
                
                if cs:HasTag(character, "Unconscious") then
                    status_window:AddItem("Unconscious", status_colors.unconscious)
                elseif cs:HasTag(character, "Knocked") then
                    status_window:AddItem("Knocked", status_colors.knocked)
                end
                
                local curseCount = 0
                local children = character:GetChildren()
                for i = 1, #children do
                    local child = children[i]
                    if child.Name == "CurseMP" and child:IsA("NumberValue") then
                        curseCount = curseCount + 1
                    end
                end
                if curseCount > 0 then
                    local curse_text = ("%d Curse Stacks%s"):format(curseCount, curseCount > 1 and "s" or "")
                    status_window:AddItem(curse_text, status_colors.curse)
                end

                local dmgMult = 1
                for i = 1, #children do
                    local child = children[i]
                    if child.Name == "CurseMP" and child:IsA("NumberValue") then
                        local toAdd = 1 + child.Value
                        if toAdd > 1 then
                            dmgMult = dmgMult * toAdd
                        end
                    end
                end

                if FindFirstChild(character, "Burned") then
                    dmgMult = dmgMult * 1.3
                end

                local frost = FindFirstChild(character, "Frostbitten")
                if frost then
                    dmgMult = dmgMult * (FindFirstChild(frost, "Lesser") and 1.2 or 1.3)
                end

                if dmgMult > 1 then
                    local damage_text = ("Damage x%.2f"):format(dmgMult)
                    status_window:AddItem(damage_text, Color3.fromRGB(255, 150, 50))
                end
                
                local boosts = FindFirstChild(character, "Boosts")
                if boosts then
                    local speed = FindFirstChild(boosts, "SpeedBoost")
                    local attack = FindFirstChild(boosts, "AttackSpeedBoost")
                    local damage = FindFirstChild(boosts, "HaseldanDamageMultiplier")
                    
                    if speed and speed.Value == 8 and attack and attack.Value == 5 then
                        if not kingsbane_active and cs:HasTag(character, "NoPotions") then
                            kingsbane_active = true
                            kingsbane_end_time = tick() + 120
                        end
                    end

                    if damage then
                        if not lordsbane_active and cs:HasTag(character, "NoPotions") then
                            lordsbane_active = true
                            lordsbane_end_time = tick() + 120
                        end
                    end
                end
                
                if cs:HasTag(character, "VertoCD") then
                    if not verto_cooldown_active then
                        verto_cooldown_active = true
                        verto_cooldown_end_time = tick() + 20
                    end
                end

                if cs:HasTag(character, "LannCool") then
                    if not lanncool_active then
                        lanncool_active = true
                        lanncool_end_time = tick() + 20
                    end
                end

                if cs:HasTag(character, "SnapCool") and FindFirstChild(character, "GateOut") then
                    if not snapcool_active then
                        snapcool_active = true
                        snapcool_end_time = tick() + 8
                    end
                end

                if cs:HasTag(character, "RecentFlock") then
                    if not flockcool_active then
                        flockcool_active = true
                        flockcool_end_time = tick() + 25
                    end
                end

                if verto_cooldown_active then
                    local remaining_time = math.max(0, verto_cooldown_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Verto CD", remaining_time)
                        status_window:AddItem(timer_text, status_colors.verto)
                    else
                        verto_cooldown_active = false
                        verto_cooldown_end_time = 0
                    end
                end

                if lanncool_active then
                    local remaining_time = math.max(0, lanncool_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Lannis CD", remaining_time)
                        status_window:AddItem(timer_text, status_colors.lanncool)
                    else
                        lanncool_active = false
                        lanncool_end_time = 0
                    end
                end

                local gate_cd_visible = false
                if snapcool_active then
                    local remaining_time = math.max(0, snapcool_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Gate CD", remaining_time)
                        status_window:AddItem(timer_text, status_colors.snapcool)
                        gate_cd_visible = true
                    else
                        snapcool_active = false
                        snapcool_end_time = 0
                    end
                elseif FindFirstChild(character, "GateOut") then
                    status_window:AddItem("Gate CD", status_colors.snapcool)
                    gate_cd_visible = true
                end

                if cs:HasTag(character, "SnapCool") and not gate_cd_visible then
                    status_window:AddItem("SnapCool", status_colors.snapcool)
                end

                if flockcool_active then
                    local remaining_time = math.max(0, flockcool_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Flock CD", remaining_time)
                        status_window:AddItem(timer_text, status_colors.flockcool)
                    else
                        flockcool_active = false
                        flockcool_end_time = 0
                    end
                end

                if FindFirstChild(character, "FireProtection") then
                    if not fire_protection_active and cs:HasTag(character, "NoPotions") then
                        fire_protection_active = true
                        fire_protection_end_time = tick() + 300
                    end
                end

                if fire_protection_active then
                    local remaining_time = math.max(0, fire_protection_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Fire Protection", remaining_time)
                        status_window:AddItem(timer_text, status_colors.fire_protection)
                    else
                        fire_protection_active = false
                        fire_protection_end_time = 0
                    end
                elseif FindFirstChild(character, "FireProtection") then
                    status_window:AddItem("Fire Protection", status_colors.fire_protection)
                end

                if FindFirstChild(character, "NoFall") then
                    if FindFirstChild(character, "TPSafe") then
                        if not gate_feather_active then
                            gate_feather_active = true
                            gate_feather_end_time = tick() + 4
                        end
                    elseif not feather_feet_active and cs:HasTag(character, "NoPotions") then
                        feather_feet_active = true
                        feather_feet_end_time = tick() + 30
                    end
                end

                if gate_feather_active then
                    local remaining_time = math.max(0, gate_feather_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("No Fall", remaining_time)
                        status_window:AddItem(timer_text, Color3.fromRGB(200, 255, 200))
                    else
                        gate_feather_active = false
                        gate_feather_end_time = 0
                    end
                elseif feather_feet_active then
                    local remaining_time = math.max(0, feather_feet_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Feather Feet", remaining_time)
                        status_window:AddItem(timer_text, Color3.fromRGB(200, 255, 200))
                    else
                        feather_feet_active = false
                        feather_feet_end_time = 0
                    end
                elseif FindFirstChild(character, "NoFall") then
                    status_window:AddItem("Feather Feet", Color3.fromRGB(200, 255, 200))
                end

                if kingsbane_active then
                    local remaining_time = math.max(0, kingsbane_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Kingsbane", remaining_time)
                        status_window:AddItem(timer_text, status_colors.kingsbane)
                    else
                        kingsbane_active = false
                        kingsbane_end_time = 0
                    end
                elseif FindFirstChild(character, "Boosts") then
                    local boosts = FindFirstChild(character, "Boosts")
                    local speed = FindFirstChild(boosts, "SpeedBoost")
                    local attack = FindFirstChild(boosts, "AttackSpeedBoost")
                    if speed and speed.Value == 8 and attack and attack.Value == 5 then
                        status_window:AddItem("Kingsbane", status_colors.kingsbane)
                    end
                end

                if lordsbane_active then
                    local remaining_time = math.max(0, lordsbane_end_time - tick())
                    if remaining_time > 0 then
                        local timer_text = formatTimer("Lordsbane", remaining_time)
                        status_window:AddItem(timer_text, status_colors.Lordsbane)
                    else
                        lordsbane_active = false
                        lordsbane_end_time = 0
                    end
                elseif FindFirstChild(character, "Boosts") then
                    local boosts = FindFirstChild(character, "Boosts")
                    local damage = FindFirstChild(boosts, "HaseldanDamageMultiplier")
                    if damage then
                        status_window:AddItem("Lordsbane", status_colors.lordsbane)
                    end
                end

                library:UpdateStatusFrame()
            end

            local status_update_connection
            local character_connections = {}
            
            local function setup(character)
                for _, conn in pairs(character_connections) do
                    conn:Disconnect()
                end
                character_connections = {}

                character_connections[#character_connections + 1] = utility:Connection(cs:GetInstanceRemovedSignal("VertoCD"), function(instance)
                    if instance == character and verto_cooldown_active then
                        verto_cooldown_active = false
                        verto_cooldown_end_time = 0
                    end
                end)

                character_connections[#character_connections + 1] = utility:Connection(character.ChildAdded, function(child)
                    if Toggles and Toggles.StatusEffects and Toggles.StatusEffects.Value then
                        task.defer(update_status)
                    end
                end)
                
                character_connections[#character_connections + 1] = utility:Connection(character.ChildRemoved, function(child)
                    if Toggles and Toggles.StatusEffects and Toggles.StatusEffects.Value then
                        task.defer(update_status)
                    end
                end)

                if Toggles and Toggles.StatusEffects and Toggles.StatusEffects.Value then
                    task.defer(update_status)
                end
            end
            
            local function char_added(character)
                if character then
                    setup(character)
                end
            end
            
            if plr.Character then
                char_added(plr.Character)
            end
            
            local player_connection = utility:Connection(plr.CharacterAdded, char_added)

            local function start_status_updates()
                if cheat_client.feature_connections.status_updates then return end

                local heartbeat_counter = 0
                local heartbeat_interval = 30

                cheat_client.feature_connections.status_updates = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    heartbeat_counter = heartbeat_counter + 1
                    if heartbeat_counter >= heartbeat_interval then
                        heartbeat_counter = 0
                        if plr.Character then
                            update_status()
                        end
                    end
                end))
            end

            local function stop_status_updates()
                if cheat_client.feature_connections.status_updates then
                    cheat_client.feature_connections.status_updates:Disconnect()
                    cheat_client.feature_connections.status_updates = nil
                end
            end

            Toggles.StatusEffects:OnChanged(function()
                local state = Toggles.StatusEffects.Value
                cheat_client.config.status_effects = state
                library.StatusFrameEnabled = state
                library:UpdateStatusFrame()

                if state then
                    start_status_updates()
                else
                    stop_status_updates()
                end
            end)

            if Toggles and Toggles.StatusEffects and Toggles.StatusEffects.Value then
                start_status_updates()
            end

            Toggles.StatusAutoHide:OnChanged(function()
                local state = Toggles.StatusAutoHide.Value
                library.HideInactiveStatus = state
                library:UpdateStatusFrame()
            end)

            Toggles.KeybindsUi:OnChanged(function()
                local state = Toggles.KeybindsUi.Value
                cheat_client.config.keybinds_ui = state
                library.KeybindFrameEnabled = state
                library:UpdateKeybindFrame()
            end)

            Toggles.KeybindsAutoHide:OnChanged(function()
                local state = Toggles.KeybindsAutoHide.Value
                library.HideInactiveKeybinds = state
                library:RefreshKeybindVisibility()
            end)
        end


        local group_keybinds = Tabs.Interface:AddRightGroupbox("Keybind Settings")

        if game.PlaceId == 3541987450 and not LPH_OBFUSCATED then
            group_keybinds:AddLabel("PS Heal Keybind"):AddKeyPicker("PsHealButtonKeybind", {
                Default = cheat_client.config.ps_heal_button_keybind,
                Text = "PS Heal Button",
                Mode = "Press",
                Callback = function(Value)
                    pcall(function()
                        fireclickdetector(workspace.PrivateServerArena.HealingPads.Part.ClickDetector)
                    end)
                end
            })

            Options.PsHealButtonKeybind:OnChanged(function()
                cheat_client.config.ps_heal_button_keybind = Options.PsHealButtonKeybind.Value
            end)
        end

        group_keybinds:AddLabel("Instant Menu Key"):AddKeyPicker("MenuKey", {
            Default = cheat_client.config.instant_menu_keybind,
            Text = "Instant Menu",
            Mode = "Press",
            Callback = function(Value)
                rps.Requests.ReturnToMenu:InvokeServer()
            end
        })

        Options.MenuKey:OnChanged(function()
            cheat_client.config.instant_menu_keybind = Options.MenuKey.Value
        end)

        do
            if shared.SaveManager and shared.ThemeManager then
                local config_folder = game.PlaceId == 14341521240 and "HYDROXIDE/rlp_configs" or "HYDROXIDE/configs"
                shared.SaveManager:SetFolder(config_folder)
                shared.ThemeManager:SetFolder("HYDROXIDE")

                shared.SaveManager:SetIgnoreIndexes({ "SavedPaths" })

                shared.SaveManager.OnConfigLoaded = function(configName)
                    if cheat_client.config.persistent_configs and mem and configName then
                        mem:SetItem("loaded_config", configName)
                    end

                    if Toggles.blatant_mode then
						mem:SetItem("blatant", "true")
                        Toggles.blatant_mode:SetValue(cheat_client.config.blatant_mode)
                    end

                    if Toggles.streamer_mode and cheat_client.config.streamer_mode then
                        if cheat_client.config.custom_name_spoof and cheat_client.config.custom_name_spoof ~= "" then
                            if not original_names[plr] then
                                local originalName
                                repeat
                                    task.wait(0.1)
                                    originalName = cheat_client:get_name(plr)
                                until originalName and originalName ~= "nil" and originalName ~= ""
                                original_names[plr] = originalName
                            end
                            task.wait(0.1)
                            cheat_client:spoof_name(cheat_client.config.custom_name_spoof)
                        end
                        Toggles.streamer_mode:SetValue(true)
                    end

                    pcall(function()
                        if cheat_client.config.char_custom_enabled then
                            if Toggles.char_customization_master then
                                task.defer(function()
                                    task.wait(0.5)
                                    if cheat_client.config.char_custom_face ~= "" then
                                        cheat_client.char_custom_enabled.face = true
                                    end

                                    if cheat_client.config.char_custom_shirt ~= "" then
                                        cheat_client.char_custom_enabled.shirt = true
                                    end
                                    if cheat_client.config.char_custom_pants ~= "" then
                                        cheat_client.char_custom_enabled.pants = true
                                    end
                                    if cheat_client.config.char_custom_accessories ~= "" then
                                        cheat_client.char_custom_enabled.accessories = true
                                    end
                                    local default_white = Color3.fromRGB(255, 255, 255)
                                    if cheat_client.config.char_custom_skin_color ~= default_white then
                                        cheat_client.char_custom_enabled.skin_color = true
                                    end
                                    if cheat_client.config.char_custom_rlface_color ~= default_white then
                                        cheat_client.char_custom_enabled.rlface_color = true
                                    end
                                    if cheat_client.config.char_custom_clothing_dye ~= default_white then
                                        cheat_client.char_custom_enabled.clothing_dye = true
                                    end

                                    Toggles.char_customization_master:SetValue(true)
                                end)
                            end
                        end
                    end)
                end

                shared.SaveManager:BuildConfigSection(Tabs.Config)
                shared.ThemeManager:ApplyToTab(Tabs.Config)

                local UtilityGroup = Tabs.Config:AddRightGroupbox("Utility")
                UtilityGroup:AddButton({
                    Text = "Unload Script",
                    Func = function()
                        if shared and shared.is_unloading then
                            return
                        end

                        utility:Unload()
                    end
                })


                UtilityGroup:AddButton({
                    Text = "Join Discord",
                    Func = function()
                        local json = {
                            ["cmd"] = "INVITE_BROWSER",
                            ["args"] = {
                                ["code"] = "fnpNyCsG4u"
                            },
                            ["nonce"] = 'a'
                        }

                        local success, result = pcall(function()
                            local req = http_request or request or syn.request
                            return req({
                                Url = 'http://127.0.0.1:6463/rpc?v=1',
                                Method = 'POST',
                                Headers = {
                                    ['Content-Type'] = 'application/json',
                                    ['Origin'] = 'https://discord.com'
                                },
                                Body = Services.HttpService:JSONEncode(json)
                            }).Body
                        end)

                        if not success then
                            library:Notify("Discord not detected or RPC failed", 3)
                        end
                    end
                })

                UtilityGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
                    Default = cheat_client.config.menu_keybind,
                    NoUI = true,
                    Text = "Menu keybind"
                })

                UtilityGroup:AddLabel("Unload bind"):AddKeyPicker("UnloadKeybind", {
                    Default = cheat_client.config.unload_keybind,
                    Text = "Unload Script",
                    Mode = "Toggle",
                    Callback = function(Value)
                        if shared and shared.is_unloading then
                            return
                        end

                        utility:Unload()
                    end
                })

                library.ToggleKeybind = Options.MenuKeybind
                Options.MenuKeybind:OnChanged(function()
                    cheat_client.config.menu_keybind = Options.MenuKeybind.Value
                end)

                Options.UnloadKeybind:OnChanged(function()
                    if cheat_client and cheat_client.config then
                        cheat_client.config.unload_keybind = Options.UnloadKeybind.Value
                    end
                end)

                if cheat_client.config.persistent_configs and persisted_config_name and persisted_config_name ~= "" then
                    local success, err = shared.SaveManager:Load(persisted_config_name)

                    if success then
                        library:Notify(string.format("Loaded persistent config: %s", persisted_config_name))
                    else
                        shared.SaveManager:LoadAutoloadConfig()
                    end
                else
                    if not shared.SaveManager.CurrentConfig or shared.SaveManager.CurrentConfig == "" then
                        shared.SaveManager:LoadAutoloadConfig()
                    end
                end

                task.spawn(function()
                    task.wait(0.5)
                    local keybind = Options.MenuKeybind.Value
                    local keybind_str = keybind and tostring(keybind) or "RightShift"
                    library:Notify("Press " .. keybind_str .. " to open menu", 8)
                end)

                task.spawn(function()
                    local success, err = pcall(function()
                        local timeout = 0
                        repeat
                            task.wait(0.1)
                            timeout = timeout + 1
                        until #plrs:GetPlayers() > 0 or timeout > 50

                        task.wait(0.5)

                    if Toggles.PlayerEsp and Toggles.PlayerEsp.Value then
                        cheat_client.player_esp_objects = cheat_client.player_esp_objects or {}
                        for _, player in pairs(plrs:GetPlayers()) do
                            if player ~= plr and not cheat_client.player_esp_objects[player] then
                                cheat_client.player_esp_objects[player] = cheat_client:add_player_esp(player)
                            end
                        end
                        cheat_client.esp_rendering.start_player_esp()
                    end

                    if cheat_client.esp_rendering.update_chams then
                        cheat_client.esp_rendering.update_chams()
                    end

                    if Toggles.TrinketEsp and Toggles.TrinketEsp.Value then
                        cheat_client.esp_rendering.start_trinket_esp()
                    end

                    if Toggles.FallionEsp and Toggles.FallionEsp.Value then
                        if game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 then
                            if FindFirstChild(ws, "NPCs") then
                                cheat_client.fallion_esp_objects = cheat_client.fallion_esp_objects or {}
                                for _, fallion in next, ws.NPCs:GetChildren() do
                                    if fallion.Name == "Fallion" and not cheat_client.fallion_esp_objects[fallion] then
                                        cheat_client:add_fallion_esp(fallion, fallion.Name)
                                    end
                                end
                            end
                        end
                        cheat_client.esp_rendering.start_fallion_esp()
                    end

                    if Toggles.NpcEsp and Toggles.NpcEsp.Value then
                        if FindFirstChild(ws, "NPCs") then
                            cheat_client.npc_esp_objects = cheat_client.npc_esp_objects or {}
                            for _, object in next, ws.NPCs:GetChildren() do
                                local is_normal_npc = FindFirstChildOfClass(object, 'Pants') and FindFirstChild(object, 'Humanoid') and FindFirstChild(object, 'Torso')
                                local is_eagle = object.Name == "The Eagle" and FindFirstChild(object, 'Humanoid') and FindFirstChild(object, 'HumanoidRootPart')

                                if (is_normal_npc or is_eagle) and not cheat_client.npc_esp_objects[object] then
                                    cheat_client:add_npc_esp(object, object.Name)
                                end
                            end
                        end
                        cheat_client.esp_rendering.start_npc_esp()
                    end

                    if Toggles.IngredientEsp and Toggles.IngredientEsp.Value then
                        cheat_client.esp_rendering.start_ingredient_esp()
                    end

                    if Toggles.ore_esp and Toggles.ore_esp.Value then
                        cheat_client.esp_rendering.start_ore_esp()
                    end
                    end)

                    if not success then
                        warn("[HXSOL] failed to initialize ESP in auto-load:", err)
                    end
                end)
            else
                local group_config = Tabs.Config:AddLeftGroupbox("Config Settings")
                group_config:AddLabel("SaveManager not available - Config system disabled")
            end
        end
    end

    do
        local model_path = "HYDROXIDE/bin/watched.rbxm"
        local legit_intent_gui = nil
        local range = 100

        if not isfolder("HYDROXIDE") then
            makefolder("HYDROXIDE")
        end

        if not isfile(model_path) then
            local success, result = pcall(function()
                return game:HttpGet("https://hydroxide.solutions/watched.rbxm")
            end)

            if success and result then
                writefile(model_path, result)
            else
                warn("failed to download intent model")
            end
        end

        if isfile(model_path) then
            local asset = getcustomasset(model_path)
            local success, model = pcall(function()
                return game:GetObjects(asset)[1]
            end)

            if success and model then
                legit_intent_gui = model
            else
                warn("failed to load intent model:", model)
            end
        end

        local function create_watched_gui(character)
            if not legit_intent_gui or not (Toggles and Toggles.LegitIntent and Toggles.LegitIntent.Value) then 
                return 
            end
            
            if FindFirstChild(character, "Watched") then 
                return 
            end
            
            repeat task.wait(0.05) until FindFirstChild(character, "HumanoidRootPart")
            local root_part = FindFirstChild(character, "HumanoidRootPart")
            if not root_part then 
                return 
            end
            
            local eye = legit_intent_gui:Clone()
            local display = FindFirstChild(eye, "Tool")
            if not display then 
                return 
            end
            
            local tool = FindFirstChildOfClass(character, "Tool")
            display.Text = tool and tool.Name or ""

            eye.Parent = hidden_folder
            eye.Adornee = root_part
            eye.Name = "Watched"
            eye.Active = false
            watched_guis[character] = {gui = eye, display = display}

            utility:Connection(character.ChildAdded, function(object)
                if object:IsA("Tool") then
                    display.Text = object.Name
                end
            end)

            utility:Connection(character.ChildRemoved, function(object)
                if object:IsA("Tool") then
                    display.Text = ""
                end
            end)
            
            local connection
            local heartbeat_counter = 0
            connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                heartbeat_counter = heartbeat_counter + 1

                if heartbeat_counter % 4 ~= 0 then return end

                if not character.Parent then
                    connection:Disconnect()
                    return
                end

                local hrp = FindFirstChild(character, "HumanoidRootPart")
                if hrp then
                    eye.Adornee = hrp
                    local camera_pos = ws.CurrentCamera.CFrame.Position
                    local distance = (camera_pos - hrp.Position).Magnitude

                    if distance < range then
                        ts:Create(display, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
                    else
                        ts:Create(display, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
                    end
                else
                    eye:Destroy()
                    watched_guis[character] = nil
                    connection:Disconnect()
                end
            end))
        end

        local function remove_watched_gui(character)
            local watched = watched_guis[character]
            if watched and watched.gui then
                ts:Create(watched.display, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
                task.wait(0.25)
                watched.gui:Destroy()
                watched_guis[character] = nil
            end
        end
        
        cheat_client.legit_intent_cleanup = function()
            for character, watched in pairs(watched_guis) do
                if watched and watched.gui then
                    watched.gui:Destroy()
                    watched_guis[character] = nil
                end
            end
        end

        local legit_intent_player_connections = {}
        local function connect_player_legit_intent(player)
            if player == plr then return end

            if legit_intent_player_connections[player] then
                for _, conn in pairs(legit_intent_player_connections[player]) do
                    conn:Disconnect()
                end
            end
            legit_intent_player_connections[player] = {}

            if player.Character then
                create_watched_gui(player.Character)
            end

            legit_intent_player_connections[player].characterAdded = utility:Connection(player.CharacterAdded, function(character)
                if shared and Toggles and Toggles.LegitIntent and Toggles.LegitIntent.Value then
                    create_watched_gui(character)
                end
            end)

            legit_intent_player_connections[player].characterRemoving = utility:Connection(player.CharacterRemoving, function(character)
                if watched_guis[character] then
                    remove_watched_gui(character)
                end
            end)
        end

        local function disconnect_player_legit_intent(player)
            if legit_intent_player_connections[player] then
                for _, conn in pairs(legit_intent_player_connections[player]) do
                    if conn and conn.Connected then
                        conn:Disconnect()
                    end
                end
                legit_intent_player_connections[player] = nil
            end

            if player.Character and watched_guis[player.Character] then
                remove_watched_gui(player.Character)
            end
        end

        local function setup()
            if not (Toggles and Toggles.LegitIntent and Toggles.LegitIntent.Value) then
                return
            end

            for _, player in pairs(plrs:GetPlayers()) do
                connect_player_legit_intent(player)
            end

            utility:Connection(plrs.PlayerAdded, function(player)
                if Toggles and Toggles.LegitIntent and Toggles.LegitIntent.Value then
                    connect_player_legit_intent(player)
                end
            end)

            utility:Connection(plrs.PlayerRemoving, disconnect_player_legit_intent)
        end

        cheat_client.legit_intent_setup = function()
            if legit_intent_gui then
                setup()
            end
        end
        
        if legit_intent_gui and Toggles and Toggles.LegitIntent and Toggles.LegitIntent.Value then
            setup()
        end
    end

    do
        cheat_client.proximity_cleanup = function()
            if proximity_connection then
                proximity_connection:Disconnect();
                proximity_connection = nil
            end

            if proximity_gui and proximity_gui.Parent then
                proximity_gui:Destroy()
                proximity_gui = nil
                proximity_label = nil
            end
        end

        local function setup()
            if not (Toggles and Toggles.proximity_notifier and Toggles.proximity_notifier.Value) then
                return
            end

            if not proximity_gui then
                proximity_gui = Instance.new("ScreenGui")
                proximity_gui.Name = "NearbyNotifier"
                proximity_gui.ResetOnSpawn = false
                proximity_gui.Parent = hidden_folder

                proximity_label = Instance.new("TextLabel")
                proximity_label.Size = UDim2.new(0, 400, 0, 50)
                proximity_label.Position = UDim2.new(0.5, -200, 0, 150)
                proximity_label.BackgroundTransparency = 1
                proximity_label.TextColor3 = Color3.fromRGB(255, 255, 255)
                proximity_label.TextStrokeTransparency = 0
                proximity_label.TextSize = 32
                proximity_label.Font = Enum.Font.SourceSansBold
                proximity_label.Text = ""
                proximity_label.Visible = false
                proximity_label.Parent = proximity_gui
            end

            local heartbeat_counter = 0
            proximity_connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                heartbeat_counter = heartbeat_counter + 1

                if heartbeat_counter % 6 ~= 0 then return end

                local threshold = Options.proximity_distance and Options.proximity_distance.Value or 100
                if threshold == 0 then
                    if proximity_label then
                        proximity_label.Visible = false
                    end
                    return
                end

                local my_char = plr.Character
                if not my_char then
                    if proximity_label then
                        proximity_label.Visible = false
                    end
                    return
                end

                local my_hrp = FindFirstChild(my_char, "HumanoidRootPart")
                if not my_hrp then
                    if proximity_label then
                        proximity_label.Visible = false
                    end
                    return
                end

                local nearest_player = nil
                local nearest_dist = math.huge
                local ignore_allies = Toggles.proximity_ignore_allies and Toggles.proximity_ignore_allies.Value or false

                for _, player in next, plrs:GetPlayers() do
                    if player ~= plr then
                        if ignore_allies and cheat_client:is_friendly(player) then
                            continue
                        end

                        local their_char = player.Character
                        if their_char then
                            local their_hrp = FindFirstChild(their_char, "HumanoidRootPart")
                            if their_hrp then
                                local dist = (my_hrp.Position - their_hrp.Position).Magnitude
                                if dist <= threshold and dist < nearest_dist then
                                    nearest_dist = dist
                                    nearest_player = player
                                end
                            end
                        end
                    end
                end

                if nearest_player and proximity_label then
                    local spoofed_name = cheat_client:get_name(nearest_player)
                    local real_name = nearest_player.Name
                    local display_name = string.format("%s (%s)", spoofed_name, real_name)
                    proximity_label.Text = string.format("%s is nearby! [%d]", display_name, math.floor(nearest_dist))
                    proximity_label.Visible = true
                elseif proximity_label then
                    proximity_label.Visible = false
                end
            end))
        end

        cheat_client.proximity_setup = function()
            setup()
        end

        if Toggles and Toggles.proximity_notifier and Toggles.proximity_notifier.Value then
            setup()
        end
    end

    do
        local function getPing()
            local success, ping = pcall(function()
                return Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping'):GetValue()
            end)
            return success and ping or 0
        end

        do
            old_hastag = hookfunction(cs.HasTag, function(self, object, tag)
                if not checkcaller() then
                    if object == plr.Character then
                        if tag == "Acrobat" and shared and Toggles and Toggles.spoof_acrobat and Toggles.spoof_acrobat.Value then
                            return true
                        elseif tag == "The Soul" and shared and Toggles and Toggles.spoof_the_soul and Toggles.spoof_the_soul.Value then
                            return true
                        end
                    end
                end
                return old_hastag(self, object, tag)
            end)
        end

        do
            local active_connections = {}

            local function sensitive(tbl, key)
                for k, _ in pairs(tbl) do
                    if typeof(k) == "string" and k:lower() == key:lower() then
                        return true
                    end
                end
                return false
            end

            if game.PlaceId == 14341521240 then
                local dialogue = FindFirstChild(rps.Requests, "Dialogue")
                if dialogue then
                    dialogue_remote = dialogue
                end
            end

            for _, remote in pairs(rps.Requests:GetChildren()) do
                if remote:IsA("RemoteEvent") then
                    local connection
                    connection = utility:Connection(remote.OnClientEvent, function(data)
                        if typeof(data) == "table" and (sensitive(data, "choices") or sensitive(data, "speaker")) then
                            if not dialogue_remote then
                                dialogue_remote = remote

                                if shared and shared.setupAutoDialogue then
                                    shared.setupAutoDialogue()
                                end

                                if Toggles and Toggles.auto_dialogue and Toggles.auto_dialogue.Value then
                                    if plr.Character and FindFirstChild(plr.Character, "InDialogue") then
                                        task.defer(function()
                                            if shared.auto_dialogue_handler then
                                                shared.auto_dialogue_handler(data)
                                            end
                                        end)
                                    end
                                end
                                
                                for _, conn in pairs(active_connections) do
                                    conn:Disconnect()
                                end
                                active_connections = {}
                                active_connections[#active_connections + 1] = connection
                            end
                        end
                    end)
                    active_connections[#active_connections + 1] = connection
                end
            end
        end

        do
            local function attempt_mana_remote_detection(char)
                mana_remote = nil
                
                local humanoid = WaitForChild(char, "Humanoid", 5)
                if not humanoid then return end
                
                local handler = WaitForChild(char, "CharacterHandler", 5)
                if not handler then return end
                
                local remotes = WaitForChild(handler, "Remotes", 5)
                if not remotes then return end
                
                local forcefield = FindFirstChildOfClass(char, "ForceField")
                
                if forcefield then
                    local connection
                    connection = utility:Connection(char.ChildRemoved, function(child)
                        if child == forcefield or child:IsA("ForceField") then
                            connection:Disconnect()
                        end
                    end)

                    while shared and not shared.is_unloading and forcefield and forcefield:IsDescendantOf(game) do
                        task.wait(0.5)
                    end
                    
                    if connection then
                        connection:Disconnect()
                    end
                end
                
                task.wait(0.3)
                
                local charge_key = Enum.KeyCode.G
                vim:SendKeyEvent(true, charge_key, false, game)
                task.wait(0.15)
                vim:SendKeyEvent(false, charge_key, false, game)
                task.wait(0.2)
            end

            local function mana_cleanup(char)
                mana_remote = nil
                
                task.spawn(function()
                    attempt_mana_remote_detection(char)
                end)
            end

            if plr.Character then 
                mana_cleanup(plr.Character)
                task.spawn(function()
                    attempt_mana_remote_detection(plr.Character)
                end)
            end
            
            utility:Connection(plr.CharacterAdded, function(char)
                mana_cleanup(char)
                task.spawn(function()
                    attempt_mana_remote_detection(char)
                end)
            end)
        end
    end
    
    do
        utility:setup_error_webhook()

        do
            aimbot_fov_circle = utility:Create("Circle", {
                Visible = false,
                Radius = 100,
                Transparency = 1,
                Thickness = 1,
                Color = Color3.fromRGB(255,255,255),
            }, "esp")

            silent_circle = utility:Create("Circle", {
                Visible = false,
                Radius = 5,
                Transparency = 0.7,
                Thickness = 1,
                Color = Color3.fromRGB(255,0,0),
            }, "esp")
        end

        do
            spellvis = utility:Create("Square", {
                Visible = false,
                Transparency = 0.45,
                Filled = true,
                ZIndex = 100,
                Color = Color3.fromRGB(255, 0, 0),
            }, "esp")

            snapvis = utility:Create("Square", {
                Visible = false,
                Transparency = 0.45,
                Filled = true,
                ZIndex = 100,
                Color = Color3.fromRGB(0, 0, 255),
            }, "esp")
        end

        do
            local char = plr and plr.Character
            
            local current_spell_instance = nil
            local current_spell = nil
            
            function cheat_client:update_visuals(tool)
                if not plr or not plr.Character then return end
                if not (Toggles and Toggles.mana_overlay and Toggles.mana_overlay.Value) then
                    cheat_client:clear_visuals()
                    return
                end
                
                if not (plr and plr.PlayerGui and 
                    FindFirstChild(plr.PlayerGui, "StatGui") and 
                    FindFirstChild(plr.PlayerGui.StatGui, "LeftContainer") and 
                    FindFirstChild(plr.PlayerGui.StatGui.LeftContainer, "Mana")) then
                    cheat_client:clear_visuals()
                    return
                end
                
                local manaBar = plr.PlayerGui.StatGui.LeftContainer.Mana
                char = plr.Character
                
                if not tool or not tool:IsDescendantOf(char) then
                    cheat_client:clear_visuals()
                    return
                end

                local spell = cheat_client.spell_cost[tool.Name]
                if not spell or not spell[1] then
                    cheat_client:clear_visuals()
                    return
                end

                local lowerbound = spell[1][1]
                local upperbound = spell[1][2]

                local data = FindFirstChild(char, "Artifacts")
                local scholar_boost = 0
                local boosts = FindFirstChild(char, "Boosts")
                if boosts then
                    local scholars = FindFirstChild(boosts, "ScholarsBoon")
                    if scholars then
                        scholar_boost = scholar_boost + scholars.Value
                    end
                end

                local backpack = FindFirstChild(plr, "Backpack")
                if backpack then
                    if FindFirstChild(backpack, "WiseCasting") then
                        scholar_boost = scholar_boost + 2
                    end
                    if FindFirstChild(backpack, "RemTraining") then
                        scholar_boost = scholar_boost + 3
                    end
                end

                lowerbound = math.max(0, lowerbound - scholar_boost)
                upperbound = math.min(100, upperbound + scholar_boost)

                local baseX = manaBar.AbsolutePosition.X
                local baseY = manaBar.AbsolutePosition.Y
                local barWidth = manaBar.AbsoluteSize.X
                local barHeight = manaBar.AbsoluteSize.Y
                local topInset = Services.GuiService:GetGuiInset().Y

                local function getY(percent)
                    return baseY + barHeight * (1 - percent / 100) + topInset
                end

                local spellTop = getY(upperbound)
                local spellBottom = getY(lowerbound)
                spellvis.Position = Vector2.new(baseX, spellTop)
                spellvis.Size = Vector2.new(barWidth, math.abs(spellBottom - spellTop))
                spellvis.Visible = true

                if spell[2] then
                    local snapLower = math.max(0, spell[2][1] - scholar_boost)
                    local snapUpper = math.min(100, spell[2][2] + scholar_boost)

                    local snapTop = getY(snapUpper)
                    local snapBottom = getY(snapLower)
                    snapvis.Position = Vector2.new(baseX, snapTop)
                    snapvis.Size = Vector2.new(barWidth, math.abs(snapBottom - snapTop))
                    snapvis.Visible = true
                else
                    snapvis.Visible = false
                end

            end

            local mana_overlay_connections = {}

            local function setup_character()
                if not plr or not plr.Character then return end
                char = plr.Character

                for _, conn in pairs(mana_overlay_connections) do
                    conn:Disconnect()
                end
                mana_overlay_connections = {}

                if utility then
                    mana_overlay_connections[#mana_overlay_connections + 1] = utility:Connection(char.ChildAdded, function(child)
                        if not (Toggles and Toggles.mana_overlay and Toggles.mana_overlay.Value) then
                            cheat_client:clear_visuals()
                            return
                        end

                        if not cheat_client.spell_cost[child.Name] then return end

                        if current_spell then
                            current_spell:Disconnect()
                            current_spell = nil
                        end

                        current_spell_instance = child
                        cheat_client:update_visuals(child)

                        current_spell = utility:Connection(child.AncestryChanged, function(_, parent)
                            if plr.Backpack and parent == plr.Backpack then
                                cheat_client:clear_visuals()
                                current_spell_instance = nil

                                if current_spell then
                                    current_spell:Disconnect()
                                    current_spell = nil
                                end
                            end
                        end)
                    end)

                    if Toggles and Toggles.mana_overlay and Toggles.mana_overlay.Value then
                        cheat_client:update_visuals(FindFirstChildOfClass(char, "Tool"))
                    end
                end
            end

            if plr and plr.Character then
                setup_character()
            end

            if utility and plr then
                utility:Connection(plr.CharacterAdded, function(newChar)
                    char = newChar
                    setup_character()
                end)

                utility:Connection(plr.CharacterRemoving, function()
                    for _, conn in pairs(mana_overlay_connections) do
                        pcall(function() conn:Disconnect() end)
                    end
                    mana_overlay_connections = {}
                end)
            end
        end

        do
            local function block()
                local blockRemote, unblockRemote
                local handler = FindFirstChild(plr.Character, "CharacterHandler", true)
                if handler then
                    local remotes = FindFirstChild(handler, "Remotes")
                    if remotes then
                        blockRemote = FindFirstChild(remotes, "Block")
                        unblockRemote = FindFirstChild(remotes, "Unblock")
                    end
                end

                if blockRemote and unblockRemote then
                    task.wait(0.01)
                    local object = {}
                    blockRemote:FireServer(false)

                    repeat
                        task.wait()
                    until FindFirstChild(plr.Character, "Action")

                    unblockRemote:FireServer(object)
                end
            end

            if game.PlaceId == 5208655184 or game.PlaceId == 3541987450 or game.PlaceId == 109732117428502 or game.PlaceId == 14341521240 then
                old_remote = hookfunction(Instance.new("RemoteEvent").FireServer, function(Event, ...)
                	local args = {...}

                    local char = plr.Character
                    local remotes_folder = char
                        and FindFirstChild(char, "CharacterHandler")
                        and FindFirstChild(char.CharacterHandler, "Remotes")

                    if shared and not mana_remote and remotes_folder and Event.Parent == remotes_folder then
                        if game.PlaceId == 14341521240 then
                            if Event.Name == "SetManaChargeState" then
                                mana_remote = Event
                            end
                        elseif game.PlaceId == 3541987450 then
                            if Event.Name:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") and #args == 1 and typeof(args[1]) == "boolean" then
                                mana_remote = Event
                            end
                        else
                            if Event.Name:sub(1,4) == "M0ai" and #args == 1 and typeof(args[1]) == "table" then
                                local t = args[1]
                                local keys = 0
                                for _ in pairs(t) do keys+=1 end
                                local a, b = t[1], t[2]
                                if keys == 2 and typeof(a)=="number" and typeof(b)=="number" and b%1~=0 then
                                    mana_remote = Event
                                end
                            end
                        end
                    end


                    if shared and remotes_folder and Event.Parent == remotes_folder then
                        local no_fall_enabled = (Toggles and Toggles.no_fall and Toggles.no_fall.Value) or (trinket_bot and trinket_bot.path_running)
                        if no_fall_enabled and #args == 2 and typeof(args[2]) == "table" then
                            return
                        end
                    end
                    
                	if shared and Toggles and Toggles.gate_anti_backfire and Toggles.gate_anti_backfire.Value and tostring(Event):match("RightClick") then
                        if plr.Character then
                            if FindFirstChild(plr.Character, 'Gate') then
                                local artifacts_folder = FindFirstChild(plr.Character, "Artifacts")
                                if artifacts_folder and FindFirstChild(artifacts_folder, "PhilosophersStone") then
                                    return old_remote(Event, ...)
                                end

                                local mana_instance = FindFirstChild(plr.Character, 'Mana')
                                if mana_instance then
                                    local mana_value = mana_instance.Value;

                                    if (mana_value > 75 and mana_value < 80) or not cs:HasTag(plr.Character,'Danger') and FindFirstChild(plr.Character, "AzaelHorn") then
                                        return old_remote(Event, ...)
                                    end
                                    
                                    return
                                end
                            end
                        end
                    end

                    if shared and Toggles and Toggles.AntiBackfireViribus and Toggles.AntiBackfireViribus.Value and tostring(Event) == "RightClick" then
                        if plr and plr.Character and cs:HasTag(plr.Character, "SnapCool") then
                            return old_remote(Event, ...)
                        end
                        
                        if plr and plr.Character and FindFirstChild(plr.Character, "Viribus") then
                            local artifacts_folder = FindFirstChild(plr.Character, "Artifacts")
                            if not (artifacts_folder and FindFirstChild(artifacts_folder, "PhilosophersStone")) then
                                local mana_instance = FindFirstChild(plr.Character, "Mana")
                                if mana_instance then
                                    local mana_value = mana_instance.Value
                                    if (mana_value > 0 and mana_value < 60) or (mana_value > 70) then
                                        task.spawn(block)
                                    end
                                end
                            end
                        end
                    end

                    if shared and Toggles and Toggles.temperature_lock and Toggles.temperature_lock.Value and rps.Requests and Event.Parent == rps.Requests and Event.Name ~= "ClearTrinket" then
                        if #args == 1 and typeof(args[1]) == "string" then
                            return 'Oresfall';
                        end
                    end

                	return old_remote(Event, ...)
                end)
            end
        end

        do
            local function find_tool(names, matching)
                if not plr.Character then return end
                local function checkItem(item)
                    for _, name in ipairs(names) do
                        if matching == "match" then
                            if string.match(item.Name:lower(), name:lower()) then
                                return item
                            end
                        else
                            if item.Name == name then
                                return item
                            end
                        end
                    end
                    return nil
                end

                if not plr.Backpack then return nil end
                for _, item in ipairs(plr.Backpack:GetChildren()) do
                    if item:IsA("Tool") then
                        local tool = checkItem(item)
                        if tool then return tool end
                    end
                end

                if plr.Character then
                    for _, item in ipairs(plr.Character:GetChildren()) do
                        if item:IsA("Tool") then
                            local tool = checkItem(item)
                            if tool then return tool end
                        end
                    end
                end

                return nil
            end

            local function use(tool)
                if not (plr.Character and tool) then return end

                local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                if not humanoid then return end

                humanoid:UnequipTools();

                if plr.Backpack and tool.Parent == plr.Backpack then
                    humanoid:EquipTool(tool)
                end

                if not FindFirstChild(plr.Character, tool.Name) then
                    tool.AncestryChanged:Wait()
                end

                task.wait(0.025)
                local charTool = FindFirstChild(plr.Character, tool.Name)
                if charTool then
                    charTool:Activate()
                end
            end

            utility:Connection(cs:GetInstanceAddedSignal("Unconscious"), function(instance)
                if plr.Character and instance == plr.Character and shared and Toggles and Toggles.auto_resurrection and Toggles.auto_resurrection.Value and cheat_client and cheat_client.window_active then
                    task.spawn(function()
                        task.wait(utility:random_wait())
                        local resurrection = find_tool({ "Resurrection", "Dragon Awakening", "Dragon Resurrection" }, "exact")
                        if resurrection then
                            use(resurrection)
                        end
                    end)
                end
            end)
        end
        
        do
            local TRANSPARENCY_VALUE = 0.7
            local DETECTION_RADIUS = 25
            
            local function makeNearbyPartsTransparent(character, rootPart)
                for part, originalTransparency in pairs(transparent_parts) do
                    if part and part.Parent and part:IsA("BasePart") then
                        part.Transparency = originalTransparency
                    end
                    transparent_parts[part] = nil
                end
                
                local nearbyParts = workspace:GetPartBoundsInRadius(rootPart.Position, DETECTION_RADIUS)
                for _, part in ipairs(nearbyParts) do
                    if not part:IsDescendantOf(character) and part:IsA("BasePart") and part.CanCollide then
                        transparent_parts[part] = part.Transparency
                        part.Transparency = TRANSPARENCY_VALUE
                    end
                end
            end
            
            local function restorePartTransparency()
                for part, originalTransparency in pairs(transparent_parts) do
                    if part and part.Parent and part:IsA("BasePart") then
                        part.Transparency = originalTransparency
                    end
                    transparent_parts[part] = nil
                end
            end
            
            function cheat_client:restore_state()
                restorePartTransparency()

                local is_bot_running = mem and mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true"

                if (was_noclip_enabled or is_bot_running) and plr and plr.Character then
                    restorePartTransparency()

                    local character = plr.Character
                    local huma = FindFirstChildOfClass(character, "Humanoid")

                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                            if part.Name == "Head" or part.Name == "Torso" then
                                part.CanCollide = true
                            else
                                part.CanCollide = false
                            end
                        end
                    end

                    if huma then
                        huma:SetStateEnabled(5, true)
                        huma:ChangeState(5)
                    end

                    local rootPart = FindFirstChild(character, "HumanoidRootPart")
                    if rootPart then
                        rootPart.Anchored = false
                    end

                    was_noclip_enabled = false
                end
            end
            
            local function start_flight_rendering()
                if cheat_client.feature_connections.flight then return end

                cheat_client.feature_connections.flight = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    local isNoclipEnabled = Toggles and Toggles.noclip and Toggles.noclip.Value or false
                    local isAutoFallEnabled = Toggles and Toggles.auto_fall and Toggles.auto_fall.Value or false

                    local character = plr.Character
                    if character then
                        local rootPart = FindFirstChild(character, "HumanoidRootPart")
                        if rootPart then
                            local camCFrame = workspace.CurrentCamera.CFrame
                            local huma = FindFirstChildOfClass(character, "Humanoid")
                            
                            if true then
                                if isNoclipEnabled then
                                    makeNearbyPartsTransparent(plr.Character, rootPart)
                                    
                                    for i,v in next, plr.Character:GetDescendants() do
                                        if v:IsA("BasePart") then
                                            v.CanCollide = false
                                            
                                            if v ~= rootPart then
                                                v.RotVelocity = Vector3.new(0, 0, 0)
                                            end
                                        end
                                    end
                                    
                                    if not was_noclip_enabled and huma then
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
                                elseif was_noclip_enabled then
                                    restorePartTransparency()
                                    
                                    for _, part in ipairs(plr.Character:GetDescendants()) do
                                        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                            if part.Name == "Head" or part.Name == "Torso" then
                                                part.CanCollide = true
                                            else
                                                part.CanCollide = false
                                            end
                                        end
                                    end
                                    
                                    if huma then
                                        huma:SetStateEnabled(5, true)
                                        huma:ChangeState(5)
                                    end
                                end
                                
                                was_noclip_enabled = isNoclipEnabled
                                
                                if not cheat_client.custom_flight_functions["GetFocusedTextBox"](uis) then
                                    local eVector = Vector3.new()
                                    local rVector, lVector, uVector = camCFrame.RightVector, camCFrame.LookVector, camCFrame.UpVector

                                    local flatLVector = Vector3.new(lVector.X, 0, lVector.Z)
                                    if flatLVector.Magnitude > 0.01 then
                                        flatLVector = flatLVector.Unit
                                    else
                                        flatLVector = Vector3.new(0, 0, 1)
                                    end
                                    local flatRVector = Vector3.new(rVector.X, 0, rVector.Z).Unit

                                    if cheat_client.custom_flight_functions["IsKeyDown"](uis, "W") then eVector += flatLVector end
                                    if cheat_client.custom_flight_functions["IsKeyDown"](uis, "S") then eVector -= flatLVector end
                                    if cheat_client.custom_flight_functions["IsKeyDown"](uis, "D") then eVector += flatRVector end
                                    if cheat_client.custom_flight_functions["IsKeyDown"](uis, "A") then eVector -= flatRVector end
                                    
                                    local isHoldingSpace = cheat_client.custom_flight_functions["IsKeyDown"](uis, "Space")
                                    if isHoldingSpace then eVector += uVector end
                                    if cheat_client.custom_flight_functions["IsKeyDown"](uis, "LeftShift") then eVector -= uVector end
                                    
                                    local isInAir = huma and huma.FloorMaterial == Enum.Material.Air
                                    local isInWater = huma and (huma:GetState() == Enum.HumanoidStateType.Swimming or huma:GetState() == Enum.HumanoidStateType.PlatformStanding and huma.FloorMaterial == Enum.Material.Water)
                                    if isAutoFallEnabled and isInAir and not isHoldingSpace and not isInWater then
                                        eVector -= Vector3.new(0, 1, 0)
                                    end

                                    local isMovingDown = cheat_client.custom_flight_functions["IsKeyDown"](uis, "LeftShift") or (isAutoFallEnabled and isInAir and not isHoldingSpace and not isInWater)
                                    if isNoclipEnabled and not isMovingDown and rootPart.AssemblyLinearVelocity.Y < 0 then
                                        local currentVelocity = rootPart.AssemblyLinearVelocity
                                        rootPart.AssemblyLinearVelocity = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
                                    end
                                    
                                    if eVector.Unit.X == eVector.Unit.X then
                                        local flightSpeed = (Options and Options.flight_speed and Options.flight_speed.Value) or 100
                                        rootPart.AssemblyLinearVelocity = eVector.Unit * flightSpeed
                                    else
                                        local currentVel = rootPart.AssemblyLinearVelocity
                                        rootPart.AssemblyLinearVelocity = currentVel * 0.85
                                    end
                                    
                                    local shouldAnchor = eVector == Vector3.new() or rootPart.AssemblyLinearVelocity.Magnitude < 1
                                    rootPart.Anchored = shouldAnchor
                                end
                            elseif was_noclip_enabled then
                                restorePartTransparency()
                                
                                for _, part in ipairs(plr.Character:GetDescendants()) do
                                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                        if part.Name == "Head" or part.Name == "Torso" then
                                            part.CanCollide = true
                                        else
                                            part.CanCollide = false
                                        end
                                    end
                                end
                                
                                if huma then
                                    huma:SetStateEnabled(5, true)
                                    huma:ChangeState(5)
                                end

                                was_noclip_enabled = false
                            end
                        end
                    end
                end), true)
            end

            local function stop_flight_rendering()
                if cheat_client.feature_connections.flight then
                    if was_noclip_enabled then
                        cheat_client:restore_state()
                    end

                    if Toggles and Toggles.noclip and Toggles.noclip.Value then
                        Toggles.noclip:SetValue(false)
                    end

                    cheat_client.feature_connections.flight:Disconnect()
                    cheat_client.feature_connections.flight = nil
                end
            end

            cheat_client.start_flight_rendering = start_flight_rendering
            cheat_client.stop_flight_rendering = stop_flight_rendering
        end

        do
            local buff_connections = {}
            local speed_object = nil

            local function make_speed_object(character)
                if character and FindFirstChild(character, "Boosts") then
                    if speed_object and speed_object.Parent then
                        speed_object:Destroy()
                    end

                    speed_object = Instance.new("IntValue")
                    speed_object.Name = "SpeedBoost"
                    speed_object.Value = (Toggles.speed_boost and Toggles.speed_boost.Value) and (Options.speed_boost_value and Options.speed_boost_value.Value or 16) or 0
                    speed_object.Parent = character.Boosts
                end
            end

            local function setup_buffs(character)
                if buff_connections.character_child_added then
                    buff_connections.character_child_added:Disconnect()
                end
                if buff_connections.boosts_child_added then
                    buff_connections.boosts_child_added:Disconnect()
                end

                if not character then return end

                local boosts = WaitForChild(character, "Boosts")
                if FindFirstChild(character, 'Confused') and Toggles and Toggles.AntiHystericus and Toggles.AntiHystericus.Value then
                    character.Confused:Destroy()
                end

                for _,v in pairs(character:GetChildren()) do
                    if cheat_client.mental_injuries[v.Name] then
                        if Toggles and Toggles.NoInsanity and Toggles.NoInsanity.Value then
                            v:Destroy()
                        end
                    end
                end

                buff_connections.character_child_added = utility:Connection(character.ChildAdded, function(obj)
                    if obj.Name == 'Confused' and Toggles and Toggles.AntiHystericus and Toggles.AntiHystericus.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if cheat_client.mental_injuries[obj.Name] and Toggles and Toggles.NoInsanity and Toggles.NoInsanity.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if cheat_client.stuns[obj.Name] and Toggles and Toggles.NoStun and Toggles.NoStun.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end
                end)

                buff_connections.boosts_child_added = utility:Connection(boosts.ChildAdded, function(obj)
                    if obj.Name == "MusicianBuff" and obj.Value ~= "Symphony of Horses" and obj.Value ~= "Song of Lethargy" then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if obj.Name == "SpeedBoost" and Toggles and Toggles.NoStun and Toggles.NoStun.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end
                end)

                make_speed_object(character)
            end

            if plr.Character then
                setup_buffs(plr.Character)
            end

            utility:Connection(plr.CharacterAdded, setup_buffs)
            if Toggles.speed_boost then
                Toggles.speed_boost:OnChanged(function()
                    if plr.Character then
                        make_speed_object(plr.Character)
                    end
                end)
            end

            if Options.speed_boost_value then
                Options.speed_boost_value:OnChanged(function()
                    if Toggles.speed_boost and Toggles.speed_boost.Value and speed_object and speed_object.Parent then
                        speed_object.Value = Options.speed_boost_value.Value
                    end
                end)
            end
        end
    
        do
            do
                for _,object in next, ws:GetChildren() do
                    if object.Name == "Part" and FindFirstChild(object, "ID") and cheat_client then
                        local trinket_name, trinket_color, trinket_zindex = cheat_client:identify_trinket(object)
                        cheat_client:add_trinket_esp(object, trinket_name, trinket_color, trinket_zindex)
                    end
                end
            end

            do
                for _, child in pairs(ws.Live:GetChildren()) do
                    if child:IsA("Model") and string.match(child.Name, ".Shrieker") and FindFirstChild(child, "MonsterInfo") then
                        cheat_client:add_shrieker_chams(child)
                    end
                end
            end

            do
                if game.PlaceId ~= 3541987450 then
                    for index, instance in next, ws:GetChildren() do
                        if ingredient_folder then 
                            break
                        end
            
                        if instance.ClassName == "Folder" then
                            for index, ingredient in next, instance:GetChildren() do
                                if ingredient.ClassName == "UnionOperation" and FindFirstChild(ingredient, "ClickDetector") and FindFirstChild(ingredient, "Blacklist") then
                                    ingredient_folder = instance
                                    break
                                end
                            end
                        end
                    end
        
                    if ingredient_folder then
                        for _,object in next, ingredient_folder:GetChildren() do
                            local ingredient_name = cheat_client:identify_ingredient(object)
                            cheat_client:add_ingredient_esp(object, ingredient_name)
                        end
                    end
                end
            end
    
            do
                if game.PlaceId ~= 14341521240 then
                    for _,object in next, ws.Ores:GetChildren() do
                        cheat_client:add_ore_esp(object)
                    end
                end
            end
        end
    
        do
            if firesignal and FindFirstChild(plr.PlayerGui, "BardGui") then
                utility:Connection(plr.PlayerGui.BardGui.ChildAdded, function(child)
                    if shared and Toggles and Toggles.auto_bard and Toggles.auto_bard.Value then
                        if child:IsA("ImageButton") and child.Name == "Button" then
                            if Toggles and Toggles.hide_bard and Toggles.hide_bard.Value then
                                plr.PlayerGui.BardGui.Enabled = false
                            else
                                child.Parent.Enabled = true
                            end
                            task.wait(.9 + ((math.random(3, 11) / 100)))
                            firesignal(child.MouseButton1Down)
                        end
                    end
                end)
            end
        end
    
        do
            if game.PlaceId ~= 14341521240 then
                local artifact_player_connections = {}
                local lastNotify = {}
                local DEBOUNCE_TIME = 1.26

                local function canNotify(player, artifact)
                    lastNotify[player] = lastNotify[player] or {}
                    local now = tick()
                    if lastNotify[player][artifact] and (now - lastNotify[player][artifact]) < DEBOUNCE_TIME then
                        return false
                    end
                    lastNotify[player][artifact] = now
                    return true
                end

                local function check_artifacts(player)
                    if library ~= nil and library.Notify then
                        for _,v in pairs(player.Backpack:GetChildren()) do
                            if table.find(cheat_client.artifacts, v.Name) and canNotify(player, v.Name) then
                                library:Notify(
                                    cheat_client:get_name(player).." ["..player.Name.."] has a "..v.Name,
                                    Color3.fromRGB(255,0,179)
                                )
                            end
                        end
                    end
                end

                local function connect_artifact_player(player)
                    if player == plr then return end

                    if artifact_player_connections[player] then
                        for _, conn in pairs(artifact_player_connections[player]) do
                            conn:Disconnect()
                        end
                    end
                    artifact_player_connections[player] = {}

                    if player.Character then
                        check_artifacts(player)
                    end

                    artifact_player_connections[player].backpackAdded = utility:Connection(player.Backpack.ChildAdded, function(child)
                        if table.find(cheat_client.artifacts, child.Name) 
                            and library ~= nil and library.Notify 
                            and canNotify(player, child.Name) then
                            library:Notify(
                                cheat_client:get_name(player).." ["..player.Name.."] has a "..child.Name,
                                Color3.fromRGB(255,0,179)
                            )
                        end
                    end)

                    artifact_player_connections[player].characterAdded = utility:Connection(player.CharacterAdded, function(character)
                        check_artifacts(player)
                    end)
                end

                local function disconnect_artifact_player(player)
                    if artifact_player_connections[player] then
                        for _, conn in pairs(artifact_player_connections[player]) do
                            if conn and conn.Connected then
                                conn:Disconnect()
                            end
                        end
                        artifact_player_connections[player] = nil
                    end
                    lastNotify[player] = nil
                end

                for _,player in pairs(plrs:GetPlayers()) do
                    if player.Character then
                        connect_artifact_player(player)
                    end
                end

                utility:Connection(plrs.PlayerAdded, function(player)
                    if player.Character then
                        connect_artifact_player(player)
                    else
                        local char_conn
                        char_conn = utility:Connection(player.CharacterAdded, function(character)
                            connect_artifact_player(player)
                            if char_conn then
                                char_conn:Disconnect()
                                char_conn = nil
                            end
                        end)
                    end
                end)

                utility:Connection(plrs.PlayerRemoving, disconnect_artifact_player)
            end
        end
    
        do
            for _,player in next, plrs:GetPlayers() do
                task.spawn(cheat_client.detect_mod, cheat_client, player)
                if player.Character then
                    task.spawn(cheat_client.detect_specs, cheat_client, player)
                end

                utility:Connection(player.CharacterAdded, function(character)
                    task.wait(1)
                    task.spawn(cheat_client.detect_specs, cheat_client, player)
                end)
            end
        end
    end
    
    do
        do
            cheat_client.player_esp_objects = cheat_client.player_esp_objects or {}

            utility:Connection(plrs.PlayerAdded, function(player)
                if player ~= plr then
                    local esp_enabled = Toggles and Toggles.PlayerEsp and Toggles.PlayerEsp.Value
                    local chams_enabled = (Toggles and Toggles.PlayerAimbotChams and Toggles.PlayerAimbotChams.Value) or
                                         (Toggles and Toggles.PlayerFriendlyChams and Toggles.PlayerFriendlyChams.Value) or
                                         (Toggles and Toggles.PlayerLowHealth and Toggles.PlayerLowHealth.Value) or
                                         (Toggles and Toggles.PlayerRacialChams and Toggles.PlayerRacialChams.Value)

                    if esp_enabled or chams_enabled then
                        cheat_client.player_esp_objects[player] = cheat_client:add_player_esp(player)
                    end
                end
            end)

            utility:Connection(plrs.PlayerRemoving, function(player)
                if cheat_client.player_esp_objects[player] then
                    if cheat_client.player_esp_objects[player].destruct then
                        cheat_client.player_esp_objects[player]:destruct()
                    end
                    cheat_client.player_esp_objects[player] = nil
                end
            end)
        end
    
        do
            utility:Connection(ws.ChildAdded, function(object)
                if object.Name == "Part" and FindFirstChild(object, "ID") and cheat_client then
                    local trinket_name, trinket_color, trinket_zindex = cheat_client:identify_trinket(object)
                    cheat_client:add_trinket_esp(object, trinket_name, trinket_color, trinket_zindex)
                end
            end)

            utility:Connection(ws.ChildRemoved, function(object)
                if cheat_client.trinket_esp_objects and cheat_client.trinket_esp_objects[object] then
                    if cheat_client.trinket_esp_objects[object].destruct then
                        cheat_client.trinket_esp_objects[object]:destruct()
                    end
                    cheat_client.trinket_esp_objects[object] = nil
                end
            end)
        end
    
        do
            if game.PlaceId ~= 3541987450 then
                if ingredient_folder then
                    utility:Connection(ingredient_folder.ChildAdded, function(object)
                        local ingredient_name = cheat_client:identify_ingredient(object)
                        cheat_client:add_ingredient_esp(object, ingredient_name)
                    end)

                    utility:Connection(ingredient_folder.ChildRemoved, function(object)
                        if cheat_client.ingredient_esp_objects and cheat_client.ingredient_esp_objects[object] then
                            if cheat_client.ingredient_esp_objects[object].destruct then
                                cheat_client.ingredient_esp_objects[object]:destruct()
                            end
                            cheat_client.ingredient_esp_objects[object] = nil
                        end
                    end)
                end
            end
        end
    
        do
            if game.PlaceId ~= 14341521240 then
                utility:Connection(ws.Ores.ChildAdded, function(object)
                    cheat_client:add_ore_esp(object)
                end)

                utility:Connection(ws.Ores.ChildRemoved, function(object)
                    if cheat_client.ore_esp_objects and cheat_client.ore_esp_objects[object] then
                        if cheat_client.ore_esp_objects[object].destruct then
                            cheat_client.ore_esp_objects[object]:destruct()
                        end
                        cheat_client.ore_esp_objects[object] = nil
                    end
                end)
            end
        end

        do
            utility:Connection(ws.Live.ChildAdded, function(child)
                if child:IsA("Model") and string.match(child.Name, ".Shrieker") then
                    cheat_client:add_shrieker_chams(child)
                end
            end)
        end

        do
            local character_debuff_connections = {}

            local function setupCharacterDebuffs(char)
                for _, conn in pairs(character_debuff_connections) do
                    conn:Disconnect()
                end
                character_debuff_connections = {}

                local boosts = WaitForChild(char, "Boosts")

                character_debuff_connections[#character_debuff_connections + 1] = utility:Connection(char.ChildAdded, function(obj)
                    if obj.Name == 'Confused' and Toggles and Toggles.AntiHystericus and Toggles.AntiHystericus.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if cheat_client.mental_injuries[obj.Name] and Toggles and Toggles.NoInsanity and Toggles.NoInsanity.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if cheat_client.stuns[obj.Name] and Toggles and Toggles.NoStun and Toggles.NoStun.Value then
                        task.defer(obj.Destroy, obj)
                        return
                    end
                end)

                character_debuff_connections[#character_debuff_connections + 1] = utility:Connection(boosts.ChildAdded, function(obj)
                    if obj.Name == "MusicianBuff" and obj.Value ~= "Symphony of Horses" and obj.Value ~= "Song of Lethargy" then
                        task.defer(obj.Destroy, obj)
                        return
                    end

                    if obj.Name == "SpeedBoost" and Toggles and Toggles.NoStun and Toggles.NoStun.Value  then
                        task.defer(obj.Destroy, obj)
                        return
                    end
                end)
            end

            if plr.Character then
                setupCharacterDebuffs(plr.Character)
            end

            utility:Connection(plr.CharacterAdded, setupCharacterDebuffs)
        end

        do
            utility:Connection(ws.Live.ChildAdded, function(child)
                if child:IsA("Model") and child.Name == plr.Name and shared and Toggles and Toggles.streamer_mode and Toggles.streamer_mode.Value then
                    task.spawn(function()
                        local statGui
                        repeat
                            task.wait(0.025)
                            statGui = FindFirstChild(plr.PlayerGui, "StatGui")
                        until statGui and FindFirstChild(statGui, "Container") and FindFirstChild(statGui.Container, "CharacterName")
                        repeat task.wait(0.05) until FindFirstChild(statGui.Container.CharacterName, "Shadow")
                        if game.PlaceId ~= 14341521240 then
                            repeat task.wait(0.025) until plr.Character and FindFirstChild(plr.Character, "FakeHumanoid",true)
                        end
                        task.wait(0.025)
                        cheat_client:apply_streamer(true)

                        if cheat_client.config.spoof_days_enabled and cheat_client.config.custom_day_spoof then
                            task.wait(0.1)
                            cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                        end
                    end)
                end
            end)
        end
    
        do
            if firesignal then
                local bard_button_connection = nil
                utility:Connection(plr.PlayerGui.ChildAdded, function(child)
                    if child.Name == "BardGui" then
                        if bard_button_connection then
                            pcall(function() bard_button_connection:Disconnect() end)
                        end
                        bard_button_connection = utility:Connection(child.ChildAdded, function(child)
                            if shared and Toggles and Toggles.auto_bard and Toggles.auto_bard.Value then
                                if child:IsA("ImageButton") and child.Name == "Button" then
                                    if Toggles and Toggles.hide_bard and Toggles.hide_bard.Value then
                                        plr.PlayerGui.BardGui.Enabled = false
                                    else
                                        child.Parent.Enabled = true
                                    end
                                    task.wait(.9 + ((math.random(3, 11) / 100)))
                                    firesignal(child.MouseButton1Down)
                                end
                            end
                        end)
                    end
                end)
            else
                local x
                x = hookmetamethod(game, "__index", LPH_NO_VIRTUALIZE(function(self,key)
                    if self == plr and key == "Name" and not checkcaller() and shared and Toggles and Toggles.auto_bard and Toggles.auto_bard.Value and getcallingscript().Parent and getcallingscript().Parent.Name == "BardGui" then
                        return "Melon_Sensei"
                    end
                    return x(self,key)
                end))
            end
        end

        do
            if game.PlaceId == 5208655184 then
                local function createSearchBar()
                    if shared and shared.is_unloading then return end

                    local playerGui = FindFirstChild(plr, "PlayerGui")
                    if not playerGui then return end

                    local startMenu = FindFirstChild(playerGui, "StartMenu")
                    if not startMenu then return end

                    local publicServers = FindFirstChild(startMenu, "PublicServers")
                    if not publicServers then return end

                    local sorts = FindFirstChild(publicServers, "Sorts")
                    if not sorts then return end

                    if FindFirstChild(sorts, "Search") then return end

                    local function getServerInfoData()
                        local jobIdToServerName = {}
                        local jobIdToPlayers = {}
                        local serverInfo = FindFirstChild(rps, "ServerInfo")
                        if serverInfo then
                            for _, jobIdFolder in pairs(serverInfo:GetChildren()) do
                                if jobIdFolder:IsA("Folder") then
                                    local jobId = jobIdFolder.Name
                                    local serverNameValue = FindFirstChild(jobIdFolder, "ServerName")
                                    if serverNameValue and serverNameValue:IsA("StringValue") then
                                        jobIdToServerName[jobId:lower()] = serverNameValue.Value
                                    end

                                    local playersValue = FindFirstChild(jobIdFolder, "Players")
                                    if playersValue and playersValue:IsA("StringValue") then
                                        local success, playerData = pcall(function()
                                            return Services.HttpService:JSONDecode(playersValue.Value)
                                        end)
                                        if success and playerData and type(playerData) == "table" then
                                            jobIdToPlayers[jobId:lower()] = playerData
                                        end
                                    end
                                end
                            end
                        end
                        return jobIdToServerName, jobIdToPlayers
                    end

                    local Search = Instance.new("TextBox")
                    local Border = Instance.new("ImageLabel")

                    Search.Name = "Search"
                    Search.Parent = sorts
                    Search.AnchorPoint = Vector2.new(0, 1)
                    Search.BackgroundColor3 = Color3.fromRGB(226, 226, 226)
                    Search.BorderColor3 = Color3.fromRGB(27, 42, 53)
                    Search.BorderSizePixel = 0
                    Search.Position = UDim2.new(0, 135, 0, 5)
                    Search.Size = UDim2.new(0, 330, 0, 20)
                    Search.ZIndex = 2
                    Search.ClearTextOnFocus = false
                    Search.Font = Enum.Font.Bodoni
                    Search.PlaceholderColor3 = Color3.fromRGB(22, 22, 22)
                    Search.Text = ""
                    Search.TextColor3 = Color3.fromRGB(27, 25, 23)
                    Search.TextSize = 20.000
                    Search.TextTransparency = 0.100

                    Border.Name = "Border"
                    Border.Parent = Search
                    Border.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    Border.BackgroundTransparency = 1.000
                    Border.BorderColor3 = Color3.fromRGB(27, 42, 53)
                    Border.BorderSizePixel = 0
                    Border.Position = UDim2.new(0, -2, 0, -2)
                    Border.Size = UDim2.new(1, 4, 1, 5)
                    Border.ZIndex = 3
                    Border.Image = "rbxassetid://2739347995"
                    Border.ImageColor3 = Color3.fromRGB(245, 197, 130)
                    Border.ScaleType = Enum.ScaleType.Slice
                    Border.SliceCenter = Rect.new(5, 5, 5, 5)

                    utility:Connection(Search:GetPropertyChangedSignal("Text"), function()
                        if shared and shared.is_unloading then return end

                        local text = Search.Text:match("^%s*(.-)%s*$"):lower()
                        local scrollingFrame = FindFirstChild(publicServers, "ScrollingFrame")
                        if not scrollingFrame then return end

                        if text == "" then
                            for _, server in pairs(scrollingFrame:GetChildren()) do
                                if server:IsA("Frame") then
                                    local serverName = FindFirstChild(server, "ServerName")
                                    local serverRegion = FindFirstChild(server, "ServerRegion")
                                    if serverName or serverRegion then
                                        server.Visible = true
                                    end
                                end
                            end
                            return
                        end

                        local jobIdToServerName, jobIdToPlayers = getServerInfoData()
                        local targetServerName = jobIdToServerName[text]
                        for _, server in pairs(scrollingFrame:GetChildren()) do
                            if server:IsA("Frame") then
                                local serverNameObj = FindFirstChild(server, "ServerName")
                                local serverRegion = FindFirstChild(server, "ServerRegion")

                                if serverNameObj and serverRegion then
                                    local matches = false

                                    if targetServerName and serverNameObj.Text == targetServerName then
                                        matches = true
                                    elseif server.Name:lower():find(text) then
                                        matches = true
                                    elseif serverRegion.Text:lower():find(text) then
                                        matches = true
                                    else
                                        for jobId, serverName in pairs(jobIdToServerName) do
                                            if jobId:find(text) and serverNameObj.Text == serverName then
                                                matches = true
                                                break
                                            end
                                        end

                                        if not matches then
                                            local displayedServerName = serverNameObj.Text

                                            for jobId, players in pairs(jobIdToPlayers) do
                                                for _, playerInfo in ipairs(players) do
                                                    if playerInfo.Name and playerInfo.Name:lower():find(text, 1, true) then
                                                        local serverName = jobIdToServerName[jobId]
                                                        if serverName and displayedServerName then
                                                            local serverLower = serverName:lower()
                                                            local displayLower = displayedServerName:lower()
                                                            if serverLower:find(displayLower, 1, true) or
                                                               displayLower:find(serverLower, 1, true) or
                                                               serverLower == displayLower then
                                                                matches = true
                                                                break
                                                            end
                                                        end
                                                    end
                                                end
                                                if matches then break end
                                            end
                                        end
                                    end

                                    server.Visible = matches
                                end
                            end
                        end
                    end)

                    task.spawn(function()
                        while Search and Search.Parent and shared and not shared.is_unloading do
                            task.wait(1)
                        end
                        if Search and Search.Parent then
                            pcall(function()
                                Search:Destroy()
                            end)
                        end
                    end)
                end

                task.spawn(function()
                    task.wait(1)
                    if Toggles and Toggles.public_server_search and Toggles.public_server_search.Value then
                        createSearchBar()
                    end
                end)

                utility:Connection(plr.PlayerGui.ChildAdded, function(child)
                    if shared and shared.is_unloading then return end

                    if child.Name == "StartMenu" then
                        task.wait(0.5)
                        if Toggles and Toggles.public_server_search and Toggles.public_server_search.Value then
                            createSearchBar()
                        end
                    end
                end)
            end
        end

        do
            local tool_list = {
                "Demon Step", "Axe Kick", "Demon Flip",
                "Lightning Drop", "Lightning Elbow",
                "Floresco",
                "Command Monsters",
                "The Wraith", "The Shadow", "The Soul", "Elegant Slash", "Needle's Eye", "Acrobat", "RapierTraining",
                "Joyous Dance", "Sweet Soothing", "Song of Lethargy",
                "Shadow Fan", "Ethereal Strike",
                "Grapple", "Resurrection",
                "Wing Soar", "Thunder Spear Crash", "Dragon Awakening",
                "Harpoon", "Skewer", "Hunter's Focus",
                "Deep Sacrifice", "Leviathan Plunge", "Chain Pull", "PrinceBlessing",
                "Charged Blow", "Hyper Body", "White Flame Charge",
                "Darkflame Burst", "Dark Sigil Helmet",
                "Remote Smithing", "Grindstone",
                "Calm Mind", "Swallow Reversal", "Triple Slash", "Blade Flash", "Flowing Counter",
                "Abyssal Scream", "Wrathful Leap",
                "Brandish", "Puncture", "Azure Ignition", "Blade Crash"
            }
            
            local tool_dict = {}
            for _, toolName in ipairs(tool_list) do
                tool_dict[toolName] = true
            end
            
            local function hasListedTools(player)
                if not player then return false end
                
                if FindFirstChild(player, "Backpack") then
                    for _, tool in ipairs(player.Backpack:GetChildren()) do
                        if tool_dict[tool.Name] then
                            return true
                        end
                    end
                end
                
                if player.Character then
                    for _, tool in ipairs(player.Character:GetChildren()) do
                        if tool_dict[tool.Name] then
                            return true
                        end
                    end
                end
                
                return false
            end
            
            local function hasObserveTool(player)
                if not player then return false end
                
                if FindFirstChild(player, "Backpack") and FindFirstChild(player.Backpack, "Observe") then
                    return true
                end
                
                if player.Character and FindFirstChild(player.Character, "Observe") then
                    return true
                end
                
                return false
            end
            
            getPlayerColor = function(player)
                if not player then return Color3.new(1, 1, 1) end
                local hasCharacter = player.Character ~= nil

                if player == plr then
                    return Color3.fromRGB(40, 225, 90)
                end

                local isModerator = false
                local isHidden = player:GetAttribute("Hidden") or false

                if cheat_client and cheat_client.mod_list and table.find(cheat_client.mod_list, player.UserId) then
                    isModerator = true
                end

                if not isModerator then
                    local success, isInGroup = pcall(function()
                        return player:IsInGroup(4556484)
                    end)
                    if success and isInGroup then
                        isModerator = true
                    end
                end

                local function hasJackTool(p)
                    local char = p.Character
                    local backpack = FindFirstChildOfClass(p, "Backpack")

                    if char then
                        local jack = FindFirstChild(char, "Jack")
                        if jack and jack:IsA("Tool") then
                            return true
                        end
                    end

                    if backpack then
                        local jack = FindFirstChild(backpack, "Jack")
                        if jack and jack:IsA("Tool") then
                            return true
                        end
                    end

                    return false
                end

                local hasJack = hasJackTool(player)
                if isModerator or isHidden or hasJack then
                    return hasCharacter and Color3.fromRGB(255, 90, 255) or Color3.fromRGB(200, 70, 200)
                end

                if hasObserveTool(player) then
                    return hasCharacter and Color3.fromRGB(41, 212, 255) or Color3.fromRGB(77, 150, 158)
                end

                if player:GetAttribute("MaxEdict") or (is_khei and FindFirstChild(player, "leaderstats")
                    and FindFirstChild(player.leaderstats, "MaxEdict")
                    and player.leaderstats.MaxEdict.Value) then
                    return hasCharacter and Color3.fromRGB(255, 214, 81) or Color3.fromRGB(180, 160, 7)
                end

                if hasListedTools(player) then
                    return hasCharacter and Color3.fromRGB(240, 80, 80) or Color3.fromRGB(150, 60, 60)
                end

                return hasCharacter and Color3.new(1, 1, 1) or Color3.fromRGB(120, 120, 120)
            end
            
            updatePlayerLabel = function(player, label)
                if not player or not label or not label:IsA("TextLabel") then return end

                if shared and Toggles and Toggles.better_leaderboard and Toggles.better_leaderboard.Value then
                    local color = getPlayerColor(player)
                    label.TextColor3 = color
                else
                    local hasMaxEdict = player:GetAttribute("MaxEdict") == true
                    local hasLeaderstat = is_khei
                        and FindFirstChild(player, "leaderstats")
                        and FindFirstChild(player.leaderstats, "MaxEdict")
                        and player.leaderstats.MaxEdict.Value == true

                    label.TextColor3 = (hasMaxEdict or hasLeaderstat)
                        and Color3.fromRGB(255, 214, 81)
                        or Color3.new(1, 1, 1)
                end
            end
            
            local function updateAllLabels()
                if not (shared and playerLabels) then return end

                local snapshot = {}
                for label, player in pairs(playerLabels) do
                    snapshot[label] = player
                end

                for label, player in pairs(snapshot) do
                    if label and label.Parent and label:IsA("TextLabel") and player and FindFirstChild(plrs, player.Name) then
                        local ok = pcall(updatePlayerLabel, player, label)
                        if not ok then
                            playerLabels[label] = nil
                        end
                    else
                        playerLabels[label] = nil
                    end
                end
            end
            
            local player_monitor_connections = {}
            local function updatePlayerLabels(player)
                if playerLabels then
                    local snapshot = {}
                    for label, p in pairs(playerLabels) do
                        if p == player then
                            snapshot[label] = p
                        end
                    end
                    for label in pairs(snapshot) do
                        if playerLabels[label] then
                            updatePlayerLabel(player, label)
                        end
                    end
                end
            end

            local function monitorPlayer(player)
                if player_monitor_connections[player] then
                    for _, conn in pairs(player_monitor_connections[player]) do
                        conn:Disconnect()
                    end
                end
                player_monitor_connections[player] = {}

                player_monitor_connections[player].characterAdded = utility:Connection(player.CharacterAdded, function(character)
                    task.wait(2)

                    if player_monitor_connections[player] and player_monitor_connections[player].characterChildAdded then
                        player_monitor_connections[player].characterChildAdded:Disconnect()
                    end

                    if character and player_monitor_connections[player] and utility then
                        player_monitor_connections[player].characterChildAdded = utility:Connection(character.ChildAdded, function(child)
                            if child:IsA("Tool") then
                                task.wait(2)
                                updatePlayerLabels(player)
                            end
                        end)
                    end

                    updatePlayerLabels(player)
                end)

                player_monitor_connections[player].characterRemoving = utility:Connection(player.CharacterRemoving, function()
                    task.wait(0.1)
                    updatePlayerLabels(player)
                end)

                if FindFirstChild(player, "Backpack") then
                    player_monitor_connections[player].backpackAdded = utility:Connection(player.Backpack.ChildAdded, function()
                        task.wait(1)
                        updatePlayerLabels(player)
                    end)
                end

                if game.PlaceId == 5208655184 then
                    player_monitor_connections[player].maxEdictAttr = utility:Connection(player:GetAttributeChangedSignal("MaxEdict"), function()
                        updatePlayerLabels(player)
                    end)
                end

                if player.Character then
                    player_monitor_connections[player].characterChildAdded = utility:Connection(player.Character.ChildAdded, function(child)
                        if child:IsA("Tool") then
                            task.wait(2)
                            updatePlayerLabels(player)
                        end
                    end)
                end
            end

            local function disconnectPlayerMonitor(player)
                if player_monitor_connections[player] then
                    for _, conn in pairs(player_monitor_connections[player]) do
                        if conn and conn.Connected then
                            conn:Disconnect()
                        end
                    end
                    player_monitor_connections[player] = nil
                end
            end

            for _, player in ipairs(plrs:GetPlayers()) do
                monitorPlayer(player)
            end

            utility:Connection(plrs.PlayerAdded, monitorPlayer)
            utility:Connection(plrs.PlayerRemoving, disconnectPlayerMonitor)

            if not shared.labelsNeedingButtons then
                shared.labelsNeedingButtons = {}
            end

            local processLeaderboardLabel = LPH_NO_VIRTUALIZE(function(label)
                if not label:IsA("TextLabel") then return end

                task.spawn(function()
                    for _, connection in pairs(getconnections(label.MouseEnter)) do
                        if connection.Function then
                            local upvalues = debug.getupvalues(connection.Function)
                            for index, value in pairs(upvalues) do
                                local player = nil

                                if type(value) == "string" then
                                    local username = value:gsub("\226\128\142", "")
                                    player = FindFirstChild(plrs, username)
                                elseif typeof(value) == "Instance" and value:IsA("Player") then
                                    player = value
                                end

                                if player then
                                    playerLabels[label] = player
                                    updatePlayerLabel(player, label)
                                    return
                                end
                            end
                        end
                    end
                end)
            end)

            local leaderboard_connections = {}
            local current_leaderboard_gui = nil

            local function cleanupLeaderboardConnections()
                for _, conn in pairs(leaderboard_connections) do
                    pcall(function() conn:Disconnect() end)
                end
                leaderboard_connections = {}
                current_leaderboard_gui = nil
            end

            local function initializeLeaderboard()
                local leaderboardGui = FindFirstChild(plr.PlayerGui, "LeaderboardGui")
                if not leaderboardGui then
                    return
                end

                if current_leaderboard_gui == leaderboardGui then
                    return
                end

                cleanupLeaderboardConnections()
                current_leaderboard_gui = leaderboardGui

                local success, leaderboardFrame = pcall(function()
                    return WaitForChild(leaderboardGui, "MainFrame", 5):WaitForChild("ScrollingFrame", 5)
                end)

                if not success or not leaderboardFrame then
                    return
                end

                if not leaderboardGui.Parent then
                    return
                end

                for _, label in ipairs(leaderboardFrame:GetChildren()) do
                    if label:IsA("TextLabel") then
                        processLeaderboardLabel(label)
                    end
                end

                leaderboard_connections[#leaderboard_connections + 1] = utility:Connection(leaderboardFrame.ChildAdded, function(label)
                    if label:IsA("TextLabel") then
                        task.wait(0.1)
                        processLeaderboardLabel(label)
                    end
                end)

                leaderboard_connections[#leaderboard_connections + 1] = utility:Connection(leaderboardFrame.ChildRemoved, function(label)
                    if playerLabels[label] then
                        playerLabels[label] = nil
                    end
                end)

                leaderboard_connections[#leaderboard_connections + 1] = utility:Connection(leaderboardGui.AncestryChanged, function(_, parent)
                    if not parent then
                        cleanupLeaderboardConnections()
                    end
                end)
            end

            task.spawn(function()
                while shared and not shared.is_unloading and not FindFirstChild(plr.PlayerGui, "LeaderboardGui") do
                    task.wait(0.5)
                end

                task.wait(0.5)
                initializeLeaderboard()

                utility:Connection(plr.PlayerGui.ChildAdded, function(child)
                    if child.Name == "LeaderboardGui" then
                        task.wait(1)
                        initializeLeaderboard()
                    end
                end)
            end)

            utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                if #shared.labelsNeedingButtons > 0 then
                    local toProcess = {}
                    for i, item in ipairs(shared.labelsNeedingButtons) do
                        toProcess[i] = item
                    end

                    for i = #shared.labelsNeedingButtons, 1, -1 do
                        shared.labelsNeedingButtons[i] = nil
                    end

                    for _, item in ipairs(toProcess) do
                        local label = item.label
                        local player = item.player

                        if label and label.Parent and player then
                            local oldButton = FindFirstChild(label, "SPB")
                            if oldButton then
                                oldButton:Destroy()
                            end

                            if shared.NameRightClick then
                                shared.NameRightClick(player, label)
                            end
                        end
                    end
                end
            end))
            
            local originalNameRightClick = shared.NameRightClick
            if originalNameRightClick then
                shared.NameRightClick = function(Player, Label, ...)
                    local result = originalNameRightClick(Player, Label, ...)
                    if Player and Label then
                        playerLabels[Label] = Player
                        updatePlayerLabel(Player, Label)
                    end
                    return result
                end
            end
            
            task.spawn(function()
                while shared and not shared.is_unloading and playerLabels and task.wait(3) do
                    updateAllLabels()
                end
            end)
        end
    
        do
            local THIS_SCRIPT = script
            local Spectating

            if shared == nil then
                shared = {}
            end

            shared.SPRLS = THIS_SCRIPT

            if shared.SPROC == nil then
                shared.SPROC = {}
            end

            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom

            if not FindFirstChild(plr.PlayerGui, LPH_ENCSTR("LeaderboardGui")) then
                local newLB = FindFirstChild(sui, LPH_ENCSTR("LeaderboardGui")):Clone()
                newLB.Parent = plr.PlayerGui
                newLB.ResetOnSpawn = true

                local connection
                connection = utility:Connection(plr.CharacterAdded, function()
                    newLB:Destroy()
                    connection:Disconnect()
                    task.wait(1)
                    local existingLB = FindFirstChild(plr.PlayerGui, LPH_ENCSTR('LeaderboardGui'))
                    if not existingLB then
                        local leaderboardSrc = FindFirstChild(sui, LPH_ENCSTR('LeaderboardGui'))
                        if leaderboardSrc then
                            existingLB = leaderboardSrc:Clone()
                            existingLB.Parent = plr.PlayerGui
                            existingLB.ResetOnSpawn = true
                        end
                    end
                    if InitSpectator then
                        InitSpectator()
                    end
                end)
            end

            local startMenu = FindFirstChild(plr.PlayerGui, LPH_ENCSTR("StartMenu"))
            if startMenu then
                local copyright = FindFirstChild(startMenu, LPH_ENCSTR("CopyrightBar"))
                if copyright then
                    copyright:Destroy()
                end
            end

            task.spawn(function()
                local gui = FindFirstChild(plr, "PlayerGui")
                while utility and shared and not shared.is_unloading and gui and gui.Parent do
                    local leaderboardGui = FindFirstChild(gui, LPH_ENCSTR("LeaderboardGui"))
                    if leaderboardGui and not leaderboardGui.Enabled then
                        leaderboardGui.Enabled = true
                    end
                    task.wait(0.2)
                end
            end)

            task.spawn(function()
                if utility then
                    local gui = FindFirstChild(plr, "PlayerGui")
                    if not plr.Character and gui then
                        local function ensureLeaderboardGui()
                            if not FindFirstChild(gui, LPH_ENCSTR('LeaderboardGui')) then
                                task.wait(1)
                                local leaderboardSrc = FindFirstChild(sui, LPH_ENCSTR('LeaderboardGui'))
                                if leaderboardSrc then
                                    local tempGui = leaderboardSrc:Clone()
                                    tempGui.Parent = gui
                                    return tempGui
                                end
                            end
                            return FindFirstChild(gui, LPH_ENCSTR('LeaderboardGui'))
                        end

                        ensureLeaderboardGui()
                        local removeConnection = utility:Connection(gui.ChildRemoved, function(child)
                            if child.Name == "LeaderboardGui" and not plr.Character then
                                task.wait(0.1)
                                ensureLeaderboardGui()
                            end
                        end)

                        local connection
                        connection = utility:Connection(plr.CharacterAdded, function()
                            if removeConnection then
                                removeConnection:Disconnect()
                            end
                            local leaderboardGui = FindFirstChild(gui, LPH_ENCSTR('LeaderboardGui'))
                            if leaderboardGui then
                                leaderboardGui:Destroy()
                            end
                            connection:Disconnect()
                            task.wait(1)
                            local existingLB = FindFirstChild(gui, LPH_ENCSTR('LeaderboardGui'))
                            if not existingLB then
                                local leaderboardSrc = FindFirstChild(sui, LPH_ENCSTR('LeaderboardGui'))
                                if leaderboardSrc then
                                    existingLB = leaderboardSrc:Clone()
                                    existingLB.Parent = gui
                                end
                            end
                            if InitSpectator then
                                InitSpectator()
                            end
                        end)
                    end
                end
            end)

            local Find = LPH_NO_VIRTUALIZE(function(Upvalues, Function)
                local Constants = {}
                if typeof(Upvalues) == "function" then
                    Constants = debug.getconstants(Upvalues)
                    Upvalues = debug.getupvalues(Upvalues)
                end

                for i, v in pairs(Upvalues) do
                    local Env = getfenv(Function)
                    Env.Constants = Constants
                    setfenv(Function, Env)
                    local S, E = pcall(Function, v)

                    if S and E then
                        local Env = getfenv(2)
                        Env.Value = v
                        Env.Index = i
                        setfenv(2, Env)
                        return v
                    end
                end

                return false
            end)

            local function InTable(Table, Value)
                for i, v in pairs(Table) do
                    if v == Value then
                        return true
                    end
                end

                return false
            end

            local ClickMenu = Instance.new("ScreenGui")
            local ClickMenuMain = Instance.new("ImageLabel")
            local ClickMenuSubtitle = Instance.new("TextLabel")
            local ClickMenuClass = Instance.new("TextLabel")
            local ClickMenuClassPadding = Instance.new("UIPadding")
            local ClickMenuBlessings = Instance.new("TextLabel")
            local ClickMenuArtifacts = Instance.new("TextLabel")
            local ClickMenuSkills = Instance.new("TextLabel")
            local ClickMenuSpells = Instance.new("TextLabel")
            local ClickMenuHealth = Instance.new("Frame")
            local ClickMenuSlider = Instance.new("Frame")
            local ClickMenuDivider = Instance.new("Frame")
            local ClickMenuNum = Instance.new("TextLabel")
            local ClickMenuHealthPadding = Instance.new("UIPadding")
            local ClickMenuOverlay = Instance.new("ImageLabel")
            local ClickMenuListLayout = Instance.new("UIListLayout")
            local ClickMenuPadding = Instance.new("UIPadding")
            local ClickMenuTags = Instance.new("TextLabel")
            local ClickMenuTitle = Instance.new("TextButton")

            ClickMenu.Name = "ClickMenu"
            ClickMenu.Parent = hidden_folder
            ClickMenu.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            ClickMenu.Enabled = false

            ClickMenuMain.Name = "MainFrame"
            ClickMenuMain.Parent = ClickMenu
            ClickMenuMain.AnchorPoint = Vector2.new(1, 0)
            ClickMenuMain.BackgroundTransparency = 1.000
            ClickMenuMain.Position = UDim2.new(0.882764041, 0, -0.000833299418, 0)
            ClickMenuMain.Size = UDim2.new(0.149999991, 0, 0, 0)
            ClickMenuMain.Image = "rbxassetid://1327087642"
            ClickMenuMain.ImageTransparency = 0.800
            ClickMenuMain.ScaleType = Enum.ScaleType.Slice
            ClickMenuMain.SliceCenter = Rect.new(20, 20, 190, 190)
            ClickMenuMain.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuSubtitle.Name = "Subtitle"
            ClickMenuSubtitle.Parent = ClickMenuMain
            ClickMenuSubtitle.BackgroundTransparency = 1.000
            ClickMenuSubtitle.LayoutOrder = 2
            ClickMenuSubtitle.Position = UDim2.new(0, 0, 0.036629919, 0)
            ClickMenuSubtitle.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuSubtitle.Font = Enum.Font.SourceSans
            ClickMenuSubtitle.Text = "Race / Class"
            ClickMenuSubtitle.TextColor3 = Color3.fromRGB(200, 200, 200)
            ClickMenuSubtitle.TextSize = 20.000
            ClickMenuSubtitle.TextStrokeTransparency = 0.500
            ClickMenuSubtitle.TextWrapped = true
            ClickMenuSubtitle.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuClass.Name = "ClassLabel"
            ClickMenuClass.Parent = ClickMenuMain
            ClickMenuClass.BackgroundTransparency = 1.000
            ClickMenuClass.LayoutOrder = 3
            ClickMenuClass.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuClass.Font = Enum.Font.SourceSansBold
            ClickMenuClass.Text = ""
            ClickMenuClass.TextColor3 = Color3.fromRGB(240, 80, 80)
            ClickMenuClass.TextSize = 19.000
            ClickMenuClass.TextStrokeTransparency = 0.500
            ClickMenuClass.TextWrapped = true
            ClickMenuClass.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuClassPadding.Name = "ClassPadding"
            ClickMenuClassPadding.Parent = ClickMenuClass
            ClickMenuClassPadding.PaddingTop = UDim.new(0, -15)

            ClickMenuBlessings.Name = "BlessingsLabel"
            ClickMenuBlessings.Parent = ClickMenuMain
            ClickMenuBlessings.BackgroundTransparency = 1.000
            ClickMenuBlessings.LayoutOrder = 4
            ClickMenuBlessings.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuBlessings.Font = Enum.Font.SourceSans
            ClickMenuBlessings.Text = "Blessings: None"
            ClickMenuBlessings.TextColor3 = Color3.fromRGB(255, 215, 0)
            ClickMenuBlessings.TextSize = 18.000
            ClickMenuBlessings.TextStrokeTransparency = 0.500
            ClickMenuBlessings.TextWrapped = true
            ClickMenuBlessings.AutomaticSize = Enum.AutomaticSize.Y
            ClickMenuBlessings.Visible = false

            ClickMenuArtifacts.Name = "ArtifactsLabel"
            ClickMenuArtifacts.Parent = ClickMenuMain
            ClickMenuArtifacts.BackgroundTransparency = 1.000
            ClickMenuArtifacts.LayoutOrder = 4.5
            ClickMenuArtifacts.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuArtifacts.Font = Enum.Font.SourceSansBold
            ClickMenuArtifacts.Text = "Artifacts: None"
            ClickMenuArtifacts.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuArtifacts.TextSize = 18.000
            ClickMenuArtifacts.TextStrokeTransparency = 0.500
            ClickMenuArtifacts.TextWrapped = true
            ClickMenuArtifacts.AutomaticSize = Enum.AutomaticSize.Y
            ClickMenuArtifacts.RichText = true
            ClickMenuArtifacts.Visible = false

            ClickMenuSkills.Name = "SkillsLabel"
            ClickMenuSkills.Parent = ClickMenuMain
            ClickMenuSkills.BackgroundTransparency = 1.000
            ClickMenuSkills.LayoutOrder = 5
            ClickMenuSkills.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuSkills.Font = Enum.Font.SourceSans
            ClickMenuSkills.Text = "Skills: Placeholder skills data"
            ClickMenuSkills.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuSkills.TextSize = 18.000
            ClickMenuSkills.TextStrokeTransparency = 0.500
            ClickMenuSkills.TextWrapped = true
            ClickMenuSkills.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuSpells.Name = "SpellsLabel"
            ClickMenuSpells.Parent = ClickMenuMain
            ClickMenuSpells.BackgroundTransparency = 1.000
            ClickMenuSpells.LayoutOrder = 6
            ClickMenuSpells.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuSpells.Font = Enum.Font.SourceSans
            ClickMenuSpells.Text = "Spells: Placeholder spells data"
            ClickMenuSpells.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuSpells.TextSize = 18.000
            ClickMenuSpells.TextStrokeTransparency = 0.500
            ClickMenuSpells.TextWrapped = true
            ClickMenuSpells.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuTags.Name = "TagsLabel"
            ClickMenuTags.Parent = ClickMenuMain
            ClickMenuTags.BackgroundTransparency = 1.000
            ClickMenuTags.LayoutOrder = 7
            ClickMenuTags.Position = UDim2.new(0, 0, 0.858957887, 0)
            ClickMenuTags.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuTags.Font = Enum.Font.SourceSans
            ClickMenuTags.Text = "Tags: Placeholder tags data"
            ClickMenuTags.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuTags.TextSize = 18.000
            ClickMenuTags.TextStrokeTransparency = 0.500
            ClickMenuTags.TextWrapped = true
            ClickMenuTags.AutomaticSize = Enum.AutomaticSize.Y

            ClickMenuHealth.Name = "Health"
            ClickMenuHealth.Parent = ClickMenuMain
            ClickMenuHealth.AnchorPoint = Vector2.new(0.5, 0)
            ClickMenuHealth.BackgroundColor3 = Color3.fromRGB(88, 69, 78)
            ClickMenuHealth.BorderColor3 = Color3.fromRGB(27, 42, 53)
            ClickMenuHealth.BorderSizePixel = 0
            ClickMenuHealth.LayoutOrder = 8
            ClickMenuHealth.Size = UDim2.new(0.867702961, 0, 0, 24)
            ClickMenuHealth.SizeConstraint = Enum.SizeConstraint.RelativeXX
            ClickMenuHealth.ZIndex = 4

            ClickMenuSlider.Name = "Slider"
            ClickMenuSlider.Parent = ClickMenuHealth
            ClickMenuSlider.BackgroundColor3 = Color3.fromRGB(206, 61, 48)
            ClickMenuSlider.BorderColor3 = Color3.fromRGB(27, 42, 53)
            ClickMenuSlider.BorderSizePixel = 0
            ClickMenuSlider.Size = UDim2.new(1.00247765, 0, 1, 0)
            ClickMenuSlider.ZIndex = 4

            ClickMenuDivider.Name = "Divider"
            ClickMenuDivider.Parent = ClickMenuSlider
            ClickMenuDivider.BackgroundColor3 = Color3.fromRGB(97, 25, 25)
            ClickMenuDivider.BorderColor3 = Color3.fromRGB(27, 42, 53)
            ClickMenuDivider.BorderSizePixel = 0
            ClickMenuDivider.Position = UDim2.new(1, 0, 0, 0)
            ClickMenuDivider.Size = UDim2.new(0, 1, 1, 0)
            ClickMenuDivider.ZIndex = 4

            ClickMenuNum.Name = "Num"
            ClickMenuNum.Parent = ClickMenuHealth
            ClickMenuNum.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuNum.BackgroundTransparency = 1.000
            ClickMenuNum.BorderColor3 = Color3.fromRGB(27, 42, 53)
            ClickMenuNum.Position = UDim2.new(0.5, 0, 0.5, 0)
            ClickMenuNum.AnchorPoint = Vector2.new(0.5, 0.5)
            ClickMenuNum.Size = UDim2.new(1, 0, 1, 0)
            ClickMenuNum.ZIndex = 4
            ClickMenuNum.Font = Enum.Font.SourceSans
            ClickMenuNum.Text = "100 / 100"
            ClickMenuNum.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuNum.TextScaled = true
            ClickMenuNum.TextSize = 12.000
            ClickMenuNum.TextStrokeTransparency = 0.000
            ClickMenuNum.TextWrapped = true

            ClickMenuHealthPadding.Parent = ClickMenuHealth
            ClickMenuHealthPadding.PaddingTop = UDim.new(0, 2)

            ClickMenuOverlay.Name = "Overlay"
            ClickMenuOverlay.Parent = ClickMenuHealth
            ClickMenuOverlay.AnchorPoint = Vector2.new(0.5, 0)
            ClickMenuOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuOverlay.BackgroundTransparency = 1.000
            ClickMenuOverlay.BorderColor3 = Color3.fromRGB(27, 42, 53)
            ClickMenuOverlay.Position = UDim2.new(0.5, 0, 0, -9)
            ClickMenuOverlay.Size = UDim2.new(1, 16, 1, 19)
            ClickMenuOverlay.ZIndex = 4
            ClickMenuOverlay.Image = "rbxassetid://2560512359"
            ClickMenuOverlay.ImageColor3 = Color3.fromRGB(245, 197, 130)
            ClickMenuOverlay.ScaleType = Enum.ScaleType.Slice
            ClickMenuOverlay.SliceCenter = Rect.new(21, 21, 21, 21)

            ClickMenuListLayout.Name = "ListLayout"
            ClickMenuListLayout.Parent = ClickMenuMain
            ClickMenuListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            ClickMenuListLayout.Padding = UDim.new(0, 15)
            ClickMenuListLayout.FillDirection = Enum.FillDirection.Vertical
            ClickMenuListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

            ClickMenuPadding.Name = "Padding"
            ClickMenuPadding.Parent = ClickMenuMain
            ClickMenuPadding.PaddingBottom = UDim.new(0, 35)
            ClickMenuPadding.PaddingLeft = UDim.new(0, 10)
            ClickMenuPadding.PaddingRight = UDim.new(0, 10)
            ClickMenuPadding.PaddingTop = UDim.new(0, 8)

            ClickMenuTitle.Name = "Title"
            ClickMenuTitle.Parent = ClickMenuMain
            ClickMenuTitle.BackgroundTransparency = 1.000
            ClickMenuTitle.LayoutOrder = 1
            ClickMenuTitle.Size = UDim2.new(1, 0, 0, 0)
            ClickMenuTitle.Font = Enum.Font.SourceSansSemibold
            ClickMenuTitle.Text = "PlayerName"
            ClickMenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
            ClickMenuTitle.TextSize = 28.000
            ClickMenuTitle.TextStrokeTransparency = 0.500
            ClickMenuTitle.TextWrapped = true
            ClickMenuTitle.AutomaticSize = Enum.AutomaticSize.Y

            local clickMenuSelectedPlayer = nil
            local clickMenuHealthConnection = nil
            local clickMenuTagsPolling = false

            local function isPlayerAlly(player)
                if not player or not cheat_client or not cheat_client.friends then
                    return false
                end

                for _, userId in pairs(cheat_client.friends) do
                    if userId == player.UserId then
                        return true
                    end
                end
                return false
            end

            local function updateTitleColor()
                if not clickMenuSelectedPlayer then
                    ClickMenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                    return
                end

                if isPlayerAlly(clickMenuSelectedPlayer) then
                    ClickMenuTitle.TextColor3 = Color3.fromRGB(144, 238, 144)
                else
                    ClickMenuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            end

            utility:Connection(ClickMenuTitle.MouseButton1Click, function()
                if not clickMenuSelectedPlayer then
                    return
                end

                if cheat_client and cheat_client.friends then
                    local isAlreadyFriend = false
                    local friendIndex = nil

                    for i, userId in pairs(cheat_client.friends) do
                        if userId == clickMenuSelectedPlayer.UserId then
                            isAlreadyFriend = true
                            friendIndex = i
                            break
                        end
                    end

                    if isAlreadyFriend then
                        table.remove(cheat_client.friends, friendIndex)
                    else
                        cheat_client.friends[#cheat_client.friends + 1] = clickMenuSelectedPlayer.UserId
                    end

                    cheat_client:save_friends()
                    updateTitleColor()
                end
            end)

            local function RoundHealth(num)
                if typeof(num) ~= "number" then
                    return 0
                end
                return math.floor(num)
            end

            local function getArtifactRarity(artifactName)
                local mythic_artifacts = {
                    ["Rift Gem"] = true,
                    ["Mysterious Artifact"] = true,
                    ["Azael Horn"] = true,
                    ["Phoenix Flower"] = true,
                }
                local artifact_tier = {
                    ["Amulet of the White King"] = true,
                    ["Lannis's Amulet"] = true,
                    ["Phoenix Down"] = true,
                    ["Night Stone"] = true,
                    ["Howler Friend"] = true,
                    ["Spider Cloak"] = true,
                    ["Philosophers Stone"] = true,
                    ["Fairfrozen"] = true,
                }
                local rare_artifacts = {
                    ["Scroll of Fimbulvetr"] = true,
                    ["Scroll of Percutiens"] = true,
                    ["Scroll of Hoppa"] = true,
                    ["Scroll of Snarvindur"] = true,
                    ["Scroll of Manus Dei"] = true,
                }

                if mythic_artifacts[artifactName] then
                    return cheat_client.trinket_colors.mythic.Color
                elseif artifact_tier[artifactName] then
                    return cheat_client.trinket_colors.artifact.Color
                elseif rare_artifacts[artifactName] then
                    return cheat_client.trinket_colors.rare.Color
                else
                    return cheat_client.trinket_colors.common.Color
                end
            end

            local function updateClickMenuHealth(player)
                if not player or not player.Character then
                    ClickMenuHealth.Visible = false
                    return
                end

                local humanoid = FindFirstChildOfClass(player.Character, "Humanoid")
                if not humanoid then
                    ClickMenuHealth.Visible = false
                    return
                end

                ClickMenuHealth.Visible = true
                local healthPercent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                ClickMenuSlider.Size = UDim2.new(healthPercent, 0, 1, 0)
                ClickMenuNum.Text = tostring(RoundHealth(humanoid.Health)) .. " / " .. tostring(RoundHealth(humanoid.MaxHealth))
            end

            local function showClickMenuForPlayer(player)
                if not player then
                    ClickMenu.Enabled = false
                    return
                end

                if clickMenuSelectedPlayer == player and ClickMenu.Enabled then
                    ClickMenu.Enabled = false
                    clickMenuSelectedPlayer = nil
                    clickMenuTagsPolling = false
                    if clickMenuHealthConnection then
                        clickMenuHealthConnection:Disconnect()
                        clickMenuHealthConnection = nil
                    end
                    return
                end

                ClickMenuClass.Text = "";
                ClickMenuSpells.Text = "Spells: None";
                ClickMenuSkills.Text = "Skills: None";
                ClickMenuTags.Text = "Tags: None";

                clickMenuTagsPolling = false
                if clickMenuHealthConnection then
                    clickMenuHealthConnection:Disconnect()
                    clickMenuHealthConnection = nil
                end

                clickMenuSelectedPlayer = player

                pcall(function()
                    local menuReturnGui = FindFirstChild(plr.PlayerGui, "MenuReturnGui")
                    if menuReturnGui then
                        local menuButton = FindFirstChild(menuReturnGui, "Menu")
                        if menuButton and menuButton:IsA("GuiButton") then
                            local menuPos = menuButton.Position
                            ClickMenuMain.Position = UDim2.new(menuPos.X.Scale, menuPos.X.Offset - 35, -0.000833299418, 0)
                        else
                            ClickMenuMain.Position = UDim2.new(0.882764041, 0, -0.000833299418, 0)
                        end
                    else
                        ClickMenuMain.Position = UDim2.new(0.882764041, 0, -0.000833299418, 0)
                    end
                end)

                if cheat_client and cheat_client.config and cheat_client.config.streamer_mode and player == plr then
                    ClickMenuTitle.Text = "Ragoozer"
                else
                    ClickMenuTitle.Text = player.Name
                end

                updateTitleColor()

                if cheat_client and cheat_client.get_name then
                    local success, name = pcall(function()
                        return cheat_client:get_name(player)
                    end)
                    ClickMenuSubtitle.Text = success and name or "Unknown"
                else
                    ClickMenuSubtitle.Text = "Unknown"
                end

                pcall(function()
                    local backpack = FindFirstChild(player, "Backpack")
                    if backpack then
                        local hasObserveBlock = FindFirstChild(backpack, "ObserveBlock")
                        local hasWatchful = FindFirstChild(backpack, "Watchful")
                        if hasObserveBlock or hasWatchful then
                            ClickMenuSubtitle.TextColor3 = Color3.fromRGB(255, 215, 0)
                        else
                            ClickMenuSubtitle.TextColor3 = Color3.fromRGB(200, 200, 200)
                        end
                    else
                        ClickMenuSubtitle.TextColor3 = Color3.fromRGB(200, 200, 200)
                    end
                end)

                pcall(function()
                    local classText = ""
                    local playerTools = {}

                    local backpack = FindFirstChild(player, "Backpack")
                    if backpack then
                        for _, tool in ipairs(backpack:GetChildren()) do
                            if tool:IsA("Tool") or tool:IsA("Folder") then
                                table.insert(playerTools, tool.Name)
                            end
                        end
                    end

                    if player.Character then
                        for _, tool in ipairs(player.Character:GetChildren()) do
                            if tool:IsA("Tool") then
                                table.insert(playerTools, tool.Name)
                            end
                        end
                    end

                    if cheat_client and cheat_client.class_identifiers then
                        for className, classTools in pairs(cheat_client.class_identifiers) do
                            for _, toolName in ipairs(playerTools) do
                                for _, classToolName in ipairs(classTools) do
                                    if toolName == classToolName then
                                        classText = className
                                        break
                                    end
                                end
                                if classText ~= "" then break end
                            end
                            if classText ~= "" then break end
                        end
                    end

                    if classText == "" then
                        if hasListedTools(player) then
                            classText = "Ultra Class"
                        elseif hasObserveTool(player) then
                            classText = "Observing"
                        else
                            classText = "Freshie"
                        end
                    end

                    ClickMenuClass.Text = classText
                end)

                if game.PlaceId == 3541987450 then
                    pcall(function()
                        if player.Character then
                            local blessings_folder = FindFirstChild(player.Character, "Blessings")
                            if blessings_folder then
                                local blessing_names = {}
                                for _, blessing in pairs(blessings_folder:GetChildren()) do
                                    table.insert(blessing_names, blessing.Name)
                                end
                                if #blessing_names > 0 then
                                    ClickMenuBlessings.Text = table.concat(blessing_names, ", ")
                                    ClickMenuBlessings.Visible = true
                                else
                                    ClickMenuBlessings.Visible = false
                                end
                            else
                                ClickMenuBlessings.Visible = false
                            end
                        else
                            ClickMenuBlessings.Visible = false
                        end
                    end)
                else
                    ClickMenuBlessings.Visible = false
                end

                pcall(function()
                    local artifact_counts = {}
                    local backpack = FindFirstChild(player, "Backpack")
                    if backpack then
                        for _, item in ipairs(backpack:GetChildren()) do
                            if item:IsA("Tool") and cheat_client and cheat_client.artifacts and table.find(cheat_client.artifacts, item.Name) then
                                artifact_counts[item.Name] = (artifact_counts[item.Name] or 0) + 1
                            end
                        end
                    end

                    local total_artifacts = 0
                    for _, count in pairs(artifact_counts) do
                        total_artifacts = total_artifacts + count
                    end

                    if total_artifacts > 0 then
                        local artifact_text = "Artifacts: "
                        local artifact_parts = {}
                        for name, count in pairs(artifact_counts) do
                            local color = getArtifactRarity(name)
                            local r, g, b = math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255)
                            local colored_name = string.format('<font color="rgb(%d,%d,%d)">%dx %s</font>', r, g, b, count, name)
                            table.insert(artifact_parts, colored_name)
                        end
                        ClickMenuArtifacts.Text = artifact_text .. table.concat(artifact_parts, ", ")
                        ClickMenuArtifacts.Visible = true
                    else
                        ClickMenuArtifacts.Visible = false
                    end
                end)

                updateClickMenuHealth(player)

                local tags = {}
                local spells = {}
                local skills = {}

                if player.Character then
                    local success, playerTags = pcall(function()
                        return Services.CollectionService:GetTags(player.Character)
                    end)
                    if success and playerTags then
                        tags = playerTags
                    end
                end

                local backpack = FindFirstChild(player, "Backpack")
                if backpack then
                    for _, item in ipairs(backpack:GetChildren()) do
                        if item:IsA("Tool") then
                            if FindFirstChild(item, "Spell") then
                                table.insert(spells, item.Name)
                            end
                            if FindFirstChild(item, "Skill") or FindFirstChild(item, "SkillSpell") then
                                table.insert(skills, item.Name)
                            end
                        elseif item:IsA("Folder") then
                            if FindFirstChild(item, "Skill") then
                                table.insert(skills, item.Name)
                            end
                        end
                    end
                end

                if player.Character then
                    for _, item in ipairs(player.Character:GetChildren()) do
                        if item:IsA("Tool") then
                            if FindFirstChild(item, "Spell") then
                                table.insert(spells, item.Name)
                            end
                            if FindFirstChild(item, "Skill") or FindFirstChild(item, "SkillSpell") then
                                table.insert(skills, item.Name)
                            end
                        end
                    end
                end

                ClickMenuTags.Text = #tags > 0 and "Tags: " .. table.concat(tags, ", ") or "Tags: None"
                ClickMenuSpells.Text = #spells > 0 and "Spells: " .. table.concat(spells, ", ") or "Spells: None"
                ClickMenuSkills.Text = #skills > 0 and "Skills: " .. table.concat(skills, ", ") or "Skills: None"

                if player.Character then
                    local humanoid = FindFirstChildOfClass(player.Character, "Humanoid")
                    if humanoid then
                        clickMenuHealthConnection = utility:Connection(humanoid.HealthChanged, function()
                            updateClickMenuHealth(player)
                        end)
                    end
                end

                local tags = {}
                if player.Character then
                    local success, playerTags = pcall(function()
                        return cs:GetTags(player.Character)
                    end)
                    if success and playerTags then
                        tags = playerTags
                    end
                end
                ClickMenuTags.Text = #tags > 0 and "Tags: " .. table.concat(tags, ", ") or "Tags: None"

                ClickMenu.Enabled = true

                clickMenuTagsPolling = true
                task.spawn(function()
                    while clickMenuTagsPolling and clickMenuSelectedPlayer == player and ClickMenu.Enabled do
                        local tags = {}
                        if player.Character then
                            local success, playerTags = pcall(function()
                                return cs:GetTags(player.Character)
                            end)
                            if success and playerTags then
                                tags = playerTags
                            end
                        end
                        ClickMenuTags.Text = #tags > 0 and "Tags: " .. table.concat(tags, ", ") or "Tags: None"
                        task.wait(0.05)
                    end
                end)
            end

            local function NameRightClick(Player, Label)
                if not shared.NameRightClick then
                    shared.NameRightClick = NameRightClick
                end
                if shared == nil or shared.SPRLS ~= THIS_SCRIPT then
                    if script ~= THIS_SCRIPT then
                        return false
                    end
                end

                local Button = FindFirstChild(Label, LPH_ENCSTR("SPB")) or Instance.new(LPH_ENCSTR("TextButton"), Label)
                Button.Name = LPH_ENCSTR("SPB")
                Button.Transparency = 1
                Button.Text = ""
                Button.Size = UDim2.new(1, 0, 1, 0)
                Button.Position = UDim2.new(0, 0, 0, 0)

                utility:Connection(Button.MouseButton2Click, function()
                    if shared == nil or shared.SPRLS ~= THIS_SCRIPT then
                        if script ~= THIS_SCRIPT then
                            return false
                        end
                    end

                    if (Spectating == Player or Player == plr) and plr.Character then
                        Spectating = nil
                        workspace.CurrentCamera.CameraSubject = FindFirstChildOfClass(plr.Character, LPH_ENCSTR("Humanoid"))
                    else
                        if Player.Character and FindFirstChild(Player.Character, LPH_ENCSTR("Humanoid")) then
                            Spectating = Player
                            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom

                            local T = Spectating.Character:GetDescendants()
                            
                            if plr.Character then
                                for i, v in pairs(plr.Character:GetDescendants()) do
                                    T[#T + 1] = v
                                end
                            end

                            workspace.CurrentCamera.CameraSubject = FindFirstChildOfClass(Player.Character, LPH_ENCSTR("Humanoid"))
                        end
                    end
                end)

                utility:Connection(Button.MouseButton1Click, function()
                    if shared == nil or shared.SPRLS ~= THIS_SCRIPT then
                        if script ~= THIS_SCRIPT then
                            return false
                        end
                    end

                    showClickMenuForPlayer(Player)
                end)

                return Label
            end

            function InitSpectator()
                pcall(LPH_NO_VIRTUALIZE(function()
                    local leaderboardGui = WaitForChild(plr.PlayerGui, "LeaderboardGui", 50)
                    if not leaderboardGui then
                        warn("LeaderboardGui not found after 30s timeout")
                        return
                    end
                    WaitForChild(leaderboardGui, "LeaderboardClient", 10)
                    wait()

                    pcall(function() collectgarbage("collect") end)
                    task.wait(0.1)

                    for i, v in pairs(getreg()) do
                        if typeof(v) == "function" and islclosure(v) and not (isourclosure and isourclosure(v)) then
                            local ups = debug.getupvalues(v)
                            local scr = getfenv(v).script

                            if Find(ups, function(x)
                                return scr and scr.Name == "LeaderboardClient" and typeof(x) == "function" and
                                    InTable(debug.getconstants(x), "HouseRank")
                            end) then
                                local Labels = {}

                                if Find(Value, function(x)
                                    return typeof(x) == "table" and x[plr]
                                end) then
                                    Labels = Value
                                    for i, v in pairs(Value) do
                                        pcall(NameRightClick, i, v)
                                    end
                                end

                                if shared == nil then
                                    shared = {}
                                end
                                
                                if shared.SPROC == nil then
                                    shared.SPROC = {}
                                end

                                local Index = (shared.SPROC[v] and shared.SPROC[v].Index) or Index
                                local Original = (shared.SPROC[v] and shared.SPROC[v].Function) or debug.getupvalues(v)[Index]
                                
                                if shared.SPROC then
                                    shared.SPROC[v] = {Index = Index, Function = Original}
                                end

                                debug.setupvalue(v, Index, function(Player, ...)
                                    local Label = Original(Player, ...)
                                    local DummyConstant = "HouseRank"
                                    local DummyTable = Labels

                                    if Player and Label and shared.labelsNeedingButtons then
                                        if #shared.labelsNeedingButtons < 100 then
                                            table.insert(shared.labelsNeedingButtons, {label = Label, player = Player})
                                        end
                                    end

                                    return Label
                                end)
                            end
                        end
                    end
                end))
            end

            InitSpectator()

            utility:Connection(plr.PlayerGui.ChildAdded, function(child)
                if child.Name == "LeaderboardGui" then
                    task.wait(1)
                    InitSpectator()
                end
            end)

            task.spawn(function()
                while shared and not shared.is_unloading do
                    task.wait(1)
                end

                if player_monitor_connections then
