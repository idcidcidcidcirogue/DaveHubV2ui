
            local server_ids = load_servers()

            local function join_server(server_id)
                if cs:HasTag(plr.Character, "Danger") and not (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value) then
                    repeat
                        rs.Heartbeat:Wait()
                    until not cs:HasTag(plr.Character, "Danger") or (Toggles and Toggles.ignore_danger and Toggles.ignore_danger.Value)
                end
                rps.Requests.JoinPrivateServer:FireServer(server_id)
            end

            local function refresh_dropdown()
                server_ids = load_servers()
                if Options.PrivateServerDropdown then
                    Options.PrivateServerDropdown:SetValues(server_ids)
                    if #server_ids > 0 then
                        Options.PrivateServerDropdown:SetValue(server_ids[1])
                    end
                end
            end

            group_ps:AddDropdown("PrivateServerDropdown", {
                Text = "Saved Servers",
                Values = server_ids,
                Default = #server_ids > 0 and server_ids[1] or nil,
                Multi = false,
                Callback = function(value) end
            })

            group_ps:AddButton({
                Text = "Copy Code",
                Func = function()
                    local server_id = Options.PrivateServerDropdown.Value
                    if server_id and server_id ~= "" then
                        if setclipboard then
                            setclipboard(server_id)
                            library:Notify("Copied code: " .. server_id, 3)
                        else
                            library:Notify("setclipboard not available", 3)
                        end
                    else
                        library:Notify("Please select a server", 3)
                    end
                end
            })

            group_ps:AddButton({
                Text = "Join Selected Server",
                DoubleClick = true,
                Func = function()
                    local server_id = Options.PrivateServerDropdown.Value
                    if server_id and server_id ~= "" then
                        join_server(server_id)
                        library:Notify("Joining private server: " .. server_id, 3)
                    else
                        library:Notify("Please select a server", 3)
                    end
                end
            })

            group_ps:AddDivider()

            group_ps:AddInput("CustomPrivateServer", {
                Text = "Server Code",
                Placeholder = "Enter server code...",
                ClearTextOnFocus = false,
            })

            group_ps:AddButton({
                Text = "Join Server Code",
                DoubleClick = true,
                Func = function()
                    local server_id = Options.CustomPrivateServer.Value
                    if server_id and server_id ~= "" then
                        join_server(server_id)
                        library:Notify("Joining private server: " .. server_id, 3)
                    else
                        library:Notify("Please enter a valid server ID", 3)
                    end
                end
            })

            group_ps:AddButton({
                Text = "Add to Saved Servers",
                Func = function()
                    local server_id = Options.CustomPrivateServer.Value
                    if server_id and server_id ~= "" then
                        for _, id in ipairs(server_ids) do
                            if id == server_id then
                                library:Notify("Server already in list", 3)
                                return
                            end
                        end
                        table.insert(server_ids, server_id)
                        save_servers(server_ids)
                        refresh_dropdown()
                        library:Notify("Added server: " .. server_id, 3)
                    else
                        library:Notify("Please enter a server ID", 3)
                    end
                end
            })

            group_ps:AddButton({
                Text = "Delete Selected Server",
                Func = function()
                    local server_id = Options.PrivateServerDropdown.Value
                    if server_id and server_id ~= "" then
                        for i, id in ipairs(server_ids) do
                            if id == server_id then
                                table.remove(server_ids, i)
                                save_servers(server_ids)
                                refresh_dropdown()
                                library:Notify("Deleted server: " .. server_id, 3)
                                return
                            end
                        end
                        library:Notify("Server not found in list", 3)
                    else
                        library:Notify("Please select a server", 3)
                    end
                end
            })
        end

        do
            local trinket_bot = {
                path_points = {},
                point_visualizations = {},
                visualize_enabled = false,
                path_running = false,
                current_path_name = "",
                session_loot = {},
                session_start_time = 0,
                moderator_detected = false,
                pending_artifact_logs = {},
                pending_pickup_ids = {}
            }

            cheat_client.trinket_bot = trinket_bot

            local visited_positions = {}
            local collected_trinket_ids = {}
            local COLLECTED_IDS_MAX_SIZE = 500
            local pending_pickup_ids = trinket_bot.pending_pickup_ids
            local active_tween_data = {tween = nil, connection = nil}

            local function mark_trinket_collected(trinket_id_value)
                local count = 0
                for _ in pairs(collected_trinket_ids) do
                    count = count + 1
                    if count > COLLECTED_IDS_MAX_SIZE then
                        collected_trinket_ids = {}
                        break
                    end
                end
                collected_trinket_ids[trinket_id_value] = true
            end

            local PENDING_PICKUP_MAX_SIZE = 100
            local function queue_pending_pickup(trinket_id_value)
                table.insert(pending_pickup_ids, trinket_id_value)
                while #pending_pickup_ids > PENDING_PICKUP_MAX_SIZE do
                    table.remove(pending_pickup_ids, 1)
                end
            end

            local kick_debounce = false
            local kick_after_path = false
            local kick_trinket_name = ""

            local proximity_warnings = {}
            local mana_initialized = false
            local emergency_gate_requested = nil
            local current_gate_section = 0
            local player_encounters = {}
            local emergency_resume_mode = false
            local INPUT_BLOCKED = false

            utility:Connection(plrs.PlayerRemoving, function(player)
                player_encounters[player.UserId] = nil
                proximity_warnings[player.UserId] = nil
            end)

            local function Get(value)
                local success, result = pcall(function()
                    return rps.Requests.Get:InvokeServer(utf8.char(65532) .. "\240\159\152\131", value)[value]
                end)
                return success and result or nil
            end

            local function blockInputs()
                INPUT_BLOCKED = true
                cas:BindAction(
                    "BlockMouse",
                    function(actionName, inputState, inputObject)
                        if INPUT_BLOCKED then
                            return Enum.ContextActionResult.Sink
                        end
                    end,
                    false,
                    Enum.UserInputType.MouseButton1,
                    Enum.UserInputType.MouseButton2
                )
            end

            local function unblockInputs()
                INPUT_BLOCKED = false
                cas:UnbindAction("BlockMouse")
            end

            local function already_visited_position(pos)
                for _, visited_pos in ipairs(visited_positions) do
                    if (pos - visited_pos).Magnitude < 5 then
                        return true
                    end
                end
                return false
            end

            local function restore_bot_state()
                if plr and plr.Character then
                    local character = plr.Character
                    local huma = FindFirstChildOfClass(character, "Humanoid")

                    for _, part in ipairs(character:GetDescendants()) do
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

            local function create_point_visualization(position, is_wait_point, is_gate_point)
                local sphere = Instance.new("Part")
                sphere.Shape = Enum.PartType.Ball
                sphere.Size = Vector3.new(2, 2, 2)
                sphere.Position = position
                sphere.Anchored = true
                sphere.CanCollide = false
                sphere.Material = Enum.Material.Neon

                if is_gate_point then
                    sphere.Color = Color3.fromRGB(255, 105, 180)
                elseif is_wait_point then
                    sphere.Color = Color3.fromRGB(0, 100, 255)
                else
                    sphere.Color = Color3.fromRGB(255, 255, 255)
                end

                sphere.Transparency = 0.3
                sphere.Name = "2holla"
                sphere.Parent = workspace.Thrown
                return sphere
            end

            local function update_visualizations()
                for _, part in ipairs(trinket_bot.point_visualizations) do
                    if part and part.Parent then
                        pcall(function() part:Destroy() end)
                    end
                end
                trinket_bot.point_visualizations = {}

                if trinket_bot.visualize_enabled then
                    local previous_sphere = nil

                    for i, point in ipairs(trinket_bot.path_points) do
                        local is_gate = point.is_gate_point or false
                        local sphere = create_point_visualization(point.position, point.wait_for_trinket, is_gate)
                        table.insert(trinket_bot.point_visualizations, sphere)

                        local billboard = Instance.new("BillboardGui")
                        billboard.Size = is_gate and UDim2.new(0, 100, 0, 50) or UDim2.new(0, 50, 0, 50)
                        billboard.AlwaysOnTop = true
                        billboard.Adornee = sphere
                        billboard.Parent = hidden_folder
                        table.insert(trinket_bot.point_visualizations, billboard)

                        local label = Instance.new("TextLabel")
                        label.Size = UDim2.new(1, 0, 1, 0)
                        label.BackgroundTransparency = 1

                        if is_gate then
                            label.Text = "G: " .. (point.gate_location or "???")
                            label.TextColor3 = Color3.fromRGB(255, 105, 180)
                        else
                            label.Text = tostring(i)
                            label.TextColor3 = point.wait_for_trinket and Color3.fromRGB(100, 150, 255) or Color3.new(1, 1, 1)
                        end

                        label.TextScaled = true
                        label.Font = Enum.Font.SourceSansBold
                        label.Parent = billboard

                        if previous_sphere then
                            local attachment0 = Instance.new("Attachment")
                            attachment0.Parent = previous_sphere

                            local attachment1 = Instance.new("Attachment")
                            attachment1.Parent = sphere

                            local beam = Instance.new("Beam")
                            beam.Attachment0 = attachment0
                            beam.Attachment1 = attachment1
                            beam.FaceCamera = true
                            beam.Width0 = 0.3
                            beam.Width1 = 0.3
                            beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
                            beam.Transparency = NumberSequence.new(0.3)
                            beam.Parent = sphere

                            table.insert(trinket_bot.point_visualizations, beam)
                        end

                        previous_sphere = sphere
                    end
                end
            end

            local loot_tracking_connection = nil
            local quantity_connections = {}
            local initial_quantities = {}
            local pd_char_connection = nil
            local auto_drop_char_connection = nil
            local auto_drop_backpack_connection = nil

            utility:Connection(plr.CharacterRemoving, function()
                for _, conn in ipairs(quantity_connections) do
                    pcall(function() conn:Disconnect() end)
                end
                quantity_connections = {}
                initial_quantities = {}
            end)

            local function log_pickup(item_name, quantity)
                quantity = quantity or 1
                if trinket_bot.session_loot[item_name] then
                    trinket_bot.session_loot[item_name] = trinket_bot.session_loot[item_name] + quantity
                else
                    trinket_bot.session_loot[item_name] = quantity
                end

                if trinket_bot.pending_artifact_logs and #trinket_bot.pending_artifact_logs > 0 then
                    local pickup_id = table.remove(pending_pickup_ids, 1)

                    if pickup_id and pickup_id ~= "" then
                        local removed = false
                        for i = 1, #trinket_bot.pending_artifact_logs do
                            if removed then break end
                            local log_entry = trinket_bot.pending_artifact_logs[i]
                            if log_entry.artifact_ids then
                                for j = #log_entry.artifact_ids, 1, -1 do
                                    if log_entry.artifact_ids[j] == pickup_id then
                                        table.remove(log_entry.artifact_ids, j)
                                        table.remove(log_entry.artifact_names, j)
                                        library:Notify(string.format("Removed %s from artifact queue by ID (picked up)", item_name))
                                        removed = true
                                        break
                                    end
                                end
                                if log_entry.artifact_names and #log_entry.artifact_names == 0 then
                                    table.remove(trinket_bot.pending_artifact_logs, i)
                                end
                            end
                        end
                    else
                        local removed = false
                        for i = 1, #trinket_bot.pending_artifact_logs do
                            if removed then break end
                            local log_entry = trinket_bot.pending_artifact_logs[i]
                            if log_entry.artifact_names then
                                for j = #log_entry.artifact_names, 1, -1 do
                                    if log_entry.artifact_names[j] == item_name then
                                        table.remove(log_entry.artifact_names, j)
                                        if log_entry.artifact_ids then
                                            table.remove(log_entry.artifact_ids, j)
                                        end
                                        library:Notify(string.format("Removed %s from artifact queue (picked up)", item_name))
                                        removed = true
                                        break
                                    end
                                end
                                if #log_entry.artifact_names == 0 then
                                    table.remove(trinket_bot.pending_artifact_logs, i)
                                end
                            end
                        end
                    end
                end
            end

            local function start_loot_tracking()
                trinket_bot.session_loot = {}
                trinket_bot.session_start_time = os.clock()
                initial_quantities = {}

                if loot_tracking_connection then
                    loot_tracking_connection:Disconnect()
                end
                for _, conn in ipairs(quantity_connections) do
                    pcall(function() conn:Disconnect() end)
                end
                quantity_connections = {}

                if plr.Backpack then
                    for _, item in pairs(plr.Backpack:GetDescendants()) do
                        if item:IsA("IntValue") and item.Name == "Quantity" and item.Parent:IsA("Tool") then
                            local tool_name = item.Parent.Name
                            initial_quantities[tool_name] = item.Value

                            local conn = utility:Connection(item:GetPropertyChangedSignal("Value"), function()
                                if not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                                    return
                                end
                                local baseline = initial_quantities[tool_name] or 0
                                local current_session = trinket_bot.session_loot[tool_name] or 0
                                local new_amount = item.Value - baseline - current_session
                                if new_amount > 0 then
                                    log_pickup(tool_name, new_amount)
                                end
                            end)
                            table.insert(quantity_connections, conn)
                        end
                    end
                end

                if not plr.Backpack then
                    warn("[Loot Tracking] Backpack not found, skipping ChildAdded connection")
                    return
                end

                loot_tracking_connection = utility:Connection(plr.Backpack.ChildAdded, function(child)
                    if not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                        return
                    end

                    if not child:IsA("Tool") then return end

                    task.wait(0.5)
                    if FindFirstChild(child, "SilverValue") then
                        local tool_name = child.Name

                        if not initial_quantities[tool_name] then
                            initial_quantities[tool_name] = 0
                        end

                        log_pickup(tool_name)
                        task.wait(1)

                        local quantity_value = FindFirstChild(child, "Quantity")
                        if quantity_value and quantity_value:IsA("IntValue") then
                            local conn = utility:Connection(quantity_value:GetPropertyChangedSignal("Value"), function()
                                if not (mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true") then
                                    return
                                end
                                local baseline = initial_quantities[tool_name] or 0
                                local current_session = trinket_bot.session_loot[tool_name] or 0
                                local new_amount = quantity_value.Value - baseline - current_session
                                if new_amount > 0 then
                                    log_pickup(tool_name, new_amount)
                                end
                            end)
                            table.insert(quantity_connections, conn)
                        end
                    end
                end)
            end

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

            local function format_loot_summary()
                local elapsed_time = os.clock() - trinket_bot.session_start_time
                local hours = math.floor(elapsed_time / 3600)
                local minutes = math.floor((elapsed_time % 3600) / 60)
                local seconds = math.floor(elapsed_time % 60)

                local summary = string.format("**Inventory Value**: %d\n**Session: %dh %dm %ds**\n", get_inventory_value(), hours, minutes, seconds)
                if not trinket_bot.session_loot or not next(trinket_bot.session_loot) then
                    summary = summary .. "No items collected"
                    return summary
                end

                local items = {}
                for item_name, count in pairs(trinket_bot.session_loot) do
                    table.insert(items, {name = item_name, count = count})
                end

                table.sort(items, function(a, b)
                    return a.count > b.count
                end)

                for _, item in ipairs(items) do
                    summary = summary .. string.format("%dx %s\n", item.count, item.name)
                end

                return summary
            end

            local function SmoothTeleport(target, is_trinket_teleport)
                is_trinket_teleport = is_trinket_teleport or false

                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                    return
                end

                if shared.is_unloading then
                    return
                end

                local root = plr.Character.HumanoidRootPart
                local targetPosition

                if typeof(target) == "CFrame" then
                    targetPosition = target.Position
                elseif typeof(target) == "Vector3" then
                    targetPosition = target
                elseif typeof(target) == "Instance" and target:IsA("BasePart") then
                    targetPosition = target.Position
                else
                    warn("Invalid target for SmoothTeleport:", target)
                    return
                end

                local current_position = root.Position
                local distance = (targetPosition - current_position).Magnitude
                if distance > 1500 then
                    library:Notify(string.format("!! Attempted teleport of %.0f studs! Stopping path... (if this is a bug DM work at a pizza place bot)", distance))
                    trinket_bot.path_running = false
                    return
                end

                local character = plr.Character
                if character then
                    local humanoid = FindFirstChildOfClass(character, "Humanoid")
                    if humanoid then
                        humanoid:SetStateEnabled(5, false)
                        humanoid:ChangeState(3)
                    end
                end

                local connection
                connection = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                    if shared.is_unloading then
                        if connection then
                            connection:Disconnect()
                            connection = nil
                            active_tween_data.connection = nil
                        end
                        return
                    end

                    if plr.Character then
                        for _, v in pairs(plr.Character:GetDescendants()) do
                            if v:IsA("BasePart") then
                                v.Velocity = Vector3.new()
                                v.CanCollide = false
                            end
                        end
                    end
                end))

                local distance = (root.Position - targetPosition).Magnitude
                local speed = Options.TrinketBotSpeed and Options.TrinketBotSpeed.Value or 100
                local time = distance / speed

                local tweenInfo = TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
                local tween = ts:Create(root, tweenInfo, {CFrame = CFrame.new(targetPosition)})

                active_tween_data.tween = tween
                active_tween_data.connection = connection

                tween:Play()

                local completed = false
                local unload_connection
                unload_connection = utility:Connection(tween.Completed, function()
                    completed = true
                    if unload_connection then
                        unload_connection:Disconnect()
                    end
                end)

                while not completed and not shared.is_unloading and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                    task.wait()
                end

                if shared.is_unloading or not trinket_bot.path_running or trinket_bot.moderator_detected then
                    tween:Cancel()
                end

                if not shared.is_unloading and is_trinket_teleport then
                    task.wait(0.25)
                end

                if character then
                    local humanoid = FindFirstChildOfClass(character, "Humanoid")
                    if humanoid then
                        humanoid:SetStateEnabled(5, true)
                        humanoid:ChangeState(5)
                    end

                    if shared.is_unloading then
                        for _, part in ipairs(character:GetDescendants()) do
                            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                if part.Name == "Head" or part.Name == "Torso" then
                                    part.CanCollide = true
                                else
                                    part.CanCollide = false
                                end
                            end
                        end
                    end
                end

                if connection then
                    connection:Disconnect()
                end

                active_tween_data.tween = nil
                active_tween_data.connection = nil
            end

            local function getPing()
                local success, ping = pcall(function()
                    return Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping'):GetValue()
                end)
                return success and ping or 0
            end

            local function IsPlayerNearPosition(position, radius)
                radius = radius or 65
                for _, other_player in next, plrs:GetPlayers() do
                    if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                        local distance = (other_player.Character.HumanoidRootPart.Position - position).Magnitude
                        if distance <= radius then
                            return true, other_player.Name
                        end
                    end
                end
                return false, nil
            end

            local function detectTrinketArea(trinket_position)
                if not FindFirstChild(ws, "AreaMarkers") then return "None" end

                local LocationName = "None"
                local LocationNumSq = math.huge
                local Area = ws.AreaMarkers

                for i, v in pairs(Area:GetChildren()) do
                    local diff = trinket_position - v.Position
                    local distSq = diff.X * diff.X + diff.Y * diff.Y + diff.Z * diff.Z
                    if distSq < LocationNumSq then
                        LocationName = v.Name
                        LocationNumSq = distSq
                    end
                end

                return LocationName
            end

            local function Gate(where, expected_destination)
                if not trinket_bot.path_running then
                    return false
                end

                if currently_dropping then
                    library:Notify("Waiting for item drop to complete before gating...")
                    while currently_dropping and trinket_bot.path_running do
                        task.wait(0.1)
                    end

                    local character = plr.Character
                    if character and cs:HasTag(character, "Danger") then
                        library:Notify("Item dropped - waiting for Danger to clear before gating...")
                        local danger_cleared = false
                        local danger_conn
                        danger_conn = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                            if instance == character then
                                danger_cleared = true
                                if danger_conn then danger_conn:Disconnect() end
                            end
                        end)

                        while not danger_cleared and trinket_bot.path_running do
                            task.wait(0.1)
                        end
                        if danger_conn then danger_conn:Disconnect() end

                        if danger_cleared then
                            library:Notify("Danger cleared after item drop - proceeding with gate")
                        end
                    end
                end

                if active_tween_data.tween then
                    active_tween_data.tween:Cancel()
                    active_tween_data.tween = nil
                end
                if active_tween_data.connection then
                    active_tween_data.connection:Disconnect()
                    active_tween_data.connection = nil
                end

                if plr.Character then
                    local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                    if humanoid then
                        humanoid:SetStateEnabled(5, true)
                        humanoid:ChangeState(5)
                    end
                end

                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                    warn("Character not found")
                    return false
                end

                local gateTool = FindFirstChild(plr.Character, "Gate") or FindFirstChild(plr.Backpack, "Gate")
                if not gateTool then
                    warn("Gate tool not found")
                    return false
                end

                if FindFirstChild(plr.Backpack, "Gate") then
                    plr.Character.Humanoid:EquipTool(plr.Backpack["Gate"])
                    task.wait(0.3)
                end

                local CollectionService = Services.CollectionService
                if CollectionService:HasTag(plr.Character, "SnapCool") then
                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                    if cs:HasTag(plr.Character, "Danger") then
                        if stay_in_server then
                            library:Notify("SnapCool + Danger active but staying in server - waiting for both to clear...")
                            while (CollectionService:HasTag(plr.Character, "SnapCool") or cs:HasTag(plr.Character, "Danger")) and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                task.wait(0.1)
                            end
                            library:Notify("SnapCool and Danger cleared - proceeding with gate")
                        else
                            library:Notify("SnapCool active while in Danger - cannot gate safely!")
                            return false
                        end
                    else
                        library:Notify("Waiting for SnapCool to expire before gating...")
                        local snap_timeout = 0
                        local max_timeout = stay_in_server and 999999 or 100

                        while CollectionService:HasTag(plr.Character, "SnapCool") and snap_timeout < max_timeout and not emergency_gate_requested do
                            task.wait(0.1)
                            snap_timeout = snap_timeout + 1
                            if not trinket_bot.path_running then
                                return false
                            end

                            if cs:HasTag(plr.Character, "Danger") then
                                if stay_in_server then
                                    library:Notify("Danger appeared while waiting for SnapCool - waiting for both to clear...")
                                    while (CollectionService:HasTag(plr.Character, "SnapCool") or cs:HasTag(plr.Character, "Danger")) and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                        task.wait(0.1)
                                    end
                                    library:Notify("SnapCool and Danger cleared - proceeding with gate")
                                    break
                                else
                                    library:Notify("Entered Danger while waiting for SnapCool - aborting gate!")
                                    return false
                                end
                            end
                        end

                        if snap_timeout >= max_timeout and not stay_in_server then
                            library:Notify("SnapCool timeout - gate aborted")
                            return false
                        end

                        if not CollectionService:HasTag(plr.Character, "SnapCool") and not cs:HasTag(plr.Character, "Danger") then
                            library:Notify("SnapCool expired - proceeding with gate")
                        end
                    end
                end

                local character = plr.Character
                local mana = FindFirstChild(character, "Mana")
                if not mana then
                    warn("Mana not found")
                    return false
                end

                if character and cs:HasTag(character, "Danger") then
                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                    local has_player_nearby = false
                    local closest_player_name = ""
                    local closest_player_distance = math.huge

                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                        local current_pos = plr.Character.HumanoidRootPart.Position
                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                local distance = (other_player.Character.HumanoidRootPart.Position - current_pos).Magnitude

                                if distance <= 250 then
                                    has_player_nearby = true
                                    if distance < closest_player_distance then
                                        closest_player_distance = distance
                                        closest_player_name = other_player.Name
                                    end
                                end
                            end
                        end
                    end

                    if has_player_nearby then
                        library:Notify(string.format("In danger with %s within %.0f studs - gating away despite danger", closest_player_name, closest_player_distance))
                    elseif stay_in_server then
                        library:Notify("In danger but staying in server - waiting for danger to clear")
                        repeat
                            task.wait(0.1)
                        until not cs:HasTag(character, "Danger") or trinket_bot.moderator_detected
                        if trinket_bot.moderator_detected then
                            return false
                        end
                        library:Notify("Danger cleared - continuing gate execution")
                    else
                        library:Notify("In danger but no players within 250 studs (likely from item drop or mobs??) - waiting for danger to clear")
                        repeat
                            task.wait(0.1)
                        until not cs:HasTag(character, "Danger") or trinket_bot.moderator_detected
                        if trinket_bot.moderator_detected then
                            return false
                        end
                        library:Notify("Danger cleared - continuing gate execution")
                    end
                end

                if not mana_initialized and vim then
                    task.wait(0.3)
                    local charge_key = Enum.KeyCode.G
                    vim:SendKeyEvent(true, charge_key, false, game)
                    task.wait(0.15)
                    vim:SendKeyEvent(false, charge_key, false, game)
                    task.wait(0.2)
                    mana_initialized = true
                end

                blockInputs()
                task.delay(5, function()
                    if INPUT_BLOCKED then
                        unblockInputs()
                    end
                end)

                local is_azael = Get and Get("Race") == "Azael"
                local has_philosophers_stone = false
                if FindFirstChild(plr.Character, "Artifacts") then
                    local artifacts = plr.Character.Artifacts
                    if FindFirstChild(artifacts, "PhilosophersStone") then
                        has_philosophers_stone = true
                    end
                end

                local in_danger = character and cs:HasTag(character, "Danger")
                if is_azael and not in_danger then
                    if mana.Value <= 15 then
                        utility:charge_mana_until(15)
                    end
                elseif has_philosophers_stone then
                    if mana.Value < 60 then
                        utility:charge_mana_until(60)
                    end
                else
                    local ping = getPing()
                    local ping_adjustment = ping / 900

                    local base_target = 79
                    local adjusted_target = base_target - (ping_adjustment * 50)
                    adjusted_target = math.clamp(adjusted_target, 75, 83)

                    if mana.Value > 83 then
                        utility:decharge_mana()
                        while mana.Value > 83 and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                            task.wait(0.05)
                        end
                    end

                    if mana.Value < adjusted_target then
                        utility:charge_mana_until(adjusted_target)
                    end
                end

                task.wait(0.05)
                utility:RightClick()
                task.wait(0.8)

                if FindFirstChild(gateTool, "PsuedoChatted") then
                    gateTool.PsuedoChatted:FireServer(where)
                end

                if INPUT_BLOCKED then
                    unblockInputs()
                end

                local post_gate_wait_start = tick()
                while tick() - post_gate_wait_start < 2.5 and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                    if FindFirstChild(character, "NoFall") then
                        task.wait(1.5)

                        if character and FindFirstChild(character, "HumanoidRootPart") then
                            local post_gate_position = character.HumanoidRootPart.Position

                            if expected_destination then
                                local distance_to_destination = (post_gate_position - expected_destination).Magnitude

                                if distance_to_destination > 700 then
                                    library:Notify(string.format("BACKFIRE detected (%.0f studs from expected destination)", distance_to_destination))
                                    return false
                                end

                                library:Notify(string.format("Successfully gated to %s (%.0f studs from destination)", where, distance_to_destination))
                                return true
                            end

                            library:Notify(string.format("Successfully gated to %s", where))
                            return true
                        else
                            warn("Character lost during gate verification")
                            return false
                        end
                    end
                    task.wait(0.1)
                end

                warn("Gate teleportation failed: NoFall not found after 2.5s")
                return false
            end

            local function CheckForTrinkets()
                local root = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")
                if not root then return end

                local trinkets = {}
                local ignore_ice = not (Toggles.PickupIceEssence and Toggles.PickupIceEssence.Value)
                local ignore_scrolls = not (Toggles.PickupScrolls and Toggles.PickupScrolls.Value)
                local selected_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {}
                local pickup_trinkets = Toggles.PickupTrinkets and Toggles.PickupTrinkets.Value
                local pickup_event_items = Toggles.PickupEventItems and Toggles.PickupEventItems.Value
                local min_distance = 350

                for _, object in next, ws:GetChildren() do
                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        local trinketName, trinketColor, trinketZIndex = cheat_client:identify_trinket(object)
                        local should_pickup = true

                        if ignore_ice and trinketName == "Ice Essence" then
                            should_pickup = false
                        elseif trinketName == "Scroll" then
                            should_pickup = not ignore_scrolls
                        else
                            local is_mythic = trinketColor == cheat_client.trinket_colors.mythic.Color
                            local is_artifact = trinketColor == cheat_client.trinket_colors.artifact.Color
                            local is_event = trinketColor == cheat_client.trinket_colors.event.Color
                            local is_common = trinketColor == cheat_client.trinket_colors.common.Color
                            local is_rare = trinketColor == cheat_client.trinket_colors.rare.Color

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
                            if distance <= min_distance and not already_visited_position(object.Position) then
                                table.insert(trinkets, {object = object, distance = distance})
                            end
                        end
                    end
                end

                local child_added_connection
                child_added_connection = utility:Connection(ws.ChildAdded, function(object)
                    if not trinket_bot.path_running then
                        if child_added_connection then
                            child_added_connection:Disconnect()
                        end
                        return
                    end

                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        local trinketName, trinketColor, trinketZIndex = cheat_client:identify_trinket(object)
                        local should_pickup = true

                        if ignore_ice and trinketName == "Ice Essence" then
                            should_pickup = false
                        elseif ignore_phoenix_down and trinketName == "Phoenix Down" then
                            should_pickup = false
                        elseif ignore_azael_horn and trinketName == "Azael Horn" then
                            should_pickup = false
                        elseif trinketName == "Scroll" then
                            should_pickup = not ignore_scrolls
                        elseif not pickup_trinkets then
                            local is_mythic = trinketColor == cheat_client.trinket_colors.mythic.Color
                            local is_artifact = trinketColor == cheat_client.trinket_colors.artifact.Color
                            local is_event = trinketColor == cheat_client.trinket_colors.event.Color
                            should_pickup = is_mythic or is_artifact or is_event
                        end

                        if should_pickup then
                            local distance = (object.Position - root.Position).Magnitude
                            if distance <= min_distance and not already_visited_position(object.Position) then
                                table.insert(trinkets, {object = object, distance = distance})
                            end
                        end
                    end
                end)

                table.sort(trinkets, function(a, b)
                    return a.distance < b.distance
                end)

                local currentPos = root.Position
                while #trinkets > 0 and trinket_bot.path_running and not shared.is_unloading and not emergency_gate_requested and not trinket_bot.moderator_detected do
                    table.sort(trinkets, function(a, b)
                        return (a.object.Position - currentPos).Magnitude < (b.object.Position - currentPos).Magnitude
                    end)

                    local trinketData = table.remove(trinkets, 1)
                    if trinketData and trinketData.object and trinketData.object.Parent then
                        local trinket_position = trinketData.object.Position
                        local trinket_id = FindFirstChild(trinketData.object, "ID")

                        SmoothTeleport(trinket_position, true)
                        table.insert(visited_positions, trinket_position)
                        if #visited_positions > 1000 then
                            table.remove(visited_positions, 1)
                        end
                        currentPos = trinket_position
                        task.wait(0.18)

                        local click_detector = FindFirstChild(trinketData.object, "ClickDetector", true)
                        if click_detector then
                            if trinket_id and trinket_id:IsA("StringValue") then
                                queue_pending_pickup(trinket_id.Value)
                            end
                            fireclickdetector(click_detector)
                            task.wait(0.18)

                            if trinket_id and trinket_id:IsA("StringValue") then
                                mark_trinket_collected(trinket_id.Value)
                            end
                        end
                    end
                end

                if child_added_connection then
                    child_added_connection:Disconnect()
                end
            end

            local function ScanTrinketsOnly()
                local root = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")
                if not root then return end

                local trinkets = {}
                local ignore_ice = not (Toggles.PickupIceEssence and Toggles.PickupIceEssence.Value)
                local ignore_scrolls = not (Toggles.PickupScrolls and Toggles.PickupScrolls.Value)
                local selected_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {}
                local pickup_trinkets = Toggles.PickupTrinkets and Toggles.PickupTrinkets.Value
                local pickup_event_items = Toggles.PickupEventItems and Toggles.PickupEventItems.Value
                local min_distance = 350

                for _, object in next, ws:GetChildren() do
                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        local trinketName, trinketColor, trinketZIndex = cheat_client:identify_trinket(object)
                        local should_pickup = true

                        if ignore_ice and trinketName == "Ice Essence" then
                            should_pickup = false
                        elseif trinketName == "Scroll" then
                            should_pickup = not ignore_scrolls
                        else
                            local is_mythic = trinketColor == cheat_client.trinket_colors.mythic.Color
                            local is_artifact = trinketColor == cheat_client.trinket_colors.artifact.Color
                            local is_event = trinketColor == cheat_client.trinket_colors.event.Color
                            local is_common = trinketColor == cheat_client.trinket_colors.common.Color
                            local is_rare = trinketColor == cheat_client.trinket_colors.rare.Color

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
                            if distance <= min_distance and not already_visited_position(object.Position) then
                                table.insert(trinkets, {object = object, distance = distance})
                            end
                        end
                    end
                end

                if #trinkets > 0 then
                    warn(string.format("Scanned %d trinkets in dangerous area (not looting)", #trinkets))
                end
            end

            local function InAir()
                local root = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")
                if not root then return false end

                local rayOrigin = root.Position
                local rayDirection = Vector3.new(0, -100, 0)
                local raycastParams = RaycastParams.new()
                raycastParams.FilterDescendantsInstances = {plr.Character}
                raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

                local result = ws:Raycast(rayOrigin, rayDirection, raycastParams)
                return result == nil
            end

            local function is_moderator(player)
                if not player then return false end

                if cheat_client and cheat_client.mod_list and table.find(cheat_client.mod_list, player.UserId) then
                    return true
                end

                local success, isInGroup = pcall(function()
                    return player:IsInGroup(4556484)
                end)
                if success and isInGroup then
                    local role = player:GetRoleInGroup(4556484)
                    if role ~= "Guest" then
                        return true
                    end
                end

                return false
            end

            local function has_observe(player)
                if not player then return false end

                if FindFirstChild(player, "Backpack") and FindFirstChild(player.Backpack, "Observe") then
                    return true
                end

                if player.Character and FindFirstChild(player.Character, "Observe") then
                    return true
                end

                return false
            end

            local teleport_debounce = false
            local function TrinketBotServerhop(reason, skip_test_mode_check)
                if not skip_test_mode_check and trinket_bot.test_mode then
                    library:Notify(string.format("Serverhop blocked (test mode): %s", reason or "Unknown"))
                    return
                end

                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                if stay_in_server then
                    library:Notify(string.format("Serverhop blocked (stay in server): %s", reason or "Unknown"))
                    if utility then
                        utility:plain_webhook(string.format("@here Serverhop blocked (stay in server): %s", reason or "Unknown"))
                    end
                    return
                end

                if trinket_bot.current_path_name and trinket_bot.current_path_name ~= "" then
                    mem:SetItem("trinket_bot_path", trinket_bot.current_path_name)
                end

                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    local pos = plr.Character.HumanoidRootPart.Position
                    mem:SetItem("lastPlayerPosition", string.format("%s,%s,%s", pos.X, pos.Y, pos.Z))
                end

                if utility then
                    utility:add_server_to_history(game.JobId)
                end

                local current_count = 0
                if mem:HasItem("serverhop_count") then
                    current_count = tonumber(mem:GetItem("serverhop_count")) or 0
                end

                if current_count > 0 and current_count % 10 == 0 and utility then
                    utility:clear_server_history()
                    library:Notify("Server cache cleared (10 serverhops)")
                end

                local httpService = Services.HttpService
                local settings_to_save = {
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
                pcall(function()
                    mem:SetItem("trinket_bot_settings", httpService:JSONEncode(settings_to_save))
                end)

                if reason and utility then
                    local boiii = reason:lower():find("repeat encounter") or reason:lower():find("unfriendly player")

                    if boiii then
                        utility:plain_webhook(reason)
                    else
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
                            title = string.format("Serverhop #%d | %s", current_count + 1, reason),
                            description = description,
                            color = 0x36ff79,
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

                if not shared.on_teleport_setup then
                    shared.on_teleport_setup = true
                    shared.on_teleport_connection = plr.OnTeleport:Connect(function(State)
                        if teleport_debounce then
                            return
                        end
                        teleport_debounce = true

                        local queue_func = queueteleport or queue_on_teleport
                        if queue_func then
                            local success, err = pcall(function()
                                local load = loader_script
                                if readfile and isfile and isfile("bazaar_loader.lua") then
                                    load = [[local code=readfile("bazaar_loader.lua") local fn,compileErr=loadstring(code) if not fn then print("[QUEUE ERROR] Compile failed:",compileErr) print("[QUEUE DEBUG] Code preview:",code:sub(1,200)) return end local s,runErr=pcall(fn) if not s then print("[QUEUE ERROR] Runtime failed:",runErr) print("[QUEUE DEBUG] Traceback:",debug.traceback()) end]]
                                end
                                queue_func(load)
                            end)

                            if not success then
                                utility:plain_webhook(string.format("FAILED to queue script: %s", tostring(err)))
                            end
                        else
                            utility:plain_webhook("WARNING: queueteleport/queue_on_teleport not available - script will NOT auto-load!")
                        end
                    end)
                end

                if trinket_bot.pending_artifact_logs and #trinket_bot.pending_artifact_logs > 0 then
                    library:Notify(string.format("Sending %d queued artifact log(s) before serverhop", #trinket_bot.pending_artifact_logs))

                    local embeds = {}
                    local webhook_url = nil
                    local username = nil

                    local mythic_artifacts = {
                        ["Rift Gem"] = true,
                        ["Mysterious Artifact"] = true,
                        ["Azael Horn"] = true,
                        ["Amulet of the White King"] = true
                    }
                    local artifact_tier = {
                        ["Lannis's Amulet"] = true,
                        ["Night Stone"] = true,
                        ["Howler Friend"] = true
                    }
                    local phoenix_items = {
                        ["Phoenix Down"] = true,
                        ["Phoenix Flower"] = true
                    }

                    local has_mythic = false
                    local has_artifact = false
                    local has_phoenix = false

                    for _, log_data in ipairs(trinket_bot.pending_artifact_logs) do
                        if not log_data.artifact_names or #log_data.artifact_names == 0 then
                            continue
                        end

                        table.insert(embeds, log_data.embed)
                        if not webhook_url then
                            webhook_url = log_data.webhook_url
                            username = log_data.username
                        end

                        for _, artifact_name in ipairs(log_data.artifact_names) do
                            if mythic_artifacts[artifact_name] then
                                has_mythic = true
                            elseif artifact_tier[artifact_name] then
                                has_artifact = true
                            elseif phoenix_items[artifact_name] then
                                has_phoenix = true
                            end
                        end
                    end

                    local role_pings = {}
                    if has_mythic then
                        table.insert(role_pings, "<@&1460283107218428109>")
                    end
                    if has_artifact then
                        table.insert(role_pings, "<@&1455341994711711955>")
                    end
                    if has_phoenix then
                        table.insert(role_pings, "<@&1460283196028752013>")
                    end

                    local ping_content = #role_pings > 0 and table.concat(role_pings, " ") or ""

                    if #embeds > 0 and webhook_url then
                        local embed_count = #embeds
                        task.spawn(function()
                            local success, result = pcall(function()
                                return HXD_SEND_WEBHOOK(webhook_url, {
                                    username = username,
                                    content = ping_content,
                                    embeds = embeds
                                })
                            end)
                            if not success then
                                library:Notify(string.format("Artifact stream error: %s", tostring(result)))
                            elseif result == false then
                                library:Notify("Artifact stream webhook failed (check console for details)")
                            else
                                library:Notify(string.format("Sent %d artifact(s) to stream", embed_count))
                            end
                        end)
                    end

                    trinket_bot.pending_artifact_logs = {}
                end

                local serverhop_success = false
                if InAir() then
                    serverhop_success = utility:Serverhop()
                else
                    pcall(function()
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end)
                    task.wait(0.1)
                    serverhop_success = utility:Serverhop()
                end

                if not serverhop_success then
                    library:Notify("!! SERVERHOP FAILED - retrying... !!")
                    if utility then
                        utility:plain_webhook("@here SERVERHOP FAILED - retrying serverhop...")
                    end

                    pcall(function()
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end)
                    task.wait(1)

                    serverhop_success = utility:Serverhop()
                    if not serverhop_success then
                        local character = plr.Character

                        if character and cs:HasTag(character, "Danger") then
                            library:Notify("!! SERVERHOP FAILED - In combat, waiting for danger to clear !!")
                            utility:plain_webhook("@here SERVERHOP FAILED - In combat, waiting for danger to clear then retrying")

                            local danger_cleared = false
                            local danger_connection

                            danger_connection = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                                if instance == character then
                                    danger_cleared = true
                                    if danger_connection then
                                        danger_connection:Disconnect()
                                        danger_connection = nil
                                    end
                                end
                            end)

                            while not danger_cleared do
                                task.wait(0.1)
                            end

                            library:Notify("Danger cleared - retrying serverhop now!")
                            utility:plain_webhook("Danger cleared after combat - retrying serverhop")

                            pcall(function()
                                rps.Requests.ReturnToMenu:InvokeServer()
                            end)
                            task.wait(0.1)

                            local final_serverhop = utility:Serverhop()
                            if not final_serverhop then
                                library:Notify("!! SERVERHOP STILL FAILED after danger cleared - kicking !!")
                                utility:plain_webhook("@here SERVERHOP FAILED even after danger cleared - kicking for safety")
                                task.wait(0.5)
                                plr:Kick("Serverhop failed after danger cleared - Kicked for safety.")
                            end
                            return
                        end

                        library:Notify("!! SERVERHOP RETRY FAILED - kicking for safety !!")
                        if utility then
                            utility:plain_webhook("@here SERVERHOP RETRY FAILED - kicking for safety")
                        end
                        task.wait(0.5)
                        plr:Kick("Serverhop failed after retry - Kicked for safety.")
                    end
                end
            end

            local function SafeServerhop(reason, skip_test_mode_check, skip_gate_escape)
                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    local pos = plr.Character.HumanoidRootPart.Position
                    mem:SetItem("lastPlayerPosition", string.format("%s,%s,%s", pos.X, pos.Y, pos.Z))
                end

                if not plr.Character or not cs:HasTag(plr.Character, "Danger") then
                    library:Notify("Not in danger - returning to menu")
                    trinket_bot.path_running = false
                    pcall(function()
                        rps.Requests.ReturnToMenu:InvokeServer()
                    end)
                    TrinketBotServerhop(reason, skip_test_mode_check)
                    return
                end

                library:Notify("In danger! Attempting escape before serverhop...")
                local escaped = false
                local CollectionService = Services.CollectionService

                if not skip_gate_escape and not escaped and trinket_bot.path_points and #trinket_bot.path_points > 0 and plr.Character then
                    if not CollectionService:HasTag(plr.Character, "SnapCool") then
                        for idx, point in ipairs(trinket_bot.path_points) do
                            if point.is_gate_point then
                                library:Notify(string.format("Escape: Gating to point %d", idx))
                                local gate_success = Gate(point.gate_location)
                                if gate_success then
                                    library:Notify("Escape gate successful!")
                                    escaped = true
                                    task.wait(0.5)
                                    break
                                end
                            end
                        end
                    else
                        library:Notify("SnapCool active - cannot gate")
                    end
                end

                if not escaped and trinket_bot.path_points and #trinket_bot.path_points > 0 and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    local current_pos = plr.Character.HumanoidRootPart.Position

                    local start_idx = 1
                    local min_dist = math.huge
                    for idx, point in ipairs(trinket_bot.path_points) do
                        if not point.is_gate_point then
                            local dist = (point.position - current_pos).Magnitude
                            if dist < min_dist then
                                min_dist = dist
                                start_idx = idx
                            end
                        end
                    end

                    if min_dist <= 300 then
                        library:Notify(string.format("Escape: Traversing from point %d", start_idx))
                        local last_pos = current_pos
                        local points_traversed = 0

                        for idx = start_idx, #trinket_bot.path_points do
                            local point = trinket_bot.path_points[idx]
                            if not point.is_gate_point then
                                local dist_from_last = (point.position - last_pos).Magnitude
                                if dist_from_last <= 300 then
                                    SmoothTeleport(point.position)
                                    last_pos = point.position
                                    points_traversed = points_traversed + 1
                                    task.wait(0.2)

                                    if plr.Character and not cs:HasTag(plr.Character, "Danger") then
                                        library:Notify(string.format("Escaped after %d points!", points_traversed))
                                        escaped = true
                                        break
                                    end

                                    if points_traversed >= 10 then
                                        library:Notify("Traversed 10 points - stopping")
                                        break
                                    end
                                else
                                    break
                                end
                            end
                        end
                    end
                end

                if not escaped and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    local current_pos = plr.Character.HumanoidRootPart.Position
                    local escape_offset = Vector3.new(math.random(-300, 300), 0, math.random(-300, 300))
                    library:Notify("Escape: Moving to random nearby position")
                    SmoothTeleport(current_pos + escape_offset)
                    task.wait(0.5)
                end

                if plr.Character and cs:HasTag(plr.Character, "Danger") then
                    library:Notify("Waiting for danger to clear...")
                    local danger_cleared = false
                    local danger_conn
                    danger_conn = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                        if instance == plr.Character then
                            danger_cleared = true
                            if danger_conn then danger_conn:Disconnect() end
                        end
                    end)

                    while not danger_cleared do
                        task.wait(0.1)
                    end
                    if danger_conn then danger_conn:Disconnect() end
                    library:Notify("Danger cleared!")
                end

                trinket_bot.path_running = false
                pcall(function()
                    rps.Requests.ReturnToMenu:InvokeServer()
                end)
                TrinketBotServerhop(reason .. (escaped and " (escaped)" or " (escape failed)"), skip_test_mode_check)
            end

            local function handle_moderator_detection(moderator_player)
                if not moderator_player then return end

                local mod_name = moderator_player.Name
                local mem_key = "moderator_encounter_" .. mod_name

                local encounter_count = 1
                if mem:HasItem(mem_key) then
                    encounter_count = tonumber(mem:GetItem(mem_key)) or 1
                    encounter_count = encounter_count + 1
                end

                mem:SetItem(mem_key, tostring(encounter_count))

                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                trinket_bot.moderator_detected = true
                trinket_bot.path_running = false

                if stay_in_server then
                    library:Notify(string.format("!! MODERATOR %s DETECTED (encounter %d) - RESETTING & RETURNING TO MENU (stay in server) !!", mod_name, encounter_count))

                    if utility then
                        utility:plain_webhook(string.format("@here Moderator %s detected (encounter %d) - Resetting character (stay in server mode)", mod_name, encounter_count))
                    end

                    if plr.Character and FindFirstChild(plr.Character, "Humanoid") then
                        plr.Character:BreakJoints()
                    end

                    local respawn_connection
                    respawn_connection = utility:Connection(plr.CharacterAdded, function(new_character)
                        if respawn_connection then
                            respawn_connection:Disconnect()
                        end

                        task.wait(1)

                        if rps.Requests and FindFirstChild(rps.Requests, "ReturnToMenu") then
                            library:Notify("Character respawned - returning to menu")
                            rps.Requests.ReturnToMenu:InvokeServer()
                        else
                            library:Notify("ERROR: ReturnToMenu not found!")
                        end
                    end)
                elseif encounter_count >= 3 then
                    library:Notify(string.format("!! MODERATOR %s ENCOUNTERED %d TIMES - TERMINATING BOT SESSION !!", mod_name, encounter_count))

                    if utility then
                        utility:plain_webhook(string.format("@everyone Encountered moderator %s over %d serverhops, terminating bot session", mod_name, encounter_count))
                    end

                    task.wait(0.5)
                    plr:Kick(string.format("Moderator %s encountered %d times - Bot session terminated", mod_name, encounter_count))
                elseif plr.Character and cs:HasTag(plr.Character, "Danger") then
                    library:Notify(string.format("!! MODERATOR %s DETECTED WHILE IN DANGER - KICKING IMMEDIATELY !!", mod_name))

                    if utility then
                        utility:plain_webhook(string.format("@everyone Moderator %s detected while in Danger - kicking immediately (encounter %d/3)", mod_name, encounter_count))
                    end

                    task.wait(0.5)
                    plr:Kick(string.format("Moderator %s detected while in danger", mod_name))
                else
                    library:Notify(string.format("!! MODERATOR %s DETECTED (encounter %d/3) - IMMEDIATE SERVERHOP !!", mod_name, encounter_count))

                    TrinketBotServerhop(string.format("Moderator %s detected (encounter %d/3)", mod_name, encounter_count), true)
                end
            end

            local function isEVILtool(Tool)
                local NAME = Tool.Name
                local conditions = Options.EmergencyServerhopConditions and Options.EmergencyServerhopConditions.Value
                if not conditions then return false end
                if not table.find(conditions, NAME) then return false end --if not in list dont do checks

                local myPosition = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character.HumanoidRootPart.Position
                local ToolPos = Tool.Parent:FindFirstChild("HumanoidRootPart") and Tool.Parent.HumanoidRootPart.Position
                if not myPosition or not ToolPos then
                    return true
                end

                local distance = (myPosition - ToolPos).Magnitude
                if distance > 650 and (NAME == "Manus Dei" or NAME == "Fimbulvetr" or NAME == "Celeritas") then
                    return false
                elseif NAME == "Opal Shard" and distance > 1000 then
                    return false
                end

                return true
            end

            local currently_dropping = false
            local droppedTools = {}

            local function ExecutePath(test_mode)
                if not cheat_client or not cheat_client.config then
                    return
                end

                test_mode = test_mode or false
                trinket_bot.test_mode = test_mode

                droppedTools = {}
                currently_dropping = false

                local serverhop_count = 0
                if mem:HasItem("serverhop_count") then
                    serverhop_count = tonumber(mem:GetItem("serverhop_count")) or 0
                end

                trinket_bot.connections = trinket_bot.connections or {}
                trinket_bot.illu_connections = trinket_bot.illu_connections or {}
                trinket_bot.gnav_connections = trinket_bot.gnav_connections or {}
                local auto_trinket_connection
                local trinket_added_connection
                local proximity_connection
                local mod_connection
                local death_connection
                local illu_connections = trinket_bot.illu_connections
                local position_lock_connection
                local temp_connection
                local affected_bricks = {}
                local emergency_serverhop_connection
                local glassmask_connection
                local glassmask_thrown_connection

                local function track_connection(name, conn)
                    trinket_bot.connections[name] = conn
                    return conn
                end

                if cheat_client and cheat_client.config and not cheat_client.config.blatant_mode and serverhop_count < 1 then
                    library:Notify("Blatant Mode must be enabled to run paths!")
                    if mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                        if utility and utility.plain_webhook then
                            utility:plain_webhook("failed to start: blatant mode not enabled - Kicking (dm the bot if this is an error)")
                        end
                        task.wait(1)
                        plr:Kick("Bot failed to start: Blatant Mode not enabled")
                    end
                    return
                end

                if #trinket_bot.path_points == 0 then
                    library:Notify("No points in path!")
                    if mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                        if utility and utility.plain_webhook then
                            utility:plain_webhook(string.format("BOT FAILED TO START: No path points loaded - Kicking (serverhop_count=%d)", serverhop_count))
                        end
                        task.wait(1)
                        plr:Kick("Bot failed to start: No path points loaded")
                    end
                    return
                end

                if trinket_bot.path_running then
                    library:Notify("Path already running!")
                    return
                end

                trinket_bot.path_running = true

                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                    trinket_bot.path_running = false
                    library:Notify("Character not found!")
                    return
                end

                local root = plr.Character.HumanoidRootPart
                local first_point = trinket_bot.path_points[1] and trinket_bot.path_points[1].position

                if not first_point or typeof(first_point) ~= "Vector3" then
                    trinket_bot.path_running = false
                    library:Notify("Invalid path data! Please reload or recreate the path.")
                    return
                end

                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                local skip_distance = trinket_bot.skip_distance_check or false

                if skip_distance then
                    library:Notify("Skipping distance check (mid-path resume after emergency gate)")
                    trinket_bot.skip_distance_check = false
                elseif not stay_in_server then
                    local distance_to_first = (root.Position - first_point).Magnitude
                    if distance_to_first > 400 then
                        trinket_bot.path_running = false
                        library:Notify(string.format("Too far from first point! Distance: %.1f studs (max: 400)", distance_to_first))
                        if not test_mode and mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                            utility:plain_webhook(string.format("**BOT KICKED**: Too far from first point (%.1f studs, max: 400) @here", distance_to_first))
                            task.wait(1)
                            plr:Kick(string.format("Too far from first point: %.1f studs (max: 400)", distance_to_first))
                        end
                        return
                    end
                end

                local stay_in_server_manual = Toggles.StayInServer and Toggles.StayInServer.Value or false
                if not stay_in_server_manual then
                    local proximity_check_distance = Options.ProximityCheck and Options.ProximityCheck.Value or 0
                    if proximity_check_distance > 0 then
                        local bot_pos = root.Position
                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                local distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                                if distance <= proximity_check_distance then
                                    trinket_bot.path_running = false
                                    library:Notify(string.format("Player %s is within %d studs! Cannot start path.", other_player.Name, math.floor(proximity_check_distance)))
                                    if not test_mode and mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                                        TrinketBotServerhop(string.format("Player %s within %d studs at spawn! Cannot start path - Serverhopping", other_player.Name, math.floor(proximity_check_distance)))
                                    end
                                    return
                                end
                            end
                        end
                    end
                end

                library:Notify(test_mode and "Starting test path..." or "Starting path...")

                visited_positions = {}
                collected_trinket_ids = {}
                trinket_bot.pending_pickup_ids = {}
                pending_pickup_ids = trinket_bot.pending_pickup_ids

                if Toggles.auto_trinket then
                    Toggles.auto_trinket:SetValue(false)
                end

                if not test_mode then
                    mem:SetItem("botstarted", "true")
                    if not mem:HasItem("serverhop_count") then
                        mem:SetItem("serverhop_count", "0")
                    end

                    if trinket_bot.current_path_name and trinket_bot.current_path_name ~= "" then
                        mem:SetItem("trinket_bot_path", trinket_bot.current_path_name)
                    end

                    start_loot_tracking()

                    for _, connection in next, getconnections(plr.Idled) do
                        connection:Disable()
                    end
                end

                local character = plr.Character
                if character then
                    local humanoid = FindFirstChildOfClass(character, "Humanoid")
                    if humanoid then
                        humanoid:SetStateEnabled(5, false)
                        humanoid:ChangeState(3)

                        death_connection = track_connection("death", utility:Connection(humanoid.Died, function()
                            if death_connection then
                                pcall(function() death_connection:Disconnect() end)
                            end

                            trinket_bot.path_running = false
                            pcall(function() library:Notify("Path stopped due to death") end)

                            local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                            if test_mode then
                                pcall(function() library:Notify("You died (test mode - not kicking)") end)
                            elseif stay_in_server then
                                pcall(function() library:Notify("You died (stay in server - not kicking)") end)
                                pcall(function() utility:plain_webhook("@here bot died (stay in server mode)") end)
                            else
                                task.spawn(function()
                                    pcall(function() utility:plain_webhook("@everyone bot died - kicking") end)
                                    task.wait(0.3)
                                    plr:Kick("bot died")
                                end)
                            end
                        end))
                    else
                        trinket_bot.path_running = false
                        if not test_mode and mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                            utility:plain_webhook("@everyone CRITICAL: Humanoid not found in ExecutePath - kicking for safety")
                            library:Notify("CRITICAL: Humanoid not found - kicking")
                            task.wait(0.5)
                            plr:Kick("Humanoid not found - cannot set up death protection")
                        end
                        return
                    end
                else
                    trinket_bot.path_running = false
                    if not test_mode and mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                        utility:plain_webhook("@everyone CRITICAL: Character not found in ExecutePath - kicking for safety")
                        library:Notify("CRITICAL: Character not found - kicking")
                        task.wait(0.5)
                        plr:Kick("Character not found - cannot set up death protection")
                    end
                    return
                end

                for _, other_player in next, plrs:GetPlayers() do
                    if other_player ~= plr and is_moderator(other_player) then
                        handle_moderator_detection(other_player)
                        return
                    end
                end

                if Toggles.SkipIllusionist and Toggles.SkipIllusionist.Value then
                    for _, other_player in next, plrs:GetPlayers() do
                        if other_player ~= plr and has_observe(other_player) then
                            library:Notify("Illusionist detected! Serverhopping.")
                            TrinketBotServerhop(string.format("Illusionist in server; %s - Serverhopping", other_player.Name))
                            return
                        end
                    end
                end

                mod_connection = track_connection("mod", utility:Connection(Services.Players.PlayerAdded, function(player)
                    if is_moderator(player) then
                        handle_moderator_detection(player)
                    end
                end))

                local glassmask_connection, glassmask_thrown_connection
                local fimbul_escape_in_progress = false
                local function handle_glassmask_detection(object)
                    if object.Name == "GlassMask" and not fimbul_escape_in_progress then
                        if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                            local bot_pos = plr.Character.HumanoidRootPart.Position
                            task.wait(0.1)

                            if object:IsA("BasePart") then
                                local mask_pos = object:IsA("BasePart") and object.Position

                                if mask_pos then
                                    local distance = (mask_pos - bot_pos).Magnitude

                                    if distance <= 300 then
                                        fimbul_escape_in_progress = true
                                        if glassmask_connection then glassmask_connection:Disconnect() end
                                        if glassmask_thrown_connection then glassmask_thrown_connection:Disconnect() end

                                        local nearby_players = {}
                                        for _, other_player in next, plrs:GetPlayers() do
                                            if other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                local player_distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                                                if player_distance <= 700 then
                                                    local rogue_name = cheat_client:get_name(other_player) or "Unknown"
                                                    table.insert(nearby_players, string.format("- %s (%s)", rogue_name, other_player.Name))
                                                end
                                            end
                                        end

                                        local player_list = #nearby_players > 0 and table.concat(nearby_players, "\n") or "- None"
                                        library:Notify(string.format("!! FIMBULVETR/MANUS DEI detected %.0f studs away !!", distance))

                                        if utility then
                                            utility:plain_webhook(string.format("@everyone Fimbulvetr/Manus detected!\n\npossible opps:\n%s", player_list))
                                        end

                                        SafeServerhop(string.format("Fimbulvetr/Manus Dei detected %.0f studs away", distance))
                                    end
                                end
                            end
                        end
                    end
                end

                glassmask_connection = track_connection("glassmask", utility:Connection(workspace.ChildAdded, handle_glassmask_detection))
                if FindFirstChild(workspace, "Thrown") then
                    glassmask_thrown_connection = track_connection("glassmask_thrown", utility:Connection(workspace.Thrown.ChildAdded, handle_glassmask_detection))
                end

                if Toggles.SkipIllusionist and Toggles.SkipIllusionist.Value then
                    for _, other_player in next, plrs:GetPlayers() do
                        if other_player ~= plr then
                            task.spawn(function()
                                local backpack = FindFirstChild(other_player, "Backpack")
                                if not backpack then
                                    backpack = other_player:WaitForChild("Backpack", 10)
                                end
                                if not backpack then return end

                                if has_observe(other_player) then
                                    library:Notify("Illusionist in server! Serverhopping.")
                                    TrinketBotServerhop(string.format("Illusionist in server; %s has Observe - Serverhopping", other_player.Name))
                                    return
                                end

                                local conn = utility:Connection(backpack.ChildAdded, function(child)
                                    if child.Name == "Observe" then
                                        library:Notify("Illusionist detected! Serverhopping.")
                                        TrinketBotServerhop(string.format("Illusionist detected; %s acquired Observe - Serverhopping", other_player.Name))
                                    end
                                end)
                                table.insert(illu_connections, conn)
                            end)

                            local char_conn = utility:Connection(other_player.CharacterAdded, function(character)
                                task.wait(0.5)
                                if has_observe(other_player) then
                                    library:Notify("Illusionist respawned! Serverhopping.")
                                    TrinketBotServerhop(string.format("Illusionist detected; %s respawned with Observe - Serverhopping", other_player.Name))
                                end
                            end)
                            table.insert(illu_connections, char_conn)
                        end
                    end

                    local player_added_conn = utility:Connection(Services.Players.PlayerAdded, function(player)
                        if player == plr then return end

                        task.spawn(function()
                            local backpack = FindFirstChild(player, "Backpack")
                            if not backpack then
                                backpack = player:WaitForChild("Backpack", 10)
                            end
                            if not backpack then return end

                            task.wait(0.5)

                            if has_observe(player) then
                                library:Notify("Illusionist joined! Serverhopping.")
                                TrinketBotServerhop(string.format("Illusionist joined; %s with Observe - Serverhopping", player.Name))
                                return
                            end

                            local bp_conn = utility:Connection(backpack.ChildAdded, function(child)
                                if child.Name == "Observe" then
                                    library:Notify("Illusionist joined! Serverhopping.")
                                    TrinketBotServerhop(string.format("Illusionist joined; %s acquired Observe - Serverhopping", player.Name))
                                end
                            end)
                            table.insert(illu_connections, bp_conn)
                        end)

                        local char_added_conn = utility:Connection(player.CharacterAdded, function(character)
                            task.wait(0.5)
                            if has_observe(player) then
                                library:Notify("Illusionist respawned! Serverhopping.")
                                TrinketBotServerhop(string.format("Illusionist respawned; %s with Observe - Serverhopping", player.Name))
                            end
                        end)
                        table.insert(illu_connections, char_added_conn)
                    end)
                    table.insert(illu_connections, player_added_conn)
                end

                proximity_warnings = {}
                local emergency_gate_in_progress = false
                local critical_serverhop_sent = false

                local emergency_serverhop_connection
                local emergency_conditions = Options.EmergencyServerhopConditions and Options.EmergencyServerhopConditions.Value or {}

                if next(emergency_conditions) ~= nil then
                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                    if not stay_in_server then
                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and other_player.Character then
                                for _, tool in next, other_player.Character:GetChildren() do
                                    if tool:IsA("Tool") and isEVILtool(tool) then
                                        library:Notify(string.format("Player %s already has %s - instant serverhop!", other_player.Name, tool.Name))
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("Player %s (%s) has dangerous item: %s - instant serverhop (detected on bot start)", other_player.Name, other_player.UserId, tool.Name))
                                        break
                                    end
                                end
                            end
                        end
                    end

                    emergency_serverhop_connection = track_connection("emergency_serverhop", utility:Connection(ws.Live.DescendantAdded, function(descendant)
                        if not trinket_bot.path_running then return end
                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                        if stay_in_server then return end

                        if descendant:IsA("Tool") and isEVILtool(descendant) then
                            local owner_player = nil
                            local ancestor = descendant.Parent

                            while ancestor and ancestor ~= ws.Live do
                                if ancestor:IsA("Model") then
                                    owner_player = plrs:GetPlayerFromCharacter(ancestor)
                                    if owner_player then break end
                                end
                                ancestor = ancestor.Parent
                            end

                            if owner_player and owner_player ~= plr then
                                library:Notify(string.format("Player %s has %s - instant serverhop!", owner_player.Name, descendant.Name))
                                trinket_bot.path_running = false
                                TrinketBotServerhop(string.format("Player %s (%s) has dangerous item: %s - instant serverhop", owner_player.Name, owner_player.UserId, descendant.Name))
                            elseif not owner_player then
                                library:Notify(string.format("Dangerous item %s detected in server - instant serverhop!", descendant.Name))
                                trinket_bot.path_running = false
                                TrinketBotServerhop(string.format("Dangerous item %s detected in server - instant serverhop (no owner identified)", descendant.Name))
                            end
                        end
                    end))
                end

                local function get_proximity_distance()
                    return Options.ProximityCheck and Options.ProximityCheck.Value or 0
                end

                local function emergency_path_traverse(current_pos, player_name)
                    library:Notify("Emergency gate failed - attempting path traversal escape")

                    local nearest_index = 1
                    local nearest_distance = math.huge
                    for i, point in ipairs(trinket_bot.path_points) do
                        local distance = (point.position - current_pos).Magnitude
                        if distance < nearest_distance then
                            nearest_distance = distance
                            nearest_index = i
                        end
                    end

                    local function find_reachable_points(start_index, direction)
                        local reachable = {}
                        local last_pos = current_pos
                        local step = direction == "forward" and 1 or -1

                        for i = start_index + step, direction == "forward" and #trinket_bot.path_points or 1, step do
                            local point = trinket_bot.path_points[i]
                            if not point.is_gate_point then
                                local distance = (point.position - last_pos).Magnitude
                                if distance <= 450 then
                                    table.insert(reachable, i)
                                    last_pos = point.position
                                else
                                    break
                                end
                            end
                        end

                        return reachable
                    end

                    local forward_points = find_reachable_points(nearest_index, "forward")
                    local reverse_points = find_reachable_points(nearest_index, "reverse")

                    local points_to_traverse = #forward_points > #reverse_points and forward_points or reverse_points
                    local direction_name = #forward_points > #reverse_points and "forward" or "reverse"

                    if #points_to_traverse == 0 then
                        library:Notify("No reachable escape points - serverhopping immediately")
                        return true
                    end

                    library:Notify(string.format("Emergency escape: traversing %s (%d points)", direction_name, #points_to_traverse))

                    for _, point_index in ipairs(points_to_traverse) do
                        if not trinket_bot.path_running then
                            library:Notify("Bot manually stopped during emergency escape")
                            return false
                        end

                        local point = trinket_bot.path_points[point_index]
                        library:Notify(string.format("Emergency escape: moving to point %d/%d", point_index, #trinket_bot.path_points))
                        SmoothTeleport(point.position)
                        task.wait(1.5)

                        if plr.Character and not cs:HasTag(plr.Character, "Danger") then
                            library:Notify("Danger cleared during emergency escape - serverhopping")
                            return true
                        end
                    end

                    library:Notify("Emergency escape: reached safe point, waiting for Danger to clear (Stop Bot to abort)")
                    while plr.Character and cs:HasTag(plr.Character, "Danger") and trinket_bot.path_running do
                        task.wait(0.1)
                    end

                    if not trinket_bot.path_running then
                        library:Notify("Bot manually stopped during Danger wait")
                        return false
                    end

                    library:Notify("Danger cleared after emergency escape - serverhopping")
                    return true
                end

                local gnav_detected = false
                local gnav_player_name = nil
                local gnav_connections = trinket_bot.gnav_connections
                local ice_dragon_skip_index = nil
                local shrieker_detected_at_point = nil
                local kick_gate_handled = false

                local function detect_shrieker_near_position(position, radius)
                    radius = radius or 150
                    if not ws.Live then return false, nil, 0 end

                    for _, child in pairs(ws.Live:GetChildren()) do
                        if child:IsA("Model") and string.match(child.Name, ".Shrieker") then
                            local shrieker_root = FindFirstChild(child, "HumanoidRootPart")
                            if shrieker_root then
                                local distance = (shrieker_root.Position - position).Magnitude
                                if distance <= radius then
                                    return true, child.Name, distance
                                end
                            end
                        end
                    end
                    return false, nil, 0
                end

                local function detect_gnav(player)
                    if not player or player == plr then return end
                    if not trinket_bot.path_running then return end

                    local backpack = FindFirstChild(player, "Backpack")
                    if not backpack then return end

                    local has_flower_god = FindFirstChild(backpack, "Flying Flower God")
                    local has_mushroom_god = FindFirstChild(backpack, "Flying Mushroom God")

                    if has_flower_god or has_mushroom_god then
                        if not gnav_detected then
                            gnav_detected = true
                            gnav_player_name = player.Name
                            local item_name = has_flower_god and "Flying Flower God" or "Flying Mushroom God"
                            library:Notify(string.format("!! GNAV DETECTED: %s has %s - ending path early !!", player.Name, item_name))
                        end
                    end
                end

                do
                    for _, player in next, plrs:GetPlayers() do
                        if player.Character then
                            task.spawn(detect_gnav, player)
                        end

                        local char_conn = utility:Connection(player.CharacterAdded, function(character)
                            task.wait(0.5)
                            task.spawn(detect_gnav, player)
                        end)
                        table.insert(gnav_connections, char_conn)
                    end

                    local player_added_conn = utility:Connection(plrs.PlayerAdded, function(player)
                        local char_conn = utility:Connection(player.CharacterAdded, function(character)
                            task.wait(0.5)
                            task.spawn(detect_gnav, player)
                        end)
                        table.insert(gnav_connections, char_conn)
                    end)
                    table.insert(gnav_connections, player_added_conn)
                end

                proximity_connection = track_connection("proximity", utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                        local bot_pos = plr.Character.HumanoidRootPart.Position
                        local critical_distance = Options.CriticalDistance and Options.CriticalDistance.Value or 60
                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                        if critical_distance > 0 and not critical_serverhop_sent and not stay_in_server then
                            for _, other_player in next, plrs:GetPlayers() do
                                if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                    local distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude

                                    if distance <= critical_distance then
                                        critical_serverhop_sent = true
                                        library:Notify(string.format("!! CRITICAL DANGER: Player %s within %.0f studs - immediate serverhop !!", other_player.Name, distance))
                                        trinket_bot.path_running = false
                                        SafeServerhop(string.format("Player %s within %.0f studs so am serverhopping instantly!!! (dangerously close)", other_player.Name, distance))
                                        return
                                    end
                                end
                            end

                            if ws.Live then
                                for _, child in pairs(ws.Live:GetChildren()) do
                                    if child:IsA("Model") and string.match(child.Name, ".Shrieker") then
                                        local shrieker_root = FindFirstChild(child, "HumanoidRootPart")
                                        if shrieker_root then
                                            local distance = (shrieker_root.Position - bot_pos).Magnitude
                                            if distance <= critical_distance then
                                                critical_serverhop_sent = true
                                                library:Notify(string.format("!! CRITICAL DANGER: Shrieker within %.0f studs - immediate serverhop !!", distance))
                                                trinket_bot.path_running = false
                                                SafeServerhop(string.format("Shrieker within %.0f studs - serverhopping instantly!!! (necromancer attack)", distance))
                                                return
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        if not ice_dragon_skip_index and trinket_bot.path_running then
                            local iceDragon = ws:FindFirstChild("Ice Dragon")
                            if iceDragon then
                                local iceDragonRoot = FindFirstChild(iceDragon, "HumanoidRootPart")
                                if iceDragonRoot then
                                    local dragon_distance = (iceDragonRoot.Position - bot_pos).Magnitude
                                    if dragon_distance <= 175 then
                                        local current_index = 1
                                        local min_dist = math.huge
                                        for idx, pt in ipairs(trinket_bot.path_points) do
                                            local dist = (pt.position - bot_pos).Magnitude
                                            if dist < min_dist then
                                                min_dist = dist
                                                current_index = idx
                                            end
                                        end

                                        for idx = current_index + 1, #trinket_bot.path_points do
                                            local pt = trinket_bot.path_points[idx]
                                            if pt then
                                                if pt.is_gate_point then
                                                    ice_dragon_skip_index = idx
                                                    warn(string.format("Ice Dragon nearby! Skipping to gate point %d", idx))
                                                    library:Notify(string.format("!! ICE DRAGON - skipping to gate point %d !!", idx))
                                                    break
                                                end
                                                local dist_from_dragon = (pt.position - iceDragonRoot.Position).Magnitude
                                                if dist_from_dragon >= 100 then
                                                    ice_dragon_skip_index = idx
                                                    warn(string.format("Ice Dragon nearby! Skipping to point %d (%.0f studs from dragon)", idx, dist_from_dragon))
                                                    library:Notify(string.format("!! ICE DRAGON - skipping to point %d !!", idx))
                                                    break
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end

                    local proximity_check_distance = get_proximity_distance()
                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                    if stay_in_server or proximity_check_distance == 0 then
                        return
                    end

                    if shared.is_unloading or not trinket_bot.path_running then
                        return
                    end

                    if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                        return
                    end

                    local bot_pos = plr.Character.HumanoidRootPart.Position
                    if emergency_gate_in_progress then
                        return
                    end

                    local now = tick()

                    for _, other_player in next, plrs:GetPlayers() do
                        if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                            local distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                            local state = proximity_warnings[other_player.UserId]

                            if distance <= proximity_check_distance then
                                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                                if stay_in_server then
                                    if not state then
                                        proximity_warnings[other_player.UserId] = {
                                            firstSeen = now,
                                            lastSeen = now,
                                            lastNotified = now
                                        }
                                        library:Notify(string.format("Stay in server enabled - ignoring player %s nearby", other_player.Name))
                                    else
                                        state.lastSeen = now
                                    end
                                else
                                    if not state then
                                        proximity_warnings[other_player.UserId] = {
                                            firstSeen = now,
                                            lastSeen = now,
                                            lastNotified = now
                                        }
                                    else
                                        state.lastSeen = now
                                    end

                                    if not emergency_gate_requested then
                                        local encounter_data = player_encounters[other_player.UserId]
                                        if not encounter_data then
                                            player_encounters[other_player.UserId] = {
                                                first_section = current_gate_section,
                                                encounter_count = 1
                                            }
                                            library:Notify(string.format("Player %s detected within %d studs (first encounter)", other_player.Name, math.floor(proximity_check_distance)))

                                            emergency_gate_requested = {
                                                action = "gate_next",
                                                player_name = other_player.Name
                                            }
                                        elseif encounter_data.first_section ~= current_gate_section then
                                            encounter_data.encounter_count = encounter_data.encounter_count + 1
                                            library:Notify(string.format("REPEAT encounter with %s - immediate serverhop (encounter #%d)", other_player.Name, encounter_data.encounter_count))
                                            trinket_bot.path_running = false
                                            SafeServerhop(string.format("Repeat encounter with %s", other_player.Name))
                                            return
                                        else
                                            library:Notify(string.format("Player %s still in same section - emergency gating", other_player.Name))
                                            emergency_gate_requested = {
                                                action = "gate_next",
                                                player_name = other_player.Name
                                            }
                                        end
                                    else
                                        if state and state.lastNotified and now - state.lastNotified >= 3 then
                                            library:Notify(string.format("Player %s still within %d studs (emergency gate pending)", other_player.Name, math.floor(proximity_check_distance)))
                                            state.lastNotified = now
                                        end
                                    end
                                end
                            else
                                if state and now - state.lastSeen > 3 then
                                    proximity_warnings[other_player.UserId] = nil
                                end
                            end
                        end
                    end
                end)))


                local trinkets_list = {}
                for _,object in next, ws:GetChildren() do
                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        trinkets_list[#trinkets_list + 1] = object
                    end
                end

                trinket_added_connection = track_connection("trinket_added", utility:Connection(ws.ChildAdded, function(object)
                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                        trinkets_list[#trinkets_list + 1] = object
                    end
                end))

                auto_trinket_connection = track_connection("auto_trinket", utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                    if not plr.Character or shared.is_unloading or not trinket_bot.path_running then return end

                    if currently_dropping then return end

                    if Toggles.ReequipGateInLoop and Toggles.ReequipGateInLoop.Value then
                        local gate_in_backpack = FindFirstChild(plr.Backpack, "Gate")
                        local gate_equipped = FindFirstChild(plr.Character, "Gate")
                        if gate_in_backpack and not gate_equipped then
                            local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                            if humanoid then
                                humanoid:EquipTool(gate_in_backpack)
                            end
                        end
                    end

                    for i = #trinkets_list, 1, -1 do
                        if not trinkets_list[i] or not trinkets_list[i].Parent then
                            table.remove(trinkets_list, i)
                        end
                    end

                    for _, object in next, trinkets_list do
                        local trinket_name, trinket_color, trinket_zindex = cheat_client:identify_trinket(object)
                        local should_pickup = false
                        local is_special_item = false
                        local selected_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {}

                        if trinket_name == "Azael Horn" or trinket_name == "Phoenix Down" or trinket_name == "Phoenix Flower" then
                            is_special_item = true
                            should_pickup = selected_mythics_artifacts[trinket_name] == true
                        elseif trinket_name == "Ice Essence" then
                            is_special_item = true
                            should_pickup = Toggles.PickupIceEssence and Toggles.PickupIceEssence.Value
                        elseif trinket_name == "Scroll" then
                            is_special_item = true
                            should_pickup = Toggles.PickupScrolls and Toggles.PickupScrolls.Value
                        end

                        if not is_special_item then
                            local is_common = trinket_color == cheat_client.trinket_colors.common.Color
                            local is_rare = trinket_color == cheat_client.trinket_colors.rare.Color
                            local is_mythic = trinket_color == cheat_client.trinket_colors.mythic.Color
                            local is_artifact = trinket_color == cheat_client.trinket_colors.artifact.Color
                            local is_event = trinket_color == cheat_client.trinket_colors.event.Color

                            if is_mythic or is_artifact then
                                should_pickup = selected_mythics_artifacts[trinket_name] == true
                            elseif is_event then
                                should_pickup = Toggles.PickupEventItems and Toggles.PickupEventItems.Value
                            elseif is_common or is_rare then
                                should_pickup = Toggles.PickupTrinkets and Toggles.PickupTrinkets.Value
                            end
                        end

                        if should_pickup then
                            local click_detector = FindFirstChild(object, "ClickDetector", true)
                            local distance = plr:DistanceFromCharacter(object.CFrame.Position)
                            local dist = 9e9

                            if click_detector then
                                dist = click_detector.MaxActivationDistance
                            end

                            if click_detector and distance > 0 and distance < dist then
                                local trinket_id = FindFirstChild(object, "ID")
                                if trinket_id and trinket_id:IsA("StringValue") then
                                    queue_pending_pickup(trinket_id.Value)
                                end
                                fireclickdetector(click_detector)
                            end
                        end
                    end
                end)))

                local container
                if game.PlaceId == 5208655184 then
                    container = FindFirstChild(ws, "Map")
                elseif game.PlaceId == 3541987450 then
                    container = ws
                end

                local affected_bricks = {}
                if container then
                    for _, v in next, container:GetChildren() do
                        local should_disable = false
                        if v:IsA("BasePart") and FindFirstChild(v, "TouchInterest") then
                            if not (cheat_client.safe_bricks[v.Name] or cheat_client.must_touch[v.BrickColor.Number]) then
                                should_disable = true
                            elseif v.Name == "Fire" then
                                should_disable = true
                            end

                            if should_disable and v.CanTouch then
                                affected_bricks[v] = true
                                v.CanTouch = false
                            end
                        end
                    end
                end

                local monsters = FindFirstChild(workspace, "MonstersSpawns") or FindFirstChild(workspace, "MonsterSpawns")
                if monsters and FindFirstChild(monsters, "Triggers") then
                    for _, obj in ipairs(monsters.Triggers:GetDescendants()) do
                        if obj and obj.ClassName == "Part" then
                            pcall(function()
                                obj.CanTouch = false
                            end)
                        end
                    end
                end

                local completed_wait_point = false
                local path_has_gates = false
                for _, check_point in ipairs(trinket_bot.path_points) do
                    if check_point.is_gate_point then
                        path_has_gates = true
                        break
                    end
                end

                if plr.Character and FindFirstChildOfClass(plr.Character, "ForceField") then
                    library:Notify("Removing ForceField before starting path...")
                    local character = plr.Character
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
                            library:Notify("ForceField removed - starting path")
                        end

                        if teleport_platform then
                            teleport_platform:Destroy()
                        end

                        SmoothTeleport(start_pos)
                        task.wait(0.5)
                    end
                end

                local i = 1
                while i <= #trinket_bot.path_points do
                    if trinket_bot.moderator_detected then
                        library:Notify("Moderator detected - exiting main loop")
                        break
                    end

                    local point = trinket_bot.path_points[i]
                    if gnav_detected then
                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                        if stay_in_server then
                            library:Notify(string.format("gnav %s detected but StayInServer enabled so am ignoring heh", gnav_player_name))
                            gnav_detected = false
                        else
                            library:Notify(string.format("gnav %s detected so we are gating to last gate point to end path early", gnav_player_name))

                            local last_gate_index = nil
                            for j = #trinket_bot.path_points, 1, -1 do
                                if trinket_bot.path_points[j].is_gate_point then
                                    last_gate_index = j
                                    break
                                end
                            end

                            if last_gate_index then
                                local stabilization_platform = nil
                                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                    local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                                    local is_in_air = humanoid and (humanoid:GetState() == Enum.HumanoidStateType.Freefall or humanoid:GetState() == Enum.HumanoidStateType.Flying)

                                    if is_in_air then
                                        library:Notify("Bot in air [1]")
                                        local hrp = plr.Character.HumanoidRootPart

                                        stabilization_platform = Instance.new("Part")
                                        stabilization_platform.Size = Vector3.new(10, 1, 10)
                                        stabilization_platform.Position = hrp.Position - Vector3.new(0, 5, 0)
                                        stabilization_platform.Anchored = true
                                        stabilization_platform.CanCollide = true
                                        stabilization_platform.Transparency = 1
                                        stabilization_platform.Parent = workspace

                                        task.wait(0.3)
                                    end
                                end

                                local gate_success = Gate(trinket_bot.path_points[last_gate_index].gate_location)
                                if stabilization_platform then
                                    stabilization_platform:Destroy()
                                    stabilization_platform = nil
                                end

                                if gate_success then
                                    library:Notify(string.format("Gated to last gate point %d - continuing to end", last_gate_index))
                                    i = last_gate_index + 1
                                    gnav_detected = false
                                    continue
                                else
                                    library:Notify("Gate to last point failed - serverhopping immediately")
                                    trinket_bot.path_running = false
                                    TrinketBotServerhop(string.format("GNAV detected (%s) but gate failed", gnav_player_name))
                                    return
                                end
                            else
                                library:Notify("No gate points in path - serverhopping immediately")
                                trinket_bot.path_running = false
                                TrinketBotServerhop(string.format("GNAV detected (%s) - no gates available", gnav_player_name))
                                return
                            end
                        end
                    end

                    if kick_after_path and not kick_gate_handled then
                        local last_gate_index = nil
                        for j = #trinket_bot.path_points, 1, -1 do
                            if trinket_bot.path_points[j].is_gate_point then
                                last_gate_index = j
                                break
                            end
                        end

                        if last_gate_index and i < last_gate_index then
                            library:Notify(string.format("%s found - gating to last gate point %d", kick_trinket_name, last_gate_index))

                            local stabilization_platform = nil
                            if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                                local is_in_air = humanoid and (humanoid:GetState() == Enum.HumanoidStateType.Freefall or humanoid:GetState() == Enum.HumanoidStateType.Flying)

                                if is_in_air then
                                    local hrp = plr.Character.HumanoidRootPart
                                    stabilization_platform = Instance.new("Part")
                                    stabilization_platform.Size = Vector3.new(10, 1, 10)
                                    stabilization_platform.Position = hrp.Position - Vector3.new(0, 5, 0)
                                    stabilization_platform.Anchored = true
                                    stabilization_platform.CanCollide = true
                                    stabilization_platform.Transparency = 1
                                    stabilization_platform.Parent = workspace
                                    task.wait(0.3)
                                end
                            end

                            local gate_success = Gate(trinket_bot.path_points[last_gate_index].gate_location)
                            if stabilization_platform then
                                stabilization_platform:Destroy()
                                stabilization_platform = nil
                            end

                            if gate_success then
                                library:Notify(string.format("Gated to last gate point %d - continuing to end then kicking", last_gate_index))
                                i = last_gate_index + 1
                                kick_gate_handled = true
                                continue
                            else
                                library:Notify("Gate to last point failed - continuing path normally")
                                kick_gate_handled = true
                            end
                        else
                            kick_gate_handled = true
                        end
                    end

                    if ice_dragon_skip_index and ice_dragon_skip_index > i then
                        local skip_point = trinket_bot.path_points[ice_dragon_skip_index]
                        if skip_point then
                            if skip_point.is_gate_point then
                                library:Notify(string.format("Ice Dragon escape: gating to point %d", ice_dragon_skip_index))
                                local gate_success = Gate(skip_point.gate_location)
                                if gate_success then
                                    i = ice_dragon_skip_index + 1
                                    ice_dragon_skip_index = nil
                                    continue
                                else
                                    library:Notify("Gate failed during ice dragon escape - teleporting instead")
                                    SmoothTeleport(skip_point.position)
                                    task.wait(0.5)
                                    i = ice_dragon_skip_index + 1
                                    ice_dragon_skip_index = nil
                                    continue
                                end
                            else
                                library:Notify(string.format("Ice Dragon escape: teleporting to point %d", ice_dragon_skip_index))
                                SmoothTeleport(skip_point.position)
                                task.wait(0.5)
                                i = ice_dragon_skip_index + 1
                                ice_dragon_skip_index = nil
                                continue
                            end
                        else
                            ice_dragon_skip_index = nil
                        end
                    end

                    if emergency_gate_requested then
                        local action = emergency_gate_requested.action
                        local player_name = emergency_gate_requested.player_name
                        emergency_gate_in_progress = true
                        emergency_gate_requested = nil

                        if action == "gate_next" then
                            library:Notify(string.format("First encounter with %s - emergency gating to next gate point", player_name))

                            local next_gate_point = nil
                            local next_gate_index = nil
                            for j = i + 1, #trinket_bot.path_points do
                                if trinket_bot.path_points[j].is_gate_point then
                                    local destination_clear = true
                                    local blocking_player = ""

                                    local check_limit = 10
                                    for k = j + 1, #trinket_bot.path_points do
                                        if trinket_bot.path_points[k].is_gate_point then
                                            check_limit = math.min(k - j, 10)
                                            break
                                        end
                                    end

                                    for k = 1, check_limit do
                                        local dest_point = trinket_bot.path_points[j + k]
                                        if dest_point then
                                            local has_player, check_player_name = IsPlayerNearPosition(dest_point.position, 250)
                                            if has_player then
                                                destination_clear = false
                                                blocking_player = check_player_name
                                                break
                                            end
                                        end
                                    end

                                    if destination_clear then
                                        next_gate_point = trinket_bot.path_points[j]
                                        next_gate_index = j
                                        break
                                    else
                                        library:Notify(string.format("Player %s near gate %d destination - skipping", blocking_player, j))
                                    end
                                end
                            end

                            if next_gate_point then
                                if not trinket_bot.path_running then return end

                                local CollectionService = Services.CollectionService
                                if plr.Character and CollectionService:HasTag(plr.Character, "SnapCool") then
                                    local critical_distance = Options.CriticalDistance and Options.CriticalDistance.Value or 60
                                    local player_in_critical_range = false
                                    local closest_player_dist = math.huge

                                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                        local bot_pos = plr.Character.HumanoidRootPart.Position
                                        for _, other_player in next, plrs:GetPlayers() do
                                            if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                local dist = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                                                if dist < closest_player_dist then
                                                    closest_player_dist = dist
                                                end
                                                if dist <= critical_distance then
                                                    player_in_critical_range = true
                                                    break
                                                end
                                            end
                                        end
                                    end

                                    if player_in_critical_range then
                                        library:Notify(string.format("Emergency gate attempted but SnapCool active + player in critical range (%.0f studs) - instant serverhop to escape %s", closest_player_dist, player_name))
                                        emergency_gate_in_progress = false
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("Emergency gate with SnapCool + player in critical range while escaping %s", player_name))
                                        return
                                    else
                                        library:Notify(string.format("SnapCool active but player not in critical range (%.0f studs) - waiting for SnapCool to expire", closest_player_dist))
                                        local snapcool_wait_start = tick()
                                        local max_snapcool_wait = 10

                                        local snapcool_wait_platform = nil
                                        if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                            local hrp = plr.Character.HumanoidRootPart
                                            snapcool_wait_platform = Instance.new("Part")
                                            snapcool_wait_platform.Size = Vector3.new(10, 1, 10)
                                            snapcool_wait_platform.Position = hrp.Position - Vector3.new(0, 3, 0)
                                            snapcool_wait_platform.Anchored = true
                                            snapcool_wait_platform.CanCollide = true
                                            snapcool_wait_platform.Transparency = 1
                                            snapcool_wait_platform.Parent = workspace
                                        end

                                        while plr.Character and CollectionService:HasTag(plr.Character, "SnapCool") and (tick() - snapcool_wait_start) < max_snapcool_wait do
                                            task.wait(0.1)

                                            if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                                local bot_pos = plr.Character.HumanoidRootPart.Position
                                                for _, other_player in next, plrs:GetPlayers() do
                                                    if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                        local dist = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude
                                                        if dist <= critical_distance then
                                                            library:Notify(string.format("Player entered critical range (%.0f studs) during SnapCool wait - instant serverhop", dist))
                                                            if snapcool_wait_platform then snapcool_wait_platform:Destroy() end
                                                            emergency_gate_in_progress = false
                                                            trinket_bot.path_running = false
                                                            TrinketBotServerhop(string.format("Player entered critical range during SnapCool wait while escaping %s", player_name))
                                                            return
                                                        end
                                                    end
                                                end
                                            end

                                            if not trinket_bot.path_running then
                                                if snapcool_wait_platform then snapcool_wait_platform:Destroy() end
                                                return
                                            end
                                        end

                                        if snapcool_wait_platform then
                                            snapcool_wait_platform:Destroy()
                                            snapcool_wait_platform = nil
                                        end

                                        if plr.Character and CollectionService:HasTag(plr.Character, "SnapCool") then
                                            library:Notify("SnapCool wait timeout (10s) - serverhopping")
                                            emergency_gate_in_progress = false
                                            trinket_bot.path_running = false
                                            TrinketBotServerhop("SnapCool wait timeout during emergency gate")
                                            return
                                        end

                                        library:Notify("SnapCool expired - proceeding with emergency gate")
                                    end
                                end

                                local character = plr.Character
                                local stabilization_platform = nil

                                if character and FindFirstChild(character, "HumanoidRootPart") then
                                    local humanoid = FindFirstChildOfClass(character, "Humanoid")
                                    local is_in_air = humanoid and (humanoid:GetState() == Enum.HumanoidStateType.Freefall or humanoid:GetState() == Enum.HumanoidStateType.Flying)

                                    if is_in_air then
                                        library:Notify("Bot in air [2]")
                                        local hrp = character.HumanoidRootPart

                                        stabilization_platform = Instance.new("Part")
                                        stabilization_platform.Size = Vector3.new(10, 1, 10)
                                        stabilization_platform.Position = hrp.Position - Vector3.new(0, 5, 0)
                                        stabilization_platform.Anchored = true
                                        stabilization_platform.CanCollide = true
                                        stabilization_platform.Transparency = 1
                                        stabilization_platform.Parent = workspace

                                        task.wait(0.3)
                                    end
                                end

                                local gate_success = Gate(next_gate_point.gate_location)

                                if stabilization_platform then
                                    stabilization_platform:Destroy()
                                    stabilization_platform = nil
                                end

                                if gate_success then
                                    library:Notify(string.format("Successfully emergency gated to point %d", next_gate_index))
                                    current_gate_section = current_gate_section + 1
                                    proximity_warnings = {}

                                    task.wait(1.06)

                                    emergency_gate_in_progress = false
                                    i = next_gate_index + 1
                                    continue
                                else
                                    local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                                    local CollectionService = Services.CollectionService
                                    if plr.Character and CollectionService:HasTag(plr.Character, "SnapCool") then
                                        if stay_in_server then
                                            library:Notify("Emergency gate failed due to SnapCool but staying in server - waiting...")

                                            local wait_start = tick()
                                            local max_wait = 30
                                            while (CollectionService:HasTag(plr.Character, "SnapCool") or cs:HasTag(plr.Character, "Danger")) and trinket_bot.path_running and (tick() - wait_start) < max_wait and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                                task.wait(0.1)
                                            end

                                            if (tick() - wait_start) >= max_wait then
                                                library:Notify("SnapCool/Danger wait timeout (30s) - serverhopping")
                                                emergency_gate_in_progress = false
                                                TrinketBotServerhop("SnapCool/Danger timeout during emergency gate")
                                                return
                                            end

                                            library:Notify("SnapCool and Danger cleared - retrying emergency gate")
                                            if not trinket_bot.path_running then
                                                emergency_gate_in_progress = false
                                                return
                                            end

                                            local character = plr.Character
                                            local teleport_platform = nil

                                            if character and FindFirstChild(character, "HumanoidRootPart") and FindFirstChildOfClass(character, "ForceField") then
                                                local hrp = character.HumanoidRootPart
                                                local start_pos = hrp.Position

                                                teleport_platform = Instance.new("Part")
                                                teleport_platform.Size = Vector3.new(7, 1, 7)
                                                teleport_platform.Position = start_pos + Vector3.new(0, -3, 18)
                                                teleport_platform.Anchored = true
                                                teleport_platform.CanCollide = true
                                                teleport_platform.Transparency = 1
                                                teleport_platform.Parent = workspace

                                                local saved_emergency_gate = emergency_gate_requested
                                                emergency_gate_requested = nil

                                                trinket_bot.path_running = true
                                                SmoothTeleport(teleport_platform.Position + Vector3.new(0, 4, 0))
                                                task.wait(1.5)

                                                if not emergency_gate_requested then
                                                    emergency_gate_requested = saved_emergency_gate
                                                end

                                                if teleport_platform then
                                                    teleport_platform:Destroy()
                                                end

                                                SmoothTeleport(start_pos)
                                                task.wait(0.5)
                                            end

                                            gate_success = Gate(next_gate_point.gate_location)

                                            if gate_success then
                                                library:Notify(string.format("Successfully emergency gated to point %d (stay in server retry)", next_gate_index))
                                                current_gate_section = current_gate_section + 1
                                                proximity_warnings = {}

                                                task.wait(3)

                                                emergency_gate_in_progress = false
                                                i = next_gate_index + 1
                                                continue
                                            else
                                                library:Notify("Emergency gate retry failed but staying in server - continuing with path")
                                                emergency_gate_in_progress = false
                                            end
                                        else
                                            library:Notify("Waiting for SnapCool to clear before retrying emergency gate...")

                                            local snapcool_wait_start = tick()
                                            local snapcool_timeout = 10
                                            local snapcool_cleared = false

                                            while tick() - snapcool_wait_start < snapcool_timeout and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                                if not CollectionService:HasTag(plr.Character, "SnapCool") then
                                                    snapcool_cleared = true
                                                    break
                                                end

                                                if cs:HasTag(plr.Character, "Danger") then
                                                    library:Notify("Danger appeared while waiting for SnapCool - aborting")
                                                    break
                                                end

                                                task.wait(0.1)
                                            end

                                            if snapcool_cleared then
                                                library:Notify("SnapCool cleared - retrying emergency gate")
                                                if not trinket_bot.path_running then
                                                    emergency_gate_in_progress = false
                                                    return
                                                end

                                                local character = plr.Character
                                                local teleport_platform = nil

                                                if character and FindFirstChild(character, "HumanoidRootPart") and FindFirstChildOfClass(character, "ForceField") then
                                                    local hrp = character.HumanoidRootPart
                                                    local start_pos = hrp.Position

                                                    teleport_platform = Instance.new("Part")
                                                    teleport_platform.Size = Vector3.new(7, 1, 7)
                                                    teleport_platform.Position = start_pos + Vector3.new(0, -3, 18)
                                                    teleport_platform.Anchored = true
                                                    teleport_platform.CanCollide = true
                                                    teleport_platform.Transparency = 1
                                                    teleport_platform.Parent = workspace

                                                    local saved_emergency_gate = emergency_gate_requested
                                                    emergency_gate_requested = nil

                                                    trinket_bot.path_running = true
                                                    SmoothTeleport(teleport_platform.Position + Vector3.new(0, 4, 0))
                                                    task.wait(1.5)

                                                    if not emergency_gate_requested then
                                                        emergency_gate_requested = saved_emergency_gate
                                                    end

                                                    if teleport_platform then
                                                        teleport_platform:Destroy()
                                                    end

                                                    SmoothTeleport(start_pos)
                                                    task.wait(0.5)
                                                end

                                                gate_success = Gate(next_gate_point.gate_location)

                                                if gate_success then
                                                    library:Notify(string.format("Successfully emergency gated to point %d (after SnapCool wait)", next_gate_index))
                                                    current_gate_section = current_gate_section + 1
                                                    proximity_warnings = {}

                                                    task.wait(3)

                                                    emergency_gate_in_progress = false
                                                    i = next_gate_index + 1
                                                    continue
                                                else
                                                    library:Notify(string.format("Emergency gate retry failed - serverhopping to escape %s", player_name))
                                                    emergency_gate_in_progress = false
                                                    trinket_bot.path_running = false
                                                    TrinketBotServerhop(string.format("Emergency gate retry failed while escaping %s", player_name))
                                                    return
                                                end
                                            else
                                                if not trinket_bot.path_running then
                                                    library:Notify("Bot was manually stopped during emergency gate wait - aborting serverhop")
                                                    emergency_gate_in_progress = false
                                                    return
                                                end

                                                local should_serverhop = emergency_path_traverse(plr.Character.HumanoidRootPart.Position, player_name)

                                                if should_serverhop then
                                                    library:Notify(string.format("SnapCool timeout or Danger detected - serverhopping to escape %s", player_name))
                                                    emergency_gate_in_progress = false
                                                    trinket_bot.path_running = false
                                                    TrinketBotServerhop(string.format("Emergency gate failed (SnapCool timeout) while escaping %s", player_name))
                                                else
                                                    emergency_gate_in_progress = false
                                                end
                                                return
                                            end
                                        end
                                    else
                                        if stay_in_server then
                                            library:Notify("Emergency gate failed but staying in server - continuing with path")
                                            emergency_gate_in_progress = false
                                        else
                                            if not trinket_bot.path_running then
                                                library:Notify("Bot was manually stopped - aborting serverhop")
                                                emergency_gate_in_progress = false
                                                return
                                            end

                                            local should_serverhop = emergency_path_traverse(plr.Character.HumanoidRootPart.Position, player_name)

                                            if should_serverhop then
                                                library:Notify(string.format("Emergency gate failed - serverhopping to escape %s", player_name))
                                                emergency_gate_in_progress = false
                                                trinket_bot.path_running = false
                                                TrinketBotServerhop(string.format("Emergency gate failed while escaping %s", player_name))
                                            else
                                                emergency_gate_in_progress = false
                                            end
                                            return
                                        end
                                    end
                                end
                            else
                                local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                                if not stay_in_server then
                                    if not path_has_gates and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                        local current_pos = plr.Character.HumanoidRootPart.Position
                                        local first_point = trinket_bot.path_points[1]
                                        local last_point = trinket_bot.path_points[#trinket_bot.path_points]
                                        local dist_to_first = (first_point.position - current_pos).Magnitude
                                        local dist_to_last = (last_point.position - current_pos).Magnitude

                                        local players_toward_first = 0
                                        local players_toward_last = 0
                                        local check_radius = 250

                                        for j = i - 1, 1, -1 do
                                            local pt = trinket_bot.path_points[j]
                                            if pt and IsPlayerNearPosition(pt.position, check_radius) then
                                                players_toward_first = players_toward_first + 1
                                            end
                                        end
                                        for j = i + 1, #trinket_bot.path_points do
                                            local pt = trinket_bot.path_points[j]
                                            if pt and IsPlayerNearPosition(pt.position, check_radius) then
                                                players_toward_last = players_toward_last + 1
                                            end
                                        end

                                        local go_to_first
                                        if players_toward_first ~= players_toward_last then
                                            go_to_first = players_toward_first < players_toward_last
                                        else
                                            go_to_first = dist_to_first <= dist_to_last
                                        end

                                        local target_index = go_to_first and 1 or #trinket_bot.path_points
                                        local step = go_to_first and -1 or 1

                                        library:Notify(string.format("No gates - escaping %s toward point %d (%.0f studs, %d players)", player_name, target_index, go_to_first and dist_to_first or dist_to_last, go_to_first and players_toward_first or players_toward_last))

                                        for j = i + step, target_index, step do
                                            if not trinket_bot.path_running or emergency_gate_requested or trinket_bot.moderator_detected then break end
                                            local escape_point = trinket_bot.path_points[j]
                                            if escape_point then
                                                SmoothTeleport(escape_point.position)
                                                task.wait(0.3)
                                            end
                                        end

                                        emergency_gate_in_progress = false
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("Escaped %s via path traversal (no gates)", player_name))
                                        return
                                    else
                                        library:Notify(string.format("No clear gate point available - serverhopping to escape %s", player_name))
                                        emergency_gate_in_progress = false
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("No clear gate point while escaping %s", player_name))
                                        return
                                    end
                                else
                                    library:Notify("No clear gate point but staying in server - continuing with path")
                                    emergency_gate_in_progress = false
                                end
                            end
                        end
                    end

                    if not trinket_bot.path_running then
                        break
                    end

                    local skip_current_point = false
                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                        local current_pos = plr.Character.HumanoidRootPart.Position

                        if completed_wait_point then
                            for _, object in next, workspace:GetChildren() do
                                if not trinket_bot.path_running then break end

                                if object.Name == "Part" and FindFirstChild(object, "ID") then
                                    local trinket_id_obj = FindFirstChild(object, "ID")
                                    if trinket_id_obj and trinket_id_obj:IsA("StringValue") then
                                        if collected_trinket_ids[trinket_id_obj.Value] then
                                            continue
                                        end
                                    end

                                    if already_visited_position(object.Position) then
                                        continue
                                    end

                                    local trinket_name, trinket_color = cheat_client:identify_trinket(object)

                                    local selected_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {}
                                    if not selected_mythics_artifacts[trinket_name] then
                                        continue
                                    end

                                    local is_mythic = trinket_color == cheat_client.trinket_colors.mythic.Color
                                    local is_artifact = trinket_color == cheat_client.trinket_colors.artifact.Color

                                    if is_mythic or is_artifact then
                                        local trinket_pos = object.Position
                                        local distance_to_trinket = (trinket_pos - current_pos).Magnitude

                                        if distance_to_trinket < 150 then
                                            local has_nearby_wait_point = false
                                            for j = i, #trinket_bot.path_points do
                                                local check_point = trinket_bot.path_points[j]
                                                if check_point and check_point.wait_for_trinket then
                                                    local dist_to_wait_point = (trinket_pos - check_point.position).Magnitude
                                                    if dist_to_wait_point <= 300 then
                                                        has_nearby_wait_point = true
                                                        break
                                                    end
                                                end
                                            end

                                            if not has_nearby_wait_point then
                                                library:Notify(string.format("Detouring for %s (%.0f studs)", trinket_name or "trinket", distance_to_trinket))

                                            if trinket_id_obj and trinket_id_obj:IsA("StringValue") then
                                                mark_trinket_collected(trinket_id_obj.Value)
                                            end

                                            local return_pos = current_pos
                                            SmoothTeleport(trinket_pos, true)
                                            table.insert(visited_positions, trinket_pos)
                                            if #visited_positions > 1000 then
                                                table.remove(visited_positions, 1)
                                            end
                                            task.wait(0.18)

                                            local click_detector = FindFirstChild(object, "ClickDetector", true)
                                            if click_detector then
                                                if trinket_id_obj and trinket_id_obj:IsA("StringValue") then
                                                    queue_pending_pickup(trinket_id_obj.Value)
                                                end
                                                fireclickdetector(click_detector)
                                                task.wait(0.18)
                                            end

                                            SmoothTeleport(return_pos)
                                            task.wait(0.2)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end

                    local target_point = point
                    if i == #trinket_bot.path_points and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                        local last_point_pos = point.position
                        local someone_camping = false
                        local camper_name = ""

                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                local distance = (other_player.Character.HumanoidRootPart.Position - last_point_pos).Magnitude
                                if distance <= 180 then
                                    someone_camping = true
                                    camper_name = other_player.Name
                                    break
                                end
                            end
                        end

                        if someone_camping then
                            library:Notify(string.format("Player %s camping last point - serverhopping", camper_name))
                            trinket_bot.path_running = false
                            SafeServerhop(string.format("Player %s camping last point", camper_name))
                            return
                        end
                    end

                    if point.is_gate_point then
                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                        local gate_success = false

                        if not stay_in_server then
                            local available_gates = {}
                            for j = i, #trinket_bot.path_points do
                                if trinket_bot.path_points[j].is_gate_point then
                                    table.insert(available_gates, {index = j, point = trinket_bot.path_points[j]})
                                end
                            end

                            for gate_num, gate_data in ipairs(available_gates) do
                                if not trinket_bot.path_running then
                                    break
                                end

                                local gate_index = gate_data.index
                                local gate_point = gate_data.point

                                if gate_index == #trinket_bot.path_points then
                                    library:Notify(string.format("Gate %d is the last point - skipping", gate_index))
                                    continue
                                end

                                local destination_blocked = false
                                local blocking_player_name = ""

                                local next_point = trinket_bot.path_points[gate_index + 1]
                                if next_point then
                                    local has_player, player_name = IsPlayerNearPosition(next_point.position, 250)
                                    if has_player then
                                        destination_blocked = true
                                        blocking_player_name = player_name
                                    end
                                end

                                if not destination_blocked then
                                    for j = gate_index + 1, #trinket_bot.path_points do
                                        local check_point = trinket_bot.path_points[j]

                                        if check_point.is_gate_point then
                                            break
                                        end

                                        if check_point.wait_for_trinket then
                                            local has_player, player_name = IsPlayerNearPosition(check_point.position, 250)
                                            if has_player then
                                                destination_blocked = true
                                                blocking_player_name = player_name
                                                break
                                            end
                                        end
                                    end
                                end

                                if destination_blocked then
                                    library:Notify(string.format("Gate %d/%d destination blocked by %s - trying next gate", gate_index, #trinket_bot.path_points, blocking_player_name))
                                else
                                    if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                        local bot_pos = plr.Character.HumanoidRootPart.Position
                                        local critical_distance = Options.CriticalDistance and Options.CriticalDistance.Value or 60
                                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                                        if critical_distance > 0 and not stay_in_server then
                                            for _, other_player in next, plrs:GetPlayers() do
                                                if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                                    local distance = (other_player.Character.HumanoidRootPart.Position - bot_pos).Magnitude

                                                    if distance <= critical_distance then
                                                        library:Notify(string.format("!! PRE-GATE CHECK: Player %s within %.0f studs - serverhopping instead of gating !!", other_player.Name, distance))
                                                        trinket_bot.path_running = false
                                                        SafeServerhop(string.format("Player %s within %.0f studs pre-gate - serverhopping instantly", other_player.Name, distance))
                                                        return
                                                    end
                                                end
                                            end
                                        end
                                    end

                                    library:Notify(string.format("Attempting gate %d/%d to %s", gate_index, #trinket_bot.path_points, gate_point.gate_location or "???"))

                                    local max_retries = 3
                                    local retry_count = 0

                                    local retry_platform = nil

                                    while not gate_success and retry_count < max_retries and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                        retry_count = retry_count + 1

                                        if not trinket_bot.path_running then
                                            break
                                        end

                                        if retry_count > 1 then
                                            library:Notify(string.format("Gate retry %d/%d for gate %d", retry_count, max_retries, gate_index))

                                            local character = plr.Character
                                            if character then
                                                local CollectionService = Services.CollectionService
                                                local has_snapcool = CollectionService:HasTag(character, "SnapCool")
                                                local has_danger = cs:HasTag(character, "Danger")

                                                if has_snapcool or has_danger then
                                                    library:Notify("Waiting for SnapCool/Danger to clear before gate retry...")

                                                    local snapcool_cleared = not has_snapcool
                                                    local danger_cleared = not has_danger
                                                    local snapcool_conn, danger_conn

                                                    if has_snapcool then
                                                        snapcool_conn = utility:Connection(CollectionService:GetInstanceRemovedSignal("SnapCool"), function(instance)
                                                            if instance == character then
                                                                snapcool_cleared = true
                                                                if snapcool_conn then snapcool_conn:Disconnect() end
                                                            end
                                                        end)
                                                    end

                                                    if has_danger then
                                                        danger_conn = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                                                            if instance == character then
                                                                danger_cleared = true
                                                                if danger_conn then danger_conn:Disconnect() end
                                                            end
                                                        end)
                                                    end

                                                    while (not snapcool_cleared or not danger_cleared) and trinket_bot.path_running and not emergency_gate_requested do
                                                        task.wait(0.1)
                                                    end

                                                    if snapcool_conn then snapcool_conn:Disconnect() end
                                                    if danger_conn then danger_conn:Disconnect() end

                                                    if not trinket_bot.path_running or emergency_gate_requested then
                                                        break
                                                    end
                                                    library:Notify("SnapCool/Danger cleared - proceeding with gate retry")
                                                end
                                            end

                                            task.wait(0.5)

                                            if not retry_platform then
                                                character = plr.Character

                                                if character and FindFirstChild(character, "HumanoidRootPart") then
                                                    local hrp = character.HumanoidRootPart

                                                    retry_platform = Instance.new("Part")
                                                    retry_platform.Size = Vector3.new(7, 1, 7)
                                                    retry_platform.Position = hrp.Position + Vector3.new(0, -3, 18)
                                                    retry_platform.Anchored = true
                                                    retry_platform.CanCollide = true
                                                    retry_platform.Transparency = 1
                                                    retry_platform.Parent = workspace

                                                    local saved_emergency_gate = emergency_gate_requested
                                                    emergency_gate_requested = nil

                                                    trinket_bot.path_running = true
                                                    SmoothTeleport(retry_platform.Position + Vector3.new(0, 4, 0))
                                                    task.wait(1.5)

                                                    if not emergency_gate_requested then
                                                        emergency_gate_requested = saved_emergency_gate
                                                    end
                                                end
                                            end
                                        end

                                        local expected_dest = trinket_bot.path_points[gate_index + 1] and trinket_bot.path_points[gate_index + 1].position or nil
                                        gate_success = Gate(gate_point.gate_location, expected_dest)
                                    end

                                    if retry_platform then
                                        retry_platform:Destroy()
                                        retry_platform = nil
                                    end

                                    if gate_success then
                                        current_gate_section = current_gate_section + 1
                                        if gate_index ~= i then
                                            library:Notify(string.format("Skipped to gate point %d from point %d", gate_index, i))
                                            i = gate_index
                                        end
                                        break
                                    else
                                        library:Notify(string.format("Gate %d failed after %d attempts - trying next gate", gate_index, retry_count))
                                    end
                                end
                            end

                            if not gate_success then
                                if active_tween_data.tween then
                                    active_tween_data.tween:Cancel()
                                    active_tween_data.tween = nil
                                end
                                if active_tween_data.connection then
                                    active_tween_data.connection:Disconnect()
                                    active_tween_data.connection = nil
                                end

                                if plr.Character then
                                    local humanoid = FindFirstChildOfClass(plr.Character, "Humanoid")
                                    if humanoid then
                                        humanoid:SetStateEnabled(5, true)
                                        humanoid:ChangeState(5)
                                    end

                                    for _, part in ipairs(plr.Character:GetDescendants()) do
                                        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                            if part.Name == "Head" or part.Name == "Torso" then
                                                part.CanCollide = true
                                            else
                                                part.CanCollide = false
                                            end
                                        end
                                    end
                                end

                                library:Notify("All gate points blocked or failed - serverhopping")
                                trinket_bot.path_running = false
                                TrinketBotServerhop("All gate points blocked or failed")
                                return
                            end
                        else
                            local max_retries = 999
                            local retry_count = 0

                            while not gate_success and retry_count < max_retries and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                retry_count = retry_count + 1

                                if not trinket_bot.path_running then
                                    break
                                end

                                if retry_count > 1 then
                                    library:Notify(string.format("Gate attempt %d for %s (stay in server mode)", retry_count, point.gate_location or "???"))

                                    local character = plr.Character
                                    if character then
                                        local CollectionService = Services.CollectionService
                                        local has_snapcool = CollectionService:HasTag(character, "SnapCool")
                                        local has_danger = cs:HasTag(character, "Danger")

                                        if has_snapcool or has_danger then
                                            library:Notify("Waiting for SnapCool/Danger to clear...")

                                            local snapcool_cleared = not has_snapcool
                                            local danger_cleared = not has_danger
                                            local snapcool_conn, danger_conn

                                            if has_snapcool then
                                                snapcool_conn = utility:Connection(CollectionService:GetInstanceRemovedSignal("SnapCool"), function(instance)
                                                    if instance == character then
                                                        snapcool_cleared = true
                                                        if snapcool_conn then snapcool_conn:Disconnect() end
                                                    end
                                                end)
                                            end

                                            if has_danger then
                                                danger_conn = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                                                    if instance == character then
                                                        danger_cleared = true
                                                        if danger_conn then danger_conn:Disconnect() end
                                                    end
                                                end)
                                            end

                                            while (not snapcool_cleared or not danger_cleared) and trinket_bot.path_running and not emergency_gate_requested do
                                                task.wait(0.1)
                                            end

                                            if snapcool_conn then snapcool_conn:Disconnect() end
                                            if danger_conn then danger_conn:Disconnect() end

                                            if not trinket_bot.path_running or emergency_gate_requested then
                                                break
                                            end
                                            library:Notify("SnapCool/Danger cleared - retrying gate")
                                        end
                                    end
                                    task.wait(0.5)
                                else
                                    library:Notify(string.format("Gating to %s (point %d/%d)", point.gate_location or "???", i, #trinket_bot.path_points))
                                end

                                local expected_dest = trinket_bot.path_points[i + 1] and trinket_bot.path_points[i + 1].position or nil
                                gate_success = Gate(point.gate_location, expected_dest)
                            end

                            if not gate_success then
                                library:Notify("Gate failed but staying in server - continuing path")
                                if utility then
                                    utility:plain_webhook(string.format("@here Gate to %s repeatedly failing (stay in server mode)", point.gate_location or "???"))
                                end
                            else
                                current_gate_section = current_gate_section + 1
                            end
                        end
                    else
                        local has_player, player_name = IsPlayerNearPosition(target_point.position, 65)
                        local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false

                        if has_player and not stay_in_server and path_has_gates then
                            library:Notify(string.format("Player %s detected at point %d - checking for gate alternative", player_name, i))

                            local next_gate_point = nil
                            local next_gate_index = nil
                            for j = i + 1, #trinket_bot.path_points do
                                if trinket_bot.path_points[j].is_gate_point then
                                    local destination_clear = true
                                    local blocking_player = ""

                                    for k = j + 1, math.min(j + 3, #trinket_bot.path_points) do
                                        local dest_point = trinket_bot.path_points[k]
                                        if dest_point then
                                            local has_player, player_name = IsPlayerNearPosition(dest_point.position, 65)
                                            if has_player then
                                                destination_clear = false
                                                blocking_player = player_name
                                                break
                                            end
                                        end
                                    end

                                    if destination_clear then
                                        next_gate_point = trinket_bot.path_points[j]
                                        next_gate_index = j
                                        break
                                    else
                                        library:Notify(string.format("Player %s near gate %d destination - skipping", blocking_player, j))
                                    end
                                end
                            end

                            if next_gate_point then
                                emergency_gate_in_progress = true
                                local gate_success = false
                                local emergency_retries = 2
                                local retry_count = 0

                                while not gate_success and retry_count < emergency_retries and trinket_bot.path_running and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                    retry_count = retry_count + 1

                                    if not trinket_bot.path_running then
                                        emergency_gate_in_progress = false
                                        break
                                    end

                                    if retry_count > 1 then
                                        library:Notify(string.format("Emergency gate retry %d/%d", retry_count, emergency_retries))

                                        local character = plr.Character
                                        if character then
                                            local CollectionService = Services.CollectionService
                                            local has_snapcool = CollectionService:HasTag(character, "SnapCool")
                                            local has_danger = cs:HasTag(character, "Danger")

                                            if has_snapcool or has_danger then
                                                library:Notify("Waiting for SnapCool/Danger to clear before emergency retry...")

                                                local snapcool_cleared = not has_snapcool
                                                local danger_cleared = not has_danger
                                                local snapcool_conn, danger_conn

                                                if has_snapcool then
                                                    snapcool_conn = utility:Connection(CollectionService:GetInstanceRemovedSignal("SnapCool"), function(instance)
                                                        if instance == character then
                                                            snapcool_cleared = true
                                                            if snapcool_conn then snapcool_conn:Disconnect() end
                                                        end
                                                    end)
                                                end

                                                if has_danger then
                                                    danger_conn = utility:Connection(cs:GetInstanceRemovedSignal("Danger"), function(instance)
                                                        if instance == character then
                                                            danger_cleared = true
                                                            if danger_conn then danger_conn:Disconnect() end
                                                        end
                                                    end)
                                                end

                                                while (not snapcool_cleared or not danger_cleared) and trinket_bot.path_running do
                                                    task.wait(0.1)
                                                end

                                                if snapcool_conn then snapcool_conn:Disconnect() end
                                                if danger_conn then danger_conn:Disconnect() end

                                                if not trinket_bot.path_running then
                                                    emergency_gate_in_progress = false
                                                    break
                                                end
                                                library:Notify("SnapCool/Danger cleared - retrying emergency gate")
                                            end
                                        end
                                        task.wait(0.5)
                                    else
                                        library:Notify(string.format("Using gate to escape player (jumping to point %d)", next_gate_index))
                                    end

                                    gate_success = Gate(next_gate_point.gate_location)
                                end

                                if gate_success then
                                    library:Notify(string.format("Successfully escaped via gate at point %d", next_gate_index))
                                    current_gate_section = current_gate_section + 1
                                    proximity_warnings = {}

                                    task.wait(3)

                                    emergency_gate_in_progress = false
                                    i = next_gate_index + 1
                                    continue
                                else
                                    if not trinket_bot.path_running then
                                        library:Notify("Bot was manually stopped - aborting serverhop")
                                        emergency_gate_in_progress = false
                                        return
                                    end

                                    local should_serverhop = emergency_path_traverse(plr.Character.HumanoidRootPart.Position, player_name)

                                    if should_serverhop then
                                        library:Notify(string.format("Emergency gate failed after retries - serverhopping to escape %s", player_name))
                                        emergency_gate_in_progress = false
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("Emergency gate failed while escaping %s", player_name))
                                    else
                                        emergency_gate_in_progress = false
                                    end
                                    return
                                end
                            else
                                if not path_has_gates and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                    local current_pos = plr.Character.HumanoidRootPart.Position
                                    local first_point = trinket_bot.path_points[1]
                                    local last_point = trinket_bot.path_points[#trinket_bot.path_points]
                                    local dist_to_first = (first_point.position - current_pos).Magnitude
                                    local dist_to_last = (last_point.position - current_pos).Magnitude

                                    local players_toward_first = 0
                                    local players_toward_last = 0
                                    local check_radius = 250

                                    for j = i - 1, 1, -1 do
                                        local pt = trinket_bot.path_points[j]
                                        if pt and IsPlayerNearPosition(pt.position, check_radius) then
                                            players_toward_first = players_toward_first + 1
                                        end
                                    end
                                    for j = i + 1, #trinket_bot.path_points do
                                        local pt = trinket_bot.path_points[j]
                                        if pt and IsPlayerNearPosition(pt.position, check_radius) then
                                            players_toward_last = players_toward_last + 1
                                        end
                                    end

                                    local go_to_first
                                    if players_toward_first ~= players_toward_last then
                                        go_to_first = players_toward_first < players_toward_last
                                    else
                                        go_to_first = dist_to_first <= dist_to_last
                                    end

                                    local target_index = go_to_first and 1 or #trinket_bot.path_points
                                    local step = go_to_first and -1 or 1

                                    library:Notify(string.format("No gates - escaping %s toward point %d (%.0f studs, %d players)", player_name, target_index, go_to_first and dist_to_first or dist_to_last, go_to_first and players_toward_first or players_toward_last))

                                    for j = i + step, target_index, step do
                                        if not trinket_bot.path_running or emergency_gate_requested or trinket_bot.moderator_detected then break end
                                        local escape_point = trinket_bot.path_points[j]
                                        if escape_point then
                                            SmoothTeleport(escape_point.position)
                                            task.wait(0.3)
                                        end
                                    end

                                    emergency_gate_in_progress = false
                                    trinket_bot.path_running = false
                                    TrinketBotServerhop(string.format("Escaped %s via path traversal (no gates)", player_name))
                                    return
                                else
                                    library:Notify(string.format("No clear gate point available - serverhopping to escape %s", player_name))
                                    emergency_gate_in_progress = false
                                    trinket_bot.path_running = false
                                    TrinketBotServerhop(string.format("No gate available to escape %s", player_name))
                                    return
                                end
                            end
                        else
                            local shrieker_found, shrieker_name, shrieker_dist = detect_shrieker_near_position(target_point.position, 65)

                            if shrieker_found then
                                library:Notify(string.format("!! SHRIEKER detected near point %d (%.0f studs) !!", i, shrieker_dist))

                                if not path_has_gates then
                                    library:Notify("Non-gate path - traversing back to point 1 for safety")

                                    for reverse_i = i - 1, 1, -1 do
                                        if not trinket_bot.path_running then break end
                                        local reverse_point = trinket_bot.path_points[reverse_i]
                                        if reverse_point then
                                            SmoothTeleport(reverse_point.position)
                                            task.wait(0.3)
                                        end
                                    end

                                    trinket_bot.path_running = false
                                    TrinketBotServerhop(string.format("Shrieker detected near point %d - returned to point 1", i))
                                    return
                                else
                                    local next_gate_point = nil
                                    local next_gate_index = nil
                                    for j = i + 1, #trinket_bot.path_points do
                                        if trinket_bot.path_points[j].is_gate_point then
                                            next_gate_point = trinket_bot.path_points[j]
                                            next_gate_index = j
                                            break
                                        end
                                    end

                                    if next_gate_point then
                                        library:Notify(string.format("Gate path - gating to point %d to escape Shrieker", next_gate_index))
                                        if utility then
                                            utility:plain_webhook(string.format("Shrieker detected near point %d - gating to point %d to escape", i, next_gate_index))
                                        end
                                        local gate_success = Gate(next_gate_point.gate_location)
                                        if gate_success then
                                            i = next_gate_index + 1
                                            continue
                                        else
                                            library:Notify("Gate failed during Shrieker escape - serverhopping")
                                            trinket_bot.path_running = false
                                            TrinketBotServerhop(string.format("Shrieker at point %d, gate escape failed", i))
                                            return
                                        end
                                    else
                                        library:Notify("No more gate points to escape Shrieker - serverhopping")
                                        trinket_bot.path_running = false
                                        TrinketBotServerhop(string.format("Shrieker at point %d, no gate available", i))
                                        return
                                    end
                                end
                            else
                                library:Notify(string.format("Moving to point %d/%d", i, #trinket_bot.path_points))
                                SmoothTeleport(target_point.position)
                            end
                        end
                    end

                    if not skip_current_point then
                        if point.wait_time and point.wait_time > 0 then
                            local start_time = tick()
                            while tick() - start_time < point.wait_time and trinket_bot.path_running and not shared.is_unloading and not emergency_gate_requested and not trinket_bot.moderator_detected do
                                task.wait(0.5)
                            end
                        end

                        if trinket_bot.original_point_1_position then
                            local dist_to_original_p1 = (point.position - trinket_bot.original_point_1_position).Magnitude
                            if dist_to_original_p1 < 5 and i > 1 then
                                TrinketBotServerhop("back to point 1!!!")
                                return
                            end
                        end

                        if point.wait_for_trinket then
                            local stay_in_server = Toggles.StayInServer and Toggles.StayInServer.Value or false
                            if not stay_in_server then
                                for _, other_player in next, plrs:GetPlayers() do
                                    if other_player ~= plr and other_player.Character and FindFirstChild(other_player.Character, "HumanoidRootPart") then
                                        local player_distance = (other_player.Character.HumanoidRootPart.Position - point.position).Magnitude
                                        if player_distance <= 150 then
                                            library:Notify(string.format("Player %s at trinket check point %d! Serverhopping...", other_player.Name, i))
                                            TrinketBotServerhop(string.format("Player %s at trinket check point %d", other_player.Name, i))
                                            return
                                        end
                                    end
                                end
                            end

                            local wait_point_count = 0
                            local current_wait_index = 0
                            for idx, p in ipairs(trinket_bot.path_points) do
                                if p.wait_for_trinket then
                                    wait_point_count = wait_point_count + 1
                                    if idx <= i then
                                        current_wait_index = wait_point_count
                                    end
                                end
                            end

                            local is_last_wait_point = (current_wait_index == wait_point_count)
                            if is_last_wait_point then
                                library:Notify(string.format("Waiting at point %d", i))
                            else
                                library:Notify(string.format("Waiting at point %d (%d/%d wait points)", i, current_wait_index, wait_point_count))
                            end

                            local disabled_noclip = false
                            if plr.Character then
                                local huma = FindFirstChildOfClass(plr.Character, "Humanoid")
                                if huma then
                                    local isInAir = huma.FloorMaterial == Enum.Material.Air
                                    if not isInAir then
                                        huma:SetStateEnabled(5, true)
                                        huma:ChangeState(5)
                                        disabled_noclip = true
                                    end
                                end
                            end

                            if plr.Character then
                                local huma = FindFirstChildOfClass(plr.Character, "Humanoid")
                                if huma and huma.FloorMaterial == Enum.Material.Air then
                                    local lock_position = point.position
                                    position_lock_connection = track_connection("position_lock", utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                                        if not trinket_bot.path_running or shared.is_unloading then
                                            if position_lock_connection then
                                                position_lock_connection:Disconnect()
                                                position_lock_connection = nil
                                            end
                                            return
                                        end

                                        local root = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")
                                        if root then
                                            root.CFrame = CFrame.new(lock_position)
                                            root.AssemblyLinearVelocity = Vector3.new()
                                        end
                                    end)))
                                end
                            end

                            local wait_start = tick()
                            local wait_duration = 8.67

                            if is_last_wait_point then
                                local should_collect = false
                                temp_connection = track_connection("temp_ws_child", utility:Connection(ws.ChildAdded, function(object)
                                    if not trinket_bot.path_running or not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                                        return
                                    end

                                    local root = plr.Character.HumanoidRootPart
                                    if object.Name == "Part" and FindFirstChild(object, "ID") then
                                        local trinketName, trinketColor, trinketZIndex = cheat_client:identify_trinket(object)
                                        local ignore_ice = not (Toggles.PickupIceEssence and Toggles.PickupIceEssence.Value)
                                        local ignore_scrolls = not (Toggles.PickupScrolls and Toggles.PickupScrolls.Value)
                                        local selected_mythics_artifacts = Options.PickupMythicsArtifacts and Options.PickupMythicsArtifacts.Value or {}
                                        local pickup_trinkets = Toggles.PickupTrinkets and Toggles.PickupTrinkets.Value
                                        local pickup_event_items = Toggles.PickupEventItems and Toggles.PickupEventItems.Value
