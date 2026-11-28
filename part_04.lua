
                                        local should_pickup = true

                                        if (trinketName == "Azael Horn" or trinketName == "Phoenix Down" or trinketName == "Phoenix Flower") then
                                            should_pickup = selected_mythics_artifacts[trinketName] == true
                                        elseif (ignore_ice and trinketName == "Ice Essence") then
                                            should_pickup = false
                                        elseif (ignore_scrolls and trinketName == "Scroll") then
                                            should_pickup = false
                                        else
                                            local is_common = trinketColor == cheat_client.trinket_colors.common.Color
                                            local is_rare = trinketColor == cheat_client.trinket_colors.rare.Color
                                            local is_mythic = trinketColor == cheat_client.trinket_colors.mythic.Color
                                            local is_artifact = trinketColor == cheat_client.trinket_colors.artifact.Color
                                            local is_event = trinketColor == cheat_client.trinket_colors.event.Color

                                            if is_mythic or is_artifact then
                                                should_pickup = selected_mythics_artifacts[trinketName] == true
                                            elseif is_event then
                                                should_pickup = pickup_event_items
                                            elseif is_common or is_rare then
                                                should_pickup = pickup_trinkets
                                            end
                                        end

                                        if should_pickup then
                                            local distance = (object.Position - root.Position).Magnitude
                                            if distance <= 100 then
                                                should_collect = true
                                            end
                                        end
                                    end
                                end))

                                while tick() - wait_start < wait_duration and not should_collect and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                    task.wait(0.1)
                                end

                                if should_collect and trinket_bot.path_running then
                                    task.wait(1.46)
                                end

                                if temp_connection then
                                    temp_connection:Disconnect()
                                end
                            else
                                local wait_elapsed = 0
                                while wait_elapsed < wait_duration and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                    task.wait(0.5)
                                    wait_elapsed = wait_elapsed + 0.5
                                end
                            end

                            if position_lock_connection then
                                position_lock_connection:Disconnect()
                                position_lock_connection = nil
                            end

                            if disabled_noclip and plr.Character then
                                local huma = FindFirstChildOfClass(plr.Character, "Humanoid")
                                if huma then
                                    huma:SetStateEnabled(5, false)
                                    huma:ChangeState(3)
                                end
                            end

                            local is_tundra2_danger = false

                            local tundra2_center = Vector3.new(3988, 439, -954)
                            local dist_to_tundra2 = (point.position - tundra2_center).Magnitude
                            if dist_to_tundra2 <= 150 then
                                local monsterSpawns = ws:FindFirstChild("MonsterSpawns")
                                if monsterSpawns then
                                    local groups = FindFirstChild(monsterSpawns, "Groups")
                                    if groups then
                                        local mazeSnakes = FindFirstChild(groups, "MazeSnakes")
                                        if mazeSnakes then
                                            local terraSerpent = FindFirstChild(mazeSnakes, "Terra Serpent")
                                            if terraSerpent then
                                                local spawned = FindFirstChild(terraSerpent, "Spawned")
                                                if spawned and spawned:IsA("BoolValue") and spawned.Value == true then
                                                    is_tundra2_danger = true
                                                    warn("terra serpent spawned in tundra 2 area so am scanning only and will teleport to safe position")
                                                end
                                            end
                                        end
                                    end
                                end
                            end

                            local is_ice_dragon_near = false
                            local ice_dragon_dist = 0
                            local iceDragon = ws:FindFirstChild("Ice Dragon")
                            if iceDragon then
                                local iceDragonRoot = FindFirstChild(iceDragon, "HumanoidRootPart")
                                if iceDragonRoot then
                                    ice_dragon_dist = (iceDragonRoot.Position - point.position).Magnitude
                                    if ice_dragon_dist <= 200 then
                                        is_ice_dragon_near = true
                                        library:Notify(string.format("!! ICE DRAGON near wait point (%.0f studs) - skipping trinket loot !!", ice_dragon_dist))
                                    end
                                end
                            end

                            local should_skip_trinkets = false
                            local has_danger_tag = plr.Character and cs:HasTag(plr.Character, "Danger")

                            if has_danger_tag then
                                local player_within_400 = false
                                local near_tundra_danger = false

                                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                    local bot_pos = plr.Character.HumanoidRootPart.Position
                                    for _, other_player in next, plrs:GetPlayers() do
                                        if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                            local distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                                            if distance <= 400 then
                                                player_within_400 = true
                                                break
                                            end
                                        end
                                    end
                                end

                                near_tundra_danger = is_tundra2_danger

                                if player_within_400 or near_tundra_danger then
                                    should_skip_trinkets = true
                                    warn("bot is in danger with plr nearby or is in tundra danger area so am gonna skip trinket collection")
                                else
                                    warn("bot is in danger but no plr within 400 studs and not in tundra danger area so am collecting trinkets")
                                end
                            end

                            if is_ice_dragon_near then
                                warn(string.format("skipping trinket collection - Ice Dragon within %.0f studs of wait point", ice_dragon_dist))
                            elseif should_skip_trinkets then
                                warn("skipping trinket collection due to danger")
                            elseif is_tundra2_danger then
                                ScanTrinketsOnly()
                            else
                                CheckForTrinkets()
                            end

                            if is_tundra2_danger then
                                local safe_position = Vector3.new(3981, 612, -1058)
                                warn("teleporting to safe tundra 2 position: " .. tostring(safe_position))
                                SmoothTeleport(safe_position)
                            end

                            completed_wait_point = true
                        end
                    end

                    if i < #trinket_bot.path_points and not path_has_gates then
                        local next_point = trinket_bot.path_points[i + 1]
                        if next_point then
                            local has_player, player_name = IsPlayerNearPosition(next_point.position, 65)
                            local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                            if has_player and not stay_in_server then
                                local is_test_mode = Options.TestPath and Options.TestPath.Value or false

                                library:Notify(string.format("Player %s blocking point %d - reversing to point 1 and serverhopping", player_name, i + 1))

                                for reverse_i = i, 1, -1 do
                                     if not trinket_bot.path_running then break end
                                    local reverse_point = trinket_bot.path_points[reverse_i]
                                    if reverse_point then
                                        SmoothTeleport(reverse_point.position)
                                    end
                                end

                                TrinketBotServerhop(string.format("Player %s blocking path so i traversed back to point 1!!", player_name))
                                return
                            end
                        end
                    end

                    i = i + 1
                end

                if kick_after_path then
                    library:Notify(string.format("Reached last point! Kicking for %s...", kick_trinket_name))
                    utility:plain_webhook(string.format("@here Reached last point after picking up %s - Kicking now", kick_trinket_name))
                    task.wait(0.5)
                    plr:Kick(string.format("%s picked up (completed path to last point)", kick_trinket_name))
                    return
                end

                if auto_trinket_connection then
                    auto_trinket_connection:Disconnect()
                end
                if trinket_added_connection then
                    trinket_added_connection:Disconnect()
                end
                if proximity_connection then
                    proximity_connection:Disconnect()
                end
                for _, conn in next, gnav_connections do
                    if conn then
                        pcall(function() conn:Disconnect() end)
                    end
                end
                trinket_bot.gnav_connections = {}
                if emergency_serverhop_connection then
                    pcall(function() emergency_serverhop_connection:Disconnect() end)
                end
                if mod_connection then
                    pcall(function() mod_connection:Disconnect() end)
                end
                if glassmask_connection then
                    pcall(function() glassmask_connection:Disconnect() end)
                end
                if glassmask_thrown_connection then
                    pcall(function() glassmask_thrown_connection:Disconnect() end)
                end
                if death_connection then
                    pcall(function() death_connection:Disconnect() end)
                end
                for _, conn in ipairs(illu_connections) do
                    if conn then
                        pcall(function() conn:Disconnect() end)
                    end
                end
                trinket_bot.illu_connections = {}
                if loot_tracking_connection then
                    pcall(function() loot_tracking_connection:Disconnect() end)
                    loot_tracking_connection = nil
                end
                for _, conn in ipairs(quantity_connections) do
                    if conn then
                        pcall(function() conn:Disconnect() end)
                    end
                end
                quantity_connections = {}
                if position_lock_connection then
                    pcall(function() position_lock_connection:Disconnect() end)
                    position_lock_connection = nil
                end
                if temp_connection then
                    pcall(function() temp_connection:Disconnect() end)
                    temp_connection = nil
                end


                for brick, _ in pairs(affected_bricks) do
                    if brick and brick.Parent then
                        brick.CanTouch = true
                    end
                end

                restore_bot_state()

                if not test_mode then
                    for _, connection in next, getconnections(plr.Idled) do
                        connection:Enable()
                    end
                end

                if not test_mode and not mem:HasItem("botstarted") then
                    trinket_bot.path_running = false
                    library:Notify("Bot stopped")
                    return
                end

                if not test_mode then
                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                    if stay_in_server then
                        library:Notify("Path completed! Waiting at current position...")

                        local run_number = (mem:HasItem("stay_in_server_runs") and tonumber(mem:GetItem("stay_in_server_runs")) or 0) + 1
                        mem:SetItem("stay_in_server_runs", tostring(run_number))

                        local serverName, serverRegion = get_server_info()
                        local elapsed_time = os.clock() - trinket_bot.session_start_time
                        local hours = math.floor(elapsed_time / 3600)
                        local minutes = math.floor((elapsed_time % 3600) / 60)
                        local seconds = math.floor(elapsed_time % 60)

                        local items_text = ""
                        if trinket_bot.session_loot and next(trinket_bot.session_loot) then
                            local items = {}
                            for item_name, count in pairs(trinket_bot.session_loot) do
                                table.insert(items, {name = item_name, count = count})
                            end
                            table.sort(items, function(a, b) return a.count > b.count end)
                            for _, item in ipairs(items) do
                                items_text = items_text .. string.format("%dx %s\n", item.count, item.name)
                            end
                        else
                            items_text = "No items collected"
                        end

                        local player_count = #plrs:GetPlayers()
                        local footer_text
                        if cheat_client.config.webhook_show_username ~= false then
                            footer_text = string.format("Players: %d/23 | %s | Job: %s", player_count, plr.Name, game.JobId)
                        else
                            footer_text = string.format("Players: %d/23 | Job: %s", player_count, game.JobId)
                        end

                        local description = string.format(
                            "**Server:** `%s (%s)`\n**Inventory Value:** %d\n**Session:** %dh %dm %ds",
                            serverName ~= "" and serverName or "Unknown",
                            serverRegion ~= "" and serverRegion or "Unknown",
                            get_inventory_value(),
                            hours, minutes, seconds
                        )

                        local embed = {
                            title = string.format("Stay In Server - Run #%d", run_number),
                            description = description,
                            color = 0x5865F2,
                            fields = {
                                {
                                    name = "Items Collected",
                                    value = string.format("```\n%s```", items_text),
                                    inline = false
                                }
                            },
                            footer = {
                                text = footer_text
                            },
                            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                        }

                        if cheat_client.config.webhook and cheat_client.config.webhook ~= "" then
                            task.spawn(function()
                                pcall(function()
                                    HXD_SEND_WEBHOOK(cheat_client.config.webhook, {
                                        username = cheat_client.config.webhook_username or "bladee",
                                        embeds = {embed}
                                    })
                                end)
                            end)
                        end

                        trinket_bot.session_loot = {}
                        trinket_bot.session_start_time = os.clock()
                        visited_positions = {}
                        collected_trinket_ids = {}
                        trinket_bot.pending_pickup_ids = {}
                        pending_pickup_ids = trinket_bot.pending_pickup_ids

                        local wait_time_minutes = Options.TimeBetweenLooting and Options.TimeBetweenLooting.Value or 5
                        local wait_time_seconds = wait_time_minutes * 60

                        library:Notify(string.format("Waiting %d minutes before restarting path...", wait_time_minutes))

                        for i = 1, wait_time_seconds do
                            if not trinket_bot.path_running or not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                                library:Notify("Bot stopped during wait period")
                                return
                            end
                            task.wait(1)
                        end

                        if not trinket_bot.path_running or not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                            library:Notify("Bot stopped before path restart")
                            return
                        end

                        library:Notify("Restarting path...")
                        task.wait(1)
                        trinket_bot.path_running = false
                        ExecutePath(false)
                    else
                        library:Notify("Path completed! Serverhopping...")
                        task.wait(0.5)
                        if not critical_serverhop_sent then
                            TrinketBotServerhop("Server farmed, serverhopping")
                        else
                            TrinketBotServerhop("Server farmed after critical event, serverhopping")
                        end
                        trinket_bot.path_running = false
                    end
                else
                    trinket_bot.path_running = false
                    library:Notify("Test path completed!")

                    local serverName, serverRegion = get_server_info()
                    local elapsed_time = os.clock() - trinket_bot.session_start_time
                    local hours = math.floor(elapsed_time / 3600)
                    local minutes = math.floor((elapsed_time % 3600) / 60)
                    local seconds = math.floor(elapsed_time % 60)

                    local items_text = ""
                    if trinket_bot.session_loot and next(trinket_bot.session_loot) then
                        local items = {}
                        for item_name, count in pairs(trinket_bot.session_loot) do
                            table.insert(items, {name = item_name, count = count})
                        end
                        table.sort(items, function(a, b) return a.count > b.count end)
                        for _, item in ipairs(items) do
                            items_text = items_text .. string.format("%dx %s\n", item.count, item.name)
                        end
                    else
                        items_text = "No items collected"
                    end

                    local player_count = #plrs:GetPlayers()
                    local footer_text
                    if cheat_client.config.webhook_show_username ~= false then
                        footer_text = string.format("Players: %d/23 | %s | Job: %s", player_count, plr.Name, game.JobId)
                    else
                        footer_text = string.format("Players: %d/23 | Job: %s", player_count, game.JobId)
                    end

                    local description = string.format(
                        "**Server:** `%s (%s)`\n**Inventory Value:** %d\n**Session:** %dh %dm %ds",
                        serverName ~= "" and serverName or "Unknown",
                        serverRegion ~= "" and serverRegion or "Unknown",
                        get_inventory_value(),
                        hours, minutes, seconds
                    )

                    local embed = {
                        title = "Test Run Completed",
                        description = description,
                        color = 0x00FF00,
                        fields = {
                            {
                                name = "Items Collected",
                                value = string.format("```\n%s```", items_text),
                                inline = false
                            }
                        },
                        footer = {
                            text = footer_text
                        },
                        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                    }

                    if cheat_client.config.webhook and cheat_client.config.webhook ~= "" then
                        task.spawn(function()
                            pcall(function()
                                HXD_SEND_WEBHOOK(cheat_client.config.webhook, {
                                    username = cheat_client.config.webhook_username or "bladee",
                                    embeds = {embed}
                                })
                            end)
                        end)
                    end
                end
            end

            local group_trinket_bot = Tabs.Botting:AddLeftGroupbox("Trinket Bot")

            group_trinket_bot:AddInput("PointWaitTime", {
                Default = "0",
                Numeric = true,
                Finished = false,
                Text = "Point Wait Time (seconds)",
                Tooltip = "Time to wait at each new point (0 = no wait)",
                Placeholder = "0"
            })

            group_trinket_bot:AddButton({
                Text = "Create Point",
                Func = function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        library:Notify("Character not found!")
                        return
                    end

                    local position = plr.Character.HumanoidRootPart.Position
                    local wait_time = tonumber(Options.PointWaitTime and Options.PointWaitTime.Value or "0") or 0
                    table.insert(trinket_bot.path_points, {
                        position = position,
                        wait_for_trinket = false,
                        wait_time = wait_time
                    })

                    if wait_time > 0 then
                        library:Notify(string.format("Created point %d (wait: %ds)", #trinket_bot.path_points, wait_time))
                    else
                        library:Notify(string.format("Created point %d at current position", #trinket_bot.path_points))
                    end
                    update_visualizations()
                end
            })

            group_trinket_bot:AddLabel("Create Point Keybind"):AddKeyPicker("CreatePointKeybind", {
                Default = "None",
                Text = "Create Point",
                Mode = "Press",
                Callback = function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        library:Notify("Character not found!")
                        return
                    end

                    local position = plr.Character.HumanoidRootPart.Position
                    local wait_time = tonumber(Options.PointWaitTime and Options.PointWaitTime.Value or "0") or 0
                    table.insert(trinket_bot.path_points, {
                        position = position,
                        wait_for_trinket = false,
                        wait_time = wait_time
                    })

                    if wait_time > 0 then
                        library:Notify(string.format("Created point %d (wait: %ds)", #trinket_bot.path_points, wait_time))
                    else
                        library:Notify(string.format("Created point %d at current position", #trinket_bot.path_points))
                    end
                    update_visualizations()
                end
            })

            group_trinket_bot:AddButton({
                Text = "Undo Point",
                Func = function()
                    if #trinket_bot.path_points == 0 then
                        library:Notify("No points to undo!")
                        return
                    end

                    table.remove(trinket_bot.path_points)
                    library:Notify(string.format("Removed last point. %d points remaining", #trinket_bot.path_points))
                    update_visualizations()
                end
            })

            group_trinket_bot:AddButton({
                Text = "Set Wait For Trinket",
                Func = function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        library:Notify("Character not found!")
                        return
                    end

                    local position = plr.Character.HumanoidRootPart.Position
                    local wait_time = tonumber(Options.PointWaitTime and Options.PointWaitTime.Value or "0") or 0
                    table.insert(trinket_bot.path_points, {
                        position = position,
                        wait_for_trinket = true,
                        wait_time = wait_time
                    })

                    if wait_time > 0 then
                        library:Notify(string.format("Created wait point %d (wait: %ds)", #trinket_bot.path_points, wait_time))
                    else
                        library:Notify(string.format("Created wait point %d at current position", #trinket_bot.path_points))
                    end
                    update_visualizations()
                end
            })

            group_trinket_bot:AddButton({
                Text = "Clear Points",
                DoubleClick = true,
                Func = function()
                    trinket_bot.path_points = {}
                    library:Notify("Cleared all points")
                    if update_visualizations then
                        update_visualizations()
                    end
                end
            })

            group_trinket_bot:AddDivider()

            group_trinket_bot:AddInput("GateLocation", {
                Default = "",
                Numeric = false,
                Finished = false,
                Text = "Gate Location",
                Tooltip = "Enter gate destination (e.g., 'Tundra 7', 'Desert 4')",
                Placeholder = "e.g. Tundra 7"
            })

            group_trinket_bot:AddButton({
                Text = "Add Gate",
                Func = function()
                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        library:Notify("Character not found!")
                        return
                    end

                    local gate_location = Options.GateLocation and Options.GateLocation.Value or ""
                    if gate_location == "" then
                        library:Notify("Please enter a gate location!")
                        return
                    end

                    local position = plr.Character.HumanoidRootPart.Position
                    table.insert(trinket_bot.path_points, {
                        position = position,
                        wait_for_trinket = false,
                        wait_time = 0,
                        is_gate_point = true,
                        gate_location = gate_location
                    })

                    library:Notify(string.format("Added gate point: %s (point #%d)", gate_location, #trinket_bot.path_points))
                    update_visualizations()
                end
            })

            group_trinket_bot:AddButton({
                Text = "Execute Gate (test)",
                Func = function()
                    local gate_location = Options.GateLocation and Options.GateLocation.Value or ""
                    if gate_location == "" then
                        library:Notify("Please enter a gate location!")
                        return
                    end

                    library:Notify(string.format("Attempting to gate to %s...", gate_location))
                    task.spawn(function()
                        local success = Gate(gate_location)
                        if success then
                            library:Notify(string.format("Successfully gated to %s!", gate_location))
                        else
                            library:Notify(string.format("Failed to gate to %s", gate_location))
                        end
                    end)
                end
            })

            group_trinket_bot:AddDivider()

            group_trinket_bot:AddToggle("VisualizePoints", {
                Text = "Visualize Points",
                Default = false,
                Callback = function(value)
                    trinket_bot.visualize_enabled = value
                    update_visualizations()
                end
            })

            group_trinket_bot:AddDivider()

            group_trinket_bot:AddToggle("SkipIllusionist", {
                Text = "Skip Illusionist Servers",
                Default = false
            })

            group_trinket_bot:AddDropdown("PickupMythicsArtifacts", {
                Text = "Pick up Mythics/Artifacts",
                Values = {
                    "Rift Gem", "Mysterious Artifact", "Phoenix Flower", "Azael Horn",
                    "Amulet of the White King", "Lannis Amulet", "Phoenix Down", "Night Stone", "Howler Friend"
                },
                Default = {
                    "Rift Gem", "Mysterious Artifact", "Phoenix Flower", "Azael Horn",
                    "Amulet of the White King", "Lannis Amulet", "Phoenix Down", "Night Stone", "Howler Friend"
                },
                Multi = true
            })

            group_trinket_bot:AddToggle("PickupScrolls", {
                Text = "Pick up Scrolls",
                Default = false
            })

            group_trinket_bot:AddToggle("PickupIceEssence", {
                Text = "Pick up Ice Essence",
                Default = false
            })

            group_trinket_bot:AddToggle("PickupEventItems", {
                Text = "Pick up Event Items",
                Default = false
            })

            group_trinket_bot:AddToggle("PickupTrinkets", {
                Text = "Pick up Common Trinkets",
                Default = false
            })

            group_trinket_bot:AddDivider()

            group_trinket_bot:AddToggle("KickOnTrinket", {
                Text = "Kick on Trinket Pickup",
                Default = false,
                Tooltip = "Kicks and webhooks when selected trinket is picked up"
            })

            group_trinket_bot:AddDropdown("KickTrinketList", {
                Text = "Trinkets to Kick On",
                Values = {
                    "Rift Gem", "Mysterious Artifact", "Phoenix Flower", "Azael Horn",
                    "Amulet of the White King", "Lannis's Amulet", "Phoenix Down", "Night Stone", "Howler Friend",
                    "???", "Scroll", "Diamond", "Emerald", "Ruby", "Sapphire", "Ice Essence", "Bound Book",
                    "Idol of the Forgotten", "Old Ring", "Ring", "Goblet", "Old Amulet", "Amulet", "Opal"
                },
                Multi = true,
                Default = {},
                Compact = true
            })

            group_trinket_bot:AddDivider()

            group_trinket_bot:AddDropdown("EmergencyServerhopConditions", {
                Text = "Emergency Serverhop Conditions",
                Tooltip = "Select items that trigger instant serverhop when equipped by another player (no emergency gate)",
                Values = {"Perflora", "Pebble", "Celeritas", "Opal Shard", "Fimbulvetr", "Manus Dei"},
                Multi = true,
                Default = {"Perflora", "Pebble", "Celeritas"},
                Compact = true
            })

            group_trinket_bot:AddToggle("DisableGPURendering", {
                Text = "Disable GPU Rendering",
                Default = false,
                Tooltip = "Disables 3D rendering when window loses focus to save CPU/GPU resources",
                Callback = function(value)
                    if value then
                        if not cpu.status.active then
                            cpu.status.active = true

                            if shared.focusConnection then
                                shared.focusConnection:Disconnect()
                            end

                            shared.focusConnection = utility:Connection(uis.WindowFocused, function()
                                if not cpu.status.active then return end
                                cpu.status.focused = true
                                setfpscap(25)
                                cpu.services.ugs.MasterVolume = cpu.services.ms
                                settings().Rendering.QualityLevel = cpu.services.ql
                                cpu.services.rs:Set3dRenderingEnabled(true)
                            end)

                            if shared.unfocusConnection then
                                shared.unfocusConnection:Disconnect()
                            end

                            shared.unfocusConnection = utility:Connection(uis.WindowFocusReleased, function()
                                if not cpu.status.active then return end
                                cpu.status.focused = false
                                setfpscap(25)
                                settings().Rendering.QualityLevel = 1
                                cpu.services.rs:Set3dRenderingEnabled(false)
                            end)
                        end
                    else
                        cpu.status.active = false
                        setfpscap(240)
                        settings().Rendering.QualityLevel = cpu.services.ql
                        cpu.services.rs:Set3dRenderingEnabled(true)

                        if shared.focusConnection then
                            shared.focusConnection:Disconnect()
                            shared.focusConnection = nil
                        end

                        if shared.unfocusConnection then
                            shared.unfocusConnection:Disconnect()
                            shared.unfocusConnection = nil
                        end
                    end
                end
            })

            group_trinket_bot:AddToggle("JoinOldestServer", {
                Text = "Join Oldest Server",
                Default = false,
                Tooltip = "Always join the oldest available server when serverhopping"
            })

            group_trinket_bot:AddToggle("AutoPopPDs", {
                Text = "Auto Pop Phoenix Downs",
                Default = false
            })

            group_trinket_bot:AddLabel("Auto Drop Items")
            group_trinket_bot:AddDropdown("AutoDropItems", {
                Text = "Auto Drop",
                Values = {
                    "Howler Friend",
                    "Ice Essence",
                    "Night Stone",
                    "Lannis's Amulet",
                    "Amulet of the White King",
                    "Phoenix Down",
                    "Scroll of Trahere",
                    "Scroll of Telorum",
                    "Scroll of Sraunus"
                },
                Multi = true,
                Default = 1,
                Tooltip = "Select items to automatically drop during botting"
            })

            group_trinket_bot:AddSlider("ProximityCheck", {
                Text = "Proximity Check (studs)",
                Default = 0,
                Min = 0,
                Max = 1000,
                Rounding = 0,
                Compact = true,
                Tooltip = "If a player is within X studs, wait 5s then serverhop (0 = disabled)"
            })

            group_trinket_bot:AddSlider("CriticalDistance", {
                Text = "Critical Distance (studs)",
                Default = 60,
                Min = 0,
                Max = 1000,
                Rounding = 0,
                Compact = true,
                Tooltip = "Bot will instantly serverhop if a player is within this range (bypasses all other checks, 0 = disabled)"
            })

            group_trinket_bot:AddSlider("MinPlayerCount", {
                Text = "Min Player Count",
                Default = 0,
                Min = 0,
                Max = 23,
                Rounding = 0,
                Compact = true
            })

            group_trinket_bot:AddSlider("TrinketBotSpeed", {
                Text = "Speed",
                Default = 100,
                Min = 0,
                Max = 300,
                Rounding = 0
            })

			group_trinket_bot:AddSlider("TrinketBotPing", {
				Text = "Hop above ping",
				Default = 500,
				Min = 50,
				Max = 500,
				Rounding = 0
			})

            local group_trinket_config = Tabs.Botting:AddRightGroupbox("Trinket Bot Config")
            local current_path_label
            local function update_path_label(path_name)
                trinket_bot.current_path_name = path_name or ""
                if current_path_label and current_path_label.Text then
                    if path_name and path_name ~= "" then
                        current_path_label:SetText("Currently Editing: " .. path_name)
                    else
                        current_path_label:SetText("Currently Editing: None")
                    end
                end
            end

            local function get_saved_paths()
                if not listfiles or not isfolder then
                    return {}
                end

                local folder_path = "HYDROXIDE/trinket_paths"

                if not isfolder(folder_path) then
                    if makefolder then
                        makefolder(folder_path)
                    end
                    return {}
                end

                local files = listfiles(folder_path)
                local path_names = {}

                for _, file_path in ipairs(files) do
                    local file_name = file_path:match("([^/\\]+)%.json$")
                    if file_name then
                        table.insert(path_names, file_name)
                    end
                end

                return path_names
            end

            local function apply_settings(settings)
                if not settings then return end
                if Toggles.SkipIllusionist then Toggles.SkipIllusionist:SetValue(settings.skip_illusionist or false) end
                if Toggles.PickupScrolls then Toggles.PickupScrolls:SetValue(settings.pickup_scrolls or false) end
                if Toggles.PickupIceEssence then Toggles.PickupIceEssence:SetValue(settings.pickup_ice_essence or false) end
                if Options.PickupMythicsArtifacts then
                    local val = settings.pickup_mythics_artifacts
                    if type(val) == "boolean" or val == nil then
                        val = val and {
                            ["Rift Gem"] = true, ["Mysterious Artifact"] = true, ["Phoenix Flower"] = true, ["Azael Horn"] = true,
                            ["Amulet of the White King"] = true, ["Lannis Amulet"] = true, ["Phoenix Down"] = true, ["Night Stone"] = true, ["Howler Friend"] = true
                        } or {}
                    end
                    if settings.pickup_phoenix_down then
                        val["Phoenix Down"] = true
                        val["Phoenix Flower"] = true
                    end
                    if settings.pickup_azael_horn then
                        val["Azael Horn"] = true
                    end
                    Options.PickupMythicsArtifacts:SetValue(val)
                end
                if Toggles.PickupEventItems then Toggles.PickupEventItems:SetValue(settings.pickup_event_items or false) end
                if Toggles.PickupTrinkets then Toggles.PickupTrinkets:SetValue(settings.pickup_trinkets or false) end
                if Toggles.DisableGPURendering then Toggles.DisableGPURendering:SetValue(settings.disable_gpu_rendering or false) end
                if Options.EmergencyServerhopConditions then Options.EmergencyServerhopConditions:SetValue(settings.emergency_serverhop_conditions or {}) end
                if Toggles.JoinOldestServer then Toggles.JoinOldestServer:SetValue(settings.join_oldest_server or false) end
                if Toggles.AutoPopPDs then Toggles.AutoPopPDs:SetValue(settings.auto_pop_pds or false) end
                if Options.AutoDropItems then Options.AutoDropItems:SetValue(settings.auto_drop_items or {}) end
                if Toggles.KickOnTrinket then Toggles.KickOnTrinket:SetValue(settings.kick_on_trinket or false) end
                if Options.KickTrinketList then Options.KickTrinketList:SetValue(settings.kick_trinket_list or {}) end
                if Toggles.StayInServer then Toggles.StayInServer:SetValue(settings.stay_in_server or false) end
                if Toggles.ReequipGateInLoop then Toggles.ReequipGateInLoop:SetValue(settings.reequip_gate_in_loop == nil and true or settings.reequip_gate_in_loop) end
                if Options.TimeBetweenLooting then Options.TimeBetweenLooting:SetValue(settings.time_between_looting or 5) end
                if Options.ProximityCheck then Options.ProximityCheck:SetValue(settings.proximity_check or 0) end
                if Options.CriticalDistance then Options.CriticalDistance:SetValue(settings.critical_distance or 60) end
                if Options.MinPlayerCount then Options.MinPlayerCount:SetValue(settings.min_player_count or 0) end
                if Options.TrinketBotSpeed then Options.TrinketBotSpeed:SetValue(settings.speed or 100) end
				if Options.TrinketBotPing then Options.TrinketBotPing:SetValue(settings.maxPing or 500) end
                if Toggles.show_in_artifact_stream then Toggles.show_in_artifact_stream:SetValue(settings.show_in_artifact_stream or false) end

                if mem:HasItem("shared_settings") then
                    local httpService = Services.HttpService
                    local success, shared_settings = pcall(function()
                        return httpService:JSONDecode(mem:GetItem("shared_settings"))
                    end)
                    if success and shared_settings then
                        if shared_settings.webhook then
                            cheat_client.config.webhook = shared_settings.webhook
                            if Options.webhook_url then
                                Options.webhook_url:SetValue(shared_settings.webhook)
                            end
                        end
                        if shared_settings.webhook_username then
                            cheat_client.config.webhook_username = shared_settings.webhook_username
                            if Options.webhook_username then
                                Options.webhook_username:SetValue(shared_settings.webhook_username)
                            end
                        end
                        if shared_settings.show_in_artifact_stream ~= nil then
                            cheat_client.config.show_in_artifact_stream = shared_settings.show_in_artifact_stream
                            if Toggles.show_in_artifact_stream then
                                Toggles.show_in_artifact_stream:SetValue(shared_settings.show_in_artifact_stream)
                            end
                        end
                    end
                end
            end

            local function load_path_by_name(path_name)
                if not path_name or path_name == "" then
                    library:Notify("Please select a path!")
                    return false
                end

                if not readfile or not isfile then
                    library:Notify("readfile/isfile not supported!")
                    return false
                end

                local file_path = "HYDROXIDE/trinket_paths/" .. path_name .. ".json"
                if not isfile(file_path) then
                    library:Notify(string.format("Path '%s' not found!", path_name))
                    return false
                end

                local httpService = Services.HttpService
                local success, save_data = pcall(function()
                    local json = readfile(file_path)
                    return httpService:JSONDecode(json)
                end)

                if success and save_data and save_data.points and #save_data.points > 0 then
                    trinket_bot.path_points = {}
                    for i, point_data in ipairs(save_data.points) do
                        table.insert(trinket_bot.path_points, {
                            position = Vector3.new(point_data.x, point_data.y, point_data.z),
                            wait_for_trinket = point_data.wait_for_trinket or false,
                            wait_time = point_data.wait_time or 0,
                            is_gate_point = point_data.is_gate_point or false,
                            gate_location = point_data.gate_location
                        })
                    end

                    apply_settings(save_data.settings)

                    library:Notify(string.format("Loaded path '%s' with %d points", path_name, #trinket_bot.path_points))
                    update_path_label(path_name)

                    if Options.PathName then
                        Options.PathName:SetValue(path_name)
                    end

                    if Toggles.VisualizePoints and Toggles.VisualizePoints.Value then
                        trinket_bot.visualize_enabled = true
                        update_visualizations()
                    end
                    return true
                else
                    library:Notify("Failed to load path!")
                    trinket_bot.path_points = {}
                    return false
                end
            end

            task.spawn(function()
                if mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                    task.wait(2)

                    trinket_bot.path_running = false

                    local should_skip_illusionist = false
					local maxPing = 500
                    if mem:HasItem("trinket_bot_settings") then
                        local httpService = Services.HttpService
                        local success_load, loaded_settings = pcall(function()
                            return httpService:JSONDecode(mem:GetItem("trinket_bot_settings"))
                        end)
                        if success_load and loaded_settings then
                            apply_settings(loaded_settings)
                            should_skip_illusionist = loaded_settings.skip_illusionist or false
							maxPing = loaded_settings.maxPing or 500 --or kinda useless since already defined as 500
                            --print(loaded_settings.maxPing, loaded_settings.skip_illusionist)
                        else
                            warn("Couldn't load trinket bot settings, ", tostring(loaded_settings))
                        end
                    end

                    
                    --print(Options.TrinketBotPing.Value, Toggles.SkipIllusionist.Value)

                    for _, other_player in next, plrs:GetPlayers() do
                        if other_player ~= plr and is_moderator(other_player) then
                            library:Notify("Moderator in server! Serverhopping...")
                            task.wait(0.5)
                            TrinketBotServerhop(string.format("MODERATOR IN SERVER; %s - Serverhopping before spawn", other_player.Name))
                            return
                        end
                    end

                    if should_skip_illusionist then
                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and has_observe(other_player) then
                                library:Notify("Illusionist in server! Serverhopping...")
                                task.wait(0.5)
                                TrinketBotServerhop(string.format("ILLUSIONIST IN SERVER; %s - Serverhopping before spawn", other_player.Name))
                                return
                            end
                        end
                    end

                    do
						local pingValue = Services.Stats.Network.ServerStatsItem["Data Ping"]
						local pingCheck = 0
						local timePing = tick()

						repeat
							if pingValue:GetValue() > maxPing then
								pingCheck -= 1
							else
								pingCheck += 1
							end

							task.wait(.5)
						until (pingCheck >= 5) or (pingCheck <= -10) or (tick()-timePing) > 10

						if pingCheck < 5 then
							library:Notify("Can't get good ping! Serverhopping...")
							task.wait(0.5)
							TrinketBotServerhop("Bad ping - Serverhopping before spawn")
							return
						end
					end

                    local success = pcall(function()
                        plr.PlayerGui:WaitForChild("StartMenu", 30)
                    end)

                    if success and plr.PlayerGui:FindFirstChild("StartMenu") then
                        task.wait(1)

                        pcall(function()
                            if plr.PlayerGui.StartMenu:FindFirstChild("Choices") and
                               plr.PlayerGui.StartMenu.Choices:FindFirstChild("Play") then
                                
                                firesignal(plr.PlayerGui.StartMenu.Choices.Play.MouseButton1Click)
                                replicatesignal(plr.PlayerGui.StartMenu.Choices.Play.MouseButton1Click)
                            end
                        end)

                        repeat task.wait(0.25) until plr.Character
                        repeat task.wait(0.25) until plr.Character:FindFirstChild("HumanoidRootPart")
                        task.wait(1)

                        local auto_start_death_connection
                        local character = plr.Character
                        if character then
                            local humanoid = character:FindFirstChildOfClass("Humanoid")
                            if humanoid then
                                auto_start_death_connection = utility:Connection(humanoid.Died, function()
                                    if auto_start_death_connection then
                                        pcall(function() auto_start_death_connection:Disconnect() end)
                                        auto_start_death_connection = nil
                                    end

                                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                                    if stay_in_server then
                                        pcall(function() library:Notify("Died during auto-start (stay in server mode)") end)
                                        pcall(function() utility:plain_webhook("@here Bot died during auto-start (stay in server mode)") end)
                                    else
                                        pcall(function() library:Notify("Died during auto-start - kicking") end)
                                        pcall(function() utility:plain_webhook("@everyone Bot died during auto-start - kicking") end)
                                        task.wait(0.3)
                                        plr:Kick("Bot died during auto-start")
                                    end
                                end)
                            else
                                utility:plain_webhook("@everyone CRITICAL: Humanoid not found during auto-start - kicking for safety")
                                library:Notify("CRITICAL: Humanoid not found - kicking")
                                task.wait(0.5)
                                plr:Kick("Humanoid not found during auto-start")
                                return
                            end
                        else
                            utility:plain_webhook("@everyone CRITICAL: Character lost during auto-start - kicking for safety")
                            library:Notify("CRITICAL: Character lost - kicking")
                            task.wait(0.5)
                            plr:Kick("Character lost during auto-start")
                            return
                        end

                        local saved_path = mem:GetItem("trinket_bot_path")
                        if not saved_path or saved_path == "" then
                            if auto_start_death_connection then
                                pcall(function() auto_start_death_connection:Disconnect() end)
                                auto_start_death_connection = nil
                            end
                            utility:plain_webhook("@everyone CRITICAL: No saved path found during auto-start (trinket_bot_path empty) - kicking for safety")
                            library:Notify("CRITICAL: No saved path found - kicking")
                            mem:RemoveItem("botstarted")
                            task.wait(0.5)
                            plr:Kick("No saved path found during auto-start")
                            return
                        end

                        local load_success = load_path_by_name(saved_path)
                        task.wait(1)

                        if not load_success or #trinket_bot.path_points == 0 then
                            if auto_start_death_connection then
                                pcall(function() auto_start_death_connection:Disconnect() end)
                                auto_start_death_connection = nil
                            end
                            utility:plain_webhook(string.format("FAILED TO LOAD PATH: %s (load_success=%s, points=%d) - Kicking", saved_path, tostring(load_success), #trinket_bot.path_points))
                            library:Notify("Path failed to load! Kicking...")
                            mem:RemoveItem("botstarted")
                            task.wait(1)
                            plr:Kick(string.format("Path failed to load: %s", saved_path))
                            return
                        end


                        local saved_position = nil
                        if mem:HasItem("lastPlayerPosition") then
                            local pos_str = mem:GetItem("lastPlayerPosition")
                            local coords = string.split(pos_str, ",")
                            if #coords == 3 then
                                saved_position = Vector3.new(tonumber(coords[1]), tonumber(coords[2]), tonumber(coords[3]))
                                library:Notify(string.format("Retrieved saved position: %.1f, %.1f, %.1f", saved_position.X, saved_position.Y, saved_position.Z))
                            end
                        end

                        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            local root = plr.Character.HumanoidRootPart
                            local first_point = trinket_bot.path_points[1] and trinket_bot.path_points[1].position

                            if first_point and typeof(first_point) == "Vector3" then
                                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                                if not stay_in_server then
                                    local distance_to_first = (root.Position - first_point).Magnitude

                                    if distance_to_first >= 20 then
                                        local reference_position = saved_position or root.Position
                                        local closest_point_index = 1
                                        local closest_distance = (reference_position - first_point).Magnitude

                                        for idx, path_point in ipairs(trinket_bot.path_points) do
                                            local dist = (reference_position - path_point.position).Magnitude
                                            if dist < closest_distance then
                                                closest_distance = dist
                                                closest_point_index = idx
                                            end
                                        end

                                        if closest_distance < 2000 then
                                            if closest_point_index > 1 then
                                                local path_has_gates = false
                                                for _, check_point in ipairs(trinket_bot.path_points) do
                                                    if check_point.is_gate_point then
                                                        path_has_gates = true
                                                        break
                                                    end
                                                end

                                                if path_has_gates and saved_position then
                                                    library:Notify(string.format("Resuming after serverhop - continuing from saved position (closest point %d)", closest_point_index))
                                                    task.wait(1)

                                                    local proximity_check_distance = Options.ProximityCheck and Options.ProximityCheck.Value or 0
                                                    if proximity_check_distance > 0 and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                                        local char_pos = plr.Character.HumanoidRootPart.Position

                                                        for _, other_player in next, plrs:GetPlayers() do
                                                            if other_player ~= plr and other_player.Character and other_player.Character:FindFirstChild("HumanoidRootPart") then
                                                                local distance = (other_player.Character.HumanoidRootPart.Position - char_pos).Magnitude

                                                                if distance <= proximity_check_distance then
                                                                    library:Notify(string.format("Player %s within %d studs after resume - serverhopping", other_player.Name, math.floor(distance)))
                                                                    SafeServerhop(string.format("Player %s within %d studs after resume", other_player.Name, math.floor(proximity_check_distance)))
                                                                    return
                                                                end
                                                            end
                                                        end
                                                    end

                                                    local character = plr.Character
                                                    local forcefield_removed = false
                                                    local teleport_platform = nil

                                                    if character and FindFirstChild(character, "HumanoidRootPart") then
                                                        teleport_platform = Instance.new("Part")
                                                        teleport_platform.Size = Vector3.new(7, 1, 7)
                                                        teleport_platform.Position = saved_position + Vector3.new(0, -3, -18)
                                                        teleport_platform.Anchored = true
                                                        teleport_platform.CanCollide = true
                                                        teleport_platform.Transparency = 1
                                                        teleport_platform.Parent = workspace

                                                        trinket_bot.path_running = true
                                                        SmoothTeleport(teleport_platform.Position + Vector3.new(0, 4, 0))
                                                        task.wait(1.5)

                                                        if character and not FindFirstChildOfClass(character, "ForceField") then
                                                            forcefield_removed = true
                                                            library:Notify("ForceField removed via SmoothTeleport at saved position")
                                                        end

                                                        if teleport_platform then
                                                            teleport_platform:Destroy()
                                                            teleport_platform = nil
                                                        end
                                                    end

                                                    if forcefield_removed then
                                                        library:Notify(string.format("Continuing path from point %d", closest_point_index))

                                                        local original_path = trinket_bot.path_points
                                                        local original_point_1_pos = original_path[1].position
                                                        local temp_path = {}

                                                        for i = closest_point_index, #original_path do
                                                            table.insert(temp_path, original_path[i])
                                                        end

                                                        for i = 1, closest_point_index - 1 do
                                                            table.insert(temp_path, original_path[i])
                                                        end

                                                        trinket_bot.path_points = temp_path
                                                        trinket_bot.original_point_1_position = original_point_1_pos

                                                        trinket_bot.skip_distance_check = true

                                                        trinket_bot.path_running = false

                                                        library:Notify(string.format("Resuming path with %d points (starting from point %d)", #temp_path, closest_point_index))
                                                        task.wait(0.5)

                                                        if auto_start_death_connection then
                                                            pcall(function() auto_start_death_connection:Disconnect() end)
                                                            auto_start_death_connection = nil
                                                        end

                                                        ExecutePath(false)
                                                        return
                                                    else
                                                        library:Notify("Could not remove ForceField at saved position - serverhopping")
                                                        trinket_bot.path_running = false
                                                        TrinketBotServerhop("Failed to remove ForceField for resume at saved position")
                                                        return
                                                    end
                                                elseif path_has_gates then
                                                    local last_gate_point = nil
                                                    local last_gate_index = nil
                                                    for i = #trinket_bot.path_points, 1, -1 do
                                                        if trinket_bot.path_points[i].is_gate_point then
                                                            last_gate_point = trinket_bot.path_points[i]
                                                            last_gate_index = i
                                                            break
                                                        end
                                                    end

                                                    if last_gate_point then
                                                        library:Notify(string.format("Resuming after serverhop (no saved position) - gating to last gate point %d", last_gate_index))
                                                        task.wait(1)

                                                        local proximity_check_distance = Options.ProximityCheck and Options.ProximityCheck.Value or 0
                                                        if proximity_check_distance > 0 and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                                            local char_pos = plr.Character.HumanoidRootPart.Position

                                                            for _, other_player in next, plrs:GetPlayers() do
                                                                if other_player ~= plr and other_player.Character and other_player.Character:FindFirstChild("HumanoidRootPart") then
                                                                    local distance = (other_player.Character.HumanoidRootPart.Position - char_pos).Magnitude

                                                                    if distance <= proximity_check_distance then
                                                                        library:Notify(string.format("Player %s within %d studs after resume - serverhopping", other_player.Name, math.floor(distance)))
                                                                        SafeServerhop(string.format("Player %s within %d studs after resume", other_player.Name, math.floor(proximity_check_distance)))
                                                                        return
                                                                    end
                                                                end
                                                            end
                                                        end

                                                        local character = plr.Character
                                                        local forcefield_removed = false
                                                        local teleport_platform = nil

                                                        if character and FindFirstChild(character, "HumanoidRootPart") then
                                                            local hrp = character.HumanoidRootPart
                                                            local start_pos = hrp.Position

                                                            teleport_platform = Instance.new("Part")
                                                            teleport_platform.Size = Vector3.new(7, 1, 7)
                                                            teleport_platform.Position = start_pos + Vector3.new(0, -3, 18)
                                                            teleport_platform.Anchored = true
                                                            teleport_platform.CanCollide = true
                                                            teleport_platform.Transparency = 1
                                                            teleport_platform.Parent = workspace

                                                            trinket_bot.path_running = true
                                                            SmoothTeleport(teleport_platform.Position + Vector3.new(0, 4, 0))
                                                            task.wait(1.5)

                                                            if character and not FindFirstChildOfClass(character, "ForceField") then
                                                                forcefield_removed = true
                                                                library:Notify("ForceField removed via SmoothTeleport")
                                                            end

                                                            if teleport_platform then
                                                                teleport_platform:Destroy()
                                                                teleport_platform = nil
                                                            end
                                                        end

                                                        if forcefield_removed then
                                                            library:Notify("ForceField removed - gating to last gate point")

                                                            local gate_success = Gate(last_gate_point.gate_location)

                                                            if gate_success then
                                                                library:Notify(string.format("Successfully gated to last gate point %d - continuing to end then serverhopping", last_gate_index))

                                                                local original_path = trinket_bot.path_points
                                                                local temp_path = {}

                                                                for i = last_gate_index + 1, #original_path do
                                                                    table.insert(temp_path, original_path[i])
                                                                end

                                                                trinket_bot.path_points = temp_path

                                                                if #temp_path == 0 then
                                                                    library:Notify("Last gate point was final destination - serverhopping")
                                                                    trinket_bot.path_running = false
                                                                    TrinketBotServerhop("Completed path after resume gate")
                                                                    return
                                                                end

                                                                first_point = temp_path[1] and temp_path[1].position

                                                                trinket_bot.skip_distance_check = true

                                                                trinket_bot.path_running = false

                                                                library:Notify(string.format("Resuming path with %d remaining points", #temp_path))
                                                                task.wait(0.5)

                                                                if auto_start_death_connection then
                                                                    pcall(function() auto_start_death_connection:Disconnect() end)
                                                                    auto_start_death_connection = nil
                                                                end

                                                                ExecutePath(false)
                                                                return
                                                            else
                                                                library:Notify("Resume gate to last point failed - serverhopping")
                                                                trinket_bot.path_running = false
                                                                TrinketBotServerhop("Resume gate failed after ForceField removal")
                                                                return
                                                            end
                                                        else
                                                            library:Notify("Could not remove ForceField - serverhopping")
                                                            trinket_bot.path_running = false
                                                            TrinketBotServerhop("Failed to remove ForceField for resume gate")
                                                            return
                                                        end
                                                    else
                                                        library:Notify("No gate points found in path - serverhopping")
                                                        TrinketBotServerhop("No gate points in path for resume")
                                                        return
                                                    end
                                                else
                                                    library:Notify(string.format("Starting from point %d (%.0f studs away), following path to point 1", closest_point_index, closest_distance))

                                                    local original_path = trinket_bot.path_points
                                                    local original_point_1_pos = original_path[1].position
                                                    local temp_path = {}

                                                    for i = closest_point_index, #original_path do
                                                        table.insert(temp_path, original_path[i])
                                                    end

                                                    for i = 1, closest_point_index - 1 do
                                                        table.insert(temp_path, original_path[i])
                                                    end

                                                    trinket_bot.path_points = temp_path
                                                    trinket_bot.original_point_1_position = original_point_1_pos
                                                end
                                            end
                                        else
                                            library:Notify(string.format("Too far from path (%.1f studs) - attempting recovery", closest_distance))

                                            if saved_position then
                                                local saved_closest_idx = 1
                                                local saved_closest_dist = (saved_position - trinket_bot.path_points[1].position).Magnitude
                                                for idx, path_point in ipairs(trinket_bot.path_points) do
                                                    local dist = (saved_position - path_point.position).Magnitude
                                                    if dist < saved_closest_dist then
                                                        saved_closest_dist = dist
                                                        saved_closest_idx = idx
                                                    end
                                                end

                                                library:Notify(string.format("Far recovery with saved position - closest point %d is %.1f studs from saved pos", saved_closest_idx, saved_closest_dist))
                                                task.wait(1)

                                                local prox_check_dist = Options.ProximityCheck and Options.ProximityCheck.Value or 0
                                                if prox_check_dist > 0 and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                                    local char_pos = plr.Character.HumanoidRootPart.Position
                                                    for _, other_player in next, plrs:GetPlayers() do
                                                        if other_player ~= plr and other_player.Character and other_player.Character:FindFirstChild("HumanoidRootPart") then
                                                            local dist = (other_player.Character.HumanoidRootPart.Position - char_pos).Magnitude
                                                            if dist <= prox_check_dist then
                                                                library:Notify(string.format("Player %s within %d studs during far recovery - serverhopping", other_player.Name, math.floor(dist)))
                                                                SafeServerhop(string.format("Player %s within %d studs during far path recovery", other_player.Name, math.floor(prox_check_dist)))
                                                                return
                                                            end
                                                        end
                                                    end
                                                end

                                                local recovery_character = plr.Character
                                                local recovery_ff_removed = false
                                                local recovery_teleport_platform = nil

                                                if recovery_character and FindFirstChild(recovery_character, "HumanoidRootPart") then
                                                    recovery_teleport_platform = Instance.new("Part")
                                                    recovery_teleport_platform.Size = Vector3.new(7, 1, 7)
                                                    recovery_teleport_platform.Position = saved_position + Vector3.new(0, -3, -18)
                                                    recovery_teleport_platform.Anchored = true
                                                    recovery_teleport_platform.CanCollide = true
                                                    recovery_teleport_platform.Transparency = 1
                                                    recovery_teleport_platform.Parent = workspace

                                                    trinket_bot.path_running = true
                                                    SmoothTeleport(recovery_teleport_platform.Position + Vector3.new(0, 4, 0))
                                                    task.wait(1.5)

                                                    if recovery_character and not FindFirstChildOfClass(recovery_character, "ForceField") then
                                                        recovery_ff_removed = true
                                                        library:Notify("ForceField removed at saved position for far recovery")
                                                    end

                                                    if recovery_teleport_platform then
                                                        recovery_teleport_platform:Destroy()
                                                        recovery_teleport_platform = nil
                                                    end
                                                end

                                                if recovery_ff_removed then
                                                    library:Notify(string.format("Continuing path from point %d after far recovery", saved_closest_idx))

                                                    local recovery_original_path = trinket_bot.path_points
                                                    local recovery_original_point_1_pos = recovery_original_path[1].position
                                                    local recovery_temp_path = {}

                                                    for i = saved_closest_idx, #recovery_original_path do
                                                        table.insert(recovery_temp_path, recovery_original_path[i])
                                                    end
                                                    for i = 1, saved_closest_idx - 1 do
                                                        table.insert(recovery_temp_path, recovery_original_path[i])
                                                    end

                                                    trinket_bot.path_points = recovery_temp_path
                                                    trinket_bot.original_point_1_position = recovery_original_point_1_pos
                                                    trinket_bot.skip_distance_check = true
                                                    trinket_bot.path_running = false

                                                    library:Notify(string.format("Resuming path with %d points after far recovery (starting from point %d)", #recovery_temp_path, saved_closest_idx))
                                                    task.wait(0.5)

                                                    if auto_start_death_connection then
                                                        pcall(function() auto_start_death_connection:Disconnect() end)
                                                        auto_start_death_connection = nil
                                                    end

                                                    ExecutePath(false)
                                                    return
                                                else
                                                    library:Notify("Could not remove ForceField at saved position - falling back to gate recovery")
                                                end
                                            end

                                            local path_has_gates_recovery = false
                                            for _, check_point in ipairs(trinket_bot.path_points) do
                                                if check_point.is_gate_point then
                                                    path_has_gates_recovery = true
                                                    break
                                                end
                                            end

                                            if path_has_gates_recovery then
                                                local recovery_gate_point = nil
                                                local recovery_gate_index = nil
                                                for idx = #trinket_bot.path_points, 1, -1 do
                                                    if trinket_bot.path_points[idx].is_gate_point then
                                                        recovery_gate_point = trinket_bot.path_points[idx]
                                                        recovery_gate_index = idx
                                                        break
                                                    end
                                                end

                                                if recovery_gate_point then
                                                    library:Notify(string.format("Far from path recovery - respawning before gating to last gate point %d", recovery_gate_index))
                                                    task.wait(1)

                                                    local prox_check_dist = Options.ProximityCheck and Options.ProximityCheck.Value or 0
                                                    if prox_check_dist > 0 and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                                        local char_pos = plr.Character.HumanoidRootPart.Position

                                                        for _, other_player in next, plrs:GetPlayers() do
                                                            if other_player ~= plr and other_player.Character and other_player.Character:FindFirstChild("HumanoidRootPart") then
                                                                local dist = (other_player.Character.HumanoidRootPart.Position - char_pos).Magnitude

                                                                if dist <= prox_check_dist then
                                                                    library:Notify(string.format("Player %s within %d studs during far recovery - serverhopping", other_player.Name, math.floor(dist)))
                                                                    SafeServerhop(string.format("Player %s within %d studs during far path recovery", other_player.Name, math.floor(prox_check_dist)))
                                                                    return
                                                                end
                                                            end
                                                        end
                                                    end

                                                    local gate_recovery_character = plr.Character
                                                    local gate_recovery_ff_removed = false
                                                    local gate_recovery_teleport_platform = nil

                                                    if gate_recovery_character and FindFirstChild(gate_recovery_character, "HumanoidRootPart") then
                                                        local hrp = gate_recovery_character.HumanoidRootPart

                                                        gate_recovery_teleport_platform = Instance.new("Part")
                                                        gate_recovery_teleport_platform.Size = Vector3.new(7, 1, 7)
                                                        gate_recovery_teleport_platform.Position = hrp.Position + Vector3.new(0, -3, 18)
                                                        gate_recovery_teleport_platform.Anchored = true
                                                        gate_recovery_teleport_platform.CanCollide = true
                                                        gate_recovery_teleport_platform.Transparency = 1
                                                        gate_recovery_teleport_platform.Parent = workspace

                                                        trinket_bot.path_running = true
                                                        SmoothTeleport(gate_recovery_teleport_platform.Position + Vector3.new(0, 4, 0))
                                                        task.wait(1.5)

                                                        if gate_recovery_character and not FindFirstChildOfClass(gate_recovery_character, "ForceField") then
                                                            gate_recovery_ff_removed = true
                                                            library:Notify("ForceField removed for far path recovery")
                                                        end

                                                        if gate_recovery_teleport_platform then
                                                            gate_recovery_teleport_platform:Destroy()
                                                            gate_recovery_teleport_platform = nil
                                                        end
                                                    end

                                                    if gate_recovery_ff_removed then
                                                        library:Notify("ForceField removed - gating to last gate point for recovery")

                                                        local recovery_gate_success = Gate(recovery_gate_point.gate_location)

                                                        if recovery_gate_success then
                                                            library:Notify(string.format("Successfully gated to last gate point %d - continuing to end then serverhopping", recovery_gate_index))

                                                            local recovery_original_path = trinket_bot.path_points
                                                            local recovery_temp_path = {}

                                                            for idx = recovery_gate_index + 1, #recovery_original_path do
                                                                table.insert(recovery_temp_path, recovery_original_path[idx])
                                                            end

                                                            trinket_bot.path_points = recovery_temp_path

                                                            if #recovery_temp_path == 0 then
                                                                library:Notify("Last gate point was final destination - serverhopping")
                                                                trinket_bot.path_running = false
                                                                TrinketBotServerhop("Completed path after far recovery gate")
                                                                return
                                                            end

                                                            first_point = recovery_temp_path[1] and recovery_temp_path[1].position

                                                            trinket_bot.skip_distance_check = true
                                                            trinket_bot.path_running = false

                                                            library:Notify(string.format("Resuming path with %d remaining points after far recovery", #recovery_temp_path))
                                                            task.wait(0.5)

                                                            if auto_start_death_connection then
                                                                pcall(function() auto_start_death_connection:Disconnect() end)
                                                                auto_start_death_connection = nil
                                                            end

                                                            ExecutePath(false)
                                                            return
                                                        else
                                                            library:Notify("Far recovery gate failed - serverhopping")
                                                            trinket_bot.path_running = false
                                                            TrinketBotServerhop("Far recovery gate failed after ForceField removal")
                                                            return
                                                        end
                                                    else
                                                        library:Notify("Could not remove ForceField for far recovery - serverhopping")
                                                        trinket_bot.path_running = false
                                                        TrinketBotServerhop("Failed to remove ForceField for far recovery gate")
                                                        return
                                                    end
                                                else
                                                    library:Notify("No gate points found for far recovery - serverhopping")
                                                    TrinketBotServerhop("No gate points in path for far recovery")
                                                    return
                                                end
                                            else
                                                library:Notify(string.format("Too far from path (%.1f studs) and no gates available - serverhopping", closest_distance))
                                                utility:plain_webhook(string.format("Bot too far from path (%.1f studs) with no gates - serverhopping", closest_distance))
                                                TrinketBotServerhop("Too far from path with no gates for recovery")
                                                return
                                            end
                                        end
                                    end
                                end

                                local stay_in_server_check = Toggles.StayInServer and Toggles.StayInServer.Value or false

                                if not stay_in_server_check then
                                    local camper_found = false
                                    local camper_name = ""
                                    local camper_distance = 0

                                    for _, other_player in next, plrs:GetPlayers() do
                                        if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                            local player_distance = (other_player.Character.HumanoidRootPart.Position - first_point).Magnitude
                                            if player_distance <= 100 then
                                                camper_found = true
                                                camper_name = other_player.Name
                                                camper_distance = player_distance
                                                break
                                            end
                                        end
                                    end

                                    if camper_found then
                                        library:Notify(string.format("Player %s is near point 1 (%.0f studs). Waiting 10s...", camper_name, camper_distance))
                                        task.wait(10)

                                        local still_camping = false
                                        for _, other_player in next, plrs:GetPlayers() do
                                            if other_player.Name == camper_name and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                local new_distance = (other_player.Character.HumanoidRootPart.Position - first_point).Magnitude
                                                if new_distance <= 100 then
                                                    still_camping = true
                                                    camper_distance = new_distance
                                                    break
                                                end
                                            end
                                        end

                                        if still_camping then
                                            library:Notify(string.format("Player %s still at point 1; Skipping server...", camper_name))
                                            task.wait(0.5)
                                            TrinketBotServerhop(string.format("PLAYER CAMPING POINT 1: %s (%.0f studs) - Skipping server", camper_name, camper_distance))
                                            return
                                        else
                                            library:Notify(string.format("Player %s moved away. Continuing...", camper_name))
                                        end
                                    end

                                    local path_has_gates = false
                                    for _, check_point in ipairs(trinket_bot.path_points) do
                                        if check_point.is_gate_point then
                                            path_has_gates = true
                                            break
                                        end
                                    end

                                    if not path_has_gates then
                                        for point_idx, path_point in ipairs(trinket_bot.path_points) do
                                            if path_point.wait_for_trinket then
                                                for _, other_player in next, plrs:GetPlayers() do
                                                    if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                        local player_distance = (other_player.Character.HumanoidRootPart.Position - path_point.position).Magnitude
                                                        if player_distance <= 150 then
                                                            library:Notify(string.format("Player %s is on the trinket point %d (%.0f studs)! Skipping server...", other_player.Name, point_idx, player_distance))
                                                            task.wait(0.5)
                                                            TrinketBotServerhop(string.format("Player is already on the trinket point %d: %s (%.0f studs) - Skipping server", point_idx, other_player.Name, player_distance))
                                                            return
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end

                            library:Notify("Setting up the trinket bot...")
                            task.wait(2)

                            if auto_start_death_connection then
                                pcall(function() auto_start_death_connection:Disconnect() end)
                                auto_start_death_connection = nil
                            end

                            ExecutePath(false)
                        else
                            if auto_start_death_connection then
                                pcall(function() auto_start_death_connection:Disconnect() end)
                                auto_start_death_connection = nil
                            end
                            utility:plain_webhook("@everyone CRITICAL: Character lost after path load during auto-start - kicking for safety")
                            library:Notify("CRITICAL: Character lost after path load - kicking")
                            mem:RemoveItem("botstarted")
                            task.wait(0.5)
                            plr:Kick("Character lost after path load during auto-start")
                            return
                        end
                    end
                end
            end)

            current_path_label = group_trinket_config:AddLabel("Currently Editing: None")
            group_trinket_config:AddDivider()

            group_trinket_config:AddInput("PathName", {
                Text = "Path Name",
                Default = "",
                Placeholder = "Enter new path name to save..."
            })

            group_trinket_config:AddButton({
                Text = "New Path",
                Func = function()
                    trinket_bot.path_points = {}
                    update_path_label(nil)
                    update_visualizations()

                    if Options.PathName then
                        Options.PathName:SetValue("")
                    end

                    if Options.SavedPaths then
                        Options.SavedPaths:SetValue(nil)
                    end

                    library:Notify("Started new path - enter a name before saving")
                end
            })

            group_trinket_config:AddDivider()

            local saved_paths = get_saved_paths()
            group_trinket_config:AddDropdown("SavedPaths", {
                Text = "Saved Paths",
                Values = saved_paths,
                Multi = false,
                Callback = function(value)
                    load_path_by_name(value)
                end
            })

            group_trinket_config:AddButton({
                Text = "Refresh Paths",
                Func = function()
                    local paths = get_saved_paths()
                    if Options.SavedPaths then
                        Options.SavedPaths:SetValues(paths)
                        library:Notify(string.format("Found %d saved paths", #paths))
                    end
                end
            })

            group_trinket_config:AddButton({
                Text = "Save Path",
                Func = function()
                    local path_name = Options.PathName and Options.PathName.Value or ""
                    if path_name == "" then
                        library:Notify("Please enter a path name!")
                        return
                    end

                    if #trinket_bot.path_points == 0 then
                        library:Notify("No points to save!")
                        return
                    end

                    if not writefile then
                        library:Notify("writefile not supported!")
                        return
                    end

                    local folder_path = "HYDROXIDE/trinket_paths"
                    if not isfolder or not isfolder(folder_path) then
                        if makefolder then
                            makefolder(folder_path)
                        end
                    end

                    local httpService = Services.HttpService
                    local serialized_points = {}
                    for i, point in ipairs(trinket_bot.path_points) do
                        table.insert(serialized_points, {
                            x = point.position.X,
                            y = point.position.Y,
                            z = point.position.Z,
                            wait_for_trinket = point.wait_for_trinket,
                            wait_time = point.wait_time or 0,
                            is_gate_point = point.is_gate_point or false,
                            gate_location = point.gate_location
                        })
                    end

                    local save_data = {
                        points = serialized_points,
                        settings = {
                            skip_illusionist = Toggles.SkipIllusionist and Toggles.SkipIllusionist.Value or false,
                            pickup_scrolls = Toggles.PickupScrolls and Toggles.PickupScrolls.Value or false,
                            pickup_ice_essence = Toggles.PickupIceEssence and Toggles.PickupIceEssence.Value or false,
                            pickup_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {},
                            pickup_event_items = Toggles.PickupEventItems and Toggles.PickupEventItems.Value or false,
                            pickup_trinkets = Toggles.PickupTrinkets and Toggles.PickupTrinkets.Value or false,
                            disable_gpu_rendering = Toggles.DisableGPURendering and Toggles.DisableGPURendering.Value or false,
                            emergency_serverhop_conditions = Options.EmergencyServerhopConditions and Options.EmergencyServerhopConditions.Value or {},
                            join_oldest_server = Toggles.JoinOldestServer and Toggles.JoinOldestServer.Value or false,
                            auto_pop_pds = Toggles.AutoPopPDs and Toggles.AutoPopPDs.Value or false,
                            auto_drop_items = Options.AutoDropItems and Options.AutoDropItems.Value or {},
                            kick_on_trinket = Toggles.KickOnTrinket and Toggles.KickOnTrinket.Value or false,
                            kick_trinket_list = Options.KickTrinketList and Options.KickTrinketList.Value or {},
                            stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false,
                            reequip_gate_in_loop = Toggles.ReequipGateInLoop == nil and true or Toggles.ReequipGateInLoop.Value,
                            time_between_looting = Options.TimeBetweenLooting and Options.TimeBetweenLooting.Value or 5,
                            proximity_check = Options.ProximityCheck and Options.ProximityCheck.Value or 0,
                            critical_distance = Options.CriticalDistance and Options.CriticalDistance.Value or 60,
                            min_player_count = Options.MinPlayerCount and Options.MinPlayerCount.Value or 0,
                            speed = Options.TrinketBotSpeed and Options.TrinketBotSpeed.Value or 100,
							maxPing = Options.TrinketBotPing and Options.TrinketBotPing.Value or 500,
                            show_in_artifact_stream = Toggles.show_in_artifact_stream and Toggles.show_in_artifact_stream.Value or false
                        }
                    }

                    local file_path = folder_path .. "/" .. path_name .. ".json"
                    local is_overwrite = isfile and isfile(file_path)

                    local success, err = pcall(function()
                        local json = httpService:JSONEncode(save_data)
                        writefile(file_path, json)
                    end)

                    if success then
                        if is_overwrite then
                            library:Notify(string.format("Overwritten path '%s' with %d points", path_name, #trinket_bot.path_points))
                        else
                            library:Notify(string.format("Saved path '%s' with %d points", path_name, #trinket_bot.path_points))
                        end

                        update_path_label(path_name)
                        if Options.SavedPaths then
                            local paths = get_saved_paths()
                            Options.SavedPaths:SetValues(paths)
                            Options.SavedPaths:SetValue(path_name)
                        end
                    else
                        library:Notify("Failed to save path: " .. tostring(err))
                    end
                end
            })

            group_trinket_config:AddButton({
                Text = "Delete Path",
                Func = function()
                    local path_name = Options.SavedPaths and Options.SavedPaths.Value or ""
                    if path_name == "" then
                        library:Notify("Please select a path to delete!")
                        return
                    end

                    if not delfile or not isfile then
                        library:Notify("delfile/isfile not supported!")
                        return
                    end

                    local file_path = "HYDROXIDE/trinket_paths/" .. path_name .. ".json"

                    if not isfile(file_path) then
                        library:Notify(string.format("Path '%s' not found!", path_name))
                        return
                    end

                    local success, err = pcall(function()
                        delfile(file_path)
                    end)

                    if success then
                        library:Notify(string.format("Deleted path '%s'", path_name))
                        update_path_label(nil)

                        local paths = get_saved_paths()
                        if Options.SavedPaths then
                            Options.SavedPaths:SetValues(paths)
                            Options.SavedPaths:SetValue(nil)
                        end

                        trinket_bot.path_points = {}
                        update_visualizations()
                    else
                        library:Notify("Failed to delete path: " .. tostring(err))
                    end
                end
            })

            group_trinket_config:AddDivider()

            group_trinket_config:AddButton("start_path", {
                Text = "Start Path",
                Tooltip = "Requires Blatant Mode to be enabled",
                Func = function()
                    task.spawn(ExecutePath, false)
                end
            })

            group_trinket_config:AddButton("test_path", {
                Text = "Test Path",
                Tooltip = "Requires Blatant Mode to be enabled",
                Func = function()
                    task.spawn(ExecutePath, true)
                end
            })

            local stop_button = group_trinket_config:AddButton("stop_bot", {
                Text = "Stop Bot",
                Tooltip = "Stop the currently running bot",
                Func = function()
                    if trinket_bot.path_running then
                        trinket_bot.path_running = false
                        mem:RemoveItem("botstarted")
                        mem:RemoveItem("serverhop_count")

                        kick_after_path = false
                        kick_debounce = false
                        kick_trinket_name = ""

                        current_gate_section = 0
                        player_encounters = {}
                        emergency_gate_requested = nil
                        proximity_warnings = {}
                        proximity_repeat_players = {}
                        mana_initialized = false
                        trinket_bot.pending_artifact_logs = {}

                        if cpu and cpu.status and cpu.status.active then
                            cpu.status.active = false
                            setfpscap(240)
                            settings().Rendering.QualityLevel = cpu.services.ql
                            cpu.services.rs:Set3dRenderingEnabled(true)
                        end

                        for _, connection in next, getconnections(plr.Idled) do
                            connection:Enable()
                        end

                        if loot_tracking_connection then
                            pcall(function() loot_tracking_connection:Disconnect() end)
                            loot_tracking_connection = nil
                        end
                        for _, conn in ipairs(quantity_connections) do
                            if conn then
                                pcall(function() conn:Disconnect() end)
                            end
                        end
                        quantity_connections = {}
                        droppedTools = {}

                        visited_positions = {}

                        if shared.playerAddedConnection then
                            shared.playerAddedConnection:Disconnect()
                            shared.playerAddedConnection = nil
                        end
                        if shared.day_farm_player_connections then
                            for player, conn in pairs(shared.day_farm_player_connections) do
                                if conn and conn.Disconnect then
                                    conn:Disconnect()
                                end
                            end
                            shared.day_farm_player_connections = {}
                        end
                        if shared.deathConnection then
                            shared.deathConnection:Disconnect()
                            shared.deathConnection = nil
                        end
                        if shared.characterAddedConnection then
                            shared.characterAddedConnection:Disconnect()
                            shared.characterAddedConnection = nil
                        end

                        for _, part in ipairs(trinket_bot.point_visualizations) do
                            if part and part.Parent then
                                part:Destroy()
                            end
                        end
                        trinket_bot.point_visualizations = {}

                        if trinket_bot.connections then
                            for name, conn in pairs(trinket_bot.connections) do
                                if conn then
                                    pcall(function() conn:Disconnect() end)
                                end
                            end
                            trinket_bot.connections = {}
                        end

                        if trinket_bot.illu_connections then
                            for _, conn in ipairs(trinket_bot.illu_connections) do
                                if conn then
                                    pcall(function() conn:Disconnect() end)
                                end
                            end
                            trinket_bot.illu_connections = {}
                        end

                        if trinket_bot.gnav_connections then
                            for _, conn in ipairs(trinket_bot.gnav_connections) do
                                if conn then
                                    pcall(function() conn:Disconnect() end)
                                end
                            end
                            trinket_bot.gnav_connections = {}
                        end

                        if active_tween_data then
                            if active_tween_data.tween then
                                pcall(function() active_tween_data.tween:Cancel() end)
                                active_tween_data.tween = nil
                            end
                            if active_tween_data.connection then
                                pcall(function() active_tween_data.connection:Disconnect() end)
                                active_tween_data.connection = nil
                            end
                        end

                        restore_bot_state()

                        if trinket_bot.visualize_enabled then
                            update_visualizations()
                        end

                        library:Notify("Bot manually stopped")
                    else
                        local was_botstarted = mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true"
                        trinket_bot.path_running = false
                        mem:RemoveItem("botstarted")
                        mem:RemoveItem("serverhop_count")

                        if was_botstarted then
                            library:Notify("Bot state reset (was in inconsistent state)")
                        else
                            library:Notify("Bot is not running")
                        end
                    end
                end
            })

            stop_button:SetVisible(false)

            task.spawn(function()
                while shared and not shared.is_unloading and task.wait(0.5) do
                    local is_running = trinket_bot.path_running or (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true")
                    stop_button:SetVisible(is_running)
                end
            end)

            local group_trinket_looping = Tabs.Botting:AddRightGroupbox("Looping Settings")

            group_trinket_looping:AddToggle("StayInServer", {
                Text = "Stay in Server",
                Default = false,
                Tooltip = "Loops the path in the same server instead of serverhopping"
            })

            group_trinket_looping:AddToggle("ReequipGateInLoop", {
                Text = "Re-equip Gate in Loop",
                Default = cheat_client.config.reequip_gate_in_loop,
                Tooltip = "Automatically re-equip gate tool if it gets unequipped during botting"
            })

            group_trinket_looping:AddSlider("TimeBetweenLooting", {
                Text = "Time Between Looting",
                Default = 5,
                Min = 0,
                Max = 30,
                Rounding = 0,
                Suffix = "m",
                Tooltip = "Wait time before respawning and restarting path (in minutes)"
            })

            if game.PlaceId == 3541987450 or game.PlaceId == 5208655184 then
                local lives_table = {
                    ["Azael"] = 2,
                    ["Kasparan"] = 4,
                    ["Cameo"] = 9
                }

                local function can_pop_pd()
                    if not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                        return false
                    end

                    if not (Toggles.AutoPopPDs and Toggles.AutoPopPDs.Value) then
                        return false
                    end

                    local lives = Get("Lives")
                    if not lives then return false end

                    local race = Get("Race")
                    if not race then return false end

                    local days_survived = Get("DaysSurvived")
                    if not days_survived then return false end

                    local max_lives = lives_table[race] or 3

                    if lives >= max_lives then
                        return false
                    end

                    local last_pd_key = "last_pd_day_" .. plr.UserId
                    if mem:HasItem(last_pd_key) then
                        local last_pd_day = tonumber(mem:GetItem(last_pd_key))
                        if last_pd_day == days_survived then
                            return false
                        end
                    end

                    return true, days_survived
                end

                local function try_pop_pd()
                    local can_pop, current_day = can_pop_pd()
                    if not can_pop then return end

                    local old_lives = Get("Lives")
                    if not old_lives then return end

                    if not plr.Backpack then return end
                    local pd = FindFirstChild(plr.Backpack, "Phoenix Down")
                    if pd and pd:IsA("Tool") then
                        local character = plr.Character
                        if character and FindFirstChild(character, "Humanoid") then
                            character.Humanoid:EquipTool(pd)

                            task.spawn(function()
                                local timeout = tick() + 5
                                while pd.Parent ~= character and tick() < timeout do
                                    task.wait()
                                end

                                if pd.Parent == character then
                                    pd:Activate()
                                    local last_pd_key = "last_pd_day_" .. plr.UserId
                                    mem:SetItem(last_pd_key, tostring(current_day))

                                    task.wait(1)
                                    local new_lives = Get("Lives")
                                    if new_lives then
                                        local msg = string.format("Auto Popped Phoenix Down: %d → %d lives", old_lives, new_lives)
                                        library:Notify(msg)
                                        local server_name, server_region = get_server_info()

                                        local player_count = #plrs:GetPlayers()
                                        local footer_text
                                        if cheat_client.config.webhook_show_username ~= false then
                                            footer_text = string.format("Players: %d/23 | %s | Job: %s", player_count, plr.Name, game.JobId)
                                        else
                                            footer_text = string.format("Players: %d/23 | Job: %s", player_count, game.JobId)
                                        end

                                        local embed = {
                                            title = "Auto Popped Phoenix Down",
                                            description = string.format(
                                                "**Server:** `%s (%s)`\n**Lives:** `%d → %d`",
                                                server_name ~= "" and server_name or "Unknown",
                                                server_region ~= "" and server_region or "Unknown",
                                                old_lives,
                                                new_lives
                                            ),
                                            color = 0xFFAE00,
                                            footer = {
                                                text = footer_text
                                            },
                                            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
                                        }

                                        if cheat_client.config.webhook and cheat_client.config.webhook ~= "" then
                                            task.spawn(function()
                                                pcall(function()
                                                    HXD_SEND_WEBHOOK(cheat_client.config.webhook, {
                                                        username = cheat_client.config.webhook_username or "bladee",
                                                        embeds = {embed}
                                                    })
                                                end)
                                            end)
                                        end
                                    else
                                        library:Notify("Used Phoenix Down!")
                                    end
                                end
                            end)
                        end
                    end
                end

                pd_char_connection = utility:Connection(plr.CharacterAdded, function(character)
                    character:WaitForChild("Humanoid", 10)
                    task.wait(1)
                    try_pop_pd()
                end)

                task.spawn(function()
                    while shared and not shared.is_unloading do
                        try_pop_pd()
                        task.wait(15)
                    end
                end)
            end

            local function drop_item(item)
                if not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                    return
                end

                if not plr.Character or not plr.Character:FindFirstChild("Humanoid") then
                    return
                end

                while currently_dropping do
                    task.wait(0.1)
                end
                currently_dropping = true

                if not (Options.AutoDropItems and Options.AutoDropItems.Value) then
                    currently_dropping = false
                    return
                end

                if droppedTools[item.Name] then
                    currently_dropping = false
                    return
                end
                local selected_items = Options.AutoDropItems.Value
                local should_drop = false

                for dropdown_name, enabled in pairs(selected_items) do
                    if enabled and item.Name:gsub(" ", "") == dropdown_name:gsub(" ", "") then
                        should_drop = true
                        break
                    end
                end

                if not should_drop then
                    currently_dropping = false
                    return
                end

                if should_drop then
                    droppedTools[item.Name] = true

                    local character = plr.Character
                    if character and character:FindFirstChild("Humanoid") then
                        local is_scroll = item.Name:lower():find("scroll of") ~= nil
                        local is_ice_essence = item.Name == "Ice Essence"
                        local should_try_use = is_scroll or is_ice_essence

                        local equip_success = pcall(function()
                            character.Humanoid:EquipTool(item)
                        end)

                        if not equip_success then
                            print("[DEBUG] Failed to equip item for dropping")
                            droppedTools[item.Name] = nil
                            currently_dropping = false
                            return
                        end

                        local start_time = tick()
                        local timeout = 3
                        while item.Parent ~= character and (tick() - start_time) < timeout do
                            task.wait(0.1)
                        end

                        if item.Parent ~= character then
                            print(string.format("[DEBUG] Timeout waiting for %s to equip", item.Name))
                            droppedTools[item.Name] = nil
                            currently_dropping = false
                            return
                        end

                        if should_try_use then
                            library:Notify(string.format("Attempting to use %s before dropping...", item.Name))
                            task.wait(0.1)

                            task.spawn(function()
                                if vim then
                                    vim:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                                    task.wait(math.random(1, 15) / 1000)
                                    vim:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                                end
                            end)

                            if utility and utility.LeftClick then
                                utility:LeftClick()
                            end

                            task.wait(0.5)

                            if not item or not item.Parent or (item.Parent ~= character and item.Parent ~= plr.Backpack) then
                                library:Notify(string.format("Used %s successfully!", item.Name))
                                droppedTools[item.Name] = nil
                                currently_dropping = false
                                return
                            end

                            library:Notify(string.format("Could not use %s, dropping instead...", item.Name))

                            if item.Parent == plr.Backpack then
                                pcall(function()
                                    character.Humanoid:EquipTool(item)
                                end)
                                task.wait(0.3)
                            end
                        end

                        task.wait(0.075)
                        vim:SendKeyEvent(true, Enum.KeyCode.Backspace, false, game)
                        task.wait()
                        vim:SendKeyEvent(false, Enum.KeyCode.Backspace, false, game)
                        library:Notify(string.format("Dropped %s", item.Name))

                        local item_name = item.Name
                        task.delay(2, function()
                            droppedTools[item_name] = nil
                        end)

                        task.wait(0.3)
                    end

                    currently_dropping = false
                end
            end

            local function setup_backpack_monitoring()
                if auto_drop_backpack_connection then
                    auto_drop_backpack_connection:Disconnect()
                    auto_drop_backpack_connection = nil
                end

                local backpack = plr:WaitForChild("Backpack", 55)
                if not backpack then
                    warn("[DEBUG] Failed to find backpack after 55 seconds")
                    return
                end

                if not utility then
                    return
                end

                auto_drop_backpack_connection = utility:Connection(backpack.ChildAdded, function(obj)
                    if not obj then return end

                    local bot_started = mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true"
                    if not bot_started then return end

                    if not obj:IsA("Tool") then return end

                    task.wait(0.05)

                    if not kick_debounce and Toggles.KickOnTrinket and Toggles.KickOnTrinket.Value and Options.KickTrinketList and Options.KickTrinketList.Value then
                        local selected_trinkets = Options.KickTrinketList.Value
                        for trinket_name, _ in next, selected_trinkets do
                            if obj.Name:gsub(" ", "") == trinket_name:gsub(" ", "") then
                                kick_debounce = true
                                kick_after_path = true
                                kick_trinket_name = trinket_name
                                print(string.format("[Kick on Trinket] MATCH FOUND: %s - will kick after reaching last point", obj.Name))
                                utility:plain_webhook(string.format("@here %s found! Going to last point then kicking.", trinket_name))
                                library:Notify(string.format("%s found! Going to last point...", trinket_name))
                                return
                            end
                        end
                    end

                    task.wait(0.67)

                    for _, item in ipairs(backpack:GetChildren()) do
                        if item then
                            local success, is_tool = pcall(function() return item:IsA("Tool") end)
                            if success and is_tool and not droppedTools[item.Name] then
                                task.spawn(drop_item, item)
                            end
                        end
                    end
                end)
            end

            task.spawn(setup_backpack_monitoring)
            auto_drop_char_connection = utility:Connection(plr.CharacterAdded, function()
                task.wait(2.5)
                setup_backpack_monitoring()
            end)
        end

        do
            local macro_system = {
                current_actions = {},
                loaded_macros = {},
                is_running = {},
                stopping = false,
            }
            cheat_client.macro_system = macro_system

            local last_m1 = 0
            utility:Connection(uis.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if plr.Character and FindFirstChild(plr.Character, "Dagger") then
                        last_m1 = tick()
                    end
                end
            end)

            local function left_click()
                if macro_system.stopping then return end
                
                last_m1 = tick()
                task.spawn(function()
                    if vim then
                        vim:SendMouseButtonEvent(0,0,0, true, game, 1)
                        task.wait(math.random(1, 15) / 1000)
                        vim:SendMouseButtonEvent(0,0,0, false, game, 1)
                    end
                end)

                if utility and utility.LeftClick then
                    utility:LeftClick()
                end
            end

            local function right_click()
                if macro_system.stopping then return end
                if utility and utility.RightClick then
                    utility:RightClick()
                end
            end

            local function is_stunned()
                local char = plr.Character
                if not char then return false end
                for _, obj in ipairs(char:GetChildren()) do
                    if cheat_client.im_lazy_stuns[obj.Name] then
                        return true
                    end
                end
                return false
            end

            local function buffer_action()
                if tick() - last_m1 < 0.05 then
                    repeat task.wait() until tick() - last_m1 > 0.05
                end
            end

            local vk_code_map = {
                A = 0x41, B = 0x42, C = 0x43, D = 0x44, E = 0x45, F = 0x46, G = 0x47,
                H = 0x48, I = 0x49, J = 0x4A, K = 0x4B, L = 0x4C, M = 0x4D, N = 0x4E,
                O = 0x4F, P = 0x50, Q = 0x51, R = 0x52, S = 0x53, T = 0x54, U = 0x55,
                V = 0x56, W = 0x57, X = 0x58, Y = 0x59, Z = 0x5A,
                Zero = 0x30, One = 0x31, Two = 0x32, Three = 0x33, Four = 0x34,
                Five = 0x35, Six = 0x36, Seven = 0x37, Eight = 0x38, Nine = 0x39,
                F1 = 0x70, F2 = 0x71, F3 = 0x72, F4 = 0x73, F5 = 0x74, F6 = 0x75,
                F7 = 0x76, F8 = 0x77, F9 = 0x78, F10 = 0x79, F11 = 0x7A, F12 = 0x7B,
                Space = 0x20, Return = 0x0D, Tab = 0x09, Escape = 0x1B, Backspace = 0x08,
                LeftShift = 0xA0, RightShift = 0xA1, LeftControl = 0xA2, RightControl = 0xA3,
                LeftAlt = 0xA4, RightAlt = 0xA5, CapsLock = 0x14,
                Up = 0x26, Down = 0x28, Left = 0x25, Right = 0x27,
                Insert = 0x2D, Delete = 0x2E, Home = 0x24, End = 0x23,
                PageUp = 0x21, PageDown = 0x22,
                NumLock = 0x90, KeypadZero = 0x60, KeypadOne = 0x61, KeypadTwo = 0x62,
                KeypadThree = 0x63, KeypadFour = 0x64, KeypadFive = 0x65, KeypadSix = 0x66,
                KeypadSeven = 0x67, KeypadEight = 0x68, KeypadNine = 0x69,
                KeypadMultiply = 0x6A, KeypadPlus = 0x6B, KeypadMinus = 0x6D,
                KeypadPeriod = 0x6E, KeypadDivide = 0x6F,
            }

            local vk_name_map = {}
            for name, code in pairs(vk_code_map) do
                vk_name_map[code] = name
            end

            local function find_tool(name)
                local lower = name:lower()
                for _, t in ipairs(plr.Backpack:GetChildren()) do
                    if t:IsA("Tool") and t.Name:lower() == lower then return t end
                end
                if plr.Character then
                    for _, t in ipairs(plr.Character:GetChildren()) do
                        if t:IsA("Tool") and t.Name:lower() == lower then return t end
                    end
                end
            end

            local active_nostun_conns = {}
            local function run_action(action)
                if macro_system.stopping then return end
                local char = plr.Character
                if action.type == "equip" then
                    local tool = find_tool(action.tool)
                    if tool and char then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if hum then hum:EquipTool(tool) end
                    end
                elseif action.type == "unequip" then
                    if char then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if hum then hum:UnequipTools() end
                    end
                    task.wait(0.005)
                elseif action.type == "wait" then
                    task.wait(action.duration or 0.1)
                elseif action.type == "bufferaction" then
                    buffer_action()
                elseif action.type == "waitstun" then
                    if is_stunned() then
                        repeat task.wait() until not is_stunned() or macro_system.stopping
                    end
                elseif action.type == "loopclick" then
                    local duration = action.duration or 1
                    local start_time = tick()
                    while tick() - start_time < duration and macro_system.is_running and not macro_system.stopping do
                        left_click()
                        task.wait()
                    end
                elseif action.type == "leftclick" then
                    left_click()
                    task.wait()
                elseif action.type == "rightclick" then
                    right_click()
                    task.wait()
                elseif action.type == "activate" then
                    if char then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end
                elseif action.type == "charge" then
                    if utility and utility.charge_mana then
                        utility:charge_mana()
                    end
                elseif action.type == "stopcharge" then
                    if utility and utility.decharge_mana then
                        utility:decharge_mana()
                    end
                elseif action.type == "chargeuntil" then
                    if utility and utility.charge_mana_until then utility:charge_mana_until(action.amount or 50) end
                elseif action.type == "nostun" then
                    local dur = action.duration or 0.2
                    local char = plr.Character
                    if not char or not utility or not utility.Connection then return end
                    local conn
                    conn = utility:Connection(char.ChildAdded, function(obj)
                        if cheat_client and cheat_client.stuns and cheat_client.stuns[obj.Name] then
                            task.defer(obj.Destroy, obj)
                        end
                    end)
                    table.insert(active_nostun_conns, conn)
                    task.delay(dur, function()
                        if conn then
                            conn:Disconnect()
                            local idx = table.find(active_nostun_conns, conn)
                            if idx then table.remove(active_nostun_conns, idx) end
                        end
                    end)
                elseif action.type == "punch" then
                    if char and utility and utility.Connection then
                        local punched = false
                        local conn

                        conn = utility:Connection(char.ChildAdded, function(obj)
                            if obj:IsA("Accessory") and obj.Name == "LightAttack" then
                                punched = true
                                if conn then conn:Disconnect() end
                            end
                        end)

                        local hum = char:FindFirstChildOfClass("Humanoid")

                        local hasDagger = FindFirstChild(char, "Dagger")
                        local hasSword = FindFirstChild(char, "Sword")

                        if hasDagger or hasSword then
                            local bypass
                            if hasDagger then
                                bypass = find_tool("Agility")
                            elseif hasSword then
                                bypass = find_tool("Action Surge")
                            end

                            if bypass and hum then
                                hum:EquipTool(bypass)
                                task.wait(0.04)
                            end
                        end

                        if hum then hum:UnequipTools() end
                        task.wait(0.01)

                        while not punched and not macro_system.stopping do
                            left_click()
                            task.wait(0.01)
                        end

                        if conn then conn:Disconnect() end
                    end
                elseif action.type == "heavypunch" then
                    if char and utility and utility.Connection then
                        local punched = false
                        local conn

                        conn = utility:Connection(char.ChildAdded, function(obj)
                            if obj:IsA("Accessory") and obj.Name == "HeavyAttack" then
                                punched = true
                                if conn then conn:Disconnect() end
                            end
                        end)

                        local hum = char:FindFirstChildOfClass("Humanoid")

                        local hasDagger = FindFirstChild(char, "Dagger")
                        local hasSword = FindFirstChild(char, "Sword")

                        if hasDagger or hasSword then
                            local bypass
                            if hasDagger then
                                bypass = find_tool("Agility")
                            elseif hasSword then
                                bypass = find_tool("Action Surge")
                            end

                            if bypass and hum then
                                hum:EquipTool(bypass)
                                task.wait(0.04)
                            end
                        end

                        if hum then hum:UnequipTools() end
                        task.wait(0.01)

                        while not punched and not macro_system.stopping do
                            right_click()
                            task.wait(0.01)
                        end

                        if conn then conn:Disconnect() end
                    end
                elseif action.type == "keyclick" then
                    local vk = tonumber(action.keycode)
                    if vk then
                        if not cheat_client.window_active then return end
                        keypress(vk)
                        task.wait(0.05)
                        keyrelease(vk)
                    end
                elseif action.type == "keypress" then
                    local vk = tonumber(action.keycode)
                    if vk then
                        if not cheat_client.window_active then return end
                        keypress(vk)
                    end
                elseif action.type == "keyrelease" then
                    local vk = tonumber(action.keycode)
                    if vk then
                        keyrelease(vk)
                    end
                elseif action.type == "executecode" then
                    if action.file and action.file ~= "" then
                        local file_path = "HYDROXIDE/macros/" .. action.file
                        if isfile(file_path) then
                            local success, err = pcall(function()
                                loadstring(readfile(file_path))()
                            end)
                            if not success then
                                warn("ExecuteCode error: " .. tostring(err))
                            end
                        else
                            warn("ExecuteCode: File not found - " .. action.file)
                        end
                    end
                end
            end

            local function run_macro(actions, macro_name)
                if not plr.Character then return end

                local name = macro_name or "unnamed"
                macro_system.is_running[name] = true

                for _, action in ipairs(actions) do
                    if action.type == "loopclick" or action.type == "chargeuntil" then
                        task.spawn(run_action, action)
                    else
                        run_action(action)
                    end
                end

                task.wait(0.5)
                macro_system.is_running[name] = nil
            end

            local function format_list(actions)
                if #actions == 0 then return "No actions added" end

                local regular_actions = {}
                local keybind_actions = {}

                for i, a in ipairs(actions) do
                    if a.type == "keybind" then
                        table.insert(keybind_actions, a)
                    else
                        table.insert(regular_actions, a)
                    end
                end

                local lines = {}
                local max_show = 8

                for i, a in ipairs(regular_actions) do
                    if i > max_show then
                        table.insert(lines, "... +" .. (#regular_actions - max_show) .. " more")
                        break
                    end
                    local text
                    if a.type == "equip" then text = i .. ". Equip: " .. a.tool
                    elseif a.type == "unequip" then text = i .. ". Unequip"
                    elseif a.type == "wait" then text = string.format("%d. Wait: %.2fs", i, a.duration)
                    elseif a.type == "click" then text = i .. ". Click"
                    elseif a.type == "activate" then text = i .. ". Activate"
                    elseif a.type == "charge" then text = i .. ". Charge Mana"
                    elseif a.type == "stopcharge" then text = i .. ". Stop Charge"
                    elseif a.type == "chargeuntil" then text = i .. ". Charge Until: " .. (a.amount or 50)
                    elseif a.type == "nostun" then text = string.format("%d. No Stun: %.2fs", i, a.duration or 0.2)
                    elseif a.type == "punch" then text = i .. ". Punch"
                    elseif a.type == "heavypunch" then text = i .. ". Heavy Punch"
                    elseif a.type == "leftclick" then text = i .. ". Left Click"
                    elseif a.type == "rightclick" then text = i .. ". Right Click"
                    elseif a.type == "loopclick" then text = string.format("%d. Loop Click: %.2fs", i, a.duration or 1)
                    elseif a.type == "bufferaction" then text = i .. ". Buffer Action"
                    elseif a.type == "waitstun" then text = i .. ". Wait Stun"
                    elseif a.type == "keyclick" then text = i .. ". Key Click: " .. (vk_name_map[a.keycode] or string.format("0x%02X", a.keycode or 0))
                    elseif a.type == "keypress" then text = i .. ". Key Press: " .. (vk_name_map[a.keycode] or string.format("0x%02X", a.keycode or 0))
                    elseif a.type == "keyrelease" then text = i .. ". Key Release: " .. (vk_name_map[a.keycode] or string.format("0x%02X", a.keycode or 0))
                    elseif a.type == "executecode" then text = i .. ". Execute: " .. (a.file or "?")
                    end
                    if text then table.insert(lines, text) end
                end

                if #keybind_actions > 0 then
                    table.insert(lines, "")
                    table.insert(lines, "")
                    table.insert(lines, "- Keybinds")

                    for i, a in ipairs(keybind_actions) do
                        local text = string.format("%d. %s -> %s", i, a.key or "?", a.tool or "?")
                        table.insert(lines, text)
                    end
                end

                if #lines == 0 then return "No actions added" end
                return table.concat(lines, "\n")
            end

            local function get_macros()
                local folder = "HYDROXIDE/macros"
                if not isfolder then return {} end
                if not isfolder(folder) then
                    if makefolder then makefolder(folder) end
                    return {}
                end
                local names = {}
                for _, path in ipairs(listfiles(folder)) do
                    local name = path:match("([^/\\]+)%.json$")
                    if name then table.insert(names, name) end
                end
                return names
            end

            local function get_lua_scripts()
                local folder = "HYDROXIDE/macros"
                if not isfolder then return {} end
                if not isfolder(folder) then
                    if makefolder then makefolder(folder) end
                    return {}
                end
                local scripts = {}
                for _, path in ipairs(listfiles(folder)) do
                    local name = path:match("([^/\\]+)%.lua$")
                    if name then table.insert(scripts, name .. ".lua") end
                end
                return scripts
            end

            local function encode_value(val)
                local t = typeof(val)
                if t == "string" then
                    return "\"" .. val:gsub("\\", "\\\\"):gsub("\"", "\\\""):gsub("\n", "\\n") .. "\""
                elseif t == "number" or t == "boolean" then
                    return tostring(val)
                elseif t == "table" then
                    local parts = {}
                    for k, v in pairs(val) do
                        table.insert(parts, "\"" .. tostring(k) .. "\": " .. encode_value(v))
                    end
                    return "{ " .. table.concat(parts, ", ") .. " }"
                else
                    return "null"
                end
            end

            local function pretty_json(data)
                local lines = {"{"}
                table.insert(lines, "  \"name\": " .. encode_value(data.name) .. ",")
                table.insert(lines, "  \"keybind\": " .. encode_value(data.keybind) .. ",")
                table.insert(lines, "  \"actions\": [")
                for i, action in ipairs(data.actions) do
                    local comma = i < #data.actions and "," or ""
                    table.insert(lines, "    " .. encode_value(action) .. comma)
                end

                local actions_closing = "  ]"
                if data.keybinds and #data.keybinds > 0 then
                    actions_closing = actions_closing .. ","
                end
                table.insert(lines, actions_closing)

                if data.keybinds and #data.keybinds > 0 then
                    table.insert(lines, "  \"keybinds\": [")
                    for i, kb in ipairs(data.keybinds) do
                        local comma = i < #data.keybinds and "," or ""
                        table.insert(lines, "    " .. encode_value(kb) .. comma)
                    end
                    table.insert(lines, "  ]")
                end

                table.insert(lines, "}")
                return table.concat(lines, "\n")
            end

            local function save_macro(name, actions, keybind)
                if not name or name == "" then
                    library:Notify("Enter a macro name!")
                    return false
                end
                if #actions == 0 then
                    library:Notify("Add at least one action!")
                    return false
                end
                local folder = "HYDROXIDE/macros"
                if not isfolder(folder) then makefolder(folder) end
                local path = folder .. "/" .. name .. ".json"
                local exists = isfile(path)

                local regular_actions = {}
                local keybinds_array = {}
                for _, action in ipairs(actions) do
                    if action.type == "keybind" then
                        table.insert(keybinds_array, {key = action.key, tool = action.tool})
                    else
                        table.insert(regular_actions, action)
                    end
                end

                local data = {
                    name = name,
                    keybind = keybind or "None",
                    actions = regular_actions,
                    keybinds = #keybinds_array > 0 and keybinds_array or nil
                }
                local ok = pcall(function()
                    writefile(path, pretty_json(data))
                end)
                if ok then
                    library:Notify(exists and "Overwrote: " .. name or "Saved: " .. name)
                else
                    library:Notify("Failed to save macro!")
                end
                return ok
            end

            local function load_macro(name)
                local path = "HYDROXIDE/macros/" .. name .. ".json"
                if not isfile(path) then
                    library:Notify("Macro not found!")
                    return nil
                end
                local ok, data = pcall(function()
                    return game:GetService("HttpService"):JSONDecode(readfile(path))
                end)
                return ok and data or nil
            end

            local function delete_macro(name)
                local path = "HYDROXIDE/macros/" .. name .. ".json"
                if isfile(path) then
                    delfile(path)
                    library:Notify("Deleted macro: " .. name)
                    return true
                end
                return false
            end

            local function setup_macro_keybind(name, macro_data)
                if not macro_data or macro_data.keybind == "None" then return end
                local key = Enum.KeyCode[macro_data.keybind]
                if not key then return end

                local running = false
                local conn = utility:Connection(uis.InputBegan, function(input, gpe)
                    if gpe or running then return end
                    if input.KeyCode == key then
                        running = true
                        task.spawn(function()
                            run_macro(macro_data.actions, name)
                            running = false
                        end)
                    end
                end)

                return conn
            end

            local function setup_keybinds_array(keybinds_data)
                local connections = {}

                if keybinds_data then
                    for _, kb in ipairs(keybinds_data) do
                        if kb.key and kb.tool then
                            local key = Enum.KeyCode[kb.key]
                            if key then
                                local conn = utility:Connection(uis.InputBegan, function(input, gpe)
                                    if gpe then return end
                                    if input.KeyCode == key then
                                        local character = plr.Character
                                        if not character then return end

                                        local hum = character:FindFirstChildOfClass("Humanoid")
                                        if not hum then return end

                                        local equipped_tool = character:FindFirstChild(kb.tool)

                                        if equipped_tool and equipped_tool:IsA("Tool") then
                                            hum:UnequipTools()
                                        else
                                            local tool = find_tool(kb.tool)
                                            if tool then
                                                hum:EquipTool(tool)
                                            end
                                        end
                                    end
                                end)
                                table.insert(connections, conn)
                            end
                        end
                    end
                end

                return connections
            end

            local group_builder = Tabs.Macros:AddLeftGroupbox("Macro Builder")
            local group_config = Tabs.Macros:AddRightGroupbox("Macro Config")

            local current_action_type = "Equip Tool"
            local current_tool_name = ""
            local current_wait_dur = 0.15
            local current_charge_amt = 50
            local current_nostun_dur = 0.2
            local current_loopclick_dur = 1
            local current_script_file = ""

            group_builder:AddLabel("Current Actions")
            local actions_list = group_builder:AddActionList({ Height = 100 })
            group_builder:AddDivider()

            group_builder:AddDropdown("MacroActionType", {
                Text = "Action Type",
                Default = "Equip Tool",
                Values = {"Equip Tool", "Unequip", "Wait", "Activate", "Punch", "Heavy Punch", "Charge Mana", "Stop Charge", "Charge Until", "No Stun", "Wait Stun", "BufferAction", "LoopClick", "LeftClick", "RightClick", "Key Click", "Key Press", "Key Release", "Keybind", "Execute Code"},
                Callback = function(v) current_action_type = v end
            })

            local script_dropdown = group_builder:AddDropdown("MacroScriptFile", {
                Text = "Script File",
                Default = "",
                Values = get_lua_scripts(),
                Callback = function(v) current_script_file = v end
            })

            group_builder:AddButton({
                Text = "Refresh Scripts",
                Func = function()
                    local scripts = get_lua_scripts()
                    script_dropdown:SetValues(scripts)
                    library:Notify("Refreshed " .. #scripts .. " script(s)")
                end
            })

            group_builder:AddInput("MacroToolName", {
                Default = "",
                Text = "Tool Name",
                Tooltip = "Case-insensitive",
                Placeholder = "e.g. Lethality",
                Callback = function(v) current_tool_name = v end
            })

            group_builder:AddButton({
                Text = "Add Equipped",
                Func = function()
                    local action

                    if current_action_type == "Equip Tool" then
                        if plr.Character then
                            local tool = plr.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                action = {type = "equip", tool = tool.Name}
                            else
                                library:Notify("No tool equipped!")
                                return
                            end
                        end
                    elseif current_action_type == "Unequip" then
                        action = {type = "unequip"}
                    elseif current_action_type == "Wait" then
                        action = {type = "wait", duration = current_wait_dur}
                    elseif current_action_type == "Activate" then
                        action = {type = "activate"}
                    elseif current_action_type == "Punch" then
                        action = {type = "punch"}
                    elseif current_action_type == "Heavy Punch" then
                        action = {type = "heavypunch"}
                    elseif current_action_type == "Charge Mana" then
                        action = {type = "charge"}
                    elseif current_action_type == "Stop Charge" then
                        action = {type = "stopcharge"}
                    elseif current_action_type == "Charge Until" then
                        action = {type = "chargeuntil", amount = current_charge_amt}
                    elseif current_action_type == "No Stun" then
                        action = {type = "nostun", duration = current_nostun_dur}
                    elseif current_action_type == "BufferAction" then
                        action = {type = "bufferaction"}
                    elseif current_action_type == "Wait Stun" then
                        action = {type = "waitstun"}
                    elseif current_action_type == "LoopClick" then
                        action = {type = "loopclick", duration = current_loopclick_dur}
                    elseif current_action_type == "LeftClick" then
                        action = {type = "leftclick"}
                    elseif current_action_type == "RightClick" then
                        action = {type = "rightclick"}
                    elseif current_action_type == "Key Click" or current_action_type == "Key Press" or current_action_type == "Key Release" then
                        local key_name = Options.MacroKeyActionKey and Options.MacroKeyActionKey.Value or "E"
                        local vk = vk_code_map[key_name]
                        if not vk then
                            library:Notify("Unsupported key: " .. tostring(key_name))
                            return
                        end
                        local type_map = {["Key Click"] = "keyclick", ["Key Press"] = "keypress", ["Key Release"] = "keyrelease"}
                        action = {type = type_map[current_action_type], keycode = vk}
                    elseif current_action_type == "Keybind" then
                        if plr.Character then
                            local tool = plr.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                local key = Options.MacroKeybindKey and Options.MacroKeybindKey.Value or "E"
                                action = {type = "keybind", tool = tool.Name, key = key}
                            else
                                library:Notify("No tool equipped!")
                                return
                            end
                        end
                    end

                    if action then
                        table.insert(macro_system.current_actions, action)
                        actions_list:SetActions(macro_system.current_actions)
                        library:Notify("Added: " .. current_action_type)
                    end
                end
            })

            group_builder:AddInput("MacroWaitDuration", {
                Default = "0.15",
                Text = "Wait Duration (s)",
                Numeric = true,
                Placeholder = "0.15",
                Callback = function(v)
                    local num = tonumber(v)
                    if num then current_wait_dur = math.clamp(num, 0.01, 10000) end
                end
            })

            group_builder:AddInput("MacroNoStunDuration", {
                Default = "0.2",
                Text = "No Stun Duration (s)",
                Numeric = true,
                Placeholder = "0.2",
                Callback = function(v)
                    local num = tonumber(v)
                    if num then current_nostun_dur = math.clamp(num, 0.01, 10000) end
                end
            })

            group_builder:AddInput("MacroLoopClickDuration", {
                Default = "1",
                Text = "Loop Click Duration (s)",
                Numeric = true,
                Placeholder = "1",
                Callback = function(v)
                    local num = tonumber(v)
                    if num then current_loopclick_dur = math.clamp(num, 0.01, 10000) end
                end
            })

            group_builder:AddSlider("MacroChargeAmount", {
                Text = "Charge Until Amount",
                Default = 50,
                Min = 1,
                Max = 100,
                Rounding = 0,
                Callback = function(v) current_charge_amt = v end
            })

            group_builder:AddLabel("Keybind Key"):AddKeyPicker("MacroKeybindKey", {
                Default = "E",
                Mode = "Press",
                Text = "Keybind Key",
                NoUI = true
            })

            group_builder:AddLabel("Key Action Key"):AddKeyPicker("MacroKeyActionKey", {
                Default = "E",
                Mode = "Press",
                Text = "Key Action Key",
                NoUI = true
            })

            group_builder:AddButton({
                Text = "Add Action",
                Func = function()
                    local action
                    if current_action_type == "Equip Tool" then
                        if current_tool_name == "" then library:Notify("Enter a tool name!") return end
                        action = {type = "equip", tool = current_tool_name}
                    elseif current_action_type == "Unequip" then
                        action = {type = "unequip"}
                    elseif current_action_type == "Wait" then
                        action = {type = "wait", duration = current_wait_dur}
                    elseif current_action_type == "Activate" then
                        action = {type = "activate"}
                    elseif current_action_type == "Punch" then
                        action = {type = "punch"}
                    elseif current_action_type == "Heavy Punch" then
                        action = {type = "heavypunch"}
                    elseif current_action_type == "Charge Mana" then
                        action = {type = "charge"}
                    elseif current_action_type == "Stop Charge" then
                        action = {type = "stopcharge"}
                    elseif current_action_type == "Charge Until" then
                        action = {type = "chargeuntil", amount = current_charge_amt}
                    elseif current_action_type == "No Stun" then
                        action = {type = "nostun", duration = current_nostun_dur}
                    elseif current_action_type == "BufferAction" then
                        action = {type = "bufferaction"}
                    elseif current_action_type == "Wait Stun" then
                        action = {type = "waitstun"}
                    elseif current_action_type == "LoopClick" then
                        action = {type = "loopclick", duration = current_loopclick_dur}
                    elseif current_action_type == "LeftClick" then
                        action = {type = "leftclick"}
                    elseif current_action_type == "RightClick" then
                        action = {type = "rightclick"}
                    elseif current_action_type == "Key Click" or current_action_type == "Key Press" or current_action_type == "Key Release" then
                        local key_name = Options.MacroKeyActionKey and Options.MacroKeyActionKey.Value or "E"
                        local vk = vk_code_map[key_name]
                        if not vk then
                            library:Notify("Unsupported key: " .. tostring(key_name))
                            return
                        end
                        local type_map = {["Key Click"] = "keyclick", ["Key Press"] = "keypress", ["Key Release"] = "keyrelease"}
                        action = {type = type_map[current_action_type], keycode = vk}
                    elseif current_action_type == "Keybind" then
                        if current_tool_name == "" then library:Notify("Enter a tool name!") return end
                        local key = Options.MacroKeybindKey and Options.MacroKeybindKey.Value or "E"
                        action = {type = "keybind", tool = current_tool_name, key = key}
                    elseif current_action_type == "Execute Code" then
                        if current_script_file == "" then library:Notify("Select a script file!") return end
                        action = {type = "executecode", file = current_script_file}
                    end
                    if action then
                        table.insert(macro_system.current_actions, action)
                        actions_list:SetActions(macro_system.current_actions)
                        library:Notify("Added: " .. current_action_type)
                    end
                end
            })

            group_builder:AddButton({
                Text = "Remove Last",
                Func = function()
                    if #macro_system.current_actions > 0 then
                        table.remove(macro_system.current_actions)
                        actions_list:SetActions(macro_system.current_actions)
                        library:Notify("Removed last action")
                    else
                        library:Notify("No actions to remove!")
                    end
                end
            })

            group_builder:AddButton({
                Text = "Clear All",
                Func = function()
                    macro_system.current_actions = {}
                    actions_list:SetActions({})
                    library:Notify("Cleared all actions")
                end
            })

            local saved_dropdown
            local current_macro_name = ""
            local selected_macro_name = ""
            local active_macro_toggles = {}

            local function save_macro_state()
                local httpService = Services.HttpService
                pcall(function()
                    local shared_settings = {}
                    if mem:HasItem("shared_settings") then
                        local success, loaded = pcall(function()
                            return httpService:JSONDecode(mem:GetItem("shared_settings"))
                        end)
                        if success and loaded then
                            shared_settings = loaded
                        end
                    end

                    local active_macros = {}
                    for macro_name, toggle in pairs(active_macro_toggles) do
                        if toggle and toggle.Value then
                            table.insert(active_macros, macro_name)
                        end
                    end

                    shared_settings.active_macros = active_macros
                    mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                end)
            end

            local function load_macro_state()
                local httpService = Services.HttpService
                local macros_to_load = {}

                if mem:HasItem("shared_settings") then
                    local success, shared_settings = pcall(function()
                        return httpService:JSONDecode(mem:GetItem("shared_settings"))
                    end)
                    if success and shared_settings and shared_settings.active_macros then
                        macros_to_load = shared_settings.active_macros
                    end
                end

                return macros_to_load
            end

            local macro_name_input = group_config:AddInput("MacroName", {
                Default = "",
                Text = "Macro Name",
                Placeholder = "e.g. Shadow Combo",
                Callback = function(v) current_macro_name = v end
            })

            group_config:AddLabel("Trigger Keybind"):AddKeyPicker("MacroSaveKeybind", {
                Default = "None",
                Mode = "Press",
                Text = "Keybind",
                NoUI = true
            })

            group_config:AddButton({
                Text = "Save Macro",
                Func = function()
                    local kb = Options.MacroSaveKeybind and Options.MacroSaveKeybind.Value or "None"
                    if save_macro(current_macro_name, macro_system.current_actions, kb) then
                        local saved = get_macros()
                        if saved_dropdown and #saved > 0 then saved_dropdown:SetValues(saved) end

                        if macro_system.loaded_macros[current_macro_name] then
                            local old_data = macro_system.loaded_macros[current_macro_name]
                            if old_data.connection then
                                old_data.connection:Disconnect()
                            end
                            if old_data.keybind_connections then
                                for _, conn in ipairs(old_data.keybind_connections) do
                                    if conn then conn:Disconnect() end
                                end
                            end

                            local new_data = load_macro(current_macro_name)
                            if new_data then
                                local trigger_conn = nil
                                if new_data.keybind and new_data.keybind ~= "None" then
                                    trigger_conn = setup_macro_keybind(current_macro_name, new_data)
                                end

                                local keybind_conns = {}
                                if new_data.keybinds then
                                    keybind_conns = setup_keybinds_array(new_data.keybinds)
                                end

                                macro_system.loaded_macros[current_macro_name] = {
                                    name = current_macro_name,
                                    keybind = new_data.keybind,
                                    actions = new_data.actions,
                                    connection = trigger_conn,
                                    keybind_connections = keybind_conns
                                }

                                local toggle = active_macro_toggles[current_macro_name]
                                if toggle then
                                    local kb_text = (new_data.keybind and new_data.keybind ~= "None") and new_data.keybind or "No Key"
                                    toggle:SetText(current_macro_name .. " (" .. kb_text .. ")")
                                end

                                library:Notify("Updated loaded macro: " .. current_macro_name)
                            end
                        end
                    end
                end
            })

            group_config:AddDivider()

            saved_dropdown = group_config:AddDropdown("SavedMacros", {
                Text = "Saved Macros",
                Default = {},
                Values = get_macros(),
                Multi = true,
                Callback = function(selected_values)
                    selected_macro_name = ""
                    for macro_name, is_selected in pairs(selected_values) do
                        if is_selected then
                            selected_macro_name = macro_name
                            break
                        end
                    end

                    for macro_name, toggle in pairs(active_macro_toggles) do
                        if not selected_values[macro_name] then
                            if toggle.Value then
                                toggle:SetValue(false)
                            end

                            local macro_data = macro_system.loaded_macros[macro_name]
                            if macro_data then
                                if macro_data.connection then
                                    macro_data.connection:Disconnect()
                                end
                                if macro_data.keybind_connections then
                                    for _, conn in ipairs(macro_data.keybind_connections) do
                                        if conn then conn:Disconnect() end
                                    end
                                end
                                macro_system.loaded_macros[macro_name] = nil
                                macro_system.is_running[macro_name] = nil
                            end

                            library:Notify("Removed: " .. macro_name)
                            save_macro_state()
                        end
                    end

                    for macro_name, is_selected in pairs(selected_values) do
                        if is_selected and not active_macro_toggles[macro_name] then
                            local data = load_macro(macro_name)
                            if data then
                                local kb_text = (data.keybind and data.keybind ~= "None") and data.keybind or "No Key"
                                local toggle = group_config:AddToggle("MacroActive_" .. macro_name, {
                                    Text = macro_name .. " (" .. kb_text .. ")",
                                    Default = false,
                                    Callback = function(state)
                                        if state then
                                            if not macro_system.loaded_macros[macro_name] then
                                                local trigger_conn = nil
                                                if data.keybind and data.keybind ~= "None" then
                                                    trigger_conn = setup_macro_keybind(macro_name, data)
                                                end

                                                local keybind_conns = {}
                                                if data.keybinds then
                                                    keybind_conns = setup_keybinds_array(data.keybinds)
                                                end

                                                macro_system.loaded_macros[macro_name] = {
                                                    name = macro_name,
                                                    keybind = data.keybind,
                                                    actions = data.actions,
                                                    connection = trigger_conn,
                                                    keybind_connections = keybind_conns
                                                }

                                                library:Notify("Activated: " .. macro_name)
                                                save_macro_state()
                                            end
                                        else
                                            local macro_data = macro_system.loaded_macros[macro_name]
                                            if macro_data then
                                                if macro_data.connection then
                                                    macro_data.connection:Disconnect()
                                                end

                                                if macro_data.keybind_connections then
                                                    for _, conn in ipairs(macro_data.keybind_connections) do
                                                        if conn then conn:Disconnect() end
                                                    end
                                                end

                                                macro_system.loaded_macros[macro_name] = nil
                                                macro_system.is_running[macro_name] = nil
                                                library:Notify("Deactivated: " .. macro_name)
                                                save_macro_state()
                                            end
                                        end
                                    end
                                })

                                active_macro_toggles[macro_name] = toggle
                                library:Notify("Toggle created for: " .. macro_name)
                            end
                        end
                    end
                end
            })

            group_config:AddLabel("Active Macros")

            local delete_confirm_name = ""
            group_config:AddButton({
                Text = "Delete Macro",
                Func = function()
                    if not selected_macro_name or selected_macro_name == "" then
                        library:Notify("Select a macro to delete!")
                        return
                    end

                    if delete_confirm_name ~= selected_macro_name then
                        delete_confirm_name = selected_macro_name
                        library:Notify("Click again to confirm delete: " .. selected_macro_name)
                        return
                    end

                    delete_confirm_name = ""
                    if delete_macro(selected_macro_name) then
                        local toggle = active_macro_toggles[selected_macro_name]
                        if toggle then
                            if toggle.Value then
                                toggle:SetValue(false)
                            end
                            active_macro_toggles[selected_macro_name] = nil
                        end

                        local macro_data = macro_system.loaded_macros[selected_macro_name]
                        if macro_data then
                            if macro_data.connection then
                                macro_data.connection:Disconnect()
                            end
                            if macro_data.keybind_connections then
                                for _, conn in ipairs(macro_data.keybind_connections) do
                                    if conn then conn:Disconnect() end
                                end
                            end
                            macro_system.loaded_macros[selected_macro_name] = nil
                            macro_system.is_running[selected_macro_name] = nil
                        end

                        if current_macro_name == selected_macro_name then
                            macro_system.current_actions = {}
                            actions_list:SetActions({})
                            current_macro_name = ""
                            if macro_name_input then
                                macro_name_input:SetValue("")
                            end
                            if Options.MacroSaveKeybind then
                                Options.MacroSaveKeybind:SetValue({"None", "Press", {}})
                            end
                        end

                        saved_dropdown:SetValues(get_macros())
                        library:Notify("Deleted: " .. selected_macro_name)
                        selected_macro_name = ""
                        save_macro_state()
                    end
                end
            })

            group_config:AddButton({
                Text = "Reload Macros",
                Func = function()
                    local saved = get_macros()
                    if saved_dropdown then
                        saved_dropdown:SetValues(saved)
                        library:Notify("Reloaded " .. #saved .. " macro(s)")
                    end
                end
            })

            group_config:AddButton({
                Text = "Load into Builder",
                Func = function()
                    local enabled_macros = {}
                    for macro_name, toggle in pairs(active_macro_toggles) do
                        if toggle and toggle.Value then
                            table.insert(enabled_macros, macro_name)
                        end
                    end

                    if #enabled_macros == 0 then
                        library:Notify("Enable a macro toggle to load it!")
                        return
                    elseif #enabled_macros > 1 then
                        library:Notify("Multiple macros enabled! Disable all but one to edit.")
                        return
                    end

                    local macro_name = enabled_macros[1]
                    local data = load_macro(macro_name)
                    if data then
                        macro_system.current_actions = {}

                        for _, action in ipairs(data.actions or {}) do
                            table.insert(macro_system.current_actions, action)
                        end

                        if data.keybinds then
                            for _, kb in ipairs(data.keybinds) do
                                table.insert(macro_system.current_actions, {
                                    type = "keybind",
                                    tool = kb.tool,
                                    key = kb.key
                                })
                            end
                        end

                        actions_list:SetActions(macro_system.current_actions)
                        current_macro_name = macro_name
                        if macro_name_input then
                            macro_name_input:SetValue(current_macro_name)
                        end

                        if Options.MacroSaveKeybind then
                            local kb = (data.keybind and data.keybind ~= "None" and data.keybind ~= "") and data.keybind or "None"
                            Options.MacroSaveKeybind:SetValue({kb, "Press", {}})
                        end

                        library:Notify("Loaded: " .. current_macro_name)
                    end
                end
            })

            group_config:AddDivider()

            local test_running = false
            group_config:AddButton({
                Text = "Test Macro",
                Func = function()
                    if test_running then return end
                    if #macro_system.current_actions == 0 then
                        library:Notify("No actions to test!")
                        return
                    end
                    test_running = true
                    library:Notify("Running macro...")
                    task.spawn(function()
                        run_macro(macro_system.current_actions)
                        test_running = false
                    end)
                end
            })

            task.spawn(function()
                task.wait(0.5)
                local macros_to_load = load_macro_state()
                if #macros_to_load > 0 then
                    library:Notify(string.format("Restoring %d macro(s) from previous session...", #macros_to_load))

                    local dropdown_selection = {}
                    for _, macro_name in ipairs(macros_to_load) do
                        dropdown_selection[macro_name] = true
                    end

                    if saved_dropdown then
                        saved_dropdown:SetValue(dropdown_selection)
                    end

                    task.wait(0.2)

                    for _, macro_name in ipairs(macros_to_load) do
                        local toggle = active_macro_toggles[macro_name]
                        if toggle then
                            toggle:SetValue(true)
                        end
                    end
                end
            end)
        end

        do
            local group_ui = Tabs.Interface:AddLeftGroupbox("UI Settings")

            group_ui:AddLabel("General Settings")
            
            do
                group_ui:AddToggle("chat_logger", {
                    Text = "Chat Logger",
                    Default = false,
                    Callback = function(state)
                        if state then
                            local success, result = pcall(function()
                                local LoggerGui = loadstring(game:HttpGet(DEFAULT_RAW .. "DEPENDENCIES/Chatlogger.lua"))()
                                return LoggerGui.new(cheat_client, utility)
                            end)

                            if success then
                                cheat_client.chat_logger_instance = result
                            else
                                warn("[Chat Logger] Failed to load:", result)
                            end
                        else
                            if cheat_client.chat_logger_instance then
                                cheat_client.chat_logger_instance:Unload()
                                cheat_client.chat_logger_instance = nil
                            end
                        end
                    end
                })
            end

            group_ui:AddToggle("notifications", {
                Text = "Notifications",
                Default = cheat_client.config.notifications,
                Callback = function(state)
                    cheat_client.config.notifications = state
                    if state then
                    else
                    end
                end
            })

            group_ui:AddSlider("notification_volume", {
                Text = "Notification Volume",
                Default = cheat_client.config.notification_volume or 5,
                Min = 0,
                Max = 10,
                Rounding = 1,
                Compact = false,
                Callback = function(value)
                    cheat_client.config.notification_volume = value
                end
            })

            group_ui:AddToggle("blatant_mode", {
                Text = "Blatant Mode",
                Default = cheat_client.config.blatant_mode,
                Callback = function(state)
                    cheat_client.config.blatant_mode = state
		            mem:SetItem("blatant", tostring(state))

                    local function updateBlatantFeature(featureName)
                        local toggle = Toggles[featureName]
                        if not toggle then return end

                        if state then
                            toggle:SetDisabled(false)

                            if toggle.Value ~= nil then
                                toggle:SetValue(toggle.Value)
                            end

                            if toggle.TextLabel then
                                toggle.TextLabel.TextColor3 = Library.Scheme.FontColor
                                Library.Registry[toggle.TextLabel].TextColor3 = "FontColor"
                            end
                        else
                            if toggle.Value then
                                toggle:SetValue(false)
                            end

                            toggle:SetDisabled(true)

                            if toggle.TextLabel then
                                toggle.TextLabel.TextColor3 = Library.Scheme.Red
                                Library.Registry[toggle.TextLabel].TextColor3 = "Red"
                            end
                        end
                    end

                    for _, featureName in pairs(shared.blatant_features) do
                        updateBlatantFeature(featureName)
                    end
                end
            })

            if Toggles.blatant_mode then
                Toggles.blatant_mode:SetValue(cheat_client.config.blatant_mode)
            end

            group_ui:AddDivider()

            group_ui:AddLabel("Safety & Security")

            group_ui:AddToggle("auto_panic", {
                Text = "Auto Panic",
                Default = cheat_client.config.auto_panic or false,
                Callback = function(state)
                    cheat_client.config.auto_panic = state
                end
            })

            group_ui:AddDropdown("AnticheatMode", {
                Text = "Anti-Cheat Mode",
                Values = {"Normal", "Kick"},
                Default = anticheat_mode == "Kick" and 2 or 1,
                Tooltip = "Normal: Silent bypass | Kick: Locks you in kick loop on detection (requires reload to apply)",
                Callback = function(value)
                    cheat_client.config.anticheat_mode = value
                    pcall(function()
                        if writefile then
                            writefile("HYDROXIDE/anticheat_mode.txt", value)
                        end
                    end)
                end
            })

            group_ui:AddDropdown("auto_panic_options", {
                Text = "Panic Conditions",
                Values = {"Unload on mod join", "Unload on Illusionist join"},
                Default = 1,
                Multi = true,
                Callback = function(value)
                    cheat_client.config.auto_panic_options = value
                end
            })

            group_ui:AddDivider()
            group_ui:AddLabel("Webhook Notifications")

            group_ui:AddToggle("webhook_show_username", {
                Text = "Show Username in Webhooks",
                Default = cheat_client.config.webhook_show_username ~= false,
                Tooltip = "When enabled, webhooks will show [**username**] prefix",
                Callback = function(state)
                    cheat_client.config.webhook_show_username = state
                end
            })

            group_ui:AddToggle("show_in_artifact_stream", {
                Text = "Show in Artifact Stream",
                Default = cheat_client.config.show_in_artifact_stream,
                Tooltip = "When enabled, artifacts will be posted to the community artifact stream (no personal info shown)",
                Callback = function(state)
                    cheat_client.config.show_in_artifact_stream = state

                    local httpService = Services.HttpService
                    pcall(function()
                        local shared_settings = {}
                        if mem:HasItem("shared_settings") then
                            local success, loaded = pcall(function()
                                return httpService:JSONDecode(mem:GetItem("shared_settings"))
                            end)
                            if success and loaded then
                                shared_settings = loaded
                            end
                        end
                        shared_settings.show_in_artifact_stream = state
                        mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                    end)
                end
            })

            group_ui:AddInput("webhook_url", {
                Default = cheat_client.config.webhook,
                Numeric = false,
                Finished = false,
                Text = "Discord Webhook URL (press enter to apply)",
                Tooltip = "Enter your Discord webhook URL for notifications (persists across serverhops)",
                Placeholder = "https://discord.com/api/webhooks/...",
                Callback = function(value)
                    if value and value ~= "" then
                        if value:match("^https://discord.com/api/webhooks/%d+/%S+$") then
                            cheat_client.config.webhook = value

                            local httpService = Services.HttpService
                            pcall(function()
                                local shared_settings = {}
                                if mem:HasItem("shared_settings") then
                                    local success, loaded = pcall(function()
                                        return httpService:JSONDecode(mem:GetItem("shared_settings"))
                                    end)
                                    if success and loaded then
                                        shared_settings = loaded
                                    end
                                end
                                shared_settings.webhook = value
                                mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                            end)
                        else
                            library:Notify("Invalid webhook URL format!")
                        end
                    else
                        cheat_client.config.webhook = ""

                        local httpService = Services.HttpService
                        pcall(function()
                            local shared_settings = {}
                            if mem:HasItem("shared_settings") then
                                local success, loaded = pcall(function()
                                    return httpService:JSONDecode(mem:GetItem("shared_settings"))
                                end)
                                if success and loaded then
                                    shared_settings = loaded
                                end
                            end
                            shared_settings.webhook = ""
                            mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                        end)
                    end
                end
            })

            group_ui:AddInput("webhook_username", {
                Default = cheat_client.config.webhook_username or "bladee",
                Numeric = false,
                Finished = false,
                Text = "Webhook Username",
                Tooltip = "Custom username for webhook messages (persists across serverhops)",
                Placeholder = "bladee",
                Callback = function(value)
                    local username = (value and value ~= "") and value or "bladee"
                    cheat_client.config.webhook_username = username

                    local httpService = Services.HttpService
                    pcall(function()
                        local shared_settings = {}
                        if mem:HasItem("shared_settings") then
                            local success, loaded = pcall(function()
                                return httpService:JSONDecode(mem:GetItem("shared_settings"))
                            end)
                            if success and loaded then
                                shared_settings = loaded
                            end
                        end
                        shared_settings.webhook_username = username
                        mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                    end)
                end
            })

            group_ui:AddButton({
                Text = "Test Webhook",
                Func = function()
                    if not cheat_client.config.webhook or cheat_client.config.webhook == "" then
                        library:Notify("Please enter a webhook URL first!")
                        return
                    end

                    if not cheat_client.config.webhook:match("^https://discord.com/api/webhooks/%d+/%S+$") then
                        library:Notify("Invalid webhook URL format!")
                        return
                    end

                    library:Notify("Sending test webhook...")

                    local send_webhook = HXD_SEND_WEBHOOK
                    print("[WEBHOOK DEBUG] Function exists:", send_webhook ~= nil)
                    print("[WEBHOOK DEBUG] Function type:", type(send_webhook))
                    print("[WEBHOOK DEBUG] Webhook URL:", cheat_client.config.webhook)

                    local success, result = pcall(function()
                        local content
                        if cheat_client.config.webhook_show_username ~= false then
                            content = string.format("||[**%s**]|| Test message from hydroxide.solutions", plr.Name)
                        else
                            content = "Test message from hydroxide.solutions"
                        end

                        print("[WEBHOOK DEBUG] Calling webhook with content:", content)
                        local res = send_webhook(cheat_client.config.webhook, {
                            username = cheat_client.config.webhook_username or "bladee",
                            content = content
                        })
                        print("[WEBHOOK DEBUG] Webhook returned:", res, type(res))
                        return res
                    end)

                    print("[WEBHOOK DEBUG] pcall success:", success, "result:", result)

                    if success and result then
                        library:Notify("Test webhook sent successfully!")
                    elseif success and not result then
                        library:Notify("Failed to send webhook [1]")
                    else
                        library:Notify("Failed to send webhook [2]: " .. tostring(result))
                    end
                end,
                DoubleClick = false,
                Tooltip = "Send a test message to verify your webhook is working"
            })

            if not LPH_OBFUSCATED then
                group_ui:AddButton({
                    Text = "Debug Info",
                    Func = function()
                        print("=== HYDROXIDE DEBUG INFO ===")

                        print("\n[Feature Connections]")
                        if cheat_client.feature_connections then
                            local active_count = 0
                            for name, connection in pairs(cheat_client.feature_connections) do
                                local status = connection and "Active" or "Inactive"
                                print(string.format("  %s: %s", name, status))
                                if connection then active_count = active_count + 1 end
                            end
                            print(string.format("  Total Active: %d", active_count))
                        end

                        print("\n[Shared Connections]")
                        if shared then
                            if shared.connections then
                                local conn_count = 0
                                for _, _ in pairs(shared.connections) do
                                    conn_count = conn_count + 1
                                end
                                print(string.format("  Total Connections: %d", conn_count))
                            end

                            if shared.hidden_connections then
                                local hidden_count = 0
                                for _, _ in pairs(shared.hidden_connections) do
                                    hidden_count = hidden_count + 1
                                end
                                print(string.format("  Hidden Connections: %d", hidden_count))
                            end

                            if shared.drawing_containers then
                                print("\n[Drawing Containers]")
                                local total_drawings = 0
                                for container_name, drawings in pairs(shared.drawing_containers) do
                                    local count = #drawings
                                    total_drawings = total_drawings + count
                                    if count > 0 then
                                        print(string.format("  %s: %d drawings", container_name, count))
                                    end
                                end
                                print(string.format("  Total Drawings: %d", total_drawings))
                            end
                        end

