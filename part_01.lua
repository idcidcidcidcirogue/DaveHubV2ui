                            Size = 13,
                            Center = true,
                            Outline = true,
                            Color = Color3.fromRGB(255,255,255),
                            ZIndex = -10
                        }, "esp")
            
                        esp.drawings.box = utility:Create("Square", {
                            Thickness = 1,
                            ZIndex = -9
                        }, "esp")
            
                        esp.drawings.health = utility:Create("Line", {
                            Thickness = 2,           
                            Color = Color3.fromRGB(0, 255, 0),
                            ZIndex = -9
                        }, "esp")
            
                        esp.drawings.health_text = utility:Create("Text", {
                            Text = "100",
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 255),
                            ZIndex = -10
                        }, "esp")

                        esp.drawings.mana = utility:Create("Line", {
                            Thickness = 2,           
                            Color = Color3.fromRGB(0, 110, 255),
                            ZIndex = -9
                        }, "esp")
        
                        esp.drawings.mana_text = utility:Create("Text", {
                            Text = "100",
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 255),
                            ZIndex = -10
                        }, "esp")
        
                        esp.drawings.status_effects = utility:Create("Text", {
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 255),
                            ZIndex = -10
                        }, "esp")

                        esp.drawings.racial = utility:Create("Text", {
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 255),
                            Center = true,
                            ZIndex = -10
                        }, "esp")

                        esp.drawings.racial_number = utility:Create("Text", {
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 255),
                            Center = true,
                            ZIndex = -10
                        }, "esp")

                        esp.drawings.observe_status = utility:Create("Text", {
                            Font = font,
                            Size = 13,
                            Outline = true,
                            Color = Color3.fromRGB(255, 255, 0),
                            Center = true,
                            ZIndex = -10
                        }, "esp")

                        if not trash_executor then
                            esp.drawings.box_outline = utility:Create("Square", {   
                                Thickness = 3,
                                Color = Color3.fromRGB(0,0,0),
                                ZIndex = -10,
                            }, "esp")

                            esp.drawings.health_outline = utility:Create("Line", {
                                Thickness = 5,           
                                Color = Color3.fromRGB(0, 0, 0),
                                ZIndex = -10
                            }, "esp")

                            esp.drawings.mana_outline = utility:Create("Line", {
                                Thickness = 5,           
                                Color = Color3.fromRGB(0, 0, 0),
                                ZIndex = -10
                            }, "esp")
                        end
                    end
                    
                    do
                        esp.highlight = utility:Object("Highlight", {
                            FillTransparency = 0.65,
                            OutlineColor = Color3.fromRGB(255, 255, 255),
                        }, "esp")
                    end
            
                    function esp:destruct()
                        for _,v in next, esp.drawings do
                            fast_remove(shared.drawing_containers.esp, v)
                            v:Remove()
                        end

                        esp.highlight:Destroy()

                        if esp.connections then
                            for _, conn in pairs(esp.connections) do
                                if conn and conn.Disconnect then
                                    conn:Disconnect()
                                end
                            end
                            esp.connections = nil
                        end

                        if cheat_client.player_esp_objects then
                            cheat_client.player_esp_objects[esp.player] = nil
                        end
                    end
            
                    local function update_player_chams()
                        if not Toggles then
                            return
                        end

                        local player_chams_enabled = shared and Toggles and Toggles.PlayerChams and Toggles.PlayerChams.Value
                        if not player_chams_enabled then
                            esp.highlight.Adornee = nil
                            esp.highlight.Enabled = false
                            esp.highlight.Parent = nil
                            return
                        end

                        local player_friendly_chams = shared and Toggles and Toggles.PlayerFriendlyChams and Toggles.PlayerFriendlyChams.Value
                        local player_low_health = shared and Toggles and Toggles.PlayerLowHealth and Toggles.PlayerLowHealth.Value
                        local player_aimbot_chams = shared and Toggles and Toggles.PlayerAimbotChams and Toggles.PlayerAimbotChams.Value
                        local player_racial_chams = shared and Toggles and Toggles.PlayerRacialChams and Toggles.PlayerRacialChams.Value

                        if not (player_friendly_chams or player_low_health or player_aimbot_chams or player_racial_chams) then
                            esp.highlight.Adornee = nil
                            esp.highlight.Enabled = false
                            esp.highlight.Parent = nil
                            return
                        end

                        if esp.player.Parent ~= nil then
                            if cheat_client.window_active and shared then
                                local character = esp.player.Character
                                if not character then
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                if esp.cache_invalidated or not esp.cached_parts.humanoid then
                                    esp.cached_parts.humanoid = FindFirstChildOfClass(character, "Humanoid")
                                    esp.cached_parts.humanoid_root_part = FindFirstChild(character, "HumanoidRootPart")

                                    esp.cached_bbox_position = nil
                                    esp.bbox_cache_frame = 0
                                    esp.cache_invalidated = false
                                end

                                local current_time = tick()
                                if not esp.status_cache_time or (current_time - esp.status_cache_time) > 0.1 then
                                    esp.cached_parts.kenhaki = FindFirstChild(character, "KenHaki")
                                    esp.cached_parts.counterspell = FindFirstChild(character, "CounterSpell")
                                    esp.status_cache_time = current_time
                                end

                                local humanoid = esp.cached_parts.humanoid
                                local humanoid_root_part = esp.cached_parts.humanoid_root_part

                                if not (humanoid_root_part and humanoid) then
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                local distance = (ws.CurrentCamera.CFrame.Position - humanoid_root_part.CFrame.Position).Magnitude

                                if distance >= ((Options and Options.PlayerRange and Options.PlayerRange.Value) or 100) then
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                local is_friendly = cheat_client:is_friendly(esp.player)
                                local current_health = humanoid.Health or 100
                                local has_kenhaki = esp.cached_parts.kenhaki ~= nil
                                local has_counterspell = esp.cached_parts.counterspell ~= nil
                                local is_aimbot_target = cheat_client.aimbot and cheat_client.aimbot.current_target == esp.player
                                local should_highlight = (player_friendly_chams and is_friendly) or (is_aimbot_target and player_aimbot_chams) or (player_low_health and current_health < 66) or (has_kenhaki and player_racial_chams) or (has_counterspell and player_racial_chams)

                                if should_highlight then
                                    if is_friendly and player_friendly_chams then
                                        esp.highlight.FillColor = Color3.fromRGB(0, 255, 0)
                                        esp.highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
                                    elseif is_aimbot_target and player_aimbot_chams then
                                        esp.highlight.FillColor = Color3.fromRGB(255, 255, 0)
                                        esp.highlight.OutlineColor = Color3.fromRGB(255, 255, 0)
                                    elseif has_counterspell and player_racial_chams then
                                        esp.highlight.FillColor = Color3.fromRGB(255, 20, 147)
                                        esp.highlight.OutlineColor = Color3.fromRGB(255, 20, 147)
                                    elseif has_kenhaki and player_racial_chams then
                                        esp.highlight.FillColor = Color3.fromRGB(25, 80, 255)
                                        esp.highlight.OutlineColor = Color3.fromRGB(25, 80, 255)
                                    elseif current_health < 66 and player_low_health then
                                        esp.highlight.FillColor = Color3.fromRGB(255, 0, 0)
                                        esp.highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                                    else
                                        esp.highlight.FillColor = Color3.fromRGB(0, 255, 255)
                                        esp.highlight.OutlineColor = Color3.fromRGB(0, 255, 255)
                                    end

                                    esp.highlight.FillTransparency = ((Toggles and Toggles.PlayerChamsPulse and Toggles.PlayerChamsPulse.Value) and math.sin(tick() * 5) - .5 / 2 or 0.65)
                                    esp.highlight.OutlineTransparency = (Toggles and Toggles.PlayerChamsPulse and Toggles.PlayerChamsPulse.Value)
                                        and (math.sin(tick() * 5)) / 1.5 or 0.25
                                    esp.highlight.Adornee = character
                                    esp.highlight.DepthMode = (Toggles and Toggles.PlayerChamsOccluded and Toggles.PlayerChamsOccluded.Value)
                                        and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
                                    esp.highlight.Enabled = true
                                    esp.highlight.Parent = hidden_folder
                                else
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                end
                            else
                                esp.highlight.Adornee = nil
                                esp.highlight.Enabled = false
                                esp.highlight.Parent = nil
                            end
                        else
                            esp.highlight.Adornee = nil
                            esp.highlight.Enabled = false
                            esp.highlight.Parent = nil
                        end
                    end

                    local function update_player_esp(toggled)
                        if not toggled then
                            if not esp.already_disabled then
                                for _,v in next, esp.drawings do
                                    v.Visible = false
                                end
                                esp.already_disabled = true
                            end
                            return
                        end

                        esp.already_disabled = false

                        if esp.player.Parent ~= nil then
                            if cheat_client.window_active and shared then
                                local character = esp.player.Character
                                if not character then
                                    for _,v in next, esp.drawings do
                                        v.Visible = false
                                    end
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                if esp.cache_invalidated or not esp.cached_parts.humanoid then
                                    esp.cached_parts.humanoid = FindFirstChildOfClass(character, "Humanoid")
                                    esp.cached_parts.humanoid_root_part = FindFirstChild(character, "HumanoidRootPart")
                                    esp.cached_parts.head = FindFirstChild(character, "Head")

                                    esp.cached_bbox_position = nil
                                    esp.bbox_cache_frame = 0
                                    esp.cache_invalidated = false
                                end

                                local current_time = tick()
                                if not esp.status_cache_time or (current_time - esp.status_cache_time) > 0.1 then
                                    esp.cached_parts.kenhaki = FindFirstChild(character, "KenHaki")
                                    esp.cached_parts.counterspell = FindFirstChild(character, "CounterSpell")
                                    esp.cached_parts.mana = FindFirstChild(character, "Mana")
                                    esp.status_cache_time = current_time
                                end

                                local humanoid = esp.cached_parts.humanoid
                                local humanoid_root_part = esp.cached_parts.humanoid_root_part
                                local head = esp.cached_parts.head

                                if not (humanoid_root_part and humanoid) then
                                    for _,v in next, esp.drawings do
                                        v.Visible = false
                                    end
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                local distance = (ws.CurrentCamera.CFrame.Position - humanoid_root_part.Position).Magnitude
                                esp.last_distance = distance

                                if distance >= ((Options and Options.PlayerRange and Options.PlayerRange.Value) or 100) then
                                    for _,v in next, esp.drawings do
                                        v.Visible = false
                                    end
                                    esp.highlight.Adornee = nil
                                    esp.highlight.Enabled = false
                                    esp.highlight.Parent = nil
                                    return
                                end

                                local screen_position, screen_size, on_screen
                                esp.bbox_cache_frame = esp.bbox_cache_frame + 1

                                if esp.bbox_cache_frame >= esp.bbox_cache_lifetime or not esp.cached_bbox_position then
                                    local screen_position_check, on_screen_check = ws.CurrentCamera:WorldToViewportPoint(humanoid_root_part.Position)
                                    on_screen = on_screen_check

                                    if not on_screen then
                                        esp.cached_bbox_on_screen = false
                                        for _,v in next, esp.drawings do
                                            v.Visible = false
                                        end
                                        esp.highlight.Adornee = nil
                                        esp.highlight.Enabled = false
                                        esp.highlight.Parent = nil
                                        return
                                    end

                                    screen_position, screen_size = cheat_client:calculate_player_bounding_box(character)

                                    esp.cached_bbox_position = screen_position
                                    esp.cached_bbox_size = screen_size
                                    esp.cached_bbox_on_screen = on_screen
                                    esp.bbox_cache_frame = 0
                                else
                                    screen_position = esp.cached_bbox_position
                                    screen_size = esp.cached_bbox_size
                                    on_screen = esp.cached_bbox_on_screen

                                    if not on_screen then
                                        for _,v in next, esp.drawings do
                                            v.Visible = false
                                        end
                                        esp.highlight.Adornee = nil
                                        esp.highlight.Enabled = false
                                        esp.highlight.Parent = nil
                                        return
                                    end
                                end

                                local player_hover_details = Toggles and Toggles.PlayerHoverDetails and Toggles.PlayerHoverDetails.Value
                                local is_far = player_hover_details and distance > 920
                                local is_hovering = false
                                local mouse_pos

                                if is_far then
                                    mouse_pos = Vector2.new(uis:GetMouseLocation().X, uis:GetMouseLocation().Y)
                                end

                                if is_far and player_hover_details and mouse_pos and esp.drawings.name.Visible and esp.drawings.name.TextBounds then
                                    local name_min = esp.drawings.name.Position - Vector2.new(esp.drawings.name.TextBounds.X/2, 0)
                                    local name_max = esp.drawings.name.Position + Vector2.new(esp.drawings.name.TextBounds.X/2, esp.drawings.name.TextBounds.Y)
                                    is_hovering = mouse_pos.X >= name_min.X and mouse_pos.X <= name_max.X and
                                                 mouse_pos.Y >= name_min.Y and mouse_pos.Y <= name_max.Y
                                end

                                local esp_transparency = (is_far and not is_hovering) and 0.3 or 1
                                local show_details = not is_far or is_hovering

                                local current_health = humanoid.Health or 100
                                local has_kenhaki = esp.cached_parts.kenhaki ~= nil
                                local has_counterspell = esp.cached_parts.counterspell ~= nil
                                local player_racial = shared and Toggles and Toggles.PlayerRacial and Toggles.PlayerRacial.Value
                                local is_friendly = cheat_client:is_friendly(esp.player)

                                if screen_position and screen_size then
                                    do
                                        if Toggles and Toggles.PlayerBox and Toggles.PlayerBox.Value and show_details then
                                            esp.drawings.box.Position = screen_position
                                            esp.drawings.box.Size = screen_size

                                            local is_aimbot_target = cheat_client.aimbot and cheat_client.aimbot.current_target == esp.player

                                            if is_friendly then
                                                esp.drawings.box.Color = Color3.fromRGB(0, 255, 0)
                                            elseif is_aimbot_target then
                                                esp.drawings.box.Color = Color3.fromRGB(255, 255, 0)
                                            elseif has_counterspell and player_racial then
                                                esp.drawings.box.Color = Color3.fromRGB(255, 20, 147)
                                            elseif has_kenhaki and player_racial then
                                                esp.drawings.box.Color = Color3.fromRGB(25, 80, 255)
                                            elseif current_health < 66 then
                                                esp.drawings.box.Color = Color3.fromRGB(255, 0, 0)
                                            else
                                                esp.drawings.box.Color = Color3.new(1, 1, 1)
                                            end

                                            if esp.drawings.box_outline then
                                                esp.drawings.box_outline.Position = screen_position
                                                esp.drawings.box_outline.Size = screen_size
                                                esp.drawings.box_outline.Transparency = esp_transparency
                                                esp.drawings.box_outline.Visible = true
                                            end

                                            esp.drawings.box.Transparency = esp_transparency
                                            esp.drawings.box.Visible = true
                                        else
                                            esp.drawings.box.Position = screen_position
                                            esp.drawings.box.Size = screen_size
                                            esp.drawings.box.Visible = false

                                            if esp.drawings.box_outline then
                                                esp.drawings.box_outline.Visible = false
                                            end
                                        end
                                    end

                                    do
                                        local observe_text = ""
                                        local has_observe = false

                                        local now = tick()
                                        local should_update_text = (now - esp.last_text_update) >= esp.text_update_interval

                                        if should_update_text then
                                            if Toggles and Toggles.PlayerName and Toggles.PlayerName.Value and Toggles and Toggles.PlayerObserve and Toggles.PlayerObserve.Value and show_details then
                                                local backpack = FindFirstChild(esp.player, "Backpack")

                                                if backpack then
                                                    if FindFirstChild(backpack, "ObserveBlock") then
                                                        observe_text = "[OBSERVE BLOCK]"
                                                        has_observe = true
                                                    elseif FindFirstChild(backpack, "Watchful") then
                                                        observe_text = "[MAX SEER]"
                                                        has_observe = true
                                                    end
                                                end
                                            end
                                            esp.cached_texts.observe = observe_text
                                            esp.cached_texts.has_observe = has_observe
                                        else
                                            observe_text = esp.cached_texts.observe or ""
                                            has_observe = esp.cached_texts.has_observe or false
                                        end

                                        do
                                            if Toggles and Toggles.PlayerName and Toggles.PlayerName.Value then
                                                if should_update_text then
                                                    esp.cached_texts.name = "["..tostring(math.floor(distance)).."m] "..esp.player.Name.."\n"..cheat_client:get_name(esp.player)
                                                    esp.last_text_update = now
                                                end

                                                esp.drawings.name.Text = esp.cached_texts.name or ""
                                                local name_offset = has_observe and -15 or 0
                                                esp.drawings.name.Position = esp.drawings.box.Position + Vector2.new(screen_size.X/2, -esp.drawings.name.TextBounds.Y + name_offset)
                                                esp.drawings.name.Transparency = esp_transparency
                                                esp.drawings.name.Visible = true
                                            else
                                                esp.drawings.name.Visible = false
                                            end
                                        end


                                        do
                                            if has_observe then
                                                esp.drawings.observe_status.Text = observe_text
                                                esp.drawings.observe_status.Position = esp.drawings.name.Position + Vector2.new(0, 27)
                                                esp.drawings.observe_status.Visible = true
                                            else
                                                esp.drawings.observe_status.Visible = false
                                            end
                                        end
                                    end

                                    do
                                        if Toggles and Toggles.PlayerHealth and Toggles.PlayerHealth.Value and humanoid and show_details then
                                            local health_ratio = humanoid.Health / humanoid.MaxHealth
                                            esp.drawings.health.From = Vector2.new((screen_position.X - 5), screen_position.Y + screen_size.Y)
                                            esp.drawings.health.To = Vector2.new(esp.drawings.health.From.X, esp.drawings.health.From.Y - health_ratio * screen_size.Y)
                                            esp.drawings.health.Color = esp.low_health:Lerp(Color3.fromRGB(0,255,0), health_ratio)

                                            if esp.drawings.health_outline then
                                                esp.drawings.health_outline.From = esp.drawings.health.From + Vector2.new(0, 1)
                                                esp.drawings.health_outline.To = Vector2.new(esp.drawings.health_outline.From.X, screen_position.Y - 1)
                                            end

                                            esp.drawings.health_text.Text = tostring(math.floor(current_health))
                                            esp.drawings.health_text.Position = esp.drawings.health.To - Vector2.new((esp.drawings.health_text.TextBounds.X + 4), 0)

                                            esp.drawings.health.Visible = true
                                            esp.drawings.health_text.Transparency = esp_transparency
                                            esp.drawings.health_text.Visible = true

                                           if esp.drawings.health_outline then
                                                esp.drawings.health_outline.Visible = true
                                            end
                                        else
                                            esp.drawings.health.Visible = false
                                            esp.drawings.health_text.Visible = false

                                            if esp.drawings.health_outline then
                                                esp.drawings.health_outline.Visible = false
                                            end
                                        end
                                    end

                                    do
                                        if Toggles and Toggles.PlayerMana and Toggles.PlayerMana.Value and show_details then
                                            local mana = esp.cached_parts.mana
                                            if mana then
                                                local mana_value = mana.Value
                                                esp.drawings.mana.From = Vector2.new((screen_position.X + screen_size.X + 5), screen_position.Y + screen_size.Y)
                                                esp.drawings.mana.To = Vector2.new(esp.drawings.mana.From.X, esp.drawings.mana.From.Y - (mana_value / 100) * screen_size.Y)

                                                if esp.drawings.mana_outline then
                                                    esp.drawings.mana_outline.From = esp.drawings.mana.From + Vector2.new(0, 1)
                                                    esp.drawings.mana_outline.To = Vector2.new(esp.drawings.mana_outline.From.X, screen_position.Y - 1)
                                                end

                                                if Toggles and Toggles.PlayerManaText and Toggles.PlayerManaText.Value then
                                                    esp.drawings.mana_text.Text = tostring(math.floor(mana_value))
                                                    esp.drawings.mana_text.Position = esp.drawings.mana.To + Vector2.new(4, 0)
                                                    esp.drawings.mana_text.Visible = true
                                                else
                                                    esp.drawings.mana_text.Visible = false
                                                end

                                                esp.drawings.mana.Visible = true

                                                if esp.drawings.mana_outline then
                                                    esp.drawings.mana_outline.Visible = true
                                                end
                                            end
                                        else
                                            esp.drawings.mana.Visible = false
                                            esp.drawings.mana_text.Visible = false

                                            if esp.drawings.mana_outline then
                                                esp.drawings.mana_outline.Visible = false
                                            end
                                        end
                                    end

                                    do
                                        if Toggles and Toggles.PlayerTags and Toggles.PlayerTags.Value and show_details then
                                            local now = tick()
                                            local should_update_status = (now - esp.last_status_update) >= 0.2

                                            if should_update_status then
                                                local status_string = ""

                                                local boosts = FindFirstChild(character, "Boosts")
                                                if boosts then
                                                    local speed = FindFirstChild(boosts, "SpeedBoost")
                                                    local attack = FindFirstChild(boosts, "AttackSpeedBoost")
                                                    local damage = FindFirstChild(boosts, "HaseldanDamageMultiplier")

                                                    if speed and speed.Value == 8 and attack and attack.Value == 5 then
                                                        status_string ..= "[kingsbane]\n"
                                                    end

                                                    if damage then
                                                        status_string ..= "[lordsbane]\n"
                                                    end
                                                end

                                                if FindFirstChild(character, 'ArmorPolished') then
                                                    status_string ..= "[grindstone]\n"
                                                end

                                                if FindFirstChild(character, 'FireProtection') then
                                                    status_string ..= "[fire protection]\n"
                                                end

                                                if FindFirstChild(character, 'Blocking') then
                                                    status_string ..= "[blocking]\n"
                                                end

                                                if FindFirstChild(character, 'Frostbitten') then
                                                    status_string ..= "[frostbite]\n"
                                                end

                                                if FindFirstChild(character, 'Burned') then
                                                    status_string ..= "[burn]\n"
                                                end

                                                local is_down = cs:HasTag(character, "Unconscious")
                                                if is_down then
                                                    status_string ..= "[down]\n"
                                                elseif cs:HasTag(character, "Knocked") then
                                                    status_string ..= "[sleep]\n"
                                                end

                                                if cs:HasTag(character, "Danger") or FindFirstChild(character, "Danger") then
                                                    status_string ..= "[danger]\n"
                                                end

                                                if FindFirstChild(character, 'ParryCool') then
                                                    status_string ..= "[parry cd]\n"
                                                end

                                                local dmgMult = 1
                                                local curseMP1 = FindFirstChild(character, "CurseMP")
                                                if curseMP1 and curseMP1:IsA("NumberValue") then
                                                    local toAdd = 1 + curseMP1.Value
                                                    if toAdd > 1 then
                                                        dmgMult *= toAdd
                                                    end
                                                end

                                                if FindFirstChild(character, "Burned") then
                                                    dmgMult *= 1.3
                                                end

                                                local frost = FindFirstChild(character, "Frostbitten")
                                                if frost then
                                                    dmgMult *= FindFirstChild(frost, "Lesser") and 1.2 or 1.3
                                                end

                                                if dmgMult > 1 then
                                                    status_string ..= string.format("[damage x%.2f]\n", dmgMult)
                                                end

                                                esp.cached_status_effects = status_string
                                                esp.last_status_update = now
                                            end

                                            esp.drawings.status_effects.Text = esp.cached_status_effects

                                            local mana_offset = (Toggles and Toggles.PlayerMana and Toggles.PlayerMana.Value) and 10 or 0
                                            esp.drawings.status_effects.Position = (screen_position) + Vector2.new(screen_size.X + 2 + mana_offset, 0)
                                            esp.drawings.status_effects.Visible = true
                                        else
                                            esp.drawings.status_effects.Visible = false
                                        end
                                    end

                                    do
                                        local disp_runes = esp.player.Character and esp.player.Character:GetAttribute("DispRunes")

                                        if Toggles and Toggles.PlayerRacial and Toggles.PlayerRacial.Value and disp_runes and disp_runes ~= 0 and show_details then
                                            esp.drawings.racial.Text = "[Runes]"
                                            esp.drawings.racial.Color = Color3.fromRGB(255, 0, 0)
                                            esp.drawings.racial.Position = esp.drawings.box.Position + Vector2.new(screen_size.X/2 - 20, esp.drawings.box.Size.Y + 2)
                                            esp.drawings.racial.Visible = true

                                            esp.drawings.racial_number.Text = tostring(disp_runes)
                                            esp.drawings.racial_number.Color = Color3.fromRGB(255, 255, 255)
                                            esp.drawings.racial_number.Position = esp.drawings.box.Position + Vector2.new(screen_size.X/2 + 20, esp.drawings.box.Size.Y + 2)
                                            esp.drawings.racial_number.Visible = true
                                        else
                                            esp.drawings.racial.Visible = false
                                            esp.drawings.racial_number.Visible = false
                                        end
                                    end

                                    do
                                        if Toggles and Toggles.PlayerIntent and Toggles.PlayerIntent.Value and show_details then
                                            local tool = FindFirstChildOfClass(character, "Tool")

                                            if tool and humanoid_root_part and distance < 700 then
                                                esp.drawings.intent.Text = tool.Name
                                                local disp_runes = esp.player.Character and esp.player.Character:GetAttribute("DispRunes")
                                                local racial_offset = (Toggles and Toggles.PlayerRacial and Toggles.PlayerRacial.Value and disp_runes and disp_runes ~= 0 and show_details) and 15 or 0
                                                esp.drawings.intent.Position = esp.drawings.box.Position + Vector2.new(screen_size.X/2, esp.drawings.box.Size.Y + 2 + racial_offset)

                                                esp.drawings.intent.Visible = true
                                            else
                                                esp.drawings.intent.Visible = false
                                            end
                                        else
                                            esp.drawings.intent.Visible = false
                                        end
                                    end
                                else
                                    for _,v in next, esp.drawings do
                                        v.Visible = false
                                    end
                                end
                            else
                                for _,v in next, esp.drawings do
                                    v.Visible = false
                                end
                            end
                        else
                            for _,v in next, esp.drawings do
                                v.Visible = false
                            end
                        end
                    end

                    esp.update_player_esp = update_player_esp
                    esp.update_player_chams = update_player_chams

                    esp.connections = {}

                    local function setup_character_connections(character)
                        if esp.connections.child_added then
                            esp.connections.child_added:Disconnect()
                            esp.connections.child_added = nil
                        end
                        if esp.connections.child_removed then
                            esp.connections.child_removed:Disconnect()
                            esp.connections.child_removed = nil
                        end
                        if esp.connections.humanoid_died then
                            esp.connections.humanoid_died:Disconnect()
                            esp.connections.humanoid_died = nil
                        end

                        if character then
                            esp.connections.child_added = utility:Connection(character.ChildAdded, function()
                                esp.cache_invalidated = true
                            end)
                            esp.connections.child_removed = utility:Connection(character.ChildRemoved, function()
                                esp.cache_invalidated = true
                            end)

                            local humanoid = FindFirstChildOfClass(character, "Humanoid")
                            if humanoid then
                                esp.connections.humanoid_died = utility:Connection(humanoid.Died, function()
                                    esp.cache_invalidated = true
                                    if esp.update_player_esp then
                                        esp.update_player_esp(false)
                                    end
                                end)
                            end
                        end
                    end

                    esp.connections.char_added = utility:Connection(esp.player.CharacterAdded, function(character)
                        esp.cache_invalidated = true
                        setup_character_connections(character)
                    end)

                    esp.connections.char_removing = utility:Connection(esp.player.CharacterRemoving, function()
                        esp.cache_invalidated = true
                        if esp.update_player_esp then
                            esp.update_player_esp(false)
                        end
                        if esp.update_player_chams then
                            esp.update_player_chams()
                        end
                    end)

                    if esp.player.Character then
                        setup_character_connections(esp.player.Character)
                    end

                    return esp
                end
            end
    
            do
                cheat_client.trinket_esp_objects = cheat_client.trinket_esp_objects or {}

                local masks = {
                    "135210454467508",
                    "130937394581985",
                    "110718109649132",
                    "78990214596147",
                    "77406341502228",
                    "118090092039844"
                }

                local function in_table(tbl, val)
                    for _, v in ipairs(tbl) do
                        if v == val then
                            return true
                        end
                    end
                    return false
                end
                
                function cheat_client:identify_trinket(v)
                    if (v.ClassName == 'UnionOperation' and gethiddenproperty(v, "AssetId"):gsub("%%20", ""):match("%d+") == "2765613127") then
                        return 'Idol of the Forgotten', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex

                    elseif (v.ClassName == 'UnionOperation' and gethiddenproperty(v, "AssetId"):gsub("%%20", ""):match("%d+") == "15583017412") then
                        return 'Ornament', cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex
                    elseif (v.ClassName == 'UnionOperation' and gethiddenproperty(v, "AssetId"):gsub("%%20", ""):match("%d+") == "15611175305") then
                        return 'Present', cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex

                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5196782997') then
                        return 'Old Ring', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5196776695') then
                        return 'Ring', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5204003946') then
                        return 'Goblet', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5196577540') then
                        return 'Old Amulet', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5196551436') then
                        return 'Amulet', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'Part' and FindFirstChildWhichIsA(v, "SpecialMesh") and FindFirstChild(v, 'OrbParticle')) then
                        return '???', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (v.ClassName == 'Part' and FindFirstChildWhichIsA(v, "SpecialMesh") and FindFirstChild(v, 'ParticleEmitter') and FindFirstChildWhichIsA(v, "SpecialMesh").MeshId == "" and FindFirstChildWhichIsA(v, "SpecialMesh").MeshType == Enum.MeshType.Sphere) then
                        return 'Opal', cheat_client.trinket_colors.common.Color, cheat_client.trinket_colors.common.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://5204453430') then
                        return 'Scroll', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (FindFirstChild(v, 'Mesh') and v.Mesh.MeshId == 'rbxassetid://%202877143560%20' and FindFirstChild(v, 'ParticleEmitter') and string.match(tostring(v.ParticleEmitter.Color), '0 1 1 1 0 1 1 1 1 0') and v.ClassName == 'Part' and tostring(v.Color) == '0.643137, 0.733333, 0.745098') then
                        return 'Diamond', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (FindFirstChild(v, 'Mesh') and v.Mesh.MeshId == 'rbxassetid://%202877143560%20' and FindFirstChild(v, 'ParticleEmitter') and string.match(tostring(v.ParticleEmitter.Color), '0 1 1 1 0 1 1 1 1 0') and v.ClassName == 'Part' and v.Color.G > v.Color.R and v.Color.G > v.Color.B) then
                        return 'Emerald', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (FindFirstChild(v, 'Mesh') and v.Mesh.MeshId == 'rbxassetid://%202877143560%20' and FindFirstChild(v, 'ParticleEmitter') and string.match(tostring(v.ParticleEmitter.Color), '0 1 1 1 0 1 1 1 1 0') and v.ClassName == 'Part' and v.Color.R > v.Color.G and v.Color.R > v.Color.B) then
                        return 'Ruby', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (FindFirstChild(v, 'Mesh') and v.Mesh.MeshId == 'rbxassetid://%202877143560%20' and FindFirstChild(v, 'ParticleEmitter') and string.match(tostring(v.ParticleEmitter.Color), '0 1 1 1 0 1 1 1 1 0') and v.ClassName == 'Part' and v.Color.B > v.Color.G and v.Color.B > v.Color.R) then
                        if v.Color == Color3.fromRGB(230,29,248) then
                            return 'Rift Gem', cheat_client.trinket_colors.mythic.Color, cheat_client.trinket_colors.mythic.ZIndex
                        end
                        return 'Sapphire', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    elseif (v.ClassName == 'Part' and FindFirstChild(v, 'ParticleEmitter') and not string.match(tostring(v.ParticleEmitter.Color), '0 1 1 1 0 1 1 1 1 0')) then
                        return 'Rift Gem', cheat_client.trinket_colors.mythic.Color, cheat_client.trinket_colors.mythic.ZIndex
                    elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://5197099782" and FindFirstChild(v, "MeshPart") and v.MeshPart.MeshId == "rbxassetid://5197111525") then
                        return 'Amulet of the White King', cheat_client.trinket_colors.artifact.Color, cheat_client.trinket_colors.artifact.ZIndex
                    elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://5196963069" and FindFirstChild(v, "MeshPart") and v.MeshPart.MeshId == "rbxassetid://5196975152") then
                        return 'Lannis Amulet', cheat_client.trinket_colors.artifact.Color, cheat_client.trinket_colors.artifact.ZIndex
                    elseif (FindFirstChild(v, 'Attachment') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter').Rate == 3) then
                        return 'Mysterious Artifact', cheat_client.trinket_colors.mythic.Color, cheat_client.trinket_colors.mythic.ZIndex

                    elseif (v:IsA('MeshPart') and v.MeshId == "rbxassetid://4103271893") then
                        return 'Candy', cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex
					elseif v.ClassName == "UnionOperation" then
					    local assetId = gethiddenproperty(v, "AssetId"):gsub("%%20", ""):match("%d+")
					
					    if in_table(masks, assetId) then
					        return "Scary Mask", cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex
					    elseif assetId == "4117970107" then
					        return "Pumpkin Centerpiece", cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex
					    elseif assetId == "17590006505" then
					        return "Idol of War", cheat_client.trinket_colors.event.Color, cheat_client.trinket_colors.event.ZIndex
					    end
                        
                    elseif (FindFirstChild(v, 'Attachment') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter').Rate == 5 and tostring(FindFirstChildOfClass(v.Attachment, 'ParticleEmitter').Color):split(" ")[3] ~= "0.8") then
                        local name = (game.PlaceId == 3541987450) and 'Phoenix Flower' or 'Azael Horn'
                        return name, cheat_client.trinket_colors.mythic.Color, cheat_client.trinket_colors.mythic.ZIndex
                    
                    elseif (FindFirstChild(v, 'Attachment') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter') and FindFirstChildOfClass(v.Attachment, 'ParticleEmitter').Rate == 5 and tostring(FindFirstChildOfClass(v.Attachment, 'ParticleEmitter').Color):split(" ")[3]=="0.8") then
                        return 'Phoenix Down', cheat_client.trinket_colors.artifact.Color, cheat_client.trinket_colors.artifact.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.BrickColor.Name == 'Black') then
                        return 'Night Stone', cheat_client.trinket_colors.artifact.Color, cheat_client.trinket_colors.artifact.ZIndex
                    elseif (v.ClassName == 'MeshPart' and v.MeshId == 'rbxassetid://%202520762076%20') then
                        return 'Howler Friend', cheat_client.trinket_colors.artifact.Color, cheat_client.trinket_colors.artifact.ZIndex
                    elseif (v.ClassName == 'Part' and FindFirstChild(v, 'OrbParticle') and string.match(tostring(v.OrbParticle.Color), '0 0.105882 0.596078 0.596078 0 1 0.105882 0.596078 0.596078 0 ')) then
                        return 'Ice Essence', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                    end

                    if game.PlaceId == 3541987450 then
                        if (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://4027112893" and FindFirstChild(v, "Part")) then
                            return 'Bound Book', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                        elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://%202877143560%20" and v.Color.B < v.Color.G and v.Color.B > v.Color.R) then
                            return 'Emerald', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.Zinde
                        elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://%202877143560%20" and v.Color.R > v.Color.G and v.Color.R > v.Color.B) then
                            return 'Ruby', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                        elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://%202877143560%20" and v.Color.B > v.Color.R and v.Color.B > v.Color.G) then
                            if v.Color == Color3.fromRGB(230,29,248) then
                                return 'Rift Gem', cheat_client.trinket_colors.mythic.Color, cheat_client.trinket_colors.mythic.ZIndex
                            end
                            return 'Sapphire', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                        elseif (v.ClassName == "MeshPart" and v.MeshId == "rbxassetid://%202877143560%20" and tostring(v.Color) == '0.643137, 0.733333, 0.745098') then
                            return 'Diamond', cheat_client.trinket_colors.rare.Color, cheat_client.trinket_colors.rare.ZIndex
                        end
                    end

                    return "Opal", cheat_client.trinket_colors.none.Color, cheat_client.trinket_colors.none.ZIndex
                end
        
                function cheat_client:add_trinket_esp(trinket, name, color, zindex)
                    local esp = {
                        object = trinket,
                        name = name,
                        color = color,
                        zindex = zindex or -10,
                        drawings = {},
                        area = "Unknown",
                        already_disabled = false,
                        cached_text = "",
                        last_text_update = 0,
                        text_update_interval = 0.2,
                    }
                    
                    local function detectTrinketArea()
                        if not FindFirstChild(ws, "AreaMarkers") then return "None" end
                        
                        local LocationName = "None"
                        local LocationNumSq = math.huge
                        local Area = ws.AreaMarkers
                        local trinketPos = trinket.Position
                        
                        for i,v in pairs(Area:GetChildren()) do
                            local diff = trinketPos - v.Position
                            local distSq = diff.X * diff.X + diff.Y * diff.Y + diff.Z * diff.Z
                            if distSq < LocationNumSq then
                                LocationName = v.Name
                                LocationNumSq = distSq
                            end
                        end
                        
                        return LocationName
                    end
                    
                    esp.area = detectTrinketArea()
    
                    do
                        esp.drawings.main_text = utility:Create("Text", {
                            Center = true,
                            Outline = true,
                            Color = esp.color,
                            Transparency = 1,
                            Text = esp.name,
                            Size = 13,
                            Font = font,
                            ZIndex = esp.zindex,
                            Visible = false
                        }, "esp")
                    end
    
                    function esp:destruct()
                        for _,v in next, esp.drawings do
                            fast_remove(shared.drawing_containers.esp, v)
                            v:Remove()
                        end

                        if cheat_client.trinket_esp_objects then
                            cheat_client.trinket_esp_objects[esp.object] = nil
                        end
                    end
    
                    local function update_trinket_esp(toggled)
                        if not toggled then
                            if not esp.already_disabled then
                                esp.drawings.main_text.Visible = false
                                esp.already_disabled = true
                            end
                            return
                        end

                        if Options and Options.TrinketTypes and Options.TrinketTypes.Value then
                            local filters = Options.TrinketTypes.Value
                            local should_show = false

                            if esp.color == cheat_client.trinket_colors.common.Color and filters["Common"] then
                                should_show = true
                            elseif esp.color == cheat_client.trinket_colors.rare.Color and filters["Rare"] then
                                should_show = true
                            elseif esp.color == cheat_client.trinket_colors.mythic.Color and filters["Mythic"] then
                                should_show = true
                            elseif esp.color == cheat_client.trinket_colors.artifact.Color and filters["Artifact"] then
                                should_show = true
                            elseif esp.color == cheat_client.trinket_colors.event.Color and filters["Event"] then
                                should_show = true
                            end

                            if not should_show then
                                esp.drawings.main_text.Visible = false
                                return
                            end
                        end

                        esp.already_disabled = false
                        if esp.object.Parent ~= nil then
                            if cheat_client.window_active then
                                local camera = ws.CurrentCamera
                                local objectPos = esp.object.CFrame.Position
                                local distance = (camera.CFrame.Position - objectPos).Magnitude

                                local ignore_range = false
                                if Options and Options.TrinketIgnoreRangeTypes and Options.TrinketIgnoreRangeTypes.Value then
                                    local ignore_types = Options.TrinketIgnoreRangeTypes.Value

                                    if (esp.color == cheat_client.trinket_colors.common.Color and ignore_types["Common"]) or
                                       (esp.color == cheat_client.trinket_colors.rare.Color and ignore_types["Rare"]) or
                                       (esp.color == cheat_client.trinket_colors.mythic.Color and ignore_types["Mythic"]) or
                                       (esp.color == cheat_client.trinket_colors.artifact.Color and ignore_types["Artifact"]) or
                                       (esp.color == cheat_client.trinket_colors.event.Color and ignore_types["Event"]) then

                                        if Options and Options.TrinketTypes and Options.TrinketTypes.Value then
                                            local filters = Options.TrinketTypes.Value
                                            if (esp.color == cheat_client.trinket_colors.common.Color and filters["Common"]) or
                                               (esp.color == cheat_client.trinket_colors.rare.Color and filters["Rare"]) or
                                               (esp.color == cheat_client.trinket_colors.mythic.Color and filters["Mythic"]) or
                                               (esp.color == cheat_client.trinket_colors.artifact.Color and filters["Artifact"]) or
                                               (esp.color == cheat_client.trinket_colors.event.Color and filters["Event"]) then
                                                ignore_range = true
                                            end
                                        end
                                    end
                                end

                                if not ignore_range and distance >= ((Options and Options.TrinketRange and Options.TrinketRange.Value) or 75) then
                                    esp.drawings.main_text.Visible = false
                                    return
                                end

                                local screen_position, on_screen = camera:WorldToViewportPoint(objectPos)

                                if not on_screen then
                                    esp.drawings.main_text.Visible = false
                                    return
                                end

                                local now = tick()
                                local should_update_text = (now - esp.last_text_update) >= esp.text_update_interval

                                if should_update_text then
                                    local area_text = (esp.area ~= "None" and Toggles and Toggles.TrinketShowArea and Toggles.TrinketShowArea.Value) and " ("..esp.area..")" or ""
                                    esp.cached_text = esp.name.."\n["..tostring(math.floor(distance)).."]"..area_text
                                    esp.last_text_update = now
                                end

                                esp.drawings.main_text.Text = esp.cached_text
                                esp.drawings.main_text.Position = Vector2.new(screen_position.X, screen_position.Y)
                                esp.drawings.main_text.Visible = true
                            else
                                esp.drawings.main_text.Visible = false
                            end
                        else
                            esp:destruct()
                        end
                    end

                    esp.update_trinket_esp = update_trinket_esp
                    cheat_client.trinket_esp_objects[trinket] = esp
                    return esp
                end
            end
            
            do
                if game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 then
                    cheat_client.fallion_esp_objects = cheat_client.fallion_esp_objects or {}
                    
                    function cheat_client:add_fallion_esp(npc, name)
                        local esp = {
                            object = npc,
                            name = "[" .. name .. "]",
                            color = Color3.fromRGB(255, 115, 229),
                            drawings = {},
                            already_disabled = false,
                        }
            
                        do
                            esp.drawings.main_text = utility:Create("Text", {
                                Center = true,
                                Outline = true,
                                Color = esp.color,
                                Transparency = 1,
                                Text = esp.name,
                                Size = 13,
                                Font = font,
                                ZIndex = -10,
                                Visible = false
                            }, "esp")
                        end
            
                        function esp:destruct()
                            for _, v in next, esp.drawings do
                                fast_remove(shared.drawing_containers.esp, v)
                                v:Remove()
                            end

                            if cheat_client.fallion_esp_objects then
                                cheat_client.fallion_esp_objects[esp.object] = nil
                            end
                        end
            
                        local function update_fallion_esp(toggled)
                            if not toggled then
                                if not esp.already_disabled then
                                    esp.drawings.main_text.Visible = false
                                    esp.already_disabled = true
                                end
                                return
                            end
                            
                            esp.already_disabled = false
                            if esp.object.Parent ~= nil then
                                if cheat_client.window_active then
                                    local distance = (ws.CurrentCamera.CFrame.Position - esp.object.HumanoidRootPart.CFrame.Position).Magnitude
                                    local screen_position, on_screen = ws.CurrentCamera:WorldToViewportPoint(esp.object.HumanoidRootPart.CFrame.Position)
                                    
                                    if not on_screen then
                                        esp.drawings.main_text.Visible = false
                                        return
                                    end
            
                                    esp.drawings.main_text.Text = esp.name .. "\n[" .. tostring(math.floor(distance)) .. "]"
                                    esp.drawings.main_text.Position = Vector2.new(screen_position.X, screen_position.Y)
                                    esp.drawings.main_text.Visible = true
                                else
                                    esp.drawings.main_text.Visible = false
                                end
                            else
                                esp:destruct()
                            end
                        end

                        esp.update_fallion_esp = update_fallion_esp
                        cheat_client.fallion_esp_objects[npc] = esp
                        return esp
                    end
                end
            end            
            
            do
                cheat_client.npc_esp_objects = cheat_client.npc_esp_objects or {}
                
                function cheat_client:add_npc_esp(npc,name)
                     local esp = {
                        object = npc,
                        name = "["..name.."]",
                        color = (name == "The Eagle" and FindFirstChild(npc, "HumanoidRootPart")) and npc.HumanoidRootPart.Color or npc.Torso.Color,
                        drawings = {},
                        already_disabled = false,
                     }
            
                     do
                        esp.drawings.main_text = utility:Create("Text", {
                           Center = true,
                           Outline = true,
                           Color = esp.color,
                           Transparency = 1,
                           Text = esp.name,
                           Size = 13,
                           Font = font,
                           ZIndex = -10,
                           Visible = false
                        }, "esp")
                     end
            
                     function esp:destruct()
                        for _,v in next, esp.drawings do
                           fast_remove(shared.drawing_containers.esp, v)
                           v:Remove()
                        end

                        if cheat_client.npc_esp_objects then
                            cheat_client.npc_esp_objects[esp.object] = nil
                        end
                     end
            
                    local function update_npc_esp(toggled)
                        if not toggled then
                            if not esp.already_disabled then
                                esp.drawings.main_text.Visible = false
                                esp.already_disabled = true
                            end
                            return
                        end
                        
                        esp.already_disabled = false
                        if esp.object.Parent ~= nil then
                            if cheat_client.window_active then
                                local distance = (ws.CurrentCamera.CFrame.Position - esp.object.HumanoidRootPart.CFrame.Position).Magnitude
                                local screen_position, on_screen = ws.CurrentCamera:WorldToViewportPoint(esp.object.HumanoidRootPart.CFrame.Position)
                                
                                if not on_screen then
                                    esp.drawings.main_text.Visible = false
                                    return
                                end
                                
                                esp.drawings.main_text.Text = esp.name.."\n["..tostring(math.floor(distance)).."]"
                                esp.drawings.main_text.Position = Vector2.new(screen_position.X, screen_position.Y)
                                esp.drawings.main_text.Visible = true
                            else
                                esp.drawings.main_text.Visible = false
                            end
                        else
                            esp:destruct()
                        end
                    end

                    esp.update_npc_esp = update_npc_esp

                    cheat_client.npc_esp_objects[npc] = esp
                    return esp
                end
            end
    
            do
                if game.PlaceId ~= 3541987450 then
                    cheat_client.ingredient_esp_objects = cheat_client.ingredient_esp_objects or {}

                    function cheat_client:identify_ingredient(object)
                        local asset_id = gethiddenproperty(object, "AssetId"):gsub("%%20", ""):match("%d+")
                        local matched_ingredient = cheat_client.ingredient_identifiers[asset_id]
            
                        if matched_ingredient then
                            return matched_ingredient
                        end
                    end
        
                    function cheat_client:add_ingredient_esp(ingredient, name)
                        local esp = {
                            object = ingredient,
                            name = name or ingredient.Name or "Unknown",
                            color = ingredient.Color,
                            drawings = {},
                            already_disabled = false,
                            cached_text = "",
                            last_text_update = 0,
                            text_update_interval = 0.5,
                        }
        
                        do
                            esp.drawings.main_text = utility:Create("Text", {
                                Center = true,
                                Outline = true,
                                Color = esp.color,
                                Transparency = 1,
                                Text = esp.name,
                                Size = 13,
                                Font = font,
                                ZIndex = -10,
                                Visible = false
                            }, "esp")
                        end
        
                        function esp:destruct()
                            for _,v in next, esp.drawings do
                                fast_remove(shared.drawing_containers.esp, v)
                                v:Remove()
                            end

                            if cheat_client.ingredient_esp_objects then
                                cheat_client.ingredient_esp_objects[esp.object] = nil
                            end
                        end
        
                        local function update_ingredient_esp(toggled)
                            if not toggled then
                                if not esp.already_disabled then
                                    esp.drawings.main_text.Visible = false
                                    esp.already_disabled = true
                                end
                                return
                            end
                            
                            esp.already_disabled = false
                            
                            if esp.object.Parent ~= nil then
                                if cheat_client.window_active then
                                    if esp.object.Transparency ~= 1 then
                                        local distance = (ws.CurrentCamera.CFrame.Position - esp.object.CFrame.Position).Magnitude

                                        if distance >= ((Options and Options.IngredientRange and Options.IngredientRange.Value) or 60) then
                                            esp.drawings.main_text.Visible = false
                                            return
                                        end

                                        if (distance < ((Options and Options.IngredientRange and Options.IngredientRange.Value) or 60)) then
                                            local screen_position, on_screen = ws.CurrentCamera:WorldToViewportPoint(esp.object.CFrame.Position)

                                            if not on_screen then
                                                esp.drawings.main_text.Visible = false
                                                return
                                            end

                                            local now = tick()
                                            local should_update_text = (now - esp.last_text_update) >= esp.text_update_interval

                                            if should_update_text then
                                                esp.cached_text = (esp.name or "Unknown") .. "\n[" .. tostring(math.floor(distance)) .. "]"
                                                esp.last_text_update = now
                                            end

                                            esp.drawings.main_text.Text = esp.cached_text
                                            esp.drawings.main_text.Position = Vector2.new(screen_position.X, screen_position.Y)
                                            esp.drawings.main_text.Visible = true
                                        else
                                            esp.drawings.main_text.Visible = false
                                        end
                                    else
                                        esp.drawings.main_text.Visible = false
                                    end
                                else
                                    esp.drawings.main_text.Visible = false
                                end
                            else
                                esp:destruct()
                            end
                        end

                        esp.update_ingredient_esp = update_ingredient_esp
                        cheat_client.ingredient_esp_objects[ingredient] = esp
                        return esp
                    end
                end
            end

            do
                cheat_client.ore_esp_objects = cheat_client.ore_esp_objects or {}

                function cheat_client:add_ore_esp(ore)
                    local esp = {
                        object = ore,
                        name = ore.Name,
                        color = ore.Color,
                        drawings = {},
                        already_disabled = false,
                        cached_text = "",
                        last_text_update = 0,
                        text_update_interval = 0.2,
                    }
    
                    do
                        esp.drawings.main_text = utility:Create("Text", {
                            Center = true,
                            Outline = true,
                            Color = esp.color,
                            Transparency = 1,
                            Text = esp.name,
                            Size = 13,
                            Font = font,
                            ZIndex = -10,
                            Visible = false
                        }, "esp")
                    end
    
                    function esp:destruct()
                        for _,v in next, esp.drawings do
                            fast_remove(shared.drawing_containers.esp, v)
                            v:Remove()
                        end

                        if cheat_client.ore_esp_objects then
                            cheat_client.ore_esp_objects[esp.object] = nil
                        end
                    end
    
                    local function update_ore_esp(toggled)
                        local oreToggleName = esp.name:lower() .. "_esp"
                        local oreToggleExists = Toggles and Toggles[oreToggleName] and Toggles[oreToggleName].Value
                        if not toggled or not oreToggleExists then
                            if not esp.already_disabled then
                                esp.drawings.main_text.Visible = false
                                esp.already_disabled = true
                            end
                            return
                        end
                        
                        esp.already_disabled = false
                        
                        if esp.object.Parent ~= nil and esp.object.Transparency ~= 1 then
                            if cheat_client.window_active then
                                local distance = (ws.CurrentCamera.CFrame.Position - esp.object.CFrame.Position).Magnitude
                                
                                if distance >= ((Options and Options.ore_range and Options.ore_range.Value) or 50) then
                                    esp.drawings.main_text.Visible = false
                                    return
                                end
                                
                                if distance < ((Options and Options.ore_range and Options.ore_range.Value) or 50) then
                                    local screen_position, on_screen = ws.CurrentCamera:WorldToViewportPoint(esp.object.CFrame.Position)


                                    if not on_screen then
                                        esp.drawings.main_text.Visible = false
                                        return
                                    end

                                    local now = tick()
                                    local should_update_text = (now - esp.last_text_update) >= esp.text_update_interval

                                    if should_update_text then
                                        esp.cached_text = esp.name.."\n["..tostring(math.floor(distance)).."]"
                                        esp.last_text_update = now
                                    end

                                    esp.drawings.main_text.Text = esp.cached_text
                                    esp.drawings.main_text.Position = Vector2.new(screen_position.X, screen_position.Y)
                                    esp.drawings.main_text.Visible = true
                                else
                                    esp.drawings.main_text.Visible = false
                                end
                            else
                                esp.drawings.main_text.Visible = false
                            end                            
                        else
                            esp.drawings.main_text.Visible = false
                        end
                    end

                    esp.update_ore_esp = update_ore_esp
                    cheat_client.ore_esp_objects[ore] = esp
                    return esp
                end
            end
            
            do
                function cheat_client:get_shrieker_color(shrieker)
                    if shrieker and FindFirstChild(shrieker, "MonsterInfo") then
                        if FindFirstChild(shrieker.MonsterInfo, "Master") then
                            if not plr.Character then
                                return Color3.fromRGB(255, 0, 80)
                            elseif shrieker.MonsterInfo.Master.Value == plr.Character then
                                return Color3.fromRGB(0, 255, 255)
                            else
                                return Color3.fromRGB(255, 0, 80)
                            end
                        end
                    end
                    return Color3.fromRGB(255, 255, 255)
                end

                function cheat_client:add_shrieker_chams(shrieker)
                    local chams = {
                        object = shrieker,
                        highlight = nil,
                        already_disabled = false,
                    }

                    chams.highlight = utility:Object("Highlight", {
                        Parent = hidden_folder,
                        Adornee = shrieker,
                        Enabled = true,
                        FillColor = cheat_client:get_shrieker_color(shrieker),
                        FillTransparency = 0.65,
                        OutlineColor = Color3.fromRGB(255, 255, 255),
                        OutlineTransparency = 0.5,
                    }, "esp")

                    function chams:destruct()
                        chams.update_connection:Disconnect()
                        chams.highlight:Destroy()
                    end

                    local function update_shrieker_chams(toggled)
                        if not toggled then
                            if not chams.already_disabled then
                                chams.highlight.Enabled = false
                                chams.already_disabled = true
                            end
                            return
                        end

                        chams.already_disabled = false

                        if not chams.object.Parent then
                            chams:destruct()
                            return
                        end

                        if not cheat_client.window_active then
                            chams.highlight.Enabled = false
                            return
                        end

                        local shriek_hrp = FindFirstChild(chams.object, "HumanoidRootPart")
                        local hrp = plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart")

                        if not shriek_hrp then
                            chams.highlight.Enabled = false
                            return
                        end

                        if not hrp then
                            chams.highlight.FillColor = Color3.fromRGB(255, 0, 80)
                            chams.highlight.Enabled = true
                            return
                        end

                        local dist = (hrp.Position - shriek_hrp.Position).Magnitude
                        if dist > 800 then
                            chams.highlight.Enabled = false
                            return
                        end

                        chams.highlight.FillColor = cheat_client:get_shrieker_color(chams.object)
                        chams.highlight.Enabled = true
                    end

                    local last_update = 0
                    local UPDATE_INTERVAL = 1/2

                    chams.update_connection = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                        local now = tick()
                        if now - last_update >= UPDATE_INTERVAL then
                            local isShriekerChamsEnabled = Toggles and Toggles.ShriekerChams and Toggles.ShriekerChams.Value or false
                            update_shrieker_chams(isShriekerChamsEnabled)
                            last_update = now
                        end
                    end))

                    return chams
                end
            end

            do
                local esp_render_connections = {
                    player_esp = nil,
                    player_chams = nil,
                    trinket_esp = nil,
                    fallion_esp = nil,
                    npc_esp = nil,
                    ingredient_esp = nil,
                    ore_esp = nil
                }

                local function start_player_esp_rendering()
                    if esp_render_connections.player_esp then return end

                    local frame_count = 0
                    esp_render_connections.player_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()


                        for player, esp in pairs(cheat_client.player_esp_objects or {}) do
                            if esp.update_player_esp then
                                esp.update_player_esp(true)
                            end
                        end
                    end))
                end

                local function stop_player_esp_rendering()
                    if esp_render_connections.player_esp then
                        esp_render_connections.player_esp:Disconnect()
                        esp_render_connections.player_esp = nil

                        for player, esp in pairs(cheat_client.player_esp_objects or {}) do
                            if esp.update_player_esp then
                                esp.update_player_esp(false)
                            end
                        end
                    end
                end

                local function is_any_chams_enabled()
                    if not (Toggles and Toggles.PlayerChams and Toggles.PlayerChams.Value) then
                        return false
                    end

                    return (Toggles and Toggles.PlayerAimbotChams and Toggles.PlayerAimbotChams.Value) or
                           (Toggles and Toggles.PlayerFriendlyChams and Toggles.PlayerFriendlyChams.Value) or
                           (Toggles and Toggles.PlayerLowHealth and Toggles.PlayerLowHealth.Value) or
                           (Toggles and Toggles.PlayerRacialChams and Toggles.PlayerRacialChams.Value)
                end

                local function start_player_chams_rendering()
                    if esp_render_connections.player_chams then return end

                    local frame_count = 0
                    esp_render_connections.player_chams = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function()
                        frame_count = frame_count + 1

                        if frame_count % 2 ~= 0 then return end

                        for player, esp in pairs(cheat_client.player_esp_objects or {}) do
                            if esp.update_player_chams then
                                esp.update_player_chams()
                            end
                        end
                    end))
                end

                local function stop_player_chams_rendering()
                    if esp_render_connections.player_chams then
                        esp_render_connections.player_chams:Disconnect()
                        esp_render_connections.player_chams = nil
                    end
                end

                local function update_chams_rendering()
                    if is_any_chams_enabled() then
                        cheat_client.player_esp_objects = cheat_client.player_esp_objects or {}

                        for _, player in pairs(plrs:GetPlayers()) do
                            if player ~= plr and not cheat_client.player_esp_objects[player] then
                                cheat_client.player_esp_objects[player] = cheat_client:add_player_esp(player)
                            end
                        end
                        start_player_chams_rendering()
                    else
                        stop_player_chams_rendering()
                        if not (Toggles and Toggles.PlayerEsp and Toggles.PlayerEsp.Value) then
                            for player, esp in pairs(cheat_client.player_esp_objects or {}) do
                                if esp and esp.destruct then
                                    esp:destruct()
                                end
                                if cheat_client.player_esp_objects then
                                    cheat_client.player_esp_objects[player] = nil
                                end
                            end
                        end
                    end
                end

                local function start_trinket_esp_rendering()
                    if esp_render_connections.trinket_esp then return end

                    local frame_count = 0
                    esp_render_connections.trinket_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()

                        for trinket, esp in pairs(cheat_client.trinket_esp_objects or {}) do
                            if esp.update_trinket_esp then
                                esp.update_trinket_esp(true)
                            end
                        end
                    end))
                end

                local function stop_trinket_esp_rendering()
                    if esp_render_connections.trinket_esp then
                        esp_render_connections.trinket_esp:Disconnect()
                        esp_render_connections.trinket_esp = nil

                        for trinket, esp in pairs(cheat_client.trinket_esp_objects or {}) do
                            if esp.update_trinket_esp then
                                esp.update_trinket_esp(false)
                            end
                        end
                    end
                end

                local function start_fallion_esp_rendering()
                    if esp_render_connections.fallion_esp then return end

                    local frame_count = 0
                    esp_render_connections.fallion_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                        frame_count = frame_count + 1

                        if frame_count % 2 ~= 0 then return end

                        for npc, esp in pairs(cheat_client.fallion_esp_objects or {}) do
                            if esp.update_fallion_esp then
                                esp.update_fallion_esp(true)
                            end
                        end
                    end))
                end

                local function stop_fallion_esp_rendering()
                    if esp_render_connections.fallion_esp then
                        esp_render_connections.fallion_esp:Disconnect()
                        esp_render_connections.fallion_esp = nil

                        for npc, esp in pairs(cheat_client.fallion_esp_objects or {}) do
                            if esp.update_fallion_esp then
                                esp.update_fallion_esp(false)
                            end
                        end
                    end
                end

                local function start_npc_esp_rendering()
                    if esp_render_connections.npc_esp then return end

                    local frame_count = 0
                    esp_render_connections.npc_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                        frame_count = frame_count + 1

                        if frame_count % 2 ~= 0 then return end

                        for npc, esp in pairs(cheat_client.npc_esp_objects or {}) do
                            if esp.update_npc_esp then
                                esp.update_npc_esp(true)
                            end
                        end
                    end))
                end

                local function stop_npc_esp_rendering()
                    if esp_render_connections.npc_esp then
                        esp_render_connections.npc_esp:Disconnect()
                        esp_render_connections.npc_esp = nil

                        for npc, esp in pairs(cheat_client.npc_esp_objects or {}) do
                            if esp.update_npc_esp then
                                esp.update_npc_esp(false)
                            end
                        end
                    end
                end

                local function start_ingredient_esp_rendering()
                    if esp_render_connections.ingredient_esp then return end

                    local frame_count = 0
                    esp_render_connections.ingredient_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                        frame_count = frame_count + 1
                        if frame_count % 2 ~= 0 then return end

                        for ingredient, esp in pairs(cheat_client.ingredient_esp_objects or {}) do
                            if esp.update_ingredient_esp then
                                esp.update_ingredient_esp(true)
                            end
                        end
                    end))
                end

                local function stop_ingredient_esp_rendering()
                    if esp_render_connections.ingredient_esp then
                        esp_render_connections.ingredient_esp:Disconnect()
                        esp_render_connections.ingredient_esp = nil

                        for ingredient, esp in pairs(cheat_client.ingredient_esp_objects or {}) do
                            if esp.update_ingredient_esp then
                                esp.update_ingredient_esp(false)
                            end
                        end
                    end
                end

                local function start_ore_esp_rendering()
                    if esp_render_connections.ore_esp then return end

                    local frame_count = 0
                    esp_render_connections.ore_esp = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function()
                        frame_count = frame_count + 1
                        if frame_count % 2 ~= 0 then return end

                        for ore, esp in pairs(cheat_client.ore_esp_objects or {}) do
                            if esp.update_ore_esp then
                                esp.update_ore_esp(true)
                            end
                        end
                    end))
                end

                local function stop_ore_esp_rendering()
                    if esp_render_connections.ore_esp then
                        esp_render_connections.ore_esp:Disconnect()
                        esp_render_connections.ore_esp = nil

                        for ore, esp in pairs(cheat_client.ore_esp_objects or {}) do
                            if esp.update_ore_esp then
                                esp.update_ore_esp(false)
                            end
                            if esp.destruct then
                                esp:destruct()
                            end
                        end
                        cheat_client.ore_esp_objects = {}
                    end
                end

                cheat_client.esp_rendering = {
                    start_player_esp = start_player_esp_rendering,
                    stop_player_esp = stop_player_esp_rendering,
                    update_chams = update_chams_rendering,
                    start_trinket_esp = start_trinket_esp_rendering,
                    stop_trinket_esp = stop_trinket_esp_rendering,
                    start_fallion_esp = start_fallion_esp_rendering,
                    stop_fallion_esp = stop_fallion_esp_rendering,
                    start_npc_esp = start_npc_esp_rendering,
                    stop_npc_esp = stop_npc_esp_rendering,
                    start_ingredient_esp = start_ingredient_esp_rendering,
                    stop_ingredient_esp = stop_ingredient_esp_rendering,
                    start_ore_esp = start_ore_esp_rendering,
                    stop_ore_esp = stop_ore_esp_rendering
                }
            end

            do
                local feature_connections = {
                    freecam = nil,
                    flight = nil,
                    day_farm = nil,
                    auto_trinket = nil,
                    auto_ingredient = nil,
                    status_updates = nil,
                    silent_aim = nil,
                    proximity_notifier = nil,
                }

                cheat_client.feature_connections = feature_connections
            end
        end

        do
            local function set_ambience(area)
                local biome = area_data.biomes[area]
                if biome then
                    local area_color
                    if biome == "desert" or biome == "oasis" then
                        area_color = lit.desertcolor
                    elseif biome == "tundraoutside" then
                        area_color = lit.tundracolor
                    elseif biome == "tundrainside" or biome == "tundracastle" then
                        area_color = lit.tundrainsidecolor
                    elseif biome == "lava" then
                        area_color = lit.lavacolor
                    else
                        area_color = lit.defaultcolor
                    end
                    if area_color ~= nil then
                        lit.areacolor.Brightness = area_color.Brightness
                        lit.areacolor.Contrast = area_color.Contrast
                        lit.areacolor.Saturation = area_color.Saturation
                        lit.areacolor.TintColor = area_color.TintColor
                    end
                    local sun_rays = false
                    if biome ~= "tundrainside" then
                        sun_rays = false
                        if biome ~= "tundraoutside" then
                            sun_rays = biome ~= "tundracastle"
                        end
                    end

                    if biome == "forest_seasonal" then
                        biome = FindFirstChild(workspace, "GaiaFallDecor") and "forestfall" or FindFirstChild(workspace, "GaiaWinterDecor") and "forestwinter" or "forest";
                    end;

                    lit.SunRays.Enabled = sun_rays
                    local ambience = nil
                    local brightness = nil
                    local outdoor_ambience = nil
                    local fog = nil
                    local fog_color = nil
                    if biome == "forest" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 1.15
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(163, 181, 177)
                        }
                        fog = {
                            FogStart = 0, 
                            FogEnd = 750
                        }
                        fog_color = {
                            Value = Color3.fromRGB(91, 159, 157)
                        }
                    elseif biome == "darkforest" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 0.6
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(163, 181, 177)
                        }
                        fog = {
                            FogStart = 0, 
                            FogEnd = 120
                        }
                        fog_color = {
                            Value = Color3.fromRGB(25, 85, 60)
                        }
                    elseif biome == "cave" or biome == "theabyss" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 0
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(11, 13, 12)
                        }
                        fog = {
                            FogStart = 0, 
                            FogEnd = 80
                        }
                        fog_color = {
                            Value = Color3.fromRGB(25, 44, 43)
                        }
                    elseif biome == "darkcave" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 0
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(11, 13, 12)
                        }
                        fog = {
                            FogStart = 0, 
                            FogEnd = 50
                        }
                        fog_color = {
                            Value = Color3.fromRGB(17, 17, 17)
                        }
                    elseif biome == "desert" or biome == "oasis" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 1.25
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(127, 126, 101)
                        }
                        fog = {
                            FogStart = 150, 
                            FogEnd = 2000
                        }
                        fog_color = {
                            Value = Color3.fromRGB(147, 130, 109)
                        }
                    elseif biome == "tundraoutside" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 1.5
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(136, 136, 136)
                        }
                        fog = {
                            FogStart = 40, 
                            FogEnd = 200
                        }
                        fog_color = {
                            Value = Color3.fromRGB(240, 255, 240)
                        }
                    elseif biome == "tundrainside" or biome == "tundracastle" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 1.5
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(136, 136, 136)
                        }
                        fog = {
                            FogStart = 100, 
                            FogEnd = 200
                        }
                        fog_color = {
                            Value = Color3.fromRGB(255, 255, 255)
                        }
                    elseif biome == "lava" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 0.5
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(239, 15, 15)
                        }
                        fog = {
                            FogStart = 100, 
                            FogEnd = 1000
                        }
                        fog_color = {
                            Value = Color3.fromRGB(240, 255, 240)
                        }
                    elseif biome == "spooky" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        }
                        brightness = {
                            Value = 0.5
                        }
                        outdoor_ambience = {
                            Value = Color3.fromRGB(50, 50, 50)
                        }
                        fog = {
                            FogStart = 0, 
                            FogEnd = 400
                        }
                        fog_color = {
                            Value = Color3.fromRGB(200, 125, 50)
                        }
                    elseif biome == "spookytown" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        };
                        brightness = {
                            Value = 0.5
                        };
                        outdoor_ambience = {
                            Value = Color3.fromRGB(50, 50, 50)
                        };
                        fog = {
                            FogStart = 0, 
                            FogEnd = 180
                        };
                        fog_color = {
                            Value = Color3.fromRGB(171, 105, 43)
                        };
                    elseif biome == "lightwinter" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        };
                        brightness = {
                            Value = 1
                        };
                        outdoor_ambience = {
                            Value = Color3.fromRGB(200, 190, 190)
                        };
                        fog = {
                            FogStart = 200, 
                            FogEnd = 400
                        };
                        fog_color = {
                            Value = Color3.fromRGB(250, 245, 240)
                        };
                    elseif biome == "forestfall" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        };
                        brightness = {
                            Value = 1.15
                        };
                        outdoor_ambience = {
                            Value = Color3.fromRGB(211, 163, 163)
                        };
                        fog = {
                            FogStart = 0, 
                            FogEnd = 750
                        };
                        fog_color = {
                            Value = Color3.fromRGB(208, 175, 123)
                        };
                    elseif biome == "forestwinter" then
                        ambience = {
                            Ambient = Color3.fromRGB(20, 20, 20)
                        };
                        brightness = {
                            Value = 1.15
                        };
                        outdoor_ambience = {
                            Value = Color3.fromRGB(193, 214, 234)
                        };
                        fog = {
                            FogStart = 0, 
                            FogEnd = 750
                        };
                        fog_color = {
                            Value = Color3.fromRGB(159, 212, 227)
                        };
                    end;
        
                    if ambience then
                        lit.Ambient = ambience.Ambient
                    end
        
                    if brightness then
                        lit.Brightness = brightness.Value
                    end
        
                    if outdoor_ambience then
                        lit.OutdoorAmbient = outdoor_ambience.Value
                    end
        
                    if fog then
                        if fog.FogEnd then
                            fog.FogEnd = fog.FogEnd * 1.5
                        end
                        lit.FogStart = fog.FogStart
                        lit.FogEnd = fog.FogEnd
                    end
        
                    if fog_color then
                        lit.FogColor = fog_color.Value
                    end
                end
            end

            local is_restoring_ambience = false
            function cheat_client:restore_ambience()
                if is_restoring_ambience then return end
                is_restoring_ambience = true

                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    local ray_result = ws:FindPartOnRayWithWhitelist(Ray.new(FindFirstChild(plr.Character, "HumanoidRootPart").Position, Vector3.new(0, 1000, 0)), { area_markers })
                    if ray_result then
                        last_area_restore = ray_result.Name
                        set_ambience(ray_result.Name)
                    else
                        if last_area_restore then
                            set_ambience(last_area_restore)
                        end
                    end
            
                    if FindFirstChild(lit, "TimeBrightness") and FindFirstChild(lit, "AreaOutdoor") and FindFirstChild(lit, "AreaFog")  then
                        local time_brightness = lit.TimeBrightness.Value
                        local area_outdoor = lit.AreaOutdoor.Value
                        local area_fog = lit.AreaFog.Value
                        local color_shift = 0.4 + time_brightness * 0.6
                        lit.Brightness = time_brightness * lit.AreaBrightness.Value
                        lit.OutdoorAmbient = Color3.new(area_outdoor.r * color_shift, area_outdoor.g * color_shift, area_outdoor.b * color_shift)
                        lit.FogColor = Color3.new(area_fog.r * color_shift, area_fog.g * color_shift, area_fog.b * color_shift)
                    end
                end

                task.defer(function()
                    is_restoring_ambience = false
                end)
            end
        end

        do
            function cheat_client:clear_visuals()
                if spellvis then spellvis.Visible = false end
                if snapvis then snapvis.Visible = false end
            end

            function cheat_client:handle_toggle(state)
                if state then
                    if plr and plr.Character then
                        local tool = FindFirstChildOfClass(plr.Character, "Tool")
                        if tool and cheat_client then
                            pcall(cheat_client.update_visuals, cheat_client, tool)
                        end
                    end
                else
                    cheat_client:clear_visuals()
                end
            end
        end

        do
            function cheat_client:spoof_name(name)
                task.wait(0.186)
                local statGui
            
                if plr.Character and FindFirstChild(plr.PlayerGui, "StatGui") then
                    statGui = FindFirstChild(plr.PlayerGui, "StatGui")
                    local charShadow = statGui:WaitForChild("Container", 2)
                        and statGui.Container:WaitForChild("CharacterName", 2)
                        and statGui.Container.CharacterName:WaitForChild("Shadow", 2)
            
                    if charShadow then
                        charShadow.Text = string.upper(name)
                        charShadow.Parent.Text = string.upper(name)
                    end
                end
            
                local splitString = {}
                local uber_title = nil

                local name_parts = name:split(",")
                if #name_parts > 1 then
                    local name_part = name_parts[1]:match("^%s*(.-)%s*$")
                    local title_part = name_parts[2]:match("^%s*(.-)%s*$")

                    splitString = name_part:split(" ")
                    uber_title = title_part
                else
                    splitString = name:split(" ")
                end

                local firstName = splitString[1] or ""
                local lastName = splitString[2] or ""

                if game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 then
                    plr:SetAttribute("FirstName", firstName)
                    plr:SetAttribute("LastName", lastName)

                    if uber_title then
                        plr:SetAttribute("UberTitle", uber_title)
                    else
                        plr:SetAttribute("UberTitle", "")
                    end
                elseif FindFirstChild(plr, "leaderstats") then
                    local leaderstats = plr.leaderstats
                    if FindFirstChild(leaderstats, "FirstName") and FindFirstChild(leaderstats, "LastName") then
                        leaderstats.FirstName.Value = firstName
                        leaderstats.LastName.Value = lastName

                        if uber_title and FindFirstChild(leaderstats, "UberTitle") then
                            leaderstats.UberTitle.Value = uber_title
                        elseif FindFirstChild(leaderstats, "UberTitle") then
                            leaderstats.UberTitle.Value = ""
                        end
                    end
                end
            end

            function cheat_client:apply_streamer(state)
                if state then
                    task.spawn(function()
                        if not original_names[plr] then
                            local originalName
                            repeat
                                task.wait(0.1)
                                originalName = cheat_client:get_name(plr)
                            until originalName and originalName ~= "nil" and originalName ~= ""
                            original_names[plr] = originalName
                        end

                        local leaderboardGui = plr.PlayerGui:WaitForChild("LeaderboardGui", 30)
                        if not leaderboardGui then return end

                        local mainFrame = leaderboardGui:WaitForChild("MainFrame", 10)
                        if not mainFrame then return end

                        local scrollingFrame = mainFrame:WaitForChild("ScrollingFrame", 10)
                        if not scrollingFrame then return end

                        for _, frame in pairs(scrollingFrame:GetChildren()) do
                            for _, connection in pairs(getconnections(frame.MouseEnter)) do
                                connection:Fire()
                            end
                            task.wait()

                            if string.gsub(frame.Text, "%W", "") == plr.Name and utility then
                                if ragoozer_frame ~= frame then
                                    for _, conn in pairs(disabled_connections) do
                                        if conn then
                                            conn:Enable()
                                        end
                                    end
                                    disabled_connections = {}

                                    for _, connection in pairs(getconnections(frame.MouseEnter)) do
                                        disabled_connections[#disabled_connections + 1] = connection
                                        connection:Disable()
                                    end
                                end

                                ragoozer_frame = frame
                                local ragoozer_conn = utility:Connection(frame.MouseEnter, function()
                                    frame.Text = "Ragoozer"
                                    frame.TextTransparency = 0.3
                                end)
                                streamer_connections[#streamer_connections + 1] = ragoozer_conn

                                for _, connection in pairs(getconnections(frame.MouseLeave)) do
                                    connection:Fire()
                                end
                                break
                            end
                        end

                        if cheat_client.config.custom_name_spoof and cheat_client.config.custom_name_spoof ~= "" then
                            cheat_client:spoof_name(cheat_client.config.custom_name_spoof)
                        elseif cheat_client.last_names and #cheat_client.last_names > 0 then
                            local random_lastname = cheat_client.last_names[math.random(1, #cheat_client.last_names)]
                            cheat_client:spoof_name("Fear " .. random_lastname)
                        end

                        utility:Connection(gui.MenuOpened, function()
                            if busy then return end
                            busy = true

                            rs.RenderStepped:Wait()
                            task.wait(0.05)

                            local robloxGui = FindFirstChild(cg, "RobloxGui") or cg:WaitForChild("RobloxGui", 0.5)
                            if not robloxGui then
                                busy = false
                                return
                            end

                            local settingsShield = FindFirstChild(robloxGui, "SettingsClippingShield")
                            local maxRetries = 8
                            local retries = 0
                            while (not settingsShield or not FindFirstChild(settingsShield, "SettingsShield")) and retries < maxRetries do
                                retries = retries + 1
                                task.wait(0.06)
                                settingsShield = FindFirstChild(robloxGui, "SettingsClippingShield")
                            end

                            if not settingsShield or not FindFirstChild(settingsShield, "SettingsShield") then
                                warn("SettingsShield not found after retries")
                                busy = false
                                return
                            end

                            local success, players = pcall(function()
                                return settingsShield.SettingsShield
                                    .MenuContainer
                                    .Page
                                    .PageViewClipper
                                    .PageView
                                    .PageViewInnerFrame
                                    .Players
                            end)

                            if not success or not players then
                                warn("Players container missing")
                                busy = false
                                return
                            end

                            local playerLabel = FindFirstChild(players, "PlayerLabel" .. plr.Name) or players:WaitForChild("PlayerLabel" .. plr.Name, 0.5)
                            if not playerLabel then
                                warn("PlayerLabel for "..plr.Name.." not found")
                                busy = false
                                return
                            end

                            do
                                playerLabel.NameLabel.Text = "@Ragoozer"
                                playerLabel.DisplayNameLabel.Text = "Ragoozer"
                                playerLabel.Icon.Image = "rbxthumb://type=Avatar&id=87261352&w=100&h=100"

                                local name_conn = utility:Connection(playerLabel.NameLabel:GetPropertyChangedSignal("Text"), function()
                                    if playerLabel.NameLabel.Text ~= "@Ragoozer" then
                                        playerLabel.NameLabel.Text = "@Ragoozer"
                                    end
                                end)
                                streamer_connections[#streamer_connections + 1] = name_conn

                                local display_conn = utility:Connection(playerLabel.DisplayNameLabel:GetPropertyChangedSignal("Text"), function()
                                    if playerLabel.DisplayNameLabel.Text ~= "Ragoozer" then
                                        playerLabel.DisplayNameLabel.Text = "Ragoozer"
                                    end
                                end)
                                streamer_connections[#streamer_connections + 1] = display_conn

                                local icon_conn = utility:Connection(playerLabel.Icon:GetPropertyChangedSignal("Image"), function()
                                    if playerLabel.Icon.Image ~= "rbxthumb://type=Avatar&id=87261352&w=100&h=100" then
                                        playerLabel.Icon.Image = "rbxthumb://type=Avatar&id=87261352&w=100&h=100"
                                    end
                                end)
                                streamer_connections[#streamer_connections + 1] = icon_conn
                            end

                            done = true
                            busy = false
                        end)
                    end)
                else
                    for _, conn in pairs(streamer_connections) do
                        if conn and conn.Connected then
                            conn:Disconnect()
                        end
                    end
                    streamer_connections = {}

                    for _, conn in pairs(disabled_connections) do
                        if conn then
                            conn:Enable()
                        end
                    end
                    disabled_connections = {}

                    if ragoozer_frame then
                        for _, connection in pairs(getconnections(ragoozer_frame.MouseEnter)) do
                            connection:Fire()
                        end
                        ragoozer_frame = nil
                    end

                    if original_names[plr] then
                        cheat_client:spoof_name(original_names[plr])
                        original_names[plr] = nil
                    end
                end
            end
        end

        function cheat_client:spoof_days(days)
            if cheat_client._spoofing_days then return end
            cheat_client._spoofing_days = true

            local stat_gui = FindFirstChild(plr.PlayerGui, "StatGui")
            if not stat_gui then
                cheat_client._spoofing_days = false
                return
            end

            local lives = FindFirstChild(stat_gui.Container.Health, "Lives")
            if not lives then
                cheat_client._spoofing_days = false
                return
            end

            local rollers = {}
            for _, child in ipairs(lives:GetChildren()) do
                if child.Name == "Roller" and FindFirstChild(child, "Char") then
                    table.insert(rollers, child)
                end
            end

            if #rollers < 4 then
                cheat_client._spoofing_days = false
                return
            end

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

            if not hundred or not ten or not one then
                cheat_client._spoofing_days = false
                return
            end

            if not original_days.hundred then
                original_days = {
                    thousand = has_thousand and {text = thousand.Char.Text, connection = nil} or nil,
                    hundred = {text = hundred.Char.Text, connection = nil},
                    ten = {text = ten.Char.Text, connection = nil},
                    one = {text = one.Char.Text, connection = nil}
                }
            end

            if original_days.thousand and original_days.thousand.connection then original_days.thousand.connection:Disconnect() end
            if original_days.hundred.connection then original_days.hundred.connection:Disconnect() end
            if original_days.ten.connection then original_days.ten.connection:Disconnect() end
            if original_days.one.connection then original_days.one.connection:Disconnect() end

            local days_str = tostring(days)
            if #days_str == 4 and has_thousand then
                thousand.Char.Text = string.sub(days_str, 1, 1)
                hundred.Char.Text = string.sub(days_str, 2, 2)
                ten.Char.Text = string.sub(days_str, 3, 3)
                one.Char.Text = string.sub(days_str, 4, 4)
            elseif #days_str == 3 then
                if has_thousand then thousand.Char.Text = "0" end
                hundred.Char.Text = string.sub(days_str, 1, 1)
                ten.Char.Text = string.sub(days_str, 2, 2)
                one.Char.Text = string.sub(days_str, 3, 3)
            elseif #days_str == 2 then
                if has_thousand then thousand.Char.Text = "0" end
                hundred.Char.Text = "0"
                ten.Char.Text = string.sub(days_str, 1, 1)
                one.Char.Text = string.sub(days_str, 2, 2)
            else
                if has_thousand then thousand.Char.Text = "0" end
                hundred.Char.Text = "0"
                ten.Char.Text = "0"
                one.Char.Text = string.sub(days_str, 1, 1)
            end

            if cheat_client.config.spoof_days_enabled then
                if has_thousand and thousand then
                    original_days.thousand.connection = utility:Connection(thousand.Char:GetPropertyChangedSignal("Text"), function()
                        if cheat_client._spoofing_days then return end
                        if cheat_client.config.spoof_days_enabled then
                            cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                        end
                    end)
                end

                original_days.hundred.connection = utility:Connection(hundred.Char:GetPropertyChangedSignal("Text"), function()
                    if cheat_client._spoofing_days then return end
                    if cheat_client.config.spoof_days_enabled then
                        cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                    end
                end)

                original_days.ten.connection = utility:Connection(ten.Char:GetPropertyChangedSignal("Text"), function()
                    if cheat_client._spoofing_days then return end
                    if cheat_client.config.spoof_days_enabled then
                        cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                    end
                end)

                original_days.one.connection = utility:Connection(one.Char:GetPropertyChangedSignal("Text"), function()
                    if cheat_client._spoofing_days then return end
                    if cheat_client.config.spoof_days_enabled then
                        cheat_client:spoof_days(cheat_client.config.custom_day_spoof)
                    end
                end)
            end

            cheat_client._spoofing_days = false
        end

        do
            local autoCraftUtils = {};

            local potions = {
                ['Health Potion'] = {
                    ['Lava Flower'] = 1;
                    ['Scroom'] = 2;
                },
    
                ['Bone Growth'] = {
                    ['Trote'] = 1,
                    ['Strange Tentacle'] = 1,
                    ['Uncanny Tentacle'] = 1
                },
    
                ['Switch Witch'] = {
                    ['Dire Flower'] = 1,
                    ['Glow Shroom'] = 2
                },
    
                ['Silver Sun'] = {
                    ['Desert Mist'] = 1,
                    ['Free Leaf'] = 1,
                    ['Polar Plant'] = 1
                },
    
                ['Lordsbane'] = {
                    ['Crown Flower'] = 3
                },
    
                ['Liquid Wisdom'] = {
                    ['Desert Mist'] = 1,
                    ['Periashroom'] = 1,
                    ['Crown Flower'] = 1,
                    ['Freeleaf'] = 1
                },
    
                ['Ice Protection'] = {
                    ['Snow Scroom'] = 2,
                    ['Trote'] = 1,
                },
    
                ['Kingsbane'] = {
                    ['Crown Flower'] = 1,
                    ['Vile Seed'] = 2,
                },
    
                ['Feather Feet'] = {
                    ['Creely'] = 1,
                    ['Dire Flower'] = 1,
                    ['Polar Plant'] = 1
                },
    
                ['Fire Protection'] = {
                    ['Trote'] = 1,
                    ['Scroom'] = 2
                },
    
                ['Tespian Elixir'] = {
                    ['Lava Flower'] = 1,
                    ['Scroom'] = 1,
                    ['Moss Plant'] = 2
                },
    
                ['Slateskin'] = {
                    ['Petrii Flower'] = 1,
                    ['Stone Scroom'] = 1,
                    ['Coconut'] = 1
                },
    
                ['Mind Mend'] = {
                    ['Grass Stem'] = 1,
                    ['Crystal Lotus'] = 1,
                    ['Winter Blossom'] = 1
                },
    
                ['Clot Control'] = {
                    ['Coconut'] = 1,
                    ['Grass Stem'] = 1,
                    ['Petri Flower'] = 1
                },
    
                ['Maidensbane'] = {
                    ['Stone Scroom'] = 1,
                    ['Fen Bloom'] = 1,
                    ['Foul Root'] = 1,
                },
    
                ['Sooth Sight'] = {
                    ['Grass Stem'] = 2,
                    ['Crystal Lotus'] = 1
                },
    
                ['Crystal Extract'] = {
                    ['Crystal Root'] = 1,
                    ['Crystal Lotus'] = 1,
                    ['Winter Blossom'] = 1
                },
    
                ['Soothing Frost'] = {
                    ['Winter Blossom'] = 1,
                    ['Snowshroom'] = 2
                },
            };
            
            local swords = {
                ['Bronze Sword'] = {
                    ['Copper Bar'] = 1,
                    ['Tin Bar'] = 2
                },
    
                ['Bronze Dagger'] = {
                    ['Copper Bar'] = 1,
                    ['Tin Bar'] = 1
                },
    
                ['Bronze Spear'] = {
                    ['Tin Bar'] = 1,
                    ['Copper Bar'] = 2
                },
    
                ['Steel Sword'] = {
                    ['Iron Bar'] = 2,
                    ['Copper Bar'] = 1
                },
    
                ['Steel Dagger'] = {
                    ['Iron Bar'] = 1,
                    ['Copper Bar'] = 1
                },
    
                ['Steel Spear'] = {
                    ['Iron Bar'] = 1,
                    ['Copper Bar'] = 2
                },
    
                ['Mythril Sword'] = {
                    ['Copper Bar'] = 1,
                    ['Iron Bar'] = 2,
                    ['Mythril Bar'] = 1
                },
    
                ['Mythril Dagger'] = {
                    ['Copper Bar'] = 1,
                    ['Iron Bar'] = 1,
                    ['Mythril Bar'] = 1
                },
    
                ['Mythril Spear'] = {
                    ['Copper Bar'] = 2,
                    ['Iron Bar'] = 1,
                    ['Mythril Bar'] = 1
                }
            }
    
            local stations = FindFirstChild(workspace, "Stations");
    
            local function GrabStation(type)
                if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                    if typeof(type) ~= "string" then
                        return warn(string.format("Expected type string got <%s>",typeof(type)))
                    elseif(not stations) then
                        return warn('[Auto Potion] No Stations');
                    end
        
                    for i,v in next, stations:GetChildren() do
                        if (v.Timer.Position-plr.Character.HumanoidRootPart.Position).Magnitude <= 15 and string.find(v.Name, type) then
                            return v
                        end
                    end
                end
            end
    
            local function hasMaterials(items, item)
                local recipe = items[item];
                local count = setmetatable({}, {__index = function() return 0 end});

                assert(recipe);

                if not plr.Backpack then return false end
                for i, v in next, plr.Backpack:GetChildren() do
                    if(recipe[v.Name]) then
                        local quantity = FindFirstChild(v, 'Quantity');
                        quantity = quantity and quantity.Value or 1;
    
                        count[v.Name] = count[v.Name] + quantity;
                    end;
                end;
    
                for i, v in next, recipe do
                    if(count[i] < v) then
                        return false;
                    end;
                end;
    
                return recipe;
            end;
            
    
            autoCraftUtils.hasMaterials = function(craftType, item)
                return hasMaterials(craftType == 'Alchemy' and potions or swords, item);
            end;
            
    
            local function addItemsToStation(items, station, part, partToClick, partToClean)
                if(station.Contents.Value ~= '[]') then
                    repeat
                        fireclickdetector(station[partToClean].ClickEmpty);
                        task.wait(utility:random_wait(true));
                    until station.Contents.Value == '[]';
            
                    task.wait(utility:random_wait(true))
                end;

                for name, count in next, items do
                    for i = 1, count do
                        if not plr.Backpack then
                            warn("[auto stuff] Backpack not found")
                            return
                        end
                        local k = FindFirstChild(plr.Backpack, name);
            
                        if not k then 
                            warn(string.format("[auto stuff] missing ingredient: %s", name)) 
                            return 
                        end 
            
                        if k.Parent == nil then 
                            warn(string.format("[auto stuff] cannot move %s, its parent is NULL", name))
                            return
                        end
            
                        task.wait(utility:random_wait(true))
                        k.Parent = plr.Character;

                        if k.Parent ~= plr.Character then
                            warn("[auto stuff] Failed to move " .. name .. " to character")
                            return
                        end


                        local remote = FindFirstChildWhichIsA(k, 'RemoteEvent');
                        if(remote) then
                            local content = station.Contents.Value;

                            repeat
                                remote:FireServer(station[part].CFrame, station[part]);
                                task.wait(utility:random_wait(true))
                            until station.Contents.Value ~= content;

                            if k.Parent and plr.Backpack then
                                k.Parent = plr.Backpack;
                            end
                            task.wait(0.1);
                        else
                            k:Activate();
            
                            repeat
                                task.wait(utility:random_wait(true))
                            until not k.Parent;
                        end;
                    end;
                end;
            
                repeat
                    fireclickdetector(station[partToClick].ClickConcoct);
                    task.wait(utility:random_wait(true))
                until station.Contents.Value == '[]';
            end;
            
    
            function utility:craft(stationType, itemToCraft)
                if not plr.Character then return false end
                if not (auto_pot_active or auto_craft_active) then return false end

                local station = GrabStation(stationType);
                local items = hasMaterials(stationType == 'Alchemy' and potions or swords, itemToCraft);

                if (library ~= nil and library.Notify) then
                    if(not station) then
                        library:Notify("You must be near a cauldron/furnace!", Color3.fromRGB(255,0,0))
                        return false
                    end
                    if(not items) then
                        library:Notify("Some ingredients are missing!", Color3.fromRGB(255,0,0))
                        return false
                    end
                end
    
                if(stationType == 'Smithing') then
                    rps.Requests.GetMouse.OnClientInvoke = function()
                        return {
                            Hit = station.Material.CFrame,
                            Target = station.Material,
                            UnitRay = mouse.UnitRay,
                            X = mouse.X,
                            Y = mouse.Y
                        }
                    end;
                end;
    
                if (stationType == 'Alchemy') then
                    repeat
                        if not auto_pot_active then return false end
                        addItemsToStation(items, station, 'Water', 'Ladle', 'Bucket');
                        items = hasMaterials(stationType == 'Alchemy' and potions or swords, itemToCraft);

                        if cheat_client and cheat_client.config and cheat_client.config.auto_craft_delay then
                            task.wait(cheat_client.config.auto_craft_delay)
                        else
                            task.wait(utility:random_wait(true))
                        end
                    until not items or not auto_pot_active;
                elseif (stationType == 'Smithing') then
                    repeat
                        if not auto_craft_active then return false end
                        addItemsToStation(items, station, 'Material', 'Hammer', 'Trash');
                        items = hasMaterials(stationType == 'Alchemy' and potions or swords, itemToCraft);

                        if cheat_client and cheat_client.config and cheat_client.config.auto_craft_delay then
                            task.wait(cheat_client.config.auto_craft_delay)
                        else
                            task.wait(utility:random_wait(true))
                        end
                    until not items or not auto_craft_active;
                end;

                rps.Requests.GetMouse.OnClientInvoke = function()
                    return {
                        Hit = mouse.Hit,
                        Target = mouse.Target,
                        UnitRay = mouse.UnitRay,
                        X = mouse.X,
                        Y = mouse.Y
                    }
                end

                return true
            end
        end

        do
            local function is_moderator(player)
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

                local success2, isInGroup2 = pcall(function()
                    return player:IsInGroup(281365)
                end)

                if success2 and isInGroup2 then
                    local role = player:GetRoleInGroup(281365)
                    if role ~= "Guest" then
                        return true
                    end
                end

                return false
            end

            local function no_kick()
                if Toggles and Toggles.no_kick and Toggles.no_kick.Value then
                    return true
                end
                return false
            end

            function cheat_client:day_farm(state)
                for _, connection in next, getconnections(plr.Idled) do
                    if state then 
                        connection:Disable()
                    else 
                        connection:Enable()
                    end
                end
                
                if not shared.deathConnection then
                    shared.deathConnection = nil
                end
                
                if not shared.characterAddedConnection then
                    shared.characterAddedConnection = nil
                end
                
                if state then
                    mem:SetItem('dayfarming', 'true')

                    local ptr = Options.day_farm_range
                    local noKickPtr = Toggles and Toggles.no_kick
                    local daygoalKickPtr = Toggles and Toggles.day_goal_kick
                    local dayGoalPtr = Options.DayGoal

                    if ptr then
                        mem:SetItem('dayfarming_range', tostring(ptr.Value))
                    else
                        mem:SetItem('dayfarming_range', "500")
                    end

                    if daygoalKickPtr then
                        mem:SetItem('day_goal_kick', daygoalKickPtr.Value and "true" or "false")
                    else
                        mem:SetItem('day_goal_kick', "false")
                    end

                    if noKickPtr then
                        mem:SetItem('no_kick', noKickPtr.Value and "true" or "false")
                    else
                        mem:SetItem('no_kick', "false")
                    end

                    if dayGoalPtr then
                        mem:SetItem('daygoal', tostring(dayGoalPtr.Value))
                    else
                        mem:SetItem('daygoal', "999")
                    end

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
                        shared_settings.webhook = cheat_client.config.webhook or ""
                        shared_settings.show_in_artifact_stream = cheat_client.config.show_in_artifact_stream or false
                        mem:SetItem("shared_settings", httpService:JSONEncode(shared_settings))
                    end)


                    local playerCount = #plrs:GetPlayers()
                    local server_name, server_region = get_server_info()

                    utility:plain_webhook(string.format(
                        "Started farming days in `%s (%s)` with %d players",
                        server_name ~= "" and server_name or "Unknown",
                        server_region ~= "" and server_region or "Unknown",
                        playerCount
                    ))


                    cpu.status.active = true
                    
                    if shared.focusConnection then
                        shared.focusConnection:Disconnect()
                    end
                    
                    shared.focusConnection = utility:Connection(uis.WindowFocused, function()
                        if not cpu.status.active then return end
                        cpu.status.focused = true
                        if cpu.status.hd_mode then
                            setfpscap(50)
                        else
                            setfpscap(20)
                        end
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
                        setfpscap(15)
                        settings().Rendering.QualityLevel = 1
                        cpu.services.rs:Set3dRenderingEnabled(false)
                    end)
                    
                    local function kickPlayer(message)
                        if cs:HasTag(plr.Character, "Danger") then
                            repeat task.wait(0.1) until not cs:HasTag(plr.Character, "Danger")
                        end

                        utility:plain_webhook(message)
                        rps.Requests.ReturnToMenu:InvokeServer()
                        plr:Kick(message)
                        utility:Unload()
                    end

                    local teleport_debounce = false
                    local function DayfarmServerhop(reason)
                        if teleport_debounce then return end

                        if plr.Character and cs:HasTag(plr.Character, "Danger") then
                            repeat task.wait(0.1) until not cs:HasTag(plr.Character, "Danger")
                        end

                        utility:plain_webhook(reason or "Dayfarm serverhopping")

                        if rps.Requests and FindFirstChild(rps.Requests, "ReturnToMenu") and plr.Character then
                            pcall(function()
                                rps.Requests.ReturnToMenu:InvokeServer()
                            end)
                            task.wait(0.5)
                        end

                        if not shared.on_teleport_setup then
                            shared.on_teleport_setup = true
                            shared.on_teleport_connection = plr.OnTeleport:Connect(function(State) --doesnt work properly me thinks
                                if teleport_debounce then return end
                                teleport_debounce = true

                                local queue_func = queueteleport or queue_on_teleport
                                if queue_func then
                                    local success, err = pcall(function()										
                                        queue_func(loader_script)
                                    end)

                                    if not success then
                                        utility:plain_webhook(string.format("FAILED to queue script: %s", tostring(err)))
                                    end
                                else
                                    utility:plain_webhook("WARNING: queueteleport not available - script will NOT auto-load!")
                                end
                            end)
                        end

                        task.wait(0.5)
                        utility:Serverhop()
                    end

                    local function handle_dayfarm_moderator(moderator_player)
                        if not moderator_player then return end

                        local mod_name = moderator_player.Name
                        local mem_key = "dayfarm_mod_encounter_" .. mod_name

                        local encounter_count = 1
                        if mem:HasItem(mem_key) then
                            encounter_count = tonumber(mem:GetItem(mem_key)) or 1
                            encounter_count = encounter_count + 1
                        end

                        mem:SetItem(mem_key, tostring(encounter_count))

                        if encounter_count >= 2 then
                            library:Notify(string.format("!! MODERATOR %s ENCOUNTERED %d TIMES - KICKING !!", mod_name, encounter_count))

                            if utility then
                                utility:plain_webhook(string.format("@everyone Encountered moderator %s again after serverhop, kicking", mod_name))
                            end

                            task.wait(0.5)
                            plr:Kick(string.format("Moderator %s encountered %d times during day farm", mod_name, encounter_count))
                        else
                            library:Notify(string.format("!! MODERATOR %s DETECTED (encounter %d/2) - SERVERHOPPING !!", mod_name, encounter_count))
                            DayfarmServerhop(string.format("Moderator %s detected (encounter %d/2)", mod_name, encounter_count))
                        end
                    end

                    shared.dangerousItemConnection = utility:Connection(ws.Live.DescendantAdded, function(descendant)
                        if not (Toggles and Toggles.day_farm and Toggles.day_farm.Value) then return end
                        if no_kick() then return end

                        if descendant:IsA("Tool") and (descendant.Name == "Perflora" or descendant.Name == "Pebble" or descendant.Name == "Celeritas") then
                            local character = descendant.Parent
                            if character and character:IsA("Model") then
                                local player = plrs:GetPlayerFromCharacter(character)
                                if player and player ~= plr then
                                    DayfarmServerhop(string.format("%s (%s) has dangerous item: %s", player.Name, player.UserId, descendant.Name))
                                end
                            end
                        end
                    end)

                    if not no_kick() then
                        for _, other_player in next, plrs:GetPlayers() do
                            if other_player ~= plr and other_player.Character then
                                for _, tool in next, other_player.Character:GetChildren() do
                                    if tool:IsA("Tool") and (tool.Name == "Perflora" or tool.Name == "Pebble" or tool.Name == "Celeritas") then
                                        DayfarmServerhop(string.format("%s (%s) already has dangerous item: %s", other_player.Name, other_player.UserId, tool.Name))
                                        return
                                    end
                                end
                            end
                        end
                    end

                    local time_elapsed = 0
                    local server_hop_initiated = false

                    cheat_client.feature_connections.day_farm = utility:Connection(rs.Heartbeat, LPH_NO_VIRTUALIZE(function(delta_time)
                        if not server_hop_initiated then
                            time_elapsed += delta_time
                            if time_elapsed >= 1 then
                                time_elapsed = 0

                                if not plr.Character or not FindFirstChild(plr.Character, "HumanoidRootPart") then
                                    return
                                end

                                if no_kick() then
                                    return
                                end

                                local range = (Options and Options.day_farm_range and Options.day_farm_range.Value) or 50
                                local myPosition = plr.Character.HumanoidRootPart.Position

                                for _, player in next, plrs:GetPlayers() do
                                    if player == plr then continue end

                                    if not player.Character or not FindFirstChild(player.Character, "HumanoidRootPart") then
                                        continue
                                    end

                                    local theirPosition = player.Character.HumanoidRootPart.Position
                                    local distance = (myPosition - theirPosition).Magnitude


                                    if distance < range and distance > 0.1 then
                                        if cs:HasTag(plr.Character, "Danger") then
                                            repeat
                                                task.wait(0.1)
                                            until not cs:HasTag(plr.Character, "Danger")
                                        end

                                        server_hop_initiated = true
                                        print(string.format("[Day Farm] TRIGGER: %s came too close (%.2f studs < %.2f range)", player.Name, distance, range))
                                        DayfarmServerhop(string.format("%s (%s) came too close (%.2f studs)", player.Name, player.UserId, distance))
                                        break
                                    end
                                end
                            end
                        end
                    end))

                    shared.day_farm_player_connections = shared.day_farm_player_connections or {}

                    for _, player in ipairs(plrs:GetPlayers()) do
                        if player == plr then continue end

                        if is_moderator(player) and not no_kick() then
                            handle_dayfarm_moderator(player)
                            return
                        end

                        if plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") and player.Character and FindFirstChild(player.Character, "HumanoidRootPart") then
                            local range = (Options and Options.day_farm_range and Options.day_farm_range.Value) or 50
                            local distance = (plr.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                            if distance < range and distance > 0.1 and not no_kick() then
                                DayfarmServerhop(string.format("%s (%s) was already too close when day farm started (%.2f studs)", player.Name, player.UserId, distance))
                                return
                            end
                        end

                        shared.day_farm_player_connections[player] = utility:Connection(player.CharacterAdded, function(character)
                            if not (Toggles and Toggles.day_farm and Toggles.day_farm.Value) then return end
                            if no_kick() then return end

                            task.wait(1)

                            if FindFirstChild(character, "HumanoidRootPart") and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                local range = (Options and Options.day_farm_range and Options.day_farm_range.Value) or 50
                                local distance = (plr.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude
                                if distance < range and distance > 0.1 then
                                    DayfarmServerhop(string.format("%s (%s) spawned too close (%.2f studs)", player.Name, player.UserId, distance))
                                end
                            end
                        end, true)
                    end

                    shared.playerAddedConnection = utility:Connection(plrs.PlayerAdded, function(player)
                        if not (Toggles and Toggles.day_farm and Toggles.day_farm.Value) then return end
                        if no_kick() then return end

                        if is_moderator(player) then
                            handle_dayfarm_moderator(player)
                            return
                        end

                        local characterAddedConnection
                        characterAddedConnection = utility:Connection(player.CharacterAdded, function(character)
                            task.wait(1)

                            if FindFirstChild(character, "HumanoidRootPart") and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                local distance = (plr.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude
                                if distance < ((Options and Options.day_farm_range and Options.day_farm_range.Value) or 50) then
                                    DayfarmServerhop(string.format("%s (%s) joined and spawned too close (%.2f studs)", player.Name, player.UserId, distance))
                                end
                            end
                            characterAddedConnection:Disconnect()
                        end, true)

                        shared.day_farm_player_connections[player] = characterAddedConnection

                        if player.Character then
                            if FindFirstChild(player.Character, "HumanoidRootPart") and plr.Character and FindFirstChild(plr.Character, "HumanoidRootPart") then
                                local distance = (plr.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                                if distance < ((Options and Options.day_farm_range and Options.day_farm_range.Value) or 50) then
                                    DayfarmServerhop(string.format("%s (%s) was already too close (%.2f studs)", player.Name, player.UserId, distance))
                                end
                            end
                        end
                    end)

                    if plr.Character and FindFirstChild(plr.Character, "Humanoid") then
                        if shared.deathConnection then
                            shared.deathConnection:Disconnect()
                        end

                        shared.deathConnection = utility:Connection(plr.Character.Humanoid.Died, function()
                            if cs:HasTag(plr.Character, "Danger") then
                                repeat
                                    task.wait(0.1)
                                until not cs:HasTag(plr.Character, "Danger")
                            end

                            utility:plain_webhook("player died during day farm??")
                            rps.Requests.ReturnToMenu:InvokeServer()
                            plr:Kick("player died during day farm")
                            utility:Unload(true)
                        end)
                    end
                    
                    if shared.characterAddedConnection then
                        shared.characterAddedConnection:Disconnect()
                    end
                    
                    shared.characterAddedConnection = utility:Connection(plr.CharacterAdded, function(character)
                        if shared.deathConnection then
                            shared.deathConnection:Disconnect()
                        end
                        
                        task.wait(1)
                        
                        if FindFirstChild(character, "Humanoid") then
                            shared.deathConnection = utility:Connection(character.Humanoid.Died, function()
                                if cs:HasTag(character, "Danger") then
                                    repeat
                                        task.wait(0.1)
                                    until not cs:HasTag(character, "Danger")
                                end

                                utility:plain_webhook("player died during day farm??")
                                rps.Requests.ReturnToMenu:InvokeServer()
                                plr:Kick("player died during day farm")
                                utility:Unload(true)
                            end)
                        end
                    end)
                else
                    cpu.status.active = false
                    setfpscap(240)
                    settings().Rendering.QualityLevel = cpu.services.ql
                    cpu.services.rs:Set3dRenderingEnabled(true)

                    if shared.cpuOptimizationConnection then
                        shared.cpuOptimizationConnection:Disconnect()
                        shared.cpuOptimizationConnection = nil
                    end
                    
                    if shared.focusConnection then
                        shared.focusConnection:Disconnect()
                        shared.focusConnection = nil
                    end
                    
                    if shared.unfocusConnection then
                        shared.unfocusConnection:Disconnect()
                        shared.unfocusConnection = nil
                    end
                    
                    if shared.deathConnection then
                        shared.deathConnection:Disconnect()
                        shared.deathConnection = nil
                    end
                    
                    if shared.characterAddedConnection then
                        shared.characterAddedConnection:Disconnect()
                        shared.characterAddedConnection = nil
                    end

                    if shared.dangerousItemConnection then
                        shared.dangerousItemConnection:Disconnect()
                        shared.dangerousItemConnection = nil
                    end

                    if cheat_client.feature_connections.day_farm then
                        cheat_client.feature_connections.day_farm:Disconnect()
                        cheat_client.feature_connections.day_farm = nil
                    end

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

                    mem:RemoveItem("dayfarming")
                    mem:RemoveItem("dayfarming_range")
                    mem:RemoveItem("day_goal_kick")
                    mem:RemoveItem("no_kick")
                    mem:RemoveItem("daygoal")
                end
            end


            task.spawn(function()
                if mem:HasItem("dayfarming") and mem:GetItem("dayfarming") == "true" then
                    task.wait(2)

                    for _, player in next, plrs:GetPlayers() do
                        if player ~= plr and is_moderator(player) then
                            local mod_name = player.Name
                            local mem_key = "dayfarm_mod_encounter_" .. mod_name

                            local encounter_count = 1
                            if mem:HasItem(mem_key) then
                                encounter_count = tonumber(mem:GetItem(mem_key)) or 1
                                encounter_count = encounter_count + 1
                            end

                            mem:SetItem(mem_key, tostring(encounter_count))

                            if encounter_count >= 2 then
                                library:Notify(string.format("!! MODERATOR %s ENCOUNTERED %d TIMES - KICKING !!", mod_name, encounter_count))
                                utility:plain_webhook(string.format("@everyone Encountered moderator %s again after serverhop during auto-restart, kicking", mod_name))
                                task.wait(0.5)
                                plr:Kick(string.format("Moderator %s encountered %d times during day farm auto-restart", mod_name, encounter_count))
                            else
                                library:Notify(string.format("!! MODERATOR %s DETECTED (encounter %d/2) - SERVERHOPPING !!", mod_name, encounter_count))
                                utility:plain_webhook(string.format("Moderator %s detected on dayfarm auto-restart (encounter %d/2) - serverhopping", mod_name, encounter_count))
                                utility:Serverhop()
                            end
                            return
                        end
                    end

                    local success = pcall(function()
                        plr.PlayerGui:WaitForChild("StartMenu", 30)
                    end)

                    if success and FindFirstChild(plr.PlayerGui, "StartMenu") then
                        task.wait(1)

                        pcall(function()
                            if FindFirstChild(plr.PlayerGui.StartMenu, "Choices") and
                               FindFirstChild(plr.PlayerGui.StartMenu.Choices, "Play") then
                                
                                firesignal(plr.PlayerGui.StartMenu.Choices.Play.MouseButton1Click)
                                replicatesignal(plr.PlayerGui.StartMenu.Choices.Play.MouseButton1Click)
                            end
                        end)

                        repeat task.wait(0.25) until plr.Character
                        repeat task.wait(0.25) until FindFirstChild(plr.Character, "HumanoidRootPart")
                        task.wait(1)

                        if mem:HasItem('dayfarming_range') then
                            local range = tonumber(mem:GetItem('dayfarming_range'))
                            if range and library.Options and library.Options.day_farm_range then
                                library.Options.day_farm_range:SetValue(range)
                            end
                        end

                        if mem:HasItem('day_goal_kick') then
                            local kick = mem:GetItem('day_goal_kick') == "true"
                            if library.Toggles and library.Toggles.day_goal_kick then
                                library.Toggles.day_goal_kick:SetValue(kick)
                            end
                        end

                        if mem:HasItem('no_kick') then
                            local no_kick_val = mem:GetItem('no_kick') == "true"
                            if library.Toggles and library.Toggles.no_kick then
                                library.Toggles.no_kick:SetValue(no_kick_val)
                            end
                        end

                        if mem:HasItem('daygoal') then
                            local goal = tonumber(mem:GetItem('daygoal'))
                            if goal and library.Options and library.Options.DayGoal then
                                library.Options.DayGoal:SetValue(tostring(goal))
                            end
                        end

                        if mem:HasItem("shared_settings") then
                            local httpService = Services.HttpService
                            local success, shared_settings = pcall(function()
                                return httpService:JSONDecode(mem:GetItem("shared_settings"))
                            end)
                            if success and shared_settings then
                                if shared_settings.webhook then
                                    cheat_client.config.webhook = shared_settings.webhook
                                    if library.Options and library.Options.webhook_url then
                                        library.Options.webhook_url:SetValue(shared_settings.webhook)
                                    end
                                end
                                if shared_settings.webhook_username then
                                    cheat_client.config.webhook_username = shared_settings.webhook_username
                                    if library.Options and library.Options.webhook_username then
                                        library.Options.webhook_username:SetValue(shared_settings.webhook_username)
                                    end
                                end
                                if shared_settings.show_in_artifact_stream ~= nil then
                                    cheat_client.config.show_in_artifact_stream = shared_settings.show_in_artifact_stream
                                    if library.Toggles and library.Toggles.show_in_artifact_stream then
                                        library.Toggles.show_in_artifact_stream:SetValue(shared_settings.show_in_artifact_stream)
                                    end
                                end
                            end
                        end

                        library:Notify("Auto-restarting day farm...")
                        task.wait(1)

                        if library.Toggles and library.Toggles.day_farm then
                            library.Toggles.day_farm:SetValue(true)
                        else
                            cheat_client:day_farm(true)
                        end
                    end
                end
            end)
        end
    end
    
    do
        local Options = library.Options
        local Toggles = library.Toggles

        local window = library:CreateWindow({
            Title = HXD_UserNote and string.format("Hydroxide | %s", HXD_UserNote:sub(1,1):upper() .. HXD_UserNote:sub(2)) or "Hydroxide",
            NotifySide = "Left",
            Footer = "",
            Center = true,
            AutoShow = false,
            Resizable = true,
            DisableSearch = false
        })

        local Tabs = {
            Combat = window:AddTab("Combat", "sword"),
            Visuals = window:AddTab("Visuals", "eye"),
            World = window:AddTab("World", "globe"),
            Exploits = window:AddTab("Exploits", "zap"),
            Movement = window:AddTab("Movement", "wind"),
            Automation = window:AddTab("Automation", "cog"),
            Misc = window:AddTab("Misc", "settings"),
            Botting = window:AddTab("Botting", "bot"),
            Macros = window:AddTab("Macros", "play"),
            Interface = window:AddTab("Interface", "monitor"),
            Config = window:AddTab("Config", "save")
        }

        do
            local group_combat_utils = Tabs.Combat:AddLeftGroupbox("Combat Utilities")

            group_combat_utils:AddToggle("NoStun", {
                Text = "No Stun",
                Default = cheat_client.config.no_stun
            })

            group_combat_utils:AddToggle("AntiHystericus", {
                Text = "No Confusion",
                Default = cheat_client.config.anti_confusion
            })

            group_combat_utils:AddToggle("PerfloraTeleport", {
                Text = "Perflora Teleport",
                Default = cheat_client.config.perflora_teleport
            })

            group_combat_utils:AddDivider()

            group_combat_utils:AddLabel("Attach to Back"):AddKeyPicker("AttachToBackKeybind", {
                Default = cheat_client.config.attach_to_back_keybind,
                Text = "Attach to Back",
            })

            Options.AttachToBackKeybind:OnChanged(function()
                cheat_client.config.attach_to_back_keybind = Options.AttachToBackKeybind.Value
            end)

            group_combat_utils:AddDivider()

            group_combat_utils:AddToggle("better_mana", {
                Text = "Better Mana Charge",
                Default = cheat_client.config.better_mana,
                Callback = function(value)
                    cheat_client.config.better_mana = value
                end
            })

            group_combat_utils:AddToggle("BetterUnequip", {
                Text = "Better Unequip",
                Default = cheat_client.config.better_unequip or false,
                Tooltip = "When your Dagger/Sword is removed, instantly equips a skill to cancel the animation then unequips",
                Callback = function(value)
                    cheat_client.config.better_unequip = value
                end
            })

            group_combat_utils:AddDivider()

            group_combat_utils:AddToggle("AutoMisogi", {
                Text = "Auto Misogi",
                Default = cheat_client.config.auto_misogi
            })

            group_combat_utils:AddToggle("AntiBackfireViribus", {
                Text = "Anti Backfire Viribus",
                Default = cheat_client.config.anti_backfire_viribus
            })

            group_combat_utils:AddDivider()

                group_combat_utils:AddToggle("HoldBlock", {
                    Text = "Hold Block (F)",
                    Default = cheat_client.config.hold_block
                })

                group_combat_utils:AddSlider("HoldBlockDelay", {
                    Text = "Block Delay (ms)",
                    Default = cheat_client.config.hold_block_delay,
                    Min = 0,
                    Max = 1000,
                    Rounding = 0,
                    Compact = true
                })

            local group_auto_parry = Tabs.Combat:AddRightGroupbox("Auto Parry")

            group_auto_parry:AddToggle("AutoPerfectBlock", {
                Text = "Auto Perfect Block",
                Default = cheat_client.config.auto_perfect_block
            })

            group_auto_parry:AddDropdown("ParryAbilities", {
                Values = {"Viribus", "Owlslash", "Shadowrush", "Verdien", "Grapple"},
                Default = 1,
                Multi = true,
                Text = "Parry Abilities",
                Tooltip = "Select which abilities to auto parry"
            })

            local group_parry_settings = Tabs.Combat:AddLeftGroupbox("Parry Settings")

            group_parry_settings:AddToggle("ParryPingAdjust", {
                Text = "Ping Adjustment",
                Default = cheat_client.config.parry_ping_adjust
            })

            group_parry_settings:AddToggle("ParryCustomDelay", {
                Text = "Use Custom Delay",
                Default = cheat_client.config.parry_custom_delay
            })

            group_parry_settings:AddSlider("ParryCustomDelayMs", {
                Text = "Custom Delay",
                Default = cheat_client.config.custom_delay,
                Min = -500,
                Max = 500,
                Rounding = 1
            })

            group_parry_settings:AddSlider("ParryFovAngle", {
                Text = "Parry FOV Angle",
                Default = cheat_client.config.parry_fov_angle,
                Min = 0,
                Max = 360,
                Rounding = 1
            })

            group_parry_settings:AddToggle("ParryDisableWhenUnfocused", {
                Text = "Disable When Window Unfocused",
                Default = cheat_client.config.parry_disable_when_unfocused
            })

            group_parry_settings:AddToggle("ParryIgnoreVisibility", {
                Text = "Ignore Visibility (Blatant)",
                Default = cheat_client.config.parry_ignore_visibility
            })

            group_parry_settings:AddToggle("ParrySemiBlatantBlock", {
                Text = "Semi-Blatant Block",
                Default = cheat_client.config.parry_semi_blatant_block
            })

            local group_silent_aim = Tabs.Combat:AddRightGroupbox("Silent Aim")

            group_silent_aim:AddToggle("SilentAim", {
                Text = "Silent Aim",
                Default = cheat_client.config.silent_aim
            })

            group_silent_aim:AddSlider("SilentAimFov", {
                Text = "FOV",
                Default = cheat_client.config.fov,
                Min = 0,
                Max = 200,
                Rounding = 1
            })

            group_silent_aim:AddToggle("IgnoreBlocking", {
                Text = "Ignore Blocking Players",
                Default = cheat_client.config.ignore_blocking,
                Tooltip = "Don't target players who are blocking"
            })

            group_silent_aim:AddToggle("HideFovCircle", {
                Text = "Hide FOV Circle",
                Default = cheat_client.config.hide_fov_circle
            })

            group_silent_aim:AddToggle("SilentAimVisibleCheck", {
                Text = "Visible Check",
                Default = cheat_client.config.visible_check
            })

            Toggles.NoStun:OnChanged(function()
                local value = Toggles.NoStun.Value
                cheat_client.config.no_stun = value
            end)

            Toggles.AntiHystericus:OnChanged(function()
                local value = Toggles.AntiHystericus.Value
                cheat_client.config.anti_confusion = value
            end)

            Toggles.PerfloraTeleport:OnChanged(function()
                local value = Toggles.PerfloraTeleport.Value
                cheat_client.config.perflora_teleport = value

                if value then
                    if cheat_client.start_perflora_teleport then
                        cheat_client.start_perflora_teleport()
                    end
                else
                    if cheat_client.stop_perflora_teleport then
                        cheat_client.stop_perflora_teleport()
                    end
                end
            end)

            Toggles.AutoMisogi:OnChanged(function()
                local value = Toggles.AutoMisogi.Value
                cheat_client.config.auto_misogi = value
            end)

            Toggles.AntiBackfireViribus:OnChanged(function()
                local value = Toggles.AntiBackfireViribus.Value
                cheat_client.config.anti_backfire_viribus = value
            end)

            Toggles.HoldBlock:OnChanged(function()
                local value = Toggles.HoldBlock.Value
                cheat_client.config.hold_block = value

                if value then
                    if cheat_client.start_hold_block then
                        cheat_client.start_hold_block()
                    end
                else
                    if cheat_client.stop_hold_block then
                        cheat_client.stop_hold_block()
                    end
                end
            end)

            Toggles.AutoPerfectBlock:OnChanged(function()
                local value = Toggles.AutoPerfectBlock.Value
                cheat_client.config.auto_perfect_block = value
            end)

            Toggles.ParryPingAdjust:OnChanged(function()
                local value = Toggles.ParryPingAdjust.Value
                cheat_client.config.parry_ping_adjust = value
            end)

            Toggles.ParryCustomDelay:OnChanged(function()
                local value = Toggles.ParryCustomDelay.Value
                cheat_client.config.parry_custom_delay = value
            end)

            Options.ParryCustomDelayMs:OnChanged(function()
                local value = Options.ParryCustomDelayMs.Value
                cheat_client.config.custom_delay = value
            end)

            Options.ParryFovAngle:OnChanged(function()
                local value = Options.ParryFovAngle.Value
                cheat_client.config.parry_fov_angle = value
            end)

            Toggles.ParryDisableWhenUnfocused:OnChanged(function()
                local value = Toggles.ParryDisableWhenUnfocused.Value
                cheat_client.config.parry_disable_when_unfocused = value
            end)

            Toggles.ParryIgnoreVisibility:OnChanged(function()
                local value = Toggles.ParryIgnoreVisibility.Value
                cheat_client.config.parry_ignore_visibility = value
            end)

            Toggles.ParrySemiBlatantBlock:OnChanged(function()
                local value = Toggles.ParrySemiBlatantBlock.Value
                cheat_client.config.parry_semi_blatant_block = value
            end)

            Toggles.SilentAim:OnChanged(function()
                local value = Toggles.SilentAim.Value
                cheat_client.config.silent_aim = value

                if value then
                    if cheat_client.start_silent_aim_rendering then
                        cheat_client.start_silent_aim_rendering()
                    end
                else
                    if cheat_client.stop_silent_aim_rendering then
                        cheat_client.stop_silent_aim_rendering()
                    end
                end
            end)

            Options.SilentAimFov:OnChanged(function()
                local value = Options.SilentAimFov.Value
                cheat_client.config.fov = value
            end)

            Toggles.IgnoreBlocking:OnChanged(function()
                local value = Toggles.IgnoreBlocking.Value
                cheat_client.config.ignore_blocking = value
            end)

            Toggles.HideFovCircle:OnChanged(function()
                local value = Toggles.HideFovCircle.Value
                cheat_client.config.hide_fov_circle = value
            end)

            Toggles.SilentAimVisibleCheck:OnChanged(function()
                local value = Toggles.SilentAimVisibleCheck.Value
                cheat_client.config.visible_check = value
            end)

        end
    
        do
            local group_player = Tabs.Visuals:AddLeftGroupbox("Player ESP")
            local group_chams = Tabs.Visuals:AddRightGroupbox("Chams")
    
            do
                group_player:AddToggle("PlayerEsp", {
                    Text = "Player ESP",
                    Default = cheat_client.config.player_esp
                }):AddKeyPicker("PlayerEspKeybind", {
                    Default = cheat_client.config.player_esp_keybind,
                    Text = "Player ESP Toggle",
                    Mode = "Toggle",
                    SyncToggleState = true,
                })

                Toggles.PlayerEsp:OnChanged(function()
                    cheat_client.config.player_esp = Toggles.PlayerEsp.Value

                    if Toggles.PlayerEsp.Value then
                        cheat_client.player_esp_objects = cheat_client.player_esp_objects or {}

                        for _, player in pairs(plrs:GetPlayers()) do
                            if player ~= plr and not cheat_client.player_esp_objects[player] then
                                cheat_client.player_esp_objects[player] = cheat_client:add_player_esp(player)
                            end
                        end
                        cheat_client.esp_rendering.start_player_esp()
                    else
                        cheat_client.esp_rendering.stop_player_esp()

                        local chams_enabled = Toggles and Toggles.PlayerChams and Toggles.PlayerChams.Value
                        local esp_still_needed = chams_enabled and ((Toggles and Toggles.PlayerAimbotChams and Toggles.PlayerAimbotChams.Value) or
                                                  (Toggles and Toggles.PlayerFriendlyChams and Toggles.PlayerFriendlyChams.Value) or
                                                  (Toggles and Toggles.PlayerLowHealth and Toggles.PlayerLowHealth.Value) or
                                                  (Toggles and Toggles.PlayerRacialChams and Toggles.PlayerRacialChams.Value))

                        if not esp_still_needed then
                            for player, esp in pairs(cheat_client.player_esp_objects or {}) do
                                if esp and esp.destruct then
                                    esp:destruct()
                                end
                                if cheat_client.player_esp_objects then
                                    cheat_client.player_esp_objects[player] = nil
                                end
                            end
                        end
                    end
                end)

                Options.PlayerEspKeybind:OnChanged(function()
                    cheat_client.config.player_esp_keybind = Options.PlayerEspKeybind.Value
                end)

                group_player:AddToggle("PlayerName", {
                    Text = "Name",
                    Default = cheat_client.config.player_name
                })

                group_player:AddToggle("PlayerBox", {
                    Text = "Box",
                    Default = cheat_client.config.player_box
                })

                group_player:AddToggle("PlayerHealth", {
                    Text = "Health",
                    Default = cheat_client.config.player_health
                })

                group_player:AddToggle("PlayerTags", {
                    Text = "Tags",
                    Default = cheat_client.config.player_tags
                })

                group_player:AddToggle("PlayerIntent", {
                    Text = "Intent",
                    Default = cheat_client.config.player_intent
                })

                group_player:AddToggle("PlayerMana", {
                    Text = "Mana",
                    Default = cheat_client.config.player_mana
                })

                group_player:AddToggle("PlayerManaText", {
                    Text = "Mana Text",
                    Default = cheat_client.config.player_mana_text
                })

                group_player:AddToggle("PlayerRacial", {
                    Text = "Racial",
                    Default = cheat_client.config.player_racial
                })

                group_player:AddToggle("PlayerObserve", {
                    Text = "Observe Block",
                    Default = cheat_client.config.player_observe
                })

                group_player:AddToggle("PlayerHoverDetails", {
                    Text = "Fade Away",
                    Default = cheat_client.config.player_hover_details
                })

                group_player:AddSlider("PlayerRange", {
                    Text = "Range",
                    Default = cheat_client.config.player_range,
                    Min = 0,
                    Max = 9000,
                    Rounding = 1
                })

                group_player:AddDivider()

                local function color_index(color)
                    for i, v in ipairs(shared.colors) do
                        if v == color then
                            return i
                        end
                    end
                    return 1
                end

                group_chams:AddToggle("PlayerChams", {
                    Text = "Player Highlights",
                    Tooltip = "Also known as Chams",
                    Default = cheat_client.config.player_chams
                })

                group_chams:AddDivider()

                group_chams:AddToggle("PlayerFriendlyChams", {
                    Text = "Friendly Chams",
                    Default = cheat_client.config.player_friendly_chams
                })

                group_chams:AddToggle("PlayerLowHealth", {
                    Text = "Low Health Chams",
                    Default = cheat_client.config.player_low_health
                })

                group_chams:AddToggle("PlayerAimbotChams", {
                    Text = "Player Aimbot Chams",
                    Default = cheat_client.config.player_aimbot_chams
                })

                group_chams:AddToggle("PlayerRacialChams", {
                    Text = "Racial Chams",
                    Default = cheat_client.config.player_racial_chams
                })

                group_chams:AddToggle("PlayerChamsPulse", {
                    Text = "Chams Pulse",
                    Default = cheat_client.config.player_chams_pulse
                })

                group_chams:AddToggle("PlayerChamsOccluded", {
                    Text = "Chams Occluded",
                    Default = cheat_client.config.player_chams_occluded
                })

                Toggles.PlayerChams:OnChanged(function()
                    cheat_client.config.player_chams = Toggles.PlayerChams.Value
                    cheat_client.esp_rendering.update_chams()
                end)

                Toggles.PlayerFriendlyChams:OnChanged(function()
                    cheat_client.esp_rendering.update_chams()
                end)

                Toggles.PlayerLowHealth:OnChanged(function()
                    cheat_client.esp_rendering.update_chams()
                end)

                Toggles.PlayerAimbotChams:OnChanged(function()
                    cheat_client.esp_rendering.update_chams()
                end)

                Toggles.PlayerRacialChams:OnChanged(function()
                    cheat_client.esp_rendering.update_chams()
                end)


                group_player:AddDivider()

                do
                    local hv_connection;
                    group_player:AddToggle("PlayerHealthview", {
                        Text = "Player Healthview",
                        Default = cheat_client.config.player_healthview
                    })

                    Toggles.PlayerHealthview:OnChanged(function()
                        local state = Toggles.PlayerHealthview.Value
                        cheat_client.config.player_healthview = state

                        if state then
                            for _, v in pairs(ws.Live:GetChildren()) do
                                if v ~= plr.Character then
                                    local z = FindFirstChildWhichIsA(v, "Humanoid")
                                    if z then
                                        z.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
                                        if FindFirstChild(v, "MonsterInfo") then
                                            z.NameDisplayDistance = 0
                                        end
                                        z.HealthDisplayDistance = 80
                                        z.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
                                    end
                                end
                            end

                            hv_connection = utility:Connection(ws.Live.ChildAdded, function(ch)
                                if ch ~= plr.Character then
                                    local z = ch:WaitForChild("Humanoid", 3)
                                    if z then
                                        z.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
                                        if FindFirstChild(ch, "MonsterInfo") then
                                            z.NameDisplayDistance = 0
                                        end
                                        z.HealthDisplayDistance = 80
                                        z.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
                                    end
                                end
                            end)

                        else
                            if plr.Character and plr.Backpack and FindFirstChild(plr.Backpack, "HealerVision") then return end
                            for _, v in pairs(ws.Live:GetChildren()) do
                                if v ~= plr.Character then
                                    local z = FindFirstChildWhichIsA(v, "Humanoid")
                                    if z then
                                        z.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
                                        if FindFirstChild(v, "MonsterInfo") then
                                            z.NameDisplayDistance = 0
                                        end
                                        z.HealthDisplayDistance = 0
                                        z.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
                                    end
                                end
                            end

                            if hv_connection then
                                hv_connection:Disconnect()
                                hv_connection = nil
                            end
                        end
                    end)

                    group_player:AddToggle("LegitIntent", {
                        Text = "Seer Intent",
                        Default = cheat_client.config.legit_intent
                    })

                    Toggles.LegitIntent:OnChanged(function(enabled)
                        if enabled and cheat_client.legit_intent_setup then
                            cheat_client.legit_intent_setup()
                        elseif not enabled and cheat_client.legit_intent_cleanup then
                            cheat_client.legit_intent_cleanup()
                        end
                    end)
                end
            end

            local group_overlays = Tabs.Visuals:AddRightGroupbox("Overlays")

            group_overlays:AddToggle("mana_overlay", {
