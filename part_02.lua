                Text = "Mana Overlay",
                Default = cheat_client.config.mana_overlay,
                Callback = function(state)
                    cheat_client.config.mana_overlay = state
                    cheat_client:handle_toggle(state)
                end
            })

            group_overlays:AddToggle("better_leaderboard", {
                Text = "Better Leaderboard",
                Default = cheat_client.config.better_leaderboard,
                Callback = function(state)
                    cheat_client.config.better_leaderboard = state

                    if playerLabels then
                        for label, player in pairs(playerLabels) do
                            if label and label:IsA("TextLabel") and player then
                                if state then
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
                        end
                    end
                end
            })

            local group_misc_esp = Tabs.Visuals:AddLeftGroupbox("World ESP")
            local group_ingredient_esp = Tabs.Visuals:AddRightGroupbox("Ingredient ESP")
            local group_ore_esp = Tabs.Visuals:AddLeftGroupbox("Ore ESP")

            do
                group_misc_esp:AddToggle("TrinketEsp", {
                    Text = "Trinket ESP",
                    Default = cheat_client.config.trinket_esp
                })

                Toggles.TrinketEsp:OnChanged(function()
                    if Toggles.TrinketEsp.Value then
                        cheat_client.trinket_esp_objects = cheat_client.trinket_esp_objects or {}
                        for _, object in pairs(ws:GetChildren()) do
                            if object.Name == "Part" and FindFirstChild(object, "ID") and not cheat_client.trinket_esp_objects[object] then
                                local trinket_name, trinket_color, trinket_zindex = cheat_client:identify_trinket(object)
                                cheat_client:add_trinket_esp(object, trinket_name, trinket_color, trinket_zindex)
                            end
                        end

                        cheat_client.esp_rendering.start_trinket_esp()
                    else
                        cheat_client.esp_rendering.stop_trinket_esp()

                        for trinket, esp in pairs(cheat_client.trinket_esp_objects or {}) do
                            if esp and esp.destruct then
                                esp:destruct()
                            end
                        end
                        cheat_client.trinket_esp_objects = {}
                    end
                end)

                group_misc_esp:AddToggle("TrinketShowArea", {
                    Text = "Show Area",
                    Default = cheat_client.config.trinket_show_area
                })

                group_misc_esp:AddDropdown("TrinketTypes", {
                    Text = "Show Types",
                    Values = {"Common", "Rare", "Mythic", "Artifact", "Event"},
                    Default = {1, 2, 3, 4, 5},
                    Multi = true,
                    Callback = function(value)
                        cheat_client.config.trinket_types = value
                    end
                })

                group_misc_esp:AddDropdown("TrinketIgnoreRangeTypes", {
                    Text = "Unlimited Range For",
                    Values = {"Common", "Rare", "Mythic", "Artifact", "Event"},
                    Default = {3, 4, 5},
                    Multi = true,
                    Callback = function(value)
                        cheat_client.config.trinket_ignore_range_types = value

                        if Options.TrinketTypes then
                            local show_types = Options.TrinketTypes.Value or {}
                            for trinket_type, enabled in pairs(value) do
                                if enabled then
                                    show_types[trinket_type] = true
                                end
                            end
                            Options.TrinketTypes:SetValue(show_types)
                        end
                    end
                })

                group_misc_esp:AddSlider("TrinketRange", {
                    Text = "Range",
                    Default = cheat_client.config.trinket_range,
                    Min = 0,
                    Max = 2000,
                    Rounding = 1
                })
            end

            group_misc_esp:AddDivider()

            do
                group_chams:AddToggle("ShriekerChams", {
                    Text = "Shrieker Chams",
                    Default = cheat_client.config.shrieker_chams
                })

                group_misc_esp:AddToggle("FallionEsp", {
                    Text = "Fallion ESP",
                    Default = cheat_client.config.fallion_esp
                })

                Toggles.FallionEsp:OnChanged(function()
                    local toggled = Toggles.FallionEsp.Value
                        cheat_client.config.fallion_esp = toggled

                        if not toggled then
                            cheat_client.esp_rendering.stop_fallion_esp()
                            for fallion, esp in pairs(cheat_client.fallion_esp_objects or {}) do
                                esp:destruct()
                            end
                            cheat_client.fallion_esp_objects = {}
                        else
                            if game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 then
                                for _, fallion in next, ws.NPCs:GetChildren() do
                                    if fallion.Name == "Fallion" then
                                        cheat_client:add_fallion_esp(fallion, fallion.Name)
                                    end
                                end
                            end
                            cheat_client.esp_rendering.start_fallion_esp()
                        end
                    end)

                group_misc_esp:AddToggle("NpcEsp", {
                    Text = "NPC ESP",
                    Default = cheat_client.config.npc_esp
                })

                Toggles.NpcEsp:OnChanged(function()
                    local toggled = Toggles.NpcEsp.Value
                        cheat_client.config.npc_esp = toggled

                        if not toggled then
                            cheat_client.esp_rendering.stop_npc_esp()
                            for npc, esp in pairs(cheat_client.npc_esp_objects or {}) do
                                esp:destruct()
                            end
                            cheat_client.npc_esp_objects = {}
                        else
                            for _,object in next, ws.NPCs:GetChildren() do
                                local is_normal_npc = FindFirstChildOfClass(object, 'Pants') and FindFirstChild(object, 'Humanoid') and FindFirstChild(object, 'Torso')
                                local is_eagle = object.Name == "The Eagle" and FindFirstChild(object, 'Humanoid') and FindFirstChild(object, 'HumanoidRootPart')

                                if is_normal_npc or is_eagle then
                                    cheat_client:add_npc_esp(object,object.Name)
                                end
                            end
                            cheat_client.esp_rendering.start_npc_esp()
                        end
                    end
                )
            end

            do
                group_ingredient_esp:AddToggle("IngredientEsp", {
                    Text = "Ingredient ESP",
                    Default = cheat_client.config.ingredient_esp
                }):AddKeyPicker("IngredientEspKeybind", {
                    Default = cheat_client.config.ingredient_esp_keybind,
                    Text = "Ingredient ESP Toggle",
                    Mode = "Toggle",
                    SyncToggleState = true,
                })

                Toggles.IngredientEsp:OnChanged(function()
                    if Toggles.IngredientEsp.Value then
                        cheat_client.ingredient_esp_objects = cheat_client.ingredient_esp_objects or {}
                        if ingredient_folder then
                            for _, object in pairs(ingredient_folder:GetChildren()) do
                                if not cheat_client.ingredient_esp_objects[object] then
                                    local ingredient_name = cheat_client:identify_ingredient(object)
                                    cheat_client:add_ingredient_esp(object, ingredient_name)
                                end
                            end
                        end

                        cheat_client.esp_rendering.start_ingredient_esp()
                    else
                        cheat_client.esp_rendering.stop_ingredient_esp()

                        for ingredient, esp in pairs(cheat_client.ingredient_esp_objects or {}) do
                            if esp and esp.destruct then
                                esp:destruct()
                            end
                        end
                        cheat_client.ingredient_esp_objects = {}
                    end
                end)

                Options.IngredientEspKeybind:OnChanged(function()
                    cheat_client.config.ingredient_esp_keybind = Options.IngredientEspKeybind.Value
                end)

                group_ingredient_esp:AddSlider("IngredientRange", {
                    Text = "Range",
                    Default = cheat_client.config.ingredient_range,
                    Min = 0,
                    Max = 2000,
                    Rounding = 1
                })
            end

            do
                if game.PlaceId ~= 14341521240 then
                    group_ore_esp:AddToggle("ore_esp", {
                    Text = "Ore ESP",
                    Default = cheat_client.config.ore_esp,
                    Callback = function(value)
                        cheat_client.config.ore_esp = value

                        if value then
                            cheat_client.ore_esp_objects = cheat_client.ore_esp_objects or {}
                            for _, object in pairs(ws.Ores:GetChildren()) do
                                if not cheat_client.ore_esp_objects[object] then
                                    cheat_client:add_ore_esp(object)
                                end
                            end

                            cheat_client.esp_rendering.start_ore_esp()
                        else
                            cheat_client.esp_rendering.stop_ore_esp()

                            for ore, esp in pairs(cheat_client.ore_esp_objects or {}) do
                                if esp and esp.destruct then
                                    esp:destruct()
                                end
                            end
                            cheat_client.ore_esp_objects = {}
                        end
                    end
                }):AddKeyPicker("OreEspKeybind", {
                    Default = cheat_client.config.ore_esp_keybind,
                    Text = "Ore ESP Toggle",
                    Mode = "Toggle",
                    SyncToggleState = true,
                })

                Options.OreEspKeybind:OnChanged(function()
                    cheat_client.config.ore_esp_keybind = Options.OreEspKeybind.Value
                end)

                group_ore_esp:AddToggle("mythril_esp", {
                    Text = "Mythril",
                    Default = cheat_client.config.mythril_esp,
                    Callback = function(value)
                        cheat_client.config.mythril_esp = value
                    end
                })

                group_ore_esp:AddToggle("copper_esp", {
                    Text = "Copper",
                    Default = cheat_client.config.copper_esp,
                    Callback = function(value)
                        cheat_client.config.copper_esp = value
                    end
                })

                group_ore_esp:AddToggle("iron_esp", {
                    Text = "Iron",
                    Default = cheat_client.config.iron_esp,
                    Callback = function(value)
                        cheat_client.config.iron_esp = value
                    end
                })

                group_ore_esp:AddToggle("tin_esp", {
                    Text = "Tin",
                    Default = cheat_client.config.tin_esp,
                    Callback = function(value)
                        cheat_client.config.tin_esp = value
                    end
                })

                group_ore_esp:AddSlider("ore_range", {
                    Text = "Range",
                    Default = cheat_client.config.ore_range,
                    Min = 0,
                    Max = 12000,
                    Rounding = 1,
                    Callback = function(value)
                        cheat_client.config.ore_range = value
                    end
                })
                end
            end

        end

        do
            local group_character = Tabs.Exploits:AddLeftGroupbox("Character")
            local group_camera = Tabs.Exploits:AddRightGroupbox("Camera")
            local group_exploits = Tabs.Exploits:AddRightGroupbox("Exploits")
    
            do
                group_character:AddToggle("instant_mine", {
                    Text = "Instant Mine",
                    Default = cheat_client.config.instant_mine,
                    Tooltip = "Need min 5 pickaxes",
                    Callback = function(value)
                        cheat_client.config.instant_mine = value
                    end
                })


                group_character:AddToggle("no_insanity", {
                    Text = "No Insane",
                    Default = cheat_client.config.no_insane,
                    Callback = function(state)
                        cheat_client.config.no_insane = state

                        if state then
                            if plr.Character then
                                for _,v in pairs(plr.Character:GetChildren()) do
                                    if cheat_client.mental_injuries[v.Name] then
                                        v:Destroy()
                                    end
                                end
                            end
                        end
                    end
                })

                group_character:AddDivider()

                group_character:AddButton("Reset", function()
                    if plr.Character then
                        utility:reset();
                    end
                end)

                group_character:AddButton("Give Mercenary Carry", function()
                    if plr and plr.Backpack then
                        Instance.new("Folder", plr.Backpack).Name = "MercenaryCarry"
                    end
                end)

                local forcefield_con
                group_character:AddToggle("forcefield", {
                    Text = "Enter Forcefield",
                    Default = false,
                    Callback = function(state)

                        if state then
                            if plr.Character then
                                local function ff()
                                    join_server:FireServer("hey")
                                end
                                ff()
                                forcefield_con = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(child)
                                    ff()
                                end))
                            end
                        else
                            if forcefield_con then
                                forcefield_con:Disconnect();
                                forcefield_con = nil
                            end
                        end
                    end
                })
            end

            if game.PlaceId ~= 3541987450 then
                local selected_inn = "Southern Sanctuary"
                local inn_locations = {
                    "Southern Sanctuary",
                    "Central Sanctuary",
                    "Castle Sanctuary",
                    "Wayside Inn",
                    "Flowerlight Town",
                    "Renova",
                    "Oresfall",
                    "Santorini",
                    "Scroomville",
                    "Sleeping Snail"
                }

                group_exploits:AddDropdown("inn_location", {
                    Values = inn_locations,
                    Default = 1,
                    Multi = false,
                    Text = "Inn Location",
                    Tooltip = "Select inn to teleport to",
                    Callback = function(value)
                        selected_inn = value
                    end
                })

                group_exploits:AddButton("teleport_to_inn", {
                    Text = "Teleport",
                    Func = function()
                        if shared and shared.is_unloading then return end
                        if not utility then return end

                        task.spawn(function()
                            if not selected_inn then
                                library:Notify("No inn selected")
                                return
                            end

                            if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                                library:Notify("Character not found")
                                return
                            end

                            local hrp = plr.Character.HumanoidRootPart
                            local dialogue_response = (selected_inn == "Flowerlight Town") and "A room, please." or "Sure."

                            local inn_keeper
                            if selected_inn == "Flowerlight Town" then
                                inn_keeper = FindFirstChild(ws.NPCs, "Ria")
                            elseif selected_inn == "Scroomville" then
                                inn_keeper = FindFirstChild(ws.NPCs, "Fungkeeper")
                            else
                                for _, npc in next, ws.NPCs:GetChildren() do
                                    if npc.Name == "Inn Keeper" and FindFirstChild(npc, "Location") and npc.Location.Value == selected_inn then
                                        inn_keeper = npc
                                        break
                                    end
                                end
                            end

                            if not inn_keeper then
                                library:Notify("Inn keeper not found at " .. selected_inn)
                                return
                            end

                            if not FindFirstChild(inn_keeper, "HumanoidRootPart") then
                                library:Notify("Inn keeper has no HumanoidRootPart")
                                return
                            end

                            local elapsed_time = 0
                            while elapsed_time < 1 and not (shared and shared.is_unloading) do
                                if plr.Character then
                                    plr.Character:PivotTo(inn_keeper:GetPivot())
                                    hrp.Velocity = Vector3.zero

                                    if (hrp.Position - inn_keeper.HumanoidRootPart.Position).Magnitude <= 10 then
                                        local click_detector = FindFirstChildWhichIsA(inn_keeper, "ClickDetector", true)
                                        if click_detector then
                                            fireclickdetector(click_detector)
                                        end
                                    end

                                    if dialogue_remote then
                                        dialogue_remote:FireServer({choice = dialogue_response})
                                    end
                                end

                                elapsed_time = elapsed_time + task.wait()
                            end

                            if plr.Character then
                                plr.Character:BreakJoints()
                            end

                            library:Notify("Teleported to " .. selected_inn)
                        end)
                    end
                })
            end

            group_exploits:AddDivider()

            group_exploits:AddButton("enable_aa_bypass", {
                Text = "AA Bypass",
                Tooltip = "EXPERIMENTAL FEATURE",
                Func = function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        library:Notify("character not found")
                        return
                    end

                    local hrp = plr.Character.HumanoidRootPart
                    local huma = FindFirstChildOfClass(plr.Character, "Humanoid")
                    local eagle = FindFirstChild(ws.NPCs, "The Eagle")

                    if not eagle or not FindFirstChild(eagle, "HumanoidRootPart") or not FindFirstChild(eagle, "ClickDetector") then
                        library:Notify("didn't find eagle npc")
                        return
                    end

                    task.defer(function()
                        local noclip_con = utility:Connection(rs.RenderStepped, function()
                            if not plr.Character or not hrp or not hrp.Parent then return end

                            for i, v in next, plr.Character:GetDescendants() do
                                if v:IsA("BasePart") then
                                    v.CanCollide = false

                                    if v ~= hrp then
                                        v.RotVelocity = Vector3.new(0, 0, 0)
                                    end
                                end
                            end

                            if huma then
                                huma:SetStateEnabled(5, false)
                                huma:ChangeState(3)
                            end

                            if hrp then
                                local camCFrame = ws.CurrentCamera.CFrame
                                local lookVector = camCFrame.LookVector
                                local flatLook = Vector3.new(lookVector.X, 0, lookVector.Z).Unit

                                if flatLook.Magnitude > 0.01 then
                                    hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + flatLook)
                                end
                            end
                        end)

                        for i = 1, 10 do
                            if not hrp or not hrp.Parent then break end
                            hrp.CFrame = eagle.HumanoidRootPart.CFrame
                            fireclickdetector(eagle.ClickDetector)
                            task.wait(0.1)
                        end

                        if noclip_con then
                            noclip_con:Disconnect()
                        end

                        if plr.Character then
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
                    end)

                    library:Notify("AA Bypass active, deactivates when forcefield disappears")
                end
            })

            group_character:AddToggle("anti_globus", {
                Text = "Anti Globus",
                Default = cheat_client.config.anti_globus,
                Callback = function(value)
                    cheat_client.config.anti_globus = value
                end
            })

            group_character:AddDivider()

            group_character:AddToggle("fling", {
                Text = "Fling",
                Default = false,
                Tooltip = "i recommend using attach to back with this feature",
                Callback = function(value)
                    if value then
                        if cheat_client.start_fling then
                            cheat_client.start_fling()
                        end
                    else
                        if cheat_client.stop_fling then
                            cheat_client.stop_fling()
                        end
                    end
                end
            }):AddKeyPicker("FlingKeybind", {
                Default = cheat_client.config.fling_keybind,
                Text = "Fling Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.FlingKeybind:OnChanged(function()
                cheat_client.config.fling_keybind = Options.FlingKeybind.Value
            end)

            group_character:AddSlider("fling_flight_speed", {
                Text = "Fling Flight Speed",
                Default = cheat_client.config.fling_flight_speed,
                Min = 0,
                Max = 200,
                Rounding = 1,
                Callback = function(value)
                    cheat_client.config.fling_flight_speed = value
                end
            })
        end

        do
            local group_flight = Tabs.Movement:AddLeftGroupbox("Flight")

            group_flight:AddToggle("flight", {
                Text = "Flight",
                Tooltip = "good for flying on the ground",
                Default = false,
                Callback = function(value)
                    if value then
                        if cheat_client.start_flight_rendering then
                            cheat_client.start_flight_rendering()
                        end
                    else
                        if cheat_client.stop_flight_rendering then
                            cheat_client.stop_flight_rendering()
                        end
                    end
                end
            }):AddKeyPicker("FlightKeybind", {
                Default = cheat_client.config.flight_keybind,
                Text = "Flight Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.FlightKeybind:OnChanged(function()
                cheat_client.config.flight_keybind = Options.FlightKeybind.Value
            end)

            group_flight:AddToggle("noclip", {
                Text = "Noclip",
                Tooltip = "separate from better flight",
                Default = cheat_client.config.noclip,
                Callback = function(value)
                    cheat_client.config.noclip = value
                end
            }):AddKeyPicker("NoclipKeybind", {
                Default = cheat_client.config.noclip_keybind,
                Text = "Noclip Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.NoclipKeybind:OnChanged(function()
                cheat_client.config.noclip_keybind = Options.NoclipKeybind.Value
            end)

            group_flight:AddToggle("auto_fall", {
                Text = "Auto Fall",
                Default = cheat_client.config.auto_fall,
                Callback = function(value)
                    cheat_client.config.auto_fall = value
                end
            })

            group_flight:AddSlider("flight_speed", {
                Text = "Speed",
                Default = cheat_client.config.flight_speed,
                Min = 0,
                Max = 145,
                Rounding = 1,
                Callback = function(value)
                    cheat_client.config.flight_speed = value
                end
            })

            group_flight:AddDivider()

            if game.PlaceId ~= 14341521240 then
                group_flight:AddToggle("better_flight", {
                Text = "Better Flight",
                Tooltip = "good for looting",
                Default = cheat_client.config.better_flight,
                Callback = function(state)
                    cheat_client.config.better_flight = state

                    if plr.Character then
                        local huma = FindFirstChildOfClass(plr.Character, "Humanoid")
                        if huma then
                            if state then
                                huma:SetStateEnabled(5, false)
                                huma:ChangeState(3)
                                if cheat_client.start_better_flight then
                                    cheat_client.start_better_flight()
                                end
                            else
                                if cheat_client.stop_better_flight then
                                    cheat_client.stop_better_flight()
                                end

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
                            end
                        end
                    end
                end})

                group_flight:AddLabel("Better Flight Keybind"):AddKeyPicker("BetterFlightKeybind", {
                    Default = cheat_client.config.better_flight_keybind,
                    Text = "Better Flight Toggle",
                    Mode = "Toggle",
                    Callback = function(Value)
                        local blatant_mode_enabled = Toggles.blatant_mode and Toggles.blatant_mode.Value
                        if blatant_mode_enabled and Toggles.better_flight then
                            Toggles.better_flight:SetValue(not Toggles.better_flight.Value)
                        end
                    end
                })

                Options.BetterFlightKeybind:OnChanged(function()
                    cheat_client.config.better_flight_keybind = Options.BetterFlightKeybind.Value
                end)
            end

        end

        do
            local group_movement = Tabs.Movement:AddRightGroupbox("Movement")

            group_movement:AddToggle("speed_boost", {
                Text = "SpeedBoost",
                Default = cheat_client.config.speed_boost or false,
                Callback = function(value)
                    cheat_client.config.speed_boost = value
                end
            })

            local last_speed_notif = 0
            group_movement:AddSlider("speed_boost_value", {
                Text = "Speed",
                Default = cheat_client.config.speed_boost_value or 16,
                Min = 0.1,
                Max = 250,
                Rounding = 1,
                Compact = false,
                Callback = function(value)
                    local blatant_mode_enabled = Toggles.blatant_mode and Toggles.blatant_mode.Value
                    if not blatant_mode_enabled and value > 20 then
                        Options.speed_boost_value:SetValue(20)
                        local now = tick()
                        if now - last_speed_notif > 2 then
                            library:Notify("Speed limited to 20 (blatant mode disabled)")
                            last_speed_notif = now
                        end
                        return
                    end
                    cheat_client.config.speed_boost_value = value
                end
            })
        end

        do
            local group_general = Tabs.Automation:AddLeftGroupbox("General")
            local group_farm = Tabs.Automation:AddRightGroupbox("Farming")

            group_general:AddToggle("auto_dialogue", {
                Text = "Auto Dialogue",
                Default = cheat_client.config.auto_dialogue,
                Callback = function(value)
                    cheat_client.config.auto_dialogue = value
                end
            })

            group_general:AddToggle("auto_bard", {
                Text = "Auto Bard",
                Default = cheat_client.config.auto_bard,
                Callback = function(value)
                    cheat_client.config.auto_bard = value
                end
            })

            group_general:AddToggle("hide_bard", {
                Text = "Hide Bard",
                Default = cheat_client.config.hide_bard,
                Callback = function(value)
                    cheat_client.config.hide_bard = value
                end
            })

            group_general:AddDivider()

            group_general:AddToggle("anti_afk", {
                Text = "Anti AFK",
                Default = cheat_client.config.anti_afk,
            })

            Toggles.anti_afk:OnChanged(function(state)
                cheat_client.config.anti_afk = state
                for _, connection in next, getconnections(plr.Idled) do
                    if state then
                        connection:Disable()
                    else
                        connection:Enable()
                    end
                end
            end)

            group_farm:AddToggle("day_farm", {
                Text = "Day Farm",
                Default = false,
                Callback = function(state)
                    cheat_client:day_farm(state)
                end
            })

            group_farm:AddToggle("day_goal_kick", {
                Text = "Kick on Day",
                Default = false,
                Callback = function(value)
                end
            })

            group_farm:AddToggle("no_kick", {
                Text = "No Kick 23 Mode",
                Default = false,
                Callback = function(value)
                end
            })

            group_farm:AddSlider("day_farm_range", {
                Text = "Range",
                Default = 500,
                Min = 100,
                Max = 2500,
                Rounding = 1,
                Callback = function(value)
                end
            })

            local days = utility:getPlayerDays()
            group_farm:AddInput("day_goal", {
                Text = "Target Day",
                Default = "",
                Numeric = true,
                Finished = false,
                Placeholder = tostring(days + 1),
                Callback = function(value)
                    local num = tonumber(value)
                    if num and num >= 0 then
                        num = math.floor(num)
                    else
                        library:Notify("Target Day must be a valid number!", 3)
                    end
                end
            })

            group_farm:AddDivider()

            group_farm:AddToggle("loop_orderly", {
                Text = "Loop Gain Orderly",
                Default = false,
                Callback = function(value)
                end
            })

            group_farm:AddToggle("train_climb", {
                Text = "Train Climb",
                Default = false,
                Callback = function(value)
                end
            })

            group_farm:AddDivider()

            group_farm:AddToggle("SnapTrain", {
                Text = "Snap Train",
                Default = false,
                Callback = function(value)
                end
            })

            group_farm:AddToggle("AutoCharge", {
                Text = "Auto Mana Charge",
                Default = cheat_client.config.auto_charge,
                Callback = function(value)
                    cheat_client.config.auto_charge = value
                end
            })

            group_farm:AddSlider("AutoChargeThreshold", {
                Text = "Charge At Percent",
                Default = cheat_client.config.auto_charge_threshold,
                Min = 1,
                Max = 100,
                Rounding = 1,
                Callback = function(value)
                    cheat_client.config.auto_charge_threshold = value
                end
            })

            local group_automation = Tabs.Automation:AddRightGroupbox("Automation")
            local group_auto_pickup = Tabs.Automation:AddLeftGroupbox("Auto Pickup")

            do
                group_automation:AddDropdown("potions", {
                    Text = "Potions",
                    Values = {"Health Potion", "Tespian Elixir", "Feather Feet", "Fire Protection", "Kingsbane", "Lordsbane", "Silver Sun", "Switch Witch"},
                    Default = "Health Potion",
                    Callback = function(value)
                    end
                })

                group_automation:AddDropdown("weapons", {
                    Text = "Weapons",
                    Values = {"Mythril Dagger", "Mythril Sword", "Mythril Spear", "Steel Dagger", "Steel Sword", "Steel Spear", "Bronze Dagger", "Bronze Sword", "Bronze Spear"},
                    Default = "Mythril Dagger",
                    Callback = function(value)
                    end
                })

                group_automation:AddToggle("auto_potion", {
                    Text = "Auto Potion",
                    Default = false,
                    Callback = function(state)
                        auto_pot_active = state
                        if auto_pot_active then
                            task.spawn(function()
                                while utility and auto_pot_active and shared and not shared.is_unloading do
                                    local success = false
                                    if Options and Options.potions and Options.potions.Value then
                                        success = utility:craft('Alchemy', Options.potions.Value)
                                    end

                                    if not success then
                                        auto_pot_active = false
                                        if Toggles and Toggles.auto_potion then
                                            Toggles.auto_potion:SetValue(false)
                                        end
                                        break
                                    end
                                end
                            end)
                        else
                            auto_pot_active = false
                        end
                    end
                })
            end

            do
                group_automation:AddToggle("auto_craft", {
                    Text = "Auto Craft",
                    Default = false,
                    Callback = function(state)
                        auto_craft_active = state
                        if auto_craft_active then
                            task.spawn(function()
                                while utility and auto_craft_active and shared and not shared.is_unloading do
                                    local success = false
                                    if Options and Options.weapons and Options.weapons.Value then
                                        success = utility:craft('Smithing', Options.weapons.Value)
                                    end

                                    if not success then
                                        auto_craft_active = false
                                        if Toggles and Toggles.auto_craft then
                                            Toggles.auto_craft:SetValue(false)
                                        end
                                        break
                                    end
                                end
                            end)
                        else
                            auto_craft_active = false
                        end
                    end
                })
            end

            do
                group_automation:AddSlider("auto_craft_delay", {
                    Text = "Auto Craft Delay",
                    Default = cheat_client.config.auto_craft_delay,
                    Min = 0.1,
                    Max = 5,
                    Rounding = 2,
                    Compact = false,
                    Suffix = "s",
                    Callback = function(value)
                        cheat_client.config.auto_craft_delay = value
                    end
                })
            end

            group_auto_pickup:AddToggle("auto_trinket", {
                Text = "Auto Trinket",
                Default = cheat_client.config.auto_trinket,
                Callback = function(value)
                    cheat_client.config.auto_trinket = value
                    if value then
                        if cheat_client.start_auto_trinket_rendering then
                            cheat_client.start_auto_trinket_rendering()
                        end
                    else
                        if cheat_client.stop_auto_trinket_rendering then
                            cheat_client.stop_auto_trinket_rendering()
                        end
                    end
                end
            }):AddKeyPicker("AutoTrinketPickupKeybind", {
                Default = cheat_client.config.auto_trinket_keybind,
                Text = "Auto Trinket Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.AutoTrinketPickupKeybind:OnChanged(function()
                cheat_client.config.auto_trinket_keybind = Options.AutoTrinketPickupKeybind.Value
            end)

            group_auto_pickup:AddToggle("auto_ingredient", {
                Text = "Auto Ingredient",
                Default = cheat_client.config.auto_ingredient,
                Callback = function(value)
                    cheat_client.config.auto_ingredient = value
                    if value then
                        if cheat_client.start_auto_ingredient_rendering then
                            cheat_client.start_auto_ingredient_rendering()
                        end
                    else
                        if cheat_client.stop_auto_ingredient_rendering then
                            cheat_client.stop_auto_ingredient_rendering()
                        end
                    end
                end
            }):AddKeyPicker("AutoIngredientPickupKeybind", {
                Default = cheat_client.config.auto_ingredient_keybind,
                Text = "Auto Ingredient Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.AutoIngredientPickupKeybind:OnChanged(function()
                cheat_client.config.auto_ingredient_keybind = Options.AutoIngredientPickupKeybind.Value
            end)

            group_auto_pickup:AddToggle("auto_weapon", {
                Text = "Auto Weapon",
                Default = cheat_client.config.auto_weapon,
                Callback = function(value)
                    cheat_client.config.auto_weapon = value
                end
            }):AddKeyPicker("AutoWeaponKeybind", {
                Default = cheat_client.config.auto_weapon_keybind,
                Text = "Auto Weapon Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.AutoWeaponKeybind:OnChanged(function()
                cheat_client.config.auto_weapon_keybind = Options.AutoWeaponKeybind.Value
            end)

            group_auto_pickup:AddToggle("auto_resurrection", {
                Text = "Auto Resurrection",
                Default = cheat_client.config.auto_resurrection,
                Callback = function(value)
                    cheat_client.config.auto_resurrection = value
                end
            })

            group_auto_pickup:AddDivider()

            group_auto_pickup:AddToggle("auto_bag", {
                Text = "Auto Bag",
                Default = cheat_client.config.auto_bag,
                Callback = function(value)
                    cheat_client.config.auto_bag = value

                    if value then
                        if cheat_client.start_auto_bag then
                            cheat_client.start_auto_bag()
                        end
                    else
                        if cheat_client.stop_auto_bag then
                            cheat_client.stop_auto_bag()
                        end
                    end

                    if Toggles.show_bag_range then
                        Toggles.show_bag_range:SetValue(value)
                    end
                end
            }):AddKeyPicker("AutoBagKeybind", {
                Default = cheat_client.config.auto_bag_keybind,
                Text = "Auto Bag Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.AutoBagKeybind:OnChanged(function()
                cheat_client.config.auto_bag_keybind = Options.AutoBagKeybind.Value
            end)

            group_auto_pickup:AddSlider("bag_range", {
                Text = "Range",
                Default = cheat_client.config.bag_range,
                Min = 1,
                Max = 80,
                Rounding = 1,
                Callback = function(value)
                    cheat_client.config.bag_range = value
                    if cheat_client.bag_range_hitbox and cheat_client.bag_range_hitbox_visible then
                        cheat_client.bag_range_hitbox.Size = Vector3.new(0.2, value * 2, value * 2)
                    end
                end
            })

            cheat_client.bag_range_hitbox = nil
            cheat_client.bag_range_hitbox_visible = false
            cheat_client.bag_range_hitbox_connection = nil

            group_auto_pickup:AddToggle("show_bag_range", {
                Text = "Show Range Hitbox",
                Default = cheat_client.config.show_bag_range,
                Callback = function(value)
                    cheat_client.bag_range_hitbox_visible = value

                    if value then
                        if not cheat_client.bag_range_hitbox then
                            local disc = Instance.new("Part")
                            disc.Shape = Enum.PartType.Cylinder
                            local range = (Options and Options.bag_range and Options.bag_range.Value) or cheat_client.config.bag_range
                            disc.Size = Vector3.new(0.2, range * 2, range * 2)
                            disc.Anchored = true
                            disc.CanCollide = false
                            disc.Material = Enum.Material.Neon
                            disc.Color = Color3.fromRGB(80, 200, 120)
                            disc.Transparency = 0.85
                            disc.Name = "BagRangeDisc"
                            disc.Parent = workspace
                            cheat_client.bag_range_hitbox = disc
                        end

                        if cheat_client.bag_range_hitbox_connection then
                            cheat_client.bag_range_hitbox_connection:Disconnect()
                        end

                        cheat_client.bag_range_hitbox_connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                            if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                if cheat_client.bag_range_hitbox then
                                    local hrp = plr.Character.HumanoidRootPart
                                    local groundPos = Vector3.new(hrp.Position.X, hrp.Position.Y - 1.5, hrp.Position.Z)
                                    cheat_client.bag_range_hitbox.CFrame = CFrame.new(groundPos) * CFrame.Angles(0, 0, math.rad(90))
                                end
                            end
                        end))
                    else
                        if cheat_client.bag_range_hitbox then
                            cheat_client.bag_range_hitbox:Destroy()
                            cheat_client.bag_range_hitbox = nil
                        end

                        if cheat_client.bag_range_hitbox_connection then
                            cheat_client.bag_range_hitbox_connection:Disconnect()
                            cheat_client.bag_range_hitbox_connection = nil
                        end
                    end
                end
            })

        end
        
        do
            local group_world = Tabs.World:AddLeftGroupbox("World Settings")
                
            group_world:AddToggle("freecam", {
                Text = "Freecam",
                Default = false,
                Callback = function(state)
                    local camera = utility:GetCamera()
                    if plr.character then
                        local humanoid, torso = FindFirstChildOfClass(plr.Character, "Humanoid"), FindFirstChild(plr.Character, "Torso")

                        if humanoid and torso then
                            if state then
                                camera.CameraType = Enum.CameraType.Scriptable
                                StartCapture()
                                if cheat_client.start_freecam_rendering then
                                    cheat_client.start_freecam_rendering()
                                end
                            else
                                camera.CameraType = Enum.CameraType.Custom
                                StopCapture()
                                camera.CameraSubject = humanoid
                                if cheat_client.stop_freecam_rendering then
                                    cheat_client.stop_freecam_rendering()
                                end
                            end
                        end
                    end
                end
            }):AddKeyPicker("FreecamKeybind", {
                Default = cheat_client.config.freecam_keybind,
                Text = "Freecam Toggle",
                Mode = "Toggle",
                SyncToggleState = true,
            })

            Options.FreecamKeybind:OnChanged(function()
                cheat_client.config.freecam_keybind = Options.FreecamKeybind.Value
            end)

            group_world:AddSlider("freecam_speed", {
                Text = "Freecam Speed",
                Default = cheat_client.config.freecam_speed,
                Min = 0,
                Max = 12,
                Rounding = 1,
                Callback = function(value)
                    cheat_client.config.freecam_speed = value
                end
            })

            group_world:AddDivider()
            
            do
                local function killbrick(state, container)
                    for _, v in next, container:GetChildren() do
                        if v:IsA("BasePart") and FindFirstChild(v, "TouchInterest") and not (cheat_client.safe_bricks[v.Name] or cheat_client.must_touch[v.BrickColor.Number]) then
                            v.CanTouch = not state
                        end
                    end
                end

                local container
                if game.PlaceId == 5208655184 then
                    container = FindFirstChild(ws, "Map")
                elseif game.PlaceId == 3541987450 then
                    container = ws
                end

                if container then
                    group_world:AddToggle("no_killbrick", {
                        Text = "No Kill Bricks",
                        Default = cheat_client.config.no_killbrick,
                        Callback = function(state)
                            killbrick(state, container)
                        end
                    })
                end
            end

            group_world:AddToggle("no_fall", {
                Text = "No Fall Damage",
                Default = cheat_client.config.no_fall,
                Callback = function(value)
                    cheat_client.config.no_fall = value
                end
            })

            do
                local function mob_trigger(state)
                    local monsters = FindFirstChild(workspace, "MonstersSpawns") or FindFirstChild(workspace, "MonsterSpawns")
                    if monsters and FindFirstChild(monsters, "Triggers") then
                        for _, obj in ipairs(monsters.Triggers:GetDescendants()) do
                            if obj and obj.ClassName == "Part" then
                                pcall(function()
                                    obj.CanTouch = not state
                                end)
                            end
                        end
                    end
                end

                group_world:AddToggle("no_mob_trigger", {
                    Text = "No Mob Trigger",
                    Default = cheat_client.config.no_mob_trigger,
                    Callback = function(state)
                        cheat_client.config.no_mob_trigger = state
                        mob_trigger(state)
                    end
                })
            end

            group_world:AddToggle("temperature_lock", {
                Text = "Temperature Lock",
                Default = cheat_client.config.temperature_lock,
                Tooltip = "!!! Disables trinkets from spawning",
                Callback = function(value)
                    cheat_client.config.temperature_lock = value
                end
            })

            do
                local texture_connections = {}
                local blacklisted_containers = {workspace.Thrown}

                local function blacklisted(part)
                    for _, container in pairs(blacklisted_containers) do
                        if part:IsDescendantOf(container) then
                            if container == workspace.Thrown then
                                local model = part.Parent
                                while model and model ~= workspace do
                                    if model:IsA("Model") and model.Name == "EarthPillar" then
                                        return false
                                    end
                                    model = model.Parent
                                end
                            end
                            return true
                        end
                    end
                    return false
                end

                local function apply(part)
                    if not part or not part:IsA("BasePart") then
                        return
                    end
                    if part:IsDescendantOf(game) == false then
                        return
                    end
                    if part.Material == Enum.Material.ForceField then
                        return
                    end
                    if blacklisted(part) then
                        return
                    end

                    if not original_materials[part] then
                        original_materials[part] = {
                            Material = part.Material,
                            Reflectance = part.Reflectance
                        }
                    end

                    part.Material = Enum.Material.SmoothPlastic
                    part.Reflectance = 0
                end

                local function restore(part)
                    if original_materials[part] then
                        part.Material = original_materials[part].Material
                        part.Reflectance = original_materials[part].Reflectance
                    end
                end

                group_world:AddToggle("textures", {
                    Text = "No Textures",
                    Default = cheat_client.config.textures,
                    Callback = function(state)
                        if state then
                            task.spawn(function()
                                local descendants = workspace:GetDescendants()
                                local batchSize = 500
                                for i = 1, #descendants, batchSize do
                                    for j = i, math.min(i + batchSize - 1, #descendants) do
                                        apply(descendants[j])
                                    end
                                    task.wait()
                                end
                            end)

                            texture_connections[#texture_connections + 1] = utility:Connection(workspace.DescendantAdded, function(descendant)
                                if Toggles and Toggles.textures and Toggles.textures.Value then
                                    apply(descendant)
                                end
                            end)
                        else
                            for _, connection in pairs(texture_connections) do
                                connection:Disconnect()
                            end
                            texture_connections = {}

                            for part, _ in pairs(original_materials) do
                                if part and part.Parent then
                                    restore(part)
                                end
                            end
                            table.clear(original_materials)
                        end
                        cheat_client.config.textures = state
                    end
                })
            end

            group_world:AddDivider()

            do
                group_world:AddToggle("proximity_notifier", {
                    Text = "Proximity Notifier",
                    Default = cheat_client.config.proximity_notifier
                })

                Toggles.proximity_notifier:OnChanged(function(enabled)
                    cheat_client.config.proximity_notifier = enabled

                    if enabled and cheat_client.proximity_setup then
                        cheat_client.proximity_setup()
                    elseif not enabled and cheat_client.proximity_cleanup then
                        cheat_client.proximity_cleanup()
                    end
                end)

                group_world:AddToggle("proximity_ignore_allies", {
                    Text = "Ignore Allies",
                    Default = cheat_client.config.proximity_ignore_allies,
                    Tooltip = "Don't notify when allies are nearby"
                })

                Toggles.proximity_ignore_allies:OnChanged(function(value)
                    cheat_client.config.proximity_ignore_allies = value
                end)

                group_world:AddSlider("proximity_distance", {
                    Text = "Distance Threshold",
                    Default = cheat_client.config.proximity_distance or 100,
                    Min = 0,
                    Max = 1000,
                    Rounding = 0,
                    Suffix = " studs",
                    Callback = function(value)
                        cheat_client.config.proximity_distance = value
                    end
                })
            end

            local group_environment = Tabs.World:AddRightGroupbox("Environment")

            do
                group_environment:AddToggle("fullbright", {
                    Text = "Fullbright",
                    Default = cheat_client.config.fullbright,
                    Callback = function(state)
                        cheat_client.config.fullbright = state

                        if state then
                            lit.areacolor.Enabled = false
                            local brightness_multiplier = cheat_client.config.brightness_level / 100
                            local color = Color3.new(brightness_multiplier, brightness_multiplier, brightness_multiplier)
                            lit.Ambient = color
                            lit.OutdoorAmbient = color
                            lit.Brightness = 1 + (brightness_multiplier * 2)
                        else
                            lit.areacolor.Enabled = true
                            lit.Brightness = 1
                            cheat_client:restore_ambience()

                            if cheat_client.config.no_fog then
                                lit.FogColor = Color3.fromRGB(254, 254, 254)
                                lit.FogEnd = 100000
                                lit.FogStart = 50
                            end
                        end
                    end
                }):AddKeyPicker("FullbrightKeybind", {
                    Default = cheat_client.config.fullbright_keybind,
                    Text = "Fullbright Toggle",
                    Mode = "Toggle",
                    SyncToggleState = true,
                })

                Options.FullbrightKeybind:OnChanged(function()
                    cheat_client.config.fullbright_keybind = Options.FullbrightKeybind.Value
                end)

                group_environment:AddSlider("brightness_level", {
                    Text = "Brightness Level",
                    Default = cheat_client.config.brightness_level,
                    Min = 0,
                    Max = 100,
                    Rounding = 0,
                    Compact = false,
                    Callback = function(value)
                        cheat_client.config.brightness_level = value

                        if cheat_client.config.fullbright then
                            local brightness_multiplier = value / 100
                            local color = Color3.new(brightness_multiplier, brightness_multiplier, brightness_multiplier)

                            lit.Ambient = color
                            lit.OutdoorAmbient = color
                            lit.Brightness = 1 + (brightness_multiplier * 2)
                        end
                    end
                })

                group_environment:AddToggle("no_fog", {
                    Text = "No Fog",
                    Default = cheat_client.config.no_fog,
                    Callback = function(state)
                        cheat_client.config.no_fog = state

                        if state then
                            lit.FogColor = Color3.fromRGB(254, 254, 254)
                            lit.FogEnd = 100000
                            lit.FogStart = 50
                        else
                            cheat_client:restore_ambience()
                        end
                    end
                }):AddKeyPicker("NoFogKeybind", {
                    Default = cheat_client.config.no_fog_keybind,
                    Text = "No Fog Toggle",
                    Mode = "Toggle",
                    SyncToggleState = true,
                })

                Options.NoFogKeybind:OnChanged(function()
                    cheat_client.config.no_fog_keybind = Options.NoFogKeybind.Value
                end)

                group_environment:AddToggle("change_time", {
                    Text = "Change Time",
                    Default = cheat_client.config.change_time,
                    Callback = function(state)
                        cheat_client.config.change_time = state

                        if state then
                            lit.ClockTime = Options and Options.clock_time and Options.clock_time.Value
                        end
                    end
                })

                group_environment:AddSlider("clock_time", {
                    Text = "Time",
                    Default = cheat_client.config.clock_time,
                    Min = 1,
                    Max = 24,
                    Rounding = 1,
                    Callback = function(value)
                        cheat_client.config.clock_time = value
                        if Toggles.change_time and Toggles.change_time.Value then
                            lit.ClockTime = value
                        end
                    end
                })

                group_environment:AddToggle("no_blindness", {
                    Text = "No Blindness",
                    Default = cheat_client.config.no_blindness,
                    Callback = function(state)
                        cheat_client.config.no_blindness = state

                        if state then
                            lit:WaitForChild("Blindness").Enabled = false
                        else
                            lit:WaitForChild("Blindness").Enabled = true
                        end
                    end
                })

                group_environment:AddToggle("no_blur", {
                    Text = "No Blur",
                    Default = cheat_client.config.no_blur,
                    Callback = function(state)
                        cheat_client.config.no_blur = state

                        if state then
                            lit:WaitForChild("Blur").Enabled = false
                        else
                            lit:WaitForChild("Blur").Enabled = true
                        end
                    end
                })

                group_environment:AddToggle("no_sanity", {
                    Text = "No Sanity",
                    Default = cheat_client.config.no_sanity,
                    Callback = function(state)
                        cheat_client.config.no_sanity = state

                        if state then
                            lit:WaitForChild("Sanity").Enabled = false
                        else
                            lit:WaitForChild("Sanity").Enabled = true
                        end
                    end
                })
            end
        end


        do
            local group_misc = Tabs.Misc:AddLeftGroupbox("Misc Settings")

            local function wait_danger()
                while shared and not shared.is_unloading and cs:HasTag(plr.Character, "Danger") and not (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value) do
                    rs.Heartbeat:Wait()
                end
            end

            if not LPH_OBFUSCATED then
                group_misc:AddToggle("spoof_the_soul", {
                    Text = "Spoof The Soul",
                    Default = cheat_client.config.the_soul,
                    Callback = function(value)
                        cheat_client.config.the_soul = value
                    end
                })

                group_misc:AddToggle("spoof_acrobat", {
                    Text = "Spoof Double Jump",
                    Default = cheat_client.config.double_jump,
                    Callback = function(value)
                        cheat_client.config.double_jump = value
                    end
                })
            end
            
            group_misc:AddButton({
                Text = "Copy Information",
                Func = function()
                    local result = ""
                    local with_links = {}
                    local without_links = {}

                    local server_name, server_region = get_server_info()
                    if server_name ~= "" and server_region ~= "" then
                        result = server_name .. " " .. game.JobId .. " [" .. server_region .. "]\n\n"
                    end

                    for _, player in ipairs(plrs:GetPlayers()) do
                        if player ~= plr then
                            local displayName = cheat_client:get_name(player)
                            local profileLink = "<https://www.roblox.com/users/" .. tostring(player.UserId) .. "/profile>"

                            local joinable = utility:get_presence(player.UserId)
                            if joinable then
                                with_links[#with_links + 1] = displayName .. " [" .. player.Name .. "] " .. profileLink
                            else
                                without_links[#without_links + 1] = displayName .. " [" .. player.Name .. "]"
                            end
                        end
                    end

                    if #with_links > 0 then
                        result = result .. table.concat(with_links, "\n")

                        if #without_links > 0 then
                            result = result .. "\n"
                        end
                    end

                    if #without_links > 0 then
                        result = result .. table.concat(without_links, "\n")
                    end

                    setclipboard(result)
                end
            })


            group_misc:AddButton({
                Text = "Unblock All",
                DoubleClick = true,
                Func = function()
                    utility:UnblockAll()
                end
            })

            group_misc:AddButton({
                Text = "Shutdown Client",
                DoubleClick = true,
                Func = function()
                    wait_danger();
                    if rps.Requests and FindFirstChild(rps.Requests, "ReturnToMenu") and plr.Character then
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end
                    game:Shutdown();
                end
            })
            
            group_misc:AddButton({
                Text = "Reconnect",
                DoubleClick = true,
                Func = function()
                    wait_danger();
                    if rps.Requests and FindFirstChild(rps.Requests, "ReturnToMenu") and plr.Character then
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end
                    utility:ForceRejoin();
                end
            })
            
            group_misc:AddButton({
                Text = "Serverhop",
                DoubleClick = true,
                Func = function()
                    wait_danger();
                    if rps.Requests and FindFirstChild(rps.Requests, "ReturnToMenu") and plr.Character then
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end
                    utility:Serverhop();
                end
            })

            group_misc:AddToggle("public_server_search", {
                Text = "Public Server Search",
                Default = true,
                Callback = function(state)
                    cheat_client.config.public_server_search = state
                end
            })

            do
                local inventory_search_frame = nil
                local inventory_search_connection = nil

                local function createInventorySearch()
                    if shared and shared.is_unloading then return end

                    if inventory_search_frame and inventory_search_frame.Parent then return end
                    inventory_search_frame = nil

                    local playerGui = FindFirstChild(plr, "PlayerGui")
                    if not playerGui then return end

                    local backpackGui = FindFirstChild(playerGui, "BackpackGui")
                    if not backpackGui then return end

                    local backpackFrame = FindFirstChild(backpackGui, "BackpackFrame")
                    if not backpackFrame then return end

                    local scrollingFrame = FindFirstChild(backpackFrame, "ScrollingFrame")
                    if not scrollingFrame then return end

                    if FindFirstChild(backpackFrame, "InventorySearch") then return end

                    local Search = Instance.new("TextBox")
                    local Border = Instance.new("ImageLabel")

                    Search.Name = "InventorySearch"
                    Search.Parent = backpackFrame
                    Search.AnchorPoint = Vector2.new(0.5, 0)
                    Search.BackgroundColor3 = Color3.fromRGB(226, 226, 226)
                    Search.BorderColor3 = Color3.fromRGB(27, 42, 53)
                    Search.BorderSizePixel = 0
                    Search.Position = UDim2.new(0.0800000057, 0, -0.0399999991, 0)
                    Search.Size = UDim2.new(0.15625, 0, 0.028, 0)
                    Search.ZIndex = 2
                    Search.ClearTextOnFocus = false
                    Search.Font = Enum.Font.Bodoni
                    Search.PlaceholderColor3 = Color3.fromRGB(22, 22, 22)
                    Search.PlaceholderText = ""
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

                    inventory_search_frame = Search

                    inventory_search_connection = utility:Connection(Search:GetPropertyChangedSignal("Text"), function()
                        if shared and shared.is_unloading then return end

                        local text = Search.Text:lower()

                        for _, v in pairs(scrollingFrame:GetChildren()) do
                            if v:IsA("TextButton") then
                                if text == "" or string.find(v.Name:lower(), text) then
                                    v.Visible = true
                                else
                                    v.Visible = false
                                end
                            end
                        end
                    end)

                    task.spawn(function()
                        while Search and Search.Parent and shared and not shared.is_unloading do
                            task.wait(1)
                        end
                        if Search then
                            pcall(function()
                                Search.Text = ""
                            end)
                        end
                        pcall(function()
                            for _, v in pairs(scrollingFrame:GetChildren()) do
                                if v:IsA("TextButton") then
                                    v.Visible = true
                                end
                            end
                        end)
                        if Search and Search.Parent then
                            pcall(function()
                                Search:Destroy()
                            end)
                        end
                        inventory_search_frame = nil
                    end)
                end

                local function cleanupInventorySearch()
                    if inventory_search_connection then
                        pcall(function() inventory_search_connection:Disconnect() end)
                        inventory_search_connection = nil
                    end
                    if inventory_search_frame then
                        pcall(function() inventory_search_frame:Destroy() end)
                        inventory_search_frame = nil
                    end
                end

                local inventory_search_char_connection = nil
                local inventory_search_gui_connection = nil

                group_misc:AddToggle("inventory_search", {
                    Text = "Inventory Search",
                    Default = cheat_client.config.inventory_search,
                    Callback = function(state)
                        cheat_client.config.inventory_search = state
                        if state then
                            if plr.Character then
                                task.delay(0.5, createInventorySearch)
                            end

                            inventory_search_char_connection = utility:Connection(plr.CharacterAdded, function()
                                if Toggles and Toggles.inventory_search and Toggles.inventory_search.Value then
                                    task.wait(1)
                                    createInventorySearch()
                                end
                            end)

                            inventory_search_gui_connection = utility:Connection(plr.PlayerGui.ChildAdded, function(child)
                                if child.Name == "BackpackGui" and Toggles and Toggles.inventory_search and Toggles.inventory_search.Value then
                                    task.wait(0.5)
                                    createInventorySearch()
                                end
                            end)
                        else
                            cleanupInventorySearch()
                            if inventory_search_char_connection then
                                pcall(function() inventory_search_char_connection:Disconnect() end)
                                inventory_search_char_connection = nil
                            end
                            if inventory_search_gui_connection then
                                pcall(function() inventory_search_gui_connection:Disconnect() end)
                                inventory_search_gui_connection = nil
                            end
                        end
                    end
                })
            end

            group_misc:AddDivider()

            group_misc:AddToggle("roblox_chat", {
                Text = "Roblox Chat",
                Default = cheat_client.config.roblox_chat,
                Callback = function(state)
                    if state then
                        txt.ChatWindowConfiguration.Enabled = true
                    else
                        txt.ChatWindowConfiguration.Enabled = false
                    end
                    cheat_client.config.roblox_chat = state
                end
            })

            do
                local unhide_connections = {}
                local unhide_playeradded_connection

                group_misc:AddToggle("unhide_players", {
                    Text = "Unhide Players (leaderboard)",
                    Default = cheat_client.config.unhide_players,
                    Callback = function(state)
                        if state then
                            local function unhide_player(v)
                                if v:GetAttribute("Hidden") then
                                    v:SetAttribute("Hidden", false)
                                end

                                if game.PlaceId == 3541987450 then
                                    local leaderstats = FindFirstChild(v, "leaderstats")
                                    if leaderstats then
                                        local hidden = FindFirstChild(leaderstats, "Hidden")
                                        if hidden and hidden:IsA("BoolValue") and hidden.Value then
                                            hidden.Value = false
                                        end
                                    end
                                end

                                if unhide_connections[v] then
                                    unhide_connections[v]:Disconnect()
                                    unhide_connections[v] = nil
                                end

                                unhide_connections[v] = utility:Connection(v.AttributeChanged, function(attribute)
                                    if attribute == "Hidden" and v:GetAttribute("Hidden") == true then
                                        v:SetAttribute("Hidden", false)
                                    end
                                end)

                                if game.PlaceId == 3541987450 then
                                    local leaderstats = FindFirstChild(v, "leaderstats")
                                    if leaderstats then
                                        local hidden = FindFirstChild(leaderstats, "Hidden")
                                        if hidden and hidden:IsA("BoolValue") then
                                            unhide_connections[v.Name.."_leaderstats"] = utility:Connection(hidden.Changed, function()
                                                if hidden.Value == true then
                                                    hidden.Value = false
                                                end
                                            end)
                                        end
                                    end
                                end
                            end

                            for _, v in pairs(plrs:GetPlayers()) do
                                unhide_player(v)
                            end

                            unhide_playeradded_connection = utility:Connection(plrs.PlayerAdded, function(v)
                                unhide_player(v)
                            end)

                            utility:Connection(plrs.PlayerRemoving, function(v)
                                if unhide_connections[v] then
                                    unhide_connections[v]:Disconnect()
                                    unhide_connections[v] = nil
                                end
                                if unhide_connections[v.Name.."_leaderstats"] then
                                    unhide_connections[v.Name.."_leaderstats"]:Disconnect()
                                    unhide_connections[v.Name.."_leaderstats"] = nil
                                end
                            end)

                        else
                            for _, v in pairs(plrs:GetPlayers()) do
                                local char = v.Character
                                local backpack = FindFirstChild(v, "Backpack")

                                local jack_char = char and FindFirstChild(char, "Jack")
                                local jack_bag = backpack and FindFirstChild(backpack, "Jack")

                                if (jack_char and jack_char:IsA("Tool")) or (jack_bag and jack_bag:IsA("Tool")) then
                                    v:SetAttribute("Hidden", true)

                                    if game.PlaceId == 3541987450 then
                                        local leaderstats = FindFirstChild(v, "leaderstats")
                                        if leaderstats then
                                            local hidden = FindFirstChild(leaderstats, "Hidden")
                                            if hidden and hidden:IsA("BoolValue") then
                                                hidden.Value = true
                                            end
                                        end
                                    end
                                end

                                if unhide_connections[v] then
                                    unhide_connections[v]:Disconnect()
                                    unhide_connections[v] = nil
                                end

                                if unhide_connections[v.Name.."_leaderstats"] then
                                    unhide_connections[v.Name.."_leaderstats"]:Disconnect()
                                    unhide_connections[v.Name.."_leaderstats"] = nil
                                end
                            end

                            if unhide_playeradded_connection then
                                unhide_playeradded_connection:Disconnect()
                                unhide_playeradded_connection = nil
                            end
                        end

                        cheat_client.config.unhide_players = state
                    end
                })
            end

            
            group_misc:AddToggle("gate_anti_backfire", {
                Text = "Gate Anti Backfire",
                Default = cheat_client.config.gate_anti_backfire,
                Callback = function(value)
                    cheat_client.config.gate_anti_backfire = value
                end
            })
        end

        do
            local group_timers = Tabs.Misc:AddRightGroupbox("Server Info")

            group_timers:AddLabel("PlrsServer", {
                Text = "Players: " .. #plrs:GetPlayers(),
                DoesWrap = false
            })

            group_timers:AddLabel("InventoryValue", {
                Text = "Inventory Value: 0",
                DoesWrap = false
            })

            group_timers:AddDivider()

            if game.PlaceId == 5208655184 then
                group_timers:AddLabel("CrLastLooted", {
                    Text = "Castle Rock: " .. math.floor((os.time() - workspace:WaitForChild("MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("CastleRockSnake"):WaitForChild("LastSpawned").Value) / 60) .. "m",
                    DoesWrap = false
                })

                group_timers:AddLabel("TempleLastLooted", {
                    Text = "Temple of Fire: " .. math.floor((os.time() - workspace:WaitForChild("MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("MazeSnakes"):WaitForChild("LastSpawned").Value) / 60) .. "m",
                    DoesWrap = false
                })

                group_timers:AddLabel("DeepLastLooted", {
                    Text = "Deep Sunken: " .. math.floor((os.time() - workspace:WaitForChild("MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("evileye2"):WaitForChild("LastSpawned").Value) / 60) .. "m",
                    DoesWrap = false
                })

                group_timers:AddLabel("CryptLastLooted", {
                    Text = "Crypt of Kings: " .. math.floor((os.time() - workspace:WaitForChild("MonsterSpawns"):WaitForChild("Triggers"):WaitForChild("CryptTrigger"):WaitForChild("LastSpawned").Value) / 60) .. "m",
                    DoesWrap = false
                })
            elseif game.PlaceId == 3541987450 then
                group_timers:AddLabel("blank2", {
                    Text = " ",
                    DoesWrap = false
                })
                
                group_timers:AddLabel("PlayerBlessings", {
                    Text = "Blessings: None",
                    DoesWrap = false
                })

                group_timers:AddLabel("blank1", {
                    Text = " ",
                    DoesWrap = false
                })
            end
        end

        do
            local group_server_join = Tabs.Misc:AddRightGroupbox("Server Join")
            local debounce = false

            local function return_to_menu()
                if plr.Character then
                    if cs:HasTag(plr.Character, "Danger") and not (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value) then
                        library:Notify("You are in danger! Please wait for safety before joining.")
                        repeat rs.Heartbeat:Wait() until not plr.Character or not cs:HasTag(plr.Character, "Danger") or (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value)
                    end
                    library:Notify("Returning to menu before joining...")
                    rps.Requests.ReturnToMenu:InvokeServer()
                    task.wait(0.5)
                end
            end

            local function join_game_by_id(jobId)
                if not jobId or jobId == "" then
                    library:Notify("Please enter a valid Job ID")
                    return
                end

                return_to_menu()
                library:Notify("Joining server: " .. jobId)

                teleport_failed = false
                teleport_fail_reason = ""
                join_server:FireServer(jobId)

                local timeout = tick() + 20
                while tick() < timeout and not teleport_failed do
                    task.wait(0.1)
                end

                if not teleport_failed then
                    print("[TELEPORT] Join appears successful, waiting for transition...")
                    task.wait(5)
                else
                    warn(string.format("[TELEPORT FAILED] Could not join server: %s", teleport_fail_reason))
                    library:Notify("Server join failed: " .. teleport_fail_reason)
                end
            end

            local function join_game_by_username(username)
                if debounce then
                    library:Notify("Please wait before trying again.")
                    return
                end
                debounce = true

                task.delay(2, function()
                    debounce = false
                end)

                if not username or username == "" then
                    library:Notify("Please enter a valid username")
                    debounce = false
                    return
                end

                library:Notify("Searching servers for '" .. username .. "' ...")
                local httpService = Services.HttpService
                local serverInfo = FindFirstChild(rps, "ServerInfo")
                if serverInfo then
                    for _, serverFolder in ipairs(serverInfo:GetChildren()) do
                        local jobId = serverFolder.Name
                        local playersValue = FindFirstChild(serverFolder, "Players")

                        if playersValue and playersValue:IsA("StringValue") then
                            local success, playerData = pcall(function()
                                return httpService:JSONDecode(playersValue.Value)
                            end)

                            if success and playerData and type(playerData) == "table" then
                                for _, playerInfo in ipairs(playerData) do
                                    if playerInfo.Name and playerInfo.Name:lower() == username:lower() then
                                        library:Notify("Found '" .. username .. "' in server! Joining...")
                                        library:Notify("Server ID: " .. jobId)
                                        join_game_by_id(jobId)
                                        return
                                    end
                                end
                            end
                        end
                    end
                end

                library:Notify("Not found in server list, checking API...")
                local success, userId = pcall(function()
                    return plrs:GetUserIdFromNameAsync(username)
                end)

                if not success or not userId then
                    library:Notify("Couldn't find user '" .. username .. "'")
                    debounce = false
                    return
                end

                library:Notify("Checking if user is in a joinable game...")

                local joinable, jobId = utility:get_presence(userId)
                if not joinable then
                    library:Notify("User is not in a joinable game.")
                    return
                end

                library:Notify("Server ID: " .. jobId)
                join_game_by_id(jobId)
            end

            group_server_join:AddInput("JobIdInput", {
                Default = "",
                Numeric = false,
                Finished = false,
                Text = "Enter Job ID(s)",
                Tooltip = "Enter Job ID(s) separated by commas (e.g., 'jobid1,jobid2,jobid3')",
                Placeholder = "Enter Job ID(s) (comma separated)"
            })

            group_server_join:AddButton({
                Text = "Join by JobID",
                Func = function()
                    local jobId = Options.JobIdInput.Value
                    join_game_by_id(jobId)
                end,
                DoubleClick = false,
                Tooltip = "Join server using the Job ID"
            })

            group_server_join:AddInput("PlayerNameInput", {
                Default = "",
                Numeric = false,
                Finished = false,
                Text = "Enter Player Name",
                Tooltip = "Enter the player name to join their server",
                Placeholder = "Enter Player Name"
            })

            group_server_join:AddButton({
                Text = "Join by Player Name",
                Func = function()
                    local username = Options.PlayerNameInput.Value
                    join_game_by_username(username)
                end,
                DoubleClick = false,
                Tooltip = "Join the server where this player is currently playing"
            })

            group_server_join:AddDivider()

            do
                local loop_join_connection = nil
                local loop_join_last_attempt = 0
                local current_job_index = 1

                group_server_join:AddToggle("loop_join", {
                    Text = "Loop Join",
                    Default = cheat_client.config.loop_join,
                    Tooltip = "Continuously attempt to join the Job ID(s) in the textbox above (10 attempts per second, cycles through multiple IDs)",
                    Callback = function(value)
                        cheat_client.config.loop_join = value

                        if loop_join_connection then
                            loop_join_connection:Disconnect()
                            loop_join_connection = nil
                        end

                        if value then
                            current_job_index = 1

                            if Toggles.anti_afk then
                                Toggles.anti_afk:SetValue(true)
                            end

                            loop_join_connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                                local current_time = tick()
                                if current_time - loop_join_last_attempt < 0.1 then return end
                                loop_join_last_attempt = current_time

                                if Options and Options.JobIdInput then
                                    local input_value = Options.JobIdInput.Value
                                    if input_value and input_value ~= "" then
                                        local job_ids = {}
                                        for job_id in string.gmatch(input_value, "[^,]+") do
                                            local trimmed = job_id:match("^%s*(.-)%s*$")
                                            if trimmed ~= "" then
                                                job_ids[#job_ids + 1] = trimmed
                                            end
                                        end

                                        if #job_ids > 0 then
                                            local jobId = job_ids[current_job_index]

                                            pcall(function()
                                                if plr.Character then
                                                    if cs:HasTag(plr.Character, "Danger") and not (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value) then
                                                        repeat rs.Heartbeat:Wait() until not plr.Character or not cs:HasTag(plr.Character, "Danger") or (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value)
                                                    end
                                                    rps.Requests.ReturnToMenu:InvokeServer()
                                                    task.wait(0.5)
                                                end

                                                join_server:FireServer(jobId)
                                            end)

                                            if #job_ids > 1 then
                                                current_job_index = (current_job_index % #job_ids) + 1
                                            end
                                        end
                                    end
                                end
                            end))
                        else
                            if Toggles.anti_afk then
                                Toggles.anti_afk:SetValue(false)
                            end
                        end
                    end
                })

                if Toggles.loop_join then
                    Toggles.loop_join:SetValue(cheat_client.config.loop_join)
                end
            end

            do
                local loop_join_player_connection = nil
                local loop_join_player_last_attempt = 0
                local cached_username = nil
                local cached_user_id = nil

                group_server_join:AddToggle("loop_join_player", {
                    Text = "Loop Join Player",
                    Default = cheat_client.config.loop_join_player or false,
                    Tooltip = "Continuously attempt to join the server where the player in the textbox above is playing (1 attempt per second, caches user ID)",
                    Callback = function(value)
                        cheat_client.config.loop_join_player = value

                        if loop_join_player_connection then
                            loop_join_player_connection:Disconnect()
                            loop_join_player_connection = nil
                        end

                        if value then
                            local username = Options.PlayerNameInput and Options.PlayerNameInput.Value or ""
                            if username == "" then
                                library:Notify("Please enter a player name first")
                                Toggles.loop_join_player:SetValue(false)
                                return
                            end

                            cached_username = username
                            library:Notify("Caching user ID for '" .. username .. "'...")

                            if Toggles.anti_afk then
                                Toggles.anti_afk:SetValue(true)
                            end

                            task.spawn(function()
                                local success, userId = pcall(function()
                                    return plrs:GetUserIdFromNameAsync(username)
                                end)

                                if not success or not userId then
                                    library:Notify("Failed to get user ID for '" .. username .. "'")
                                    Toggles.loop_join_player:SetValue(false)
                                    return
                                end

                                cached_user_id = userId
                                library:Notify("Cached user ID for '" .. username .. "' (" .. userId .. ")")

                                loop_join_player_connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                                    local current_time = tick()
                                    if current_time - loop_join_player_last_attempt < 1 then return end
                                    loop_join_player_last_attempt = current_time

                                    pcall(function()
                                        local jobId = nil

                                        local serverInfo = FindFirstChild(rps, "ServerInfo")
                                        if serverInfo then
                                            for _, serverFolder in ipairs(serverInfo:GetChildren()) do
                                                local serverId = serverFolder.Name
                                                local playersValue = FindFirstChild(serverFolder, "Players")

                                                if playersValue and playersValue:IsA("StringValue") then
                                                    local success, playerData = pcall(function()
                                                        return Services.HttpService:JSONDecode(playersValue.Value)
                                                    end)

                                                    if success and playerData and type(playerData) == "table" then
                                                        for _, playerInfo in ipairs(playerData) do
                                                            if playerInfo.Name and playerInfo.Name:lower() == cached_username:lower() then
                                                                jobId = serverId
                                                                break
                                                            end
                                                        end
                                                    end
                                                end

                                                if jobId then break end
                                            end
                                        end

                                        if not jobId then
                                            local joinable, apiJobId = utility:get_presence(cached_user_id)
                                            if joinable and apiJobId then
                                                jobId = apiJobId
                                            end
                                        end

                                        if jobId then
                                            if plr.Character then
                                                if cs:HasTag(plr.Character, "Danger") and not (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value) then
                                                    repeat rs.Heartbeat:Wait() until not plr.Character or not cs:HasTag(plr.Character, "Danger") or (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value)
                                                end
                                                rps.Requests.ReturnToMenu:InvokeServer()
                                                task.wait(0.5)
                                            end

                                            join_server:FireServer(jobId)
                                        end
                                    end)
                                end))
                            end)
                        else
                            cached_username = nil
                            cached_user_id = nil

                            if Toggles.anti_afk then
                                Toggles.anti_afk:SetValue(false)
                            end
                        end
                    end
                })

                if Toggles.loop_join_player then
                    Toggles.loop_join_player:SetValue(cheat_client.config.loop_join_player or false)
                end
            end

            group_server_join:AddToggle("ignore_danger", {
                Text = "Ignore Danger",
                Default = cheat_client.config.ignore_danger,
                Callback = function(value)
                    cheat_client.config.ignore_danger = value
                end
            })

            group_server_join:AddDivider()

            group_server_join:AddToggle("execute_on_serverhop", {
                Text = "Execute on Serverhop",
                Default = cheat_client.config.execute_on_serverhop,
                Tooltip = "Automatically re-execute the script after teleporting to another server",
                Callback = function(value)
                    cheat_client.config.execute_on_serverhop = value
                end
            })

            group_server_join:AddToggle("persistent_configs", {
                Text = "Persistent Configs",
                Default = cheat_client.config.persistent_configs,
                Tooltip = "Remember manually loaded configs across serverhops",
                Callback = function(value)
                    cheat_client.config.persistent_configs = value
                end
            })

            group_server_join:AddDivider()

            group_server_join:AddButton({
                Text = "Join Largest Server",
                Func = function()
                    library:Notify("Finding largest server...")
                    local jobId = utility:get_largest_server()
                    if jobId then
                        utility:add_server_to_history(jobId)
                        join_game_by_id(jobId)
                    else
                        library:Notify("Failed to find largest server")
                    end
                end,
                DoubleClick = false,
                Tooltip = "Join the server with the most players"
            })

            group_server_join:AddButton({
                Text = "Join Smallest Server",
                Func = function()
                    library:Notify("Finding smallest server...")
                    local jobId = utility:get_smallest_server()
                    if jobId then
                        utility:add_server_to_history(jobId)
                        join_game_by_id(jobId)
                    else
                        library:Notify("Failed to find smallest server")
                    end
                end,
                DoubleClick = false,
                Tooltip = "Join the server with the least players"
            })

            group_server_join:AddButton({
                Text = "Join Oldest Server",
                Func = function()
                    library:Notify("Finding oldest server...")
                    local jobId = utility:get_oldest_server()
                    if jobId then
                        utility:add_server_to_history(jobId)
                        join_game_by_id(jobId)
                    else
                        library:Notify("Failed to find oldest server")
                    end
                end,
                DoubleClick = false,
                Tooltip = "Join the server with the highest lifespan"
            })

            group_server_join:AddButton({
                Text = "Join Newest Server",
                Func = function()
                    library:Notify("Finding newest server...")
                    local jobId = utility:get_newest_server()
                    if jobId then
                        utility:add_server_to_history(jobId)
                        join_game_by_id(jobId)
                    else
                        library:Notify("Failed to find newest server")
                    end
                end,
                DoubleClick = false,
                Tooltip = "Join the server with the lowest lifespan"
            })

            group_server_join:AddDivider()

            group_server_join:AddButton({
                Text = "Clear Server History",
                Func = function()
                    utility:clear_server_history()
                    library:Notify("Server history cleared")
                end,
                DoubleClick = false,
                Tooltip = "Clear recent server cache (max 15 servers)"
            })

        end

        do
            local group_spoofing = Tabs.Misc:AddLeftGroupbox("Spoofing")

            local char_custom_connection = nil
            local current_accessories = {}
            local char_monitor_connections = {}
            local char_custom_enabled = {
                face = false,
                shirt = false,
                pants = false,
                accessories = false,
                skin_color = false,
                rlface_color = false,
                clothing_dye = false
            }
            local original_char_state = {
                face = nil,
                shirt = nil,
                pants = nil,
                skin_color = nil,
                rlface_color = nil,
                cached = false
            }

            local function clear_character_item(character, class_name)
                if not character or not character.Parent then return end
                local item = FindFirstChildOfClass(character, class_name)
                if item then
                    item:Destroy()
                end
            end

            local function get_player_gender()
                local success, result = pcall(function()
                    return rps.Requests.Get:InvokeServer(utf8.char(65532) .. "\240\159\152\131", "Gender")["Gender"]
                end)
                return success and result or "Male"
            end

            local function get_face_presets()
                local faces = {}
                local success, err = pcall(function()
                    local assets_faces = rps.Assets.Faces
                    for _, child in ipairs(assets_faces:GetChildren()) do
                        if child:IsA("Decal") then
                            faces[child.Name] = child.Texture
                        end
                    end
                    local rigan_folder = FindFirstChild(assets_faces, "Rigan")
                    if rigan_folder then
                        for _, child in ipairs(rigan_folder:GetChildren()) do
                            if child:IsA("Decal") then
                                faces["Rigan" .. child.Name] = child.Texture
                            end
                        end
                    end
                end)
                return faces
            end

            local function get_outfit_presets()
                local outfits = {}
                local success = pcall(function()
                    local assets_outfits = rps.Assets.Outfits
                    for _, outfit_folder in ipairs(assets_outfits:GetChildren()) do
                        if outfit_folder:IsA("Folder") then
                            outfits[outfit_folder.Name] = outfit_folder
                        end
                    end
                end)
                return outfits
            end

            local function apply_outfit(character, outfit_folder)
                if not character or not character.Parent then return end
                if not outfit_folder then return end

                local gender = get_player_gender()
                local gender_folder = FindFirstChild(outfit_folder, gender)

                if not gender_folder then
                    gender_folder = FindFirstChild(outfit_folder, "Male") or FindFirstChild(outfit_folder, "Female")
                end

                if not gender_folder then return end

                local success,err = pcall(function()
                    local shirt = FindFirstChild(gender_folder, "Shirt")
                    if shirt and shirt:IsA("Shirt") then
                        cheat_client.config.char_custom_shirt = shirt.ShirtTemplate
                        cheat_client.config.outfit_shirt_color = shirt.Color3

                        if Options and Options.char_custom_shirt then
                            Options.char_custom_shirt:SetValue(shirt.ShirtTemplate)
                        end

                        clear_character_item(character, "Shirt")
                        local new_shirt = shirt:Clone()
                        new_shirt.Parent = character

                        char_custom_enabled.shirt = true
                    end

                    local pants = FindFirstChild(gender_folder, "Pants")
                    if pants and pants:IsA("Pants") then
                        cheat_client.config.char_custom_pants = pants.PantsTemplate
                        cheat_client.config.outfit_pants_color = pants.Color3

                        if Options and Options.char_custom_pants then
                            Options.char_custom_pants:SetValue(pants.PantsTemplate)
                        end

                        clear_character_item(character, "Pants")
                        new_pants = pants:Clone()
                        new_pants.Parent = character

                        char_custom_enabled.pants = true
                    end

                    char_custom_enabled.clothing_dye = false
                end)

                if not success then print("Error applying outfit: " .. tostring(err)) end
            end

            local function cache_original_state(character)
                if original_char_state.cached then return end
                if not character or not character.Parent then return end

                pcall(function()
                    local head = FindFirstChild(character, "Head")
                    if head then
                        local face = FindFirstChildOfClass(head, "Decal")
                        if face then
                            original_char_state.face = face.Texture
                        end

                        local rlface = FindFirstChild(head, "RLFace")
                        if rlface and rlface:IsA("Decal") then
                            original_char_state.rlface_color = rlface.Color3
                        end
                    end

                    local shirt = FindFirstChildOfClass(character, "Shirt")
                    if shirt then
                        original_char_state.shirt = shirt.ShirtTemplate
                        original_char_state.shirt_color = shirt.Color3
                    end

                    local pants = FindFirstChildOfClass(character, "Pants")
                    if pants then
                        original_char_state.pants = pants.PantsTemplate
                        original_char_state.pants_color = pants.Color3
                    end

                    local head = FindFirstChild(character, "Head")
                    if head then
                        original_char_state.skin_color = head.Color
                    end

                    original_char_state.cached = true
                end)
            end

            local function update_cached_state(character)
                if not character or not character.Parent then return end

                pcall(function()
                    local head = FindFirstChild(character, "Head")
                    if head then
                        local face = FindFirstChildOfClass(head, "Decal")
                        if face then
                            original_char_state.face = face.Texture
                        end

                        local rlface = FindFirstChild(head, "RLFace")
                        if rlface and rlface:IsA("Decal") then
                            original_char_state.rlface_color = rlface.Color3
                        end
                    end

                    local shirt = FindFirstChildOfClass(character, "Shirt")
                    if shirt then
                        original_char_state.shirt = shirt.ShirtTemplate
                        original_char_state.shirt_color = shirt.Color3
                    end

                    local pants = FindFirstChildOfClass(character, "Pants")
                    if pants then
                        original_char_state.pants = pants.PantsTemplate
                        original_char_state.pants_color = pants.Color3
                    end

                    local head = FindFirstChild(character, "Head")
                    if head then
                        original_char_state.skin_color = head.Color
                    end
                end)
            end

            local function restore_original_state(character)
                if not character or not character.Parent then return end
                if not original_char_state.cached then return end

                pcall(function()
                    if original_char_state.face then
                        local head = FindFirstChild(character, "Head")
                        if head then
                            local rlface = FindFirstChild(head, "RLFace")
                            if rlface and rlface:IsA("Decal") then
                                rlface.Texture = original_char_state.face
                                if original_char_state.rlface_color then
                                    rlface.Color3 = original_char_state.rlface_color
                                end
                            end
                        end
                    end

                    if original_char_state.shirt then
                        clear_character_item(character, "Shirt")
                        local shirt = Instance.new("Shirt")
                        shirt.ShirtTemplate = original_char_state.shirt
                        if original_char_state.shirt_color then
                            shirt.Color3 = original_char_state.shirt_color
                        end
                        shirt.Parent = character
                    end

                    if original_char_state.pants then
                        clear_character_item(character, "Pants")
                        local pants = Instance.new("Pants")
                        pants.PantsTemplate = original_char_state.pants
                        if original_char_state.pants_color then
                            pants.Color3 = original_char_state.pants_color
                        end
                        pants.Parent = character
                    end

                    if original_char_state.skin_color then
                        local body_colors = FindFirstChildOfClass(character, "BodyColors")
                        if not body_colors then
                            body_colors = Instance.new("BodyColors")
                            body_colors.Parent = character
                        end
                        body_colors.HeadColor3 = original_char_state.skin_color
                        body_colors.TorsoColor3 = original_char_state.skin_color
                        body_colors.LeftArmColor3 = original_char_state.skin_color
                        body_colors.RightArmColor3 = original_char_state.skin_color
                        body_colors.LeftLegColor3 = original_char_state.skin_color
                        body_colors.RightLegColor3 = original_char_state.skin_color
                    end


                    for _, acc in ipairs(current_accessories) do
                        if acc and acc.Parent then
                            acc:Destroy()
                        end
                    end
                    current_accessories = {}
                end)
            end

            local function apply_face(character, face_id)
                if not character or not character.Parent then return end
                local head = FindFirstChild(character, "Head")
                if not head then return end

                if face_id == "" then return end

                local success, err = pcall(function()
                    local extracted_id = face_id:match("asset/%?id=(%d+)") or
                                       face_id:match("rbxassetid://(%d+)") or
                                       face_id:match("^(%d+)$") or
                                       face_id

                    local texture = "rbxassetid://" .. extracted_id

                    local rlface = FindFirstChild(head, "RLFace")
                    if rlface and rlface:IsA("Decal") then
                        rlface.Texture = texture
                    end
                end)

                if not success then
                    print("Failed to apply face: " .. tostring(err))
                end
            end

            local function apply_rlface_color(character, color)
                if not character or not character.Parent then return end
                local head = FindFirstChild(character, "Head")
                if not head then return end

                local success, err = pcall(function()
                    local rlface = FindFirstChild(head, "RLFace")
                    if rlface and rlface:IsA("Decal") then
                        rlface.Color3 = color
                    end
                end)

                if not success then
                    print("Failed to apply RLFace color: " .. tostring(err))
                end
            end

            local httpService = Services.HttpService
            local template_cache = {}
            local MAX_TEMPLATE_CACHE = 500

            local function get_template_id(asset_id)
                if template_cache[asset_id] then
                    return template_cache[asset_id].templateId
                end

                local success, result = pcall(function()
                    local req = http_request or request or syn.request
                    local response = req({
                        Url = "https://assetdelivery.roblox.com/v1/asset/?id=" .. asset_id,
                        Method = "GET",
                        Headers = ROBLOX_API_HEADERS
                    })

                    if not (response and response.Success and response.StatusCode == 200) then
                        return nil
                    end

                    local template_id = response.Body:match("id=(%d+)")

                    if template_id then
                        local cache_count = 0
                        for _ in pairs(template_cache) do
                            cache_count = cache_count + 1
                        end

                        if cache_count >= MAX_TEMPLATE_CACHE then
                            local oldest_key = next(template_cache)
                            template_cache[oldest_key] = nil
                        end

                        template_cache[asset_id] = {
                            assetId = tonumber(asset_id),
                            templateId = tonumber(template_id),
                            templateUrl = "rbxassetid://" .. template_id
                        }
                        return template_id
                    end

                    return nil
                end)

                if success and result then
                    return result
                end

                return nil
            end

            local function apply_shirt(character, shirt_id)
                if not character or not character.Parent then return end
                if shirt_id == "" then return end

                local success, err = pcall(function()
                    local extracted_id = shirt_id:match("rbxassetid://(%d+)") or shirt_id:match("^(%d+)$") or shirt_id

                    if #extracted_id > 50 then
                        warn("Shirt ID too long (max 50 digits): " .. extracted_id)
                        return
                    end
                    
                    local template_id = get_template_id(extracted_id)
                    local target_template = template_id and ("rbxassetid://" .. template_id) or ("rbxassetid://" .. extracted_id)

                    local old_shirt = FindFirstChildOfClass(character, "Shirt")
                    if old_shirt then
                        old_shirt:Destroy()
                    end

                    local shirt = Instance.new("Shirt")
                    shirt.Parent = character
                    shirt.ShirtTemplate = target_template

                    task.wait(0.5)
                    if shirt.ShirtTemplate == target_template and utility then
                        utility:Connection(shirt:GetPropertyChangedSignal("ShirtTemplate"), function()
                            if shirt.ShirtTemplate ~= target_template then
                                shirt.ShirtTemplate = target_template
                            end
                        end)
                    else
                        warn("Shirt ID failed to load (might be invalid): " .. extracted_id)
                        library:Notify("Shirt ID " .. extracted_id .. " failed to load", 3)
                    end
                end)

                if not success then
                    print("Failed to apply shirt: " .. tostring(err))
                end
            end

            local function apply_pants(character, pants_id)
                if not character or not character.Parent then return end
                if pants_id == "" then return end

                local success, err = pcall(function()
                    local extracted_id = pants_id:match("rbxassetid://(%d+)") or pants_id:match("^(%d+)$") or pants_id

                    if #extracted_id > 50 then
                        warn("Pants ID too long (max 50 digits): " .. extracted_id)
                        return
                    end

                    local template_id = get_template_id(extracted_id)
                    local target_template = template_id and ("rbxassetid://" .. template_id) or ("rbxassetid://" .. extracted_id)

                    local old_pants = FindFirstChildOfClass(character, "Pants")
                    if old_pants then
                        old_pants:Destroy()
                    end

                    local pants = Instance.new("Pants")
                    pants.Parent = character
                    pants.PantsTemplate = target_template

                    task.wait(0.5)
                    if pants.PantsTemplate == target_template and utility then
                        utility:Connection(pants:GetPropertyChangedSignal("PantsTemplate"), function()
                            if pants.PantsTemplate ~= target_template then
                                pants.PantsTemplate = target_template
                            end
                        end)
                    else
                        warn("Pants ID failed to load (might be invalid): " .. extracted_id)
                        library:Notify("Pants ID " .. extracted_id .. " failed to load", 3)
                    end
                end)

                if not success then
                    print("Failed to apply pants: " .. tostring(err))
                end
            end

            local function apply_skin_color(character, color)
                if not character or not character.Parent then return end

                local success, err = pcall(function()
                    local body_colors = FindFirstChildOfClass(character, "BodyColors")
                    if not body_colors then
                        body_colors = Instance.new("BodyColors")
                        body_colors.Parent = character
                    end
                    body_colors.HeadColor3 = color
                    body_colors.TorsoColor3 = color
                    body_colors.LeftArmColor3 = color
                    body_colors.RightArmColor3 = color
                    body_colors.LeftLegColor3 = color
                    body_colors.RightLegColor3 = color
                end)

                if not success then
                    print("Failed to apply skin color: " .. tostring(err))
                end
            end

            local function apply_clothing_dye(character, color)
                if not character or not character.Parent then return end

                local success, err = pcall(function()
                    local shirt = FindFirstChildOfClass(character, "Shirt")
                    if shirt then
                        shirt.Color3 = color
                    end

                    local pants = FindFirstChildOfClass(character, "Pants")
                    if pants then
                        pants.Color3 = color
                    end
                end)

                if not success then
                    print("Failed to apply clothing dye: " .. tostring(err))
                end
            end

            local function apply_accessories(character, accessories_string)
                if not character or not character.Parent then return end
                if accessories_string == "" then return end

                for _, acc in ipairs(current_accessories) do
                    if acc and acc.Parent then
                        acc:Destroy()
                    end
                end
                current_accessories = {}

                local head = FindFirstChild(character, "Head")
                if not head then return end

                for id in accessories_string:gmatch("[^,]+") do
                    id = id:match("^%s*(.-)%s*$")
                    local extracted_id = id:match("rbxassetid://(%d+)") or id:match("^(%d+)$") or id

                    local success, err = pcall(function()
                        local acc = game:GetObjects("rbxassetid://" .. extracted_id)[1]
                        if not acc then return end

                        if acc then
                            acc.Name = "Asset:" .. extracted_id
                            acc.Parent = character

                            local handle = acc:WaitForChild("Handle", 5)
                            if not handle then return end

                            for _, obj in ipairs(handle:GetChildren()) do
                                if obj:IsA("Weld") or obj:IsA("WeldConstraint") or obj:IsA("Motor6D") then
                                    obj:Destroy()
                                end
                            end

                            local accAtt = FindFirstChildWhichIsA(handle, "Attachment")
                            if not accAtt then
                                warn("Accessory " .. extracted_id .. " has no attachment inside Handle")
                                return
                            end

                            local headAtt = FindFirstChild(head, accAtt.Name)
                            if not headAtt then
                                warn("Head has no matching attachment for " .. accAtt.Name)
                                return
                            end

                            local weld = Instance.new("Weld")
                            weld.Name = "AccessoryWeld"
                            weld.Part0 = handle
                            weld.Part1 = head
                            weld.C0 = accAtt.CFrame
                            weld.C1 = headAtt.CFrame
                            weld.Parent = handle

                            table.insert(current_accessories, acc)
                        end
                    end)

                    if not success then
                        warn("Failed to load accessory " .. extracted_id .. ": " .. tostring(err))
                    end
                end
            end

            local function is_color3_valid(color)
                if not color then return false end
                local default_white = Color3.fromRGB(255, 255, 255)
                return not (math.abs(color.R - default_white.R) < 0.001 and
                           math.abs(color.G - default_white.G) < 0.001 and
                           math.abs(color.B - default_white.B) < 0.001)
            end

            local function apply_all_customizations(character)
                repeat task.wait() until FindFirstChild(character, "Humanoid")
                repeat task.wait() until FindFirstChild(character, "Head")
                repeat task.wait() until character:FindFirstChild("Head"):FindFirstChild("RLFace")

                task.wait(0.5)
                if not character or not character.Parent then return end

                cache_original_state(character)

                for _, conn in ipairs(char_monitor_connections) do
                    if conn and conn.Disconnect then
                        pcall(function() conn:Disconnect() end)
                    end
                end
                char_monitor_connections = {}

                local config = cheat_client.config

                if char_custom_enabled.face and config.char_custom_face ~= "" then
                    apply_face(character, config.char_custom_face)
                end

                if char_custom_enabled.shirt and config.char_custom_shirt ~= "" then
                    apply_shirt(character, config.char_custom_shirt)
                    if config.outfit_shirt_color then
                        task.wait(0.1)
                        local shirt = FindFirstChildOfClass(character, "Shirt")
                        if shirt then
                            shirt.Color3 = config.outfit_shirt_color
                        end
                    end
                end

                if char_custom_enabled.pants and config.char_custom_pants ~= "" then
                    apply_pants(character, config.char_custom_pants)
                    if config.outfit_pants_color then
                        task.wait(0.1)
                        local pants = FindFirstChildOfClass(character, "Pants")
                        if pants then
                            pants.Color3 = config.outfit_pants_color
                        end
                    end
                end

                if char_custom_enabled.accessories and config.char_custom_accessories ~= "" then
                    apply_accessories(character, config.char_custom_accessories)
                end

                if char_custom_enabled.skin_color then
                    apply_skin_color(character, config.char_custom_skin_color)
                end

                if char_custom_enabled.rlface_color then
                    apply_rlface_color(character, config.char_custom_rlface_color)
                end

                if char_custom_enabled.clothing_dye then
                    apply_clothing_dye(character, config.char_custom_clothing_dye)
                end


                local reapply_debounce = false
                local function setup_monitoring()
                    local shirt_conn = utility:Connection(character.ChildAdded, function(child)
                        if reapply_debounce then return end
                        if child:IsA("Shirt") and config.char_custom_shirt ~= "" then
                            task.wait(0.1)
                            if child.ShirtTemplate ~= "rbxassetid://" .. config.char_custom_shirt then
                                reapply_debounce = true
                                apply_shirt(character, config.char_custom_shirt)
                                task.wait(0.5)
                                reapply_debounce = false
                            end
                        elseif child:IsA("Pants") and config.char_custom_pants ~= "" then
                            task.wait(0.1)
                            if child.PantsTemplate ~= "rbxassetid://" .. config.char_custom_pants then
                                reapply_debounce = true
                                apply_pants(character, config.char_custom_pants)
                                task.wait(0.5)
                                reapply_debounce = false
                            end
                        end
                    end)

                    local body_conn = utility:Connection(character.ChildAdded, function(child)
                        if reapply_debounce then return end
                        if child:IsA("BodyColors") and config.char_custom_skin_color then
                            task.wait(0.1)
                            if child.HeadColor3 ~= config.char_custom_skin_color then
                                reapply_debounce = true
                                apply_skin_color(character, config.char_custom_skin_color)
                                task.wait(0.5)
                                reapply_debounce = false
                            end
                        end
                    end)

                    local head = FindFirstChild(character, "Head")
                    if head then
                        local face_conn = utility:Connection(head.ChildAdded, function(child)
                            if reapply_debounce then return end
                            if child:IsA("Decal") and config.char_custom_face ~= "" then
                                task.wait(0.1)
                                local expected_texture = config.char_custom_face:match("^rbxassetid://") and config.char_custom_face or ("rbxassetid://" .. config.char_custom_face)
                                if child.Texture ~= expected_texture then
                                    reapply_debounce = true
                                    apply_face(character, config.char_custom_face)
                                    task.wait(0.5)
                                    reapply_debounce = false
                                end
                            end
                        end)
                        table.insert(char_monitor_connections, face_conn)
                    end

                    table.insert(char_monitor_connections, shirt_conn)
                    table.insert(char_monitor_connections, body_conn)
                end

                if utility then
                    setup_monitoring()
                end
            end

            local function clear_all_customizations(character)
                if not character or not character.Parent then return end

                for _, conn in ipairs(char_monitor_connections) do
                    if conn and conn.Disconnect then
                        pcall(function() conn:Disconnect() end)
                    end
                end
                char_monitor_connections = {}

                restore_original_state(character)
            end

            local function setup_char_customization()
                if char_custom_connection then
                    char_custom_connection:Disconnect()
                    char_custom_connection = nil
                end

                char_custom_connection = utility:Connection(plr.CharacterAdded, function(character)
                    apply_all_customizations(character)
                end)

                utility:Connection(plr.CharacterRemoving, function()
                    for _, conn in ipairs(char_monitor_connections) do
                        pcall(function() conn:Disconnect() end)
                    end
                    char_monitor_connections = {}
                end)

                if plr.Character then
                    apply_all_customizations(plr.Character)
                end
            end

            cheat_client.char_custom_restore = restore_original_state
            cheat_client.char_custom_setup = setup_char_customization
            cheat_client.char_custom_enabled = char_custom_enabled

            group_spoofing:AddToggle("streamer_mode", {
                Text = "Streamer Mode",
                Default = cheat_client.config.streamer_mode,
                Callback = function(state)
                    if cheat_client and cheat_client.config then
                        cheat_client.config.streamer_mode = state
                    end
                    if state then
                        if not original_names[plr] then
                            local originalName
                            repeat
                                task.wait(0.1)
                                originalName = cheat_client:get_name(plr)
                            until originalName and originalName ~= "nil" and originalName ~= ""
                            original_names[plr] = originalName
                        end
                        cheat_client:apply_streamer(state)
                    else
                        cheat_client:apply_streamer(state)
                    end
                end
            })

            group_spoofing:AddInput("custom_name_spoof", {
                Default = cheat_client.config.custom_name_spoof,
                Numeric = false,
                Finished = false,
                Text = "Custom Name",
                Tooltip = "Requires Streamer Mode enabled. Leave empty for default (Fear + random last name)",
                Placeholder = "Leave empty for default",
                Callback = function(value)
                    cheat_client.config.custom_name_spoof = value

                    if not Toggles.streamer_mode or not Toggles.streamer_mode.Value then
                        library:Notify("Enable Streamer Mode first!")
                        return
                    end

                    if not original_names[plr] then
                        local originalName
                        repeat
                            task.wait(0.1)
                            originalName = cheat_client:get_name(plr)
                        until originalName and originalName ~= "nil" and originalName ~= ""
                        original_names[plr] = originalName
                    end

                    if value and value ~= "" then
                        cheat_client:spoof_name(value)
                    else
                        if cheat_client.last_names and #cheat_client.last_names > 0 then
                            local random_lastname = cheat_client.last_names[math.random(1, #cheat_client.last_names)]
                            cheat_client:spoof_name("Fear " .. random_lastname)
                        end
                    end
                end
            })

            group_spoofing:AddInput("custom_day_spoof", {
                Text = "Custom Days",
                Default = tostring(cheat_client.config.custom_day_spoof),
                Numeric = true,
                Finished = false,
                Placeholder = "Enter days (1-999)",
                Callback = function(value)
                    local num_value = tonumber(value)
                    if num_value and num_value >= 1 and num_value <= 999 then
                        cheat_client.config.custom_day_spoof = num_value
                        if cheat_client.config.spoof_days_enabled then
                            cheat_client:spoof_days(num_value)
                        end
                    end
                end
            })

            group_spoofing:AddToggle("spoof_days_enabled", {
                Text = "Enable Day Spoof",
                Default = cheat_client.config.spoof_days_enabled,
                Callback = function(state)
                    cheat_client.config.spoof_days_enabled = state
                    if state then
                        cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                    else
                        if original_days.hundred then
                            local stat_gui = FindFirstChild(plr.PlayerGui, "StatGui")
                            if stat_gui then
                                local lives = FindFirstChild(stat_gui.Container.Health, "Lives")
                                if lives then
                                    local rollers = {}
                                    for _, child in ipairs(lives:GetChildren()) do
                                        if child.Name == "Roller" and FindFirstChild(child, "Char") then
                                            table.insert(rollers, child)
                                        end
                                    end

                                    if #rollers >= 4 then
                                        local has_thousand = #rollers >= 6

                                        local thousand, hundred, ten, one
                                        if has_thousand then
                                            thousand = rollers[2]
                                            hundred = rollers[3]
                                            ten = rollers[4]
                                            one = rollers[5]
                                        else
                                            hundred = rollers[2]
                                            ten = rollers[3]
                                            one = rollers[4]
                                        end

                                        if thousand and original_days.thousand and original_days.thousand.text then
                                            thousand.Char.Text = original_days.thousand.text
                                        end
                                        if hundred and original_days.hundred.text then
                                            hundred.Char.Text = original_days.hundred.text
                                        end
                                        if ten and original_days.ten.text then
                                            ten.Char.Text = original_days.ten.text
                                        end
                                        if one and original_days.one.text then
                                            one.Char.Text = original_days.one.text
                                        end

                                        if original_days.thousand and original_days.thousand.connection then
                                            original_days.thousand.connection:Disconnect()
                                            original_days.thousand.connection = nil
                                        end
                                        if original_days.hundred.connection then
                                            original_days.hundred.connection:Disconnect()
                                            original_days.hundred.connection = nil
                                        end
                                        if original_days.ten.connection then
                                            original_days.ten.connection:Disconnect()
                                            original_days.ten.connection = nil
                                        end
                                        if original_days.one.connection then
                                            original_days.one.connection:Disconnect()
                                            original_days.one.connection = nil
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            })

            group_spoofing:AddDivider()
            group_spoofing:AddLabel("Character Customization")

            group_spoofing:AddToggle("char_customization_master", {
                Text = "Enable Character Customization",
                Default = cheat_client.config.char_custom_enabled,
                Callback = function(value)
                    cheat_client.config.char_custom_enabled = value

                    if value then
                        if plr.Character then
                            cache_original_state(plr.Character)
                        end
                        setup_char_customization()
                        library:Notify("Character customization enabled")
                    else
                        for type_name, _ in pairs(char_custom_enabled) do
                            char_custom_enabled[type_name] = false
                        end

                        if char_custom_connection then
                            char_custom_connection:Disconnect()
                            char_custom_connection = nil
                        end

                        for _, conn in ipairs(char_monitor_connections) do
                            if conn and conn.Disconnect then
                                pcall(function() conn:Disconnect() end)
                            end
                        end
                        char_monitor_connections = {}

                        if plr.Character then
                            restore_original_state(plr.Character)
                        end

                        library:Notify("Character customization disabled & restored")
                    end
                end,
                Tooltip = "Master toggle for all character customizations"
            })

            if cheat_client.config.char_custom_enabled then
                task.defer(function()
                    if plr.Character then
                        cache_original_state(plr.Character)
                    end
                    setup_char_customization()
                end)
            end

            local face_presets = get_face_presets()
            local face_preset_names = {}
            for name, _ in pairs(face_presets) do
                table.insert(face_preset_names, name)
            end
            table.sort(face_preset_names)

            group_spoofing:AddDropdown("face_preset_dropdown", {
                Values = face_preset_names,
                Default = 1,
                Multi = false,
                Text = "Face Preset",
                Tooltip = "Select a face from game assets",
                Callback = function(value)
                    local texture = face_presets[value]
                    if texture then
                        cheat_client.config.char_custom_face = texture
                        if Options and Options.char_custom_face then
                            Options.char_custom_face:SetValue(texture)
                        end
                    end
                end
            })

            group_spoofing:AddInput("char_custom_face", {
                Default = cheat_client.config.char_custom_face,
                Numeric = false,
                Finished = false,
                Text = "Face ID",
                Tooltip = "Custom Face ID (overrides preset)",
                Placeholder = "Enter Face ID",
                Callback = function(value)
                    cheat_client.config.char_custom_face = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Face",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local face = cheat_client.config.char_custom_face
                    if face == "" and Options and Options.char_custom_face then
                        face = Options.char_custom_face.Value or ""
                    end
                    cheat_client.config.char_custom_face = face
                    char_custom_enabled.face = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_face(plr.Character, face)
                        library:Notify("Face enabled & applied")
                    else
                        library:Notify("Face enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Face",
                Func = function()
                    cheat_client.config.char_custom_face = ""
                    char_custom_enabled.face = false

                    if plr.Character and original_char_state.face then
                        local head = FindFirstChild(plr.Character, "Head")
                        if head then
                            local rlface = FindFirstChild(head, "RLFace")
                            if rlface and rlface:IsA("Decal") then
                                rlface.Texture = original_char_state.face
                            end
                        end
                        library:Notify("Face disabled & cleared")
                    else
                        library:Notify("Face disabled")
                    end
                end
            })

            local outfit_presets = get_outfit_presets()
            local outfit_preset_names = {}
            for name, _ in pairs(outfit_presets) do
                table.insert(outfit_preset_names, name)
            end
            table.sort(outfit_preset_names)

            group_spoofing:AddDropdown("outfit_preset_dropdown", {
                Values = outfit_preset_names,
                Default = 1,
                Multi = false,
                Text = "Outfit Preset",
                Tooltip = "Select an outfit from game assets (auto-detects gender)",
                Callback = function(value)
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Outfit",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local selected = Options and Options.outfit_preset_dropdown and Options.outfit_preset_dropdown.Value
                    if not selected then
                        library:Notify("Select an outfit first")
                        return
                    end

                    local outfit_folder = outfit_presets[selected]
                    if not outfit_folder then
                        library:Notify("Outfit not found")
                        return
                    end

                    char_custom_enabled.shirt = true
                    char_custom_enabled.pants = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_outfit(plr.Character, outfit_folder)
                        library:Notify(string.format("Outfit '%s' applied (%s)", selected, get_player_gender()))
                    else
                        library:Notify("No character found")
                    end
                end,
                Tooltip = "Applies both shirt and pants from the selected outfit"
            })

            group_spoofing:AddInput("char_custom_shirt", {
                Default = cheat_client.config.char_custom_shirt,
                Numeric = false,
                Finished = false,
                Text = "Shirt ID",
                Tooltip = "Enter Shirt Template ID",
                Placeholder = "Enter Shirt ID",
                Callback = function(value)
                    cheat_client.config.char_custom_shirt = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Shirt",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_shirt and Options.char_custom_shirt.Value) or cheat_client.config.char_custom_shirt
                    cheat_client.config.char_custom_shirt = value
                    char_custom_enabled.shirt = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_shirt(plr.Character, value)
                        library:Notify("Shirt enabled & applied")
                    else
                        library:Notify("Shirt enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Shirt",
                Func = function()
                    cheat_client.config.char_custom_shirt = ""
                    char_custom_enabled.shirt = false

                    if plr.Character and original_char_state.shirt then
                        clear_character_item(plr.Character, "Shirt")
                        local shirt = Instance.new("Shirt")
                        shirt.ShirtTemplate = original_char_state.shirt
                        shirt.Parent = plr.Character
                        library:Notify("Shirt disabled & cleared")
                    else
                        if plr.Character then
                            clear_character_item(plr.Character, "Shirt")
                        end
                        library:Notify("Shirt disabled")
                    end
                end
            })

            group_spoofing:AddInput("char_custom_pants", {
                Default = cheat_client.config.char_custom_pants,
                Numeric = false,
                Finished = false,
                Text = "Pants ID",
                Tooltip = "Enter Pants Template ID",
                Placeholder = "Enter Pants ID",
                Callback = function(value)
                    cheat_client.config.char_custom_pants = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Pants",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_pants and Options.char_custom_pants.Value) or cheat_client.config.char_custom_pants
                    cheat_client.config.char_custom_pants = value
                    char_custom_enabled.pants = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_pants(plr.Character, value)
                        library:Notify("Pants enabled & applied")
                    else
                        library:Notify("Pants enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Pants",
                Func = function()
                    cheat_client.config.char_custom_pants = ""
                    char_custom_enabled.pants = false

                    if plr.Character and original_char_state.pants then
                        clear_character_item(plr.Character, "Pants")
                        local pants = Instance.new("Pants")
                        pants.PantsTemplate = original_char_state.pants
                        pants.Parent = plr.Character
                        library:Notify("Pants disabled & cleared")
                    else
                        if plr.Character then
                            clear_character_item(plr.Character, "Pants")
                        end
                        library:Notify("Pants disabled")
                    end
                end
            })

            group_spoofing:AddInput("char_custom_accessories", {
                Default = cheat_client.config.char_custom_accessories,
                Numeric = false,
                Finished = false,
                Text = "Accessories",
                Tooltip = "Enter comma-separated accessory IDs",
                Placeholder = "e.g. 123456,789012",
                Callback = function(value)
                    cheat_client.config.char_custom_accessories = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Accessories",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_accessories and Options.char_custom_accessories.Value) or cheat_client.config.char_custom_accessories
                    cheat_client.config.char_custom_accessories = value
                    char_custom_enabled.accessories = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_accessories(plr.Character, value)
                        library:Notify("Accessories enabled & applied")
                    else
                        library:Notify("Accessories enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Accessories",
                Func = function()
                    cheat_client.config.char_custom_accessories = ""
                    char_custom_enabled.accessories = false

                    if plr.Character then
                        for _, acc in ipairs(current_accessories) do
                            if acc and acc.Parent then
                                acc:Destroy()
                            end
                        end
                        current_accessories = {}

                        for _, child in ipairs(plr.Character:GetChildren()) do
                            if child:IsA("Accessory") then
                                child:Destroy()
                            end
                        end

                        library:Notify("All accessories destroyed & cleared")
                    else
                        library:Notify("Accessories disabled")
                    end
                end
            })

            group_spoofing:AddLabel("Skin Color"):AddColorPicker("char_custom_skin_color", {
                Default = cheat_client.config.char_custom_skin_color,
                Title = "Skin Color",
                Transparency = 0,
                Callback = function(value)
                    cheat_client.config.char_custom_skin_color = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Skin Color",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_skin_color and Options.char_custom_skin_color.Value) or cheat_client.config.char_custom_skin_color
                    cheat_client.config.char_custom_skin_color = value
                    char_custom_enabled.skin_color = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_skin_color(plr.Character, value)
                        library:Notify("Skin color enabled & applied")
                    else
                        library:Notify("Skin color enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Skin Color",
                Func = function()
                    cheat_client.config.char_custom_skin_color = Color3.fromRGB(255, 253, 247)
                    char_custom_enabled.skin_color = false

                    if plr.Character and original_char_state.skin_color then
                        local body_colors = FindFirstChildOfClass(plr.Character, "BodyColors")
                        if not body_colors then
                            body_colors = Instance.new("BodyColors")
                            body_colors.Parent = plr.Character
                        end
                        body_colors.HeadColor3 = original_char_state.skin_color
                        body_colors.TorsoColor3 = original_char_state.skin_color
                        body_colors.LeftArmColor3 = original_char_state.skin_color
                        body_colors.RightArmColor3 = original_char_state.skin_color
                        body_colors.LeftLegColor3 = original_char_state.skin_color
                        body_colors.RightLegColor3 = original_char_state.skin_color
                        library:Notify("Skin color disabled & cleared")
                    else
                        library:Notify("Skin color disabled")
                    end
                end
            })

            group_spoofing:AddLabel("Clothing Dye"):AddColorPicker("char_custom_clothing_dye", {
                Default = cheat_client.config.char_custom_clothing_dye or Color3.fromRGB(255, 253, 247),
                Title = "Clothing Dye",
                Transparency = 0,
                Callback = function(value)
                    cheat_client.config.char_custom_clothing_dye = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply Clothing Dye",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_clothing_dye and Options.char_custom_clothing_dye.Value) or cheat_client.config.char_custom_clothing_dye
                    cheat_client.config.char_custom_clothing_dye = value
                    char_custom_enabled.clothing_dye = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_clothing_dye(plr.Character, value)
                        library:Notify("Clothing dye enabled & applied")
                    else
                        library:Notify("Clothing dye enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear Clothing Dye",
                Func = function()
                    cheat_client.config.char_custom_clothing_dye = Color3.fromRGB(255, 253, 247)
                    char_custom_enabled.clothing_dye = false

                    if plr.Character and (original_char_state.shirt_color or original_char_state.pants_color) then
                        local shirt = FindFirstChildOfClass(plr.Character, "Shirt")
                        if shirt and original_char_state.shirt_color then
                            shirt.Color3 = original_char_state.shirt_color
                        end

                        local pants = FindFirstChildOfClass(plr.Character, "Pants")
                        if pants and original_char_state.pants_color then
                            pants.Color3 = original_char_state.pants_color
                        end
                        library:Notify("Clothing dye disabled & cleared")
                    else
                        library:Notify("Clothing dye disabled")
                    end
                end
            })

            group_spoofing:AddLabel("RLFace Color"):AddColorPicker("char_custom_rlface_color", {
                Default = cheat_client.config.char_custom_rlface_color,
                Title = "RLFace Color",
                Transparency = 0,
                Callback = function(value)
                    cheat_client.config.char_custom_rlface_color = value
                end
            })

            group_spoofing:AddButton({
                Text = "Apply RLFace Color",
                Func = function()
                    if not (Toggles and Toggles.char_customization_master and Toggles.char_customization_master.Value) then
                        library:Notify("Enable Character Customization master toggle first!")
                        return
                    end

                    local value = (Options and Options.char_custom_rlface_color and Options.char_custom_rlface_color.Value) or cheat_client.config.char_custom_rlface_color
                    cheat_client.config.char_custom_rlface_color = value
                    char_custom_enabled.rlface_color = true

                    if not char_custom_connection then
                        setup_char_customization()
                    end

                    if plr.Character then
                        apply_rlface_color(plr.Character, value)
                        library:Notify("RLFace color enabled & applied")
                    else
                        library:Notify("RLFace color enabled")
                    end
                end
            })

            group_spoofing:AddButton({
                Text = "Clear RLFace Color",
                Func = function()
                    cheat_client.config.char_custom_rlface_color = Color3.fromRGB(255, 253, 247)
                    char_custom_enabled.rlface_color = false

                    if plr.Character and original_char_state.rlface_color then
                        local head = FindFirstChild(plr.Character, "Head")
                        if head then
                            local rlface = FindFirstChild(head, "RLFace")
                            if rlface and rlface:IsA("Decal") then
                                rlface.Color3 = original_char_state.rlface_color
                            end
                        end
                        library:Notify("RLFace color disabled & cleared")
                    else
                        library:Notify("RLFace color disabled")
                    end
                end
            })

            group_spoofing:AddDivider()

            group_spoofing:AddButton({
                Text = "Clear All & Disable",
                Func = function()
                    cheat_client.config.char_custom_face = ""
                    cheat_client.config.char_custom_shirt = ""
                    cheat_client.config.char_custom_pants = ""
                    cheat_client.config.char_custom_accessories = ""
                    cheat_client.config.char_custom_skin_color = Color3.fromRGB(255, 253, 247)
                    cheat_client.config.char_custom_rlface_color = Color3.fromRGB(255, 253, 247)
                    cheat_client.config.char_custom_clothing_dye = Color3.fromRGB(255, 253, 247)

                    char_custom_enabled.face = false
                    char_custom_enabled.shirt = false
                    char_custom_enabled.pants = false
                    char_custom_enabled.accessories = false
                    char_custom_enabled.skin_color = false
                    char_custom_enabled.rlface_color = false
                    char_custom_enabled.clothing_dye = false

                    if char_custom_connection then
                        char_custom_connection:Disconnect()
                        char_custom_connection = nil
                    end

                    if plr.Character then
                        clear_all_customizations(plr.Character)
                    end

                    library:Notify("Character customization disabled and cleared")
                end,
                Tooltip = "Clear all customizations and disable auto-apply"
            })
        end

        do
            local group_ps = Tabs.Misc:AddRightGroupbox("PS Servers")

            local ps_file = "HYDROXIDE/private_servers.json"
            local http_service = Services.HttpService

            local function load_servers()
                if not isfile(ps_file) then
                    return {"1967beef", "ffdc35ae", "555985b2"}
                end
                local success, result = pcall(function()
                    return http_service:JSONDecode(readfile(ps_file))
                end)
                if success and type(result) == "table" then
                    return result
                end
                return {"1967beef", "ffdc35ae", "555985b2"}
            end

            local function save_servers(servers)
                local success = pcall(function()
                    writefile(ps_file, http_service:JSONEncode(servers))
                end)
                return success
            end
