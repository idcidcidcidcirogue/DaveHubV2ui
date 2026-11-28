if not game:IsLoaded() then
    game.Loaded:Wait()
end

local DEFAULT_RAW = getgenv().hydroxide_raw or "https://git.fable.bz/zyu/hydroxide/raw/branch/main/"
local loader_script = string.format([[
if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(1)
getgenv().hydroxide_raw = "%s"
local s,code=pcall(function() return game:HttpGet("%sloader.lua?nonce="..tostring(math.random())) end)
if not s then
    print("[QUEUE ERROR] HttpGet failed:",code)
    return
end
local fn,compileErr=loadstring(code) if not fn then print("[QUEUE ERROR] Compile failed:",compileErr) print("[QUEUE DEBUG] Response preview:",tostring(code):sub(1,200)) return end local ok,runErr=pcall(fn) if not ok then print("[QUEUE ERROR] Runtime failed:",runErr) print("[QUEUE DEBUG] Traceback:",debug.traceback()) end
]], DEFAULT_RAW, DEFAULT_RAW)

local cloneref = cloneref or function(v) return v end
local Services = setmetatable({}, {
    __index = function(self, name)
        local success, result = pcall(game.GetService, game, name)
        if success then
            local service = cloneref(result)
            rawset(self, name, service)
            return service
        end
        warn("Invalid Service: " .. tostring(name))
    end
})

local Players = Services.Players
repeat task.wait() until Players.LocalPlayer
repeat task.wait() until Players.LocalPlayer.Backpack

local StarterGui = Services.StarterGui
repeat task.wait() until StarterGui:FindFirstChild("LeaderboardGui")

pcall(function()
    if getconnections then
        for _,v in pairs(getconnections(Services.ScriptContext.Error)) do
            v:Disable();
        end
    end
end)

loadstring([[
    function LPH_NO_VIRTUALIZE(f) return f end;
]])();

loadstring([[
    function LPH_ENCSTR(f) return f end;
]])();

loadstring([[
    LPH_OBFUSCATED = false;
]])();

pcall(loadstring([[if not HXD_HWID then HXD_HWID="STUB_HWID" HXD_DISCORD_ID="123456789" HXD_EXPIRES_AT=os.time()+2592000 HXD_STATUS="active" HXD_EXECUTION_COUNT=1 HXD_SECONDS_LEFT=2592000 HXD_UserNote="beta" end]]));
pcall(loadstring([[if not HXD_SANITIZE then function HXD_SANITIZE(value,pattern)if not value or not pattern then return""end;value=tostring(value)local charset=pattern:match("%[(.-)%]")if not charset then return""end;local _,max=pattern:match("{%s*(%d+)%s*,%s*(%d+)%s*}")local max_len=tonumber(max)or#value;local extra_chars="→←↑↓★☆"charset=charset:gsub("%]","%%]")value=value:gsub("[^"..charset..extra_chars.."]","")return value:sub(1,max_len)end end]]));
do
    local existing = rawget(getgenv(), "HXD_SEND_WEBHOOK")
    if not existing or (type(existing) ~= "function" and type(existing) ~= "table") then
        getgenv().HXD_SEND_WEBHOOK = function(url, data)
            local req = http_request or request or (syn and syn.request)
            if not req then warn("[STUB] No HTTP function") return false end
            local body = game:GetService("HttpService"):JSONEncode(data)
            local ok, res = pcall(req, {Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = body})
            if not ok then warn("[STUB] Request failed:", res) return false end
            if type(res) ~= "table" then return true end
            local code = res.StatusCode or res.statusCode or 200
            return code >= 200 and code < 300
        end
    end
end

local anticheat_mode = "Normal"
pcall(function()
    if isfile and readfile and isfile("HYDROXIDE/anticheat_mode.txt") then
        local saved_mode = readfile("HYDROXIDE/anticheat_mode.txt")
        if saved_mode == "Kick" or saved_mode == "Normal" then
            anticheat_mode = saved_mode
        end
    end
end)

local Required = {
	"hookfunction",
	"getconnections",
	"hookmetamethod",
	"bit32",
	"getgenv",
	"setmetatable",
    "clonefunction",
    "cloneref",
    "getconnections",
    "fireclickdetector",
    "checkcaller"
}

local Kick = clonefunction and clonefunction(Services.Players.LocalPlayer.Kick) or Services.Players.LocalPlayer.Kick
for i = 1, #Required do
	local v = Required[i]
	if not getgenv()[v] then
        Kick(Services.Players.LocalPlayer, `Your executor does not support [{v}], which is required to use hydroxide.sol @ Rogue Lineage.`)
	end
end

local function process_string(str, salt)
    salt = salt or 27
    if not bit32 or not bit32.bxor then
        warn("bit32.bxor not available")
        return str
    end
    local chars = {}
    for i = 1, #str do
        local char = string.byte(str, i)
        local processedChar = bit32.bxor(char, salt + (i % 7))
        chars[i] = string.char(processedChar)
    end
    return table.concat(chars)
end

local function encode(str, salt) return process_string(str, salt) end
local function decode(str, salt) return process_string(str, salt) end

local function generate_key()
    local p = game.PlaceId
    local j = game.JobId
    local u = Services.Players.LocalPlayer.UserId
    return encode(p.."_"..j:sub(1,5).."_"..tostring(u):sub(-4))
end

local key = generate_key()
if game.PlaceId == 3541987450 or game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 or game.PlaceId == 14341521240 then
    if getgenv()[key] and type(getgenv()[key]) == "table" then return end
    getgenv()[key] = setmetatable({}, { __tostring = function() return "nil" end })

    local success, err = xpcall(function()
    local old_destroy = nil
    do
        if not getgenv().lolololol then
            old_destroy = hookfunction(workspace.Destroy, function(Self)
                if not checkcaller() then
                    if tostring(Self) == "CharacterHandler" then
                        return
                    end
                end

                return old_destroy(Self)
            end)

            if anticheat_mode == "Kick" then
                task.spawn(function()
                    local cw
                    local lockThreads = {}

                    cw = hookfunction(coroutine.wrap, newcclosure(function(f,...)
                        if not checkcaller() then
                            if type(f) == "function" and islclosure(f) then
                                local consts, upvals = getconstants(f), getupvalues(f)
                                local g3 = getfenv(3)

                                if typeof(upvals[2]) == "Instance" and upvals[2]:IsA("AnimationTrack") and upvals[1] == upvals[2].Play then
                                    lockThreads[g3] = true
                                end

                                if consts[1] == "scr" and consts[2] == "Parent" then
                                    lockThreads[g3] = true
                                end

                                if consts[1] == "coroutine" and consts[2] == "create" and table.find(consts,"dead") then
                                    lockThreads[g3] = true
                                end

                                if g3 and lockThreads[g3] then
                                    local plrs_local = Services.Players
                                    while true do
                                        plrs_local.LocalPlayer:Kick("Ban Attempt")
                                        task.wait()
                                    end
                                end
                            end

                            if lockThreads[getfenv(3)] then
                                return function() end
                            end
                        end

                        return cw(f,...)
                    end))
                end)
            else
                LPH_NO_VIRTUALIZE(function()
                    local type = type
                    local getupvalues = getupvalues
                    local islclosure = islclosure
                    local EmptyFunc = function() end
                    local RunService = Services.RunService
                    local debug_info = debug.info

                    local old
                    old = hookfunction(coroutine.wrap, newcclosure(function(func)
                        if not checkcaller() then
                            if type(func) == "function" and islclosure(func) then
                                local upvals = getupvalues(func)
                                if #upvals == 1 then
                                    if upvals[1] == RunService then
                                        return old(EmptyFunc)
                                    end
                                end
                            end

                            local stackfunc = debug_info(5, "n")
                            if stackfunc and stackfunc == "pcall" then
                                return
                            end
                        end
                        return old(func)
                    end))
                end)()
            end
        end
    end

    local start = os.clock()
    do
        makefolder("HYDROXIDE")
        if game.PlaceId == 14341521240 then
            makefolder("HYDROXIDE\\rlp_configs")
        else
            makefolder("HYDROXIDE\\configs")
        end
    end

    local cas  = Services.ContextActionService
    local vim  = cloneref(Instance.new("VirtualInputManager"))
    local mem  = Services.MemStorageService
    local rps  = Services.ReplicatedStorage
    local cs   = Services.CollectionService
    local uis  = Services.UserInputService
    local tps  = Services.TeleportService
    local txt  = Services.TextChatService
    local ts   = Services.TweenService
    local vs   = Services.VirtualUser
    local sui  = Services.StarterGui
    local rs   = Services.RunService
    local gui  = Services.GuiService
    local lit  = Services.Lighting
    local plrs = Services.Players
    local ws   = Services.Workspace
    local deb  = Services.Debris
    local cg   = Services.CoreGui

    local plr = plrs.LocalPlayer
    local mouse = cloneref(plr:GetMouse())

    local FindFirstChild = game.FindFirstChild
    local WaitForChild = game.WaitForChild
    local FindFirstChildWhichIsA = game.FindFirstChildWhichIsA
    local FindFirstChildOfClass = game.FindFirstChildOfClass

    local persisted_config_name = nil
    if mem and mem:HasItem("loaded_config") then
        persisted_config_name = mem:GetItem("loaded_config")
    end
    
    local ui = tostring(identifyexecutor()) == "Volt" and cg or (gethui and gethui() or cg)
    local font = (Drawing.Fonts and Drawing.Fonts.UI) or 2


    local flagged_chats = {'clipped','exploiter','banned','blacklisted','clip','hacker'}
    local hidden_folder = Instance.new("Folder", ui)
    local area_markers = ws:WaitForChild("AreaMarkers")
    local area_data = require(rps:WaitForChild("Info"):WaitForChild("AreaData"))

    local get_mouse_remote
    if game.PlaceId == 14341521240 then
        get_mouse_remote = nil
    else
        get_mouse_remote = rps:WaitForChild("Requests"):WaitForChild("GetMouse")
    end

    local join_server
    if game.PlaceId == 14341521240 then
        join_server = nil
    else
        join_server = rps:WaitForChild("Requests"):WaitForChild("JoinPublicServer")
    end

    local live_folder = ws:WaitForChild("Live")
    local headers = {["content-type"] = "application/json"}

    local teleport_failed = false
    local teleport_fail_reason = ""
    local teleport_init_failed_connection = tps.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage)
        teleport_failed = true
        teleport_fail_reason = errorMessage or "Unknown error"
        warn(string.format("[TELEPORT FAILED] %s - Retrying serverhop...", teleport_fail_reason))
		--pcall(function()
        --    task.wait(.25)
		--	Services.GuiService:ClearError()
		--end)
    end)

    local is_gaia = game.PlaceId == 5208655184;
    local is_khei = game.PlaceId == 3541987450 or game.PlaceId == 14341521240;

    local updatePlayerLabel, getPlayerColor
    local last_area_restore = nil
    local ingredient_folder = nil
    local auto_pot_active = false
    local auto_craft_active = false
    local was_noclip_enabled = false

    local mana_overlay = {}
    local transparent_parts = {}
    local original_names = {}
    local original_days = {}
    local original_materials = {}
    local dialogue_remote = nil
    local mana_remote = nil
    local old_remote = nil
    local old_hastag = nil
    local old_newindex = nil
    local old_find_first_child = nil
    local watched_guis = {}
    local hooked_connections = {}
    local playerLabels = {}

    local proximity_gui
    local proximity_label
    local proximity_connection

    local streamer_connections = {}
    local ragoozer_frame = nil
    local disabled_connections = {}

    local done = false
    local busy = false

    local game_client = {}
    local library = {}
    local utility = {
        day_cache = 0,
    }
    local shared = {
        is_unloading = false,
        on_teleport_setup = false,
        on_teleport_connection = nil,
        drawing_containers = {
            menu = {},
            notification = {},
            esp = {},
            status = {},
        },
        connections = {},
        hidden_connections = {},
        blatant_features = {"flight", "better_flight", "no_fall", "no_killbrick", "auto_bag", "NoStun", "PerfloraTeleport", "parry_ignore_visibility", "forcefield", "anti_globus", "fling", "loop_orderly", "start_path", "test_path", "enable_aa_bypass"},
        blatant_toggles = {},
        theme = {
            inline = Color3.fromRGB(3, 3, 3),
            dark = Color3.fromRGB(24, 24, 24),
            text = Color3.fromRGB(155, 155, 155),
            section = Color3.fromRGB(60, 60, 60),
            accent = Color3.fromRGB(255,0,0),
        },
        accents = {},
        moveKeys = {
            ["Movement"] = {
                ["Up"] = "Up",
                ["Down"] = "Down"
            },
            ["Action"] = {
                ["Left"] = "Left",
                ["Right"] = "Right"
            }
        },
        allowedKeyCodes = {"Q","W","E","R","T","Y","U","I","O","P","A","S","D","F","G","H","J","K","L","Z","X","C","V","B","N","M","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Zero","F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12","KeypadOne","KeypadTwo","KeypadThree","KeypadFour","KeypadFive","KeypadSix","KeypadSeven","KeypadEight","KeypadNine","KeypadZero","KeypadPeriod","KeypadDivide","KeypadMultiply","KeypadMinus","KeypadPlus","KeypadEnter","Insert","Tab","Home","End","LeftAlt","LeftControl","LeftShift","RightAlt","RightControl","RightShift","CapsLock","Return","Up","Down","Left","Right"},
        allowedInputTypes = {"MouseButton1","MouseButton2","MouseButton3"},
        shortenedInputs = {
            ["LeftControl"] = 'left control',
            ["RightControl"] = 'right control',
            ["LeftShift"] = 'left shift',
            ["RightShift"] = 'right shift',

            ["Backquote"] = "grave",
            ["Tilde"] = "~",
            ["At"] = "@",
            ["Hash"] = "#",
            ["Dollar"] = "$",
            ["Percent"] = "%",
            ["Caret"] = "^",
            ["Ampersand"] = "&",
            ["Asterisk"] = "*",
            ["LeftParenthesis"] = "(",
            ["RightParenthesis"] = ")",

            ["Underscore"] = '_',
            ["Minus"] = '-',
            ["Plus"] = '+',
            ["Period"] = '.',
            ["Slash"] = '/',
            ["BackSlash"] = '\\',
            ["Question"] = '?',

            ["PageUp"] = "pgup",
            ["PageDown"] = "pgdwn",

            ["Comma"] = ",",
            ["Period"] = ".",
            ["Semicolon"] = ",",
            ["Colon"] = ":",
            ["GreaterThan"] = ">",
            ["LessThan"] = "<",
            ["LeftBracket"] = "[",
            ["RightBracket"] = "]",
            ["LeftCurly"] = "{",
            ["RightCurly"] = "}",
            ["Pipe"] = "|",

            ["NumLock"] = "num lock",
            ["KeypadNine"] = "num 9",
            ["KeypadEight"] = "num 8",
            ["KeypadSeven"] = "num 7",
            ["KeypadSix"] = "num 6",
            ["KeypadFive"] = "num 5",
            ["KeypadFour"] = "num 4",
            ["KeypadThree"] = "num 3",
            ["KeypadTwo"] = "num 2",
            ["KeypadOne"] = "num 1",
            ["KeypadZero"] = "num 0",

            ["KeypadMultiply"] = "num multiply",
            ["KeypadDivide"] = "num divide",
            ["KeypadPeriod"] = "num decimal",
            ["KeypadPlus"] = "num plus",
            ["KeypadMinus"] = "num sub",
            ["KeypadEnter"] = "num enter",
            ["KeypadEquals"] = "num equals",

            ["MouseButton1"] = 'mouse1',
            ["MouseButton2"] = 'mouse2',
            ["MouseButton3"] = 'mouse3',
        },
        colors = {Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 100, 0), Color3.fromRGB(255, 200, 0), Color3.fromRGB(210, 255, 0), Color3.fromRGB(110, 255, 0), Color3.fromRGB(10, 255, 0), Color3.fromRGB(0, 255, 90), Color3.fromRGB(0, 255, 190), Color3.fromRGB(0, 220, 255), Color3.fromRGB(0, 120, 255), Color3.fromRGB(0, 20, 255), Color3.fromRGB(80, 0, 255), Color3.fromRGB(180, 0, 255), Color3.fromRGB(255, 0, 230), Color3.fromRGB(255, 0, 130), Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0)},
        windowActive = true,
        notifications = {},
    }
    local cheat_client = {
        config = {
            anticheat_mode = "Normal",
            perflora_teleport = false,
            auto_misogi = false,
            anti_backfire_viribus = false,
            hold_block = false,
            hold_block_delay = 0,
            no_stun = false,
            anti_confusion = false,

            auto_perfect_block = false,
            parry_viribus = false,
            parry_owlslash = false,
            parry_shadowrush = false,
            parry_verdien = false,
            parry_grapple = false,

            parry_ping_adjust = true,
            parry_custom_delay = false,
            custom_delay = 0,
            parry_fov_angle = 180,
            parry_disable_when_unfocused = true,
            parry_ignore_visibility = false,
            parry_semi_blatant_block = false,

            silent_aim = false,
            fov = 80,
            aimbot_hitboxes = 1,
            ignore_blocking = false,
            hide_fov_circle = false,
            visible_check = true,
    
            player_esp = true,
            player_box = true,
            player_health = true,
            player_name = true,
            player_tags = true,
            player_intent = true,
            player_mana = true,
            player_mana_text = false,
            player_hover_details = true,
            player_observe = false,
            player_racial = true,
            player_range = 2000,

            player_chams = false,
            player_friendly_chams = false,
            player_low_health = false,
            player_aimbot_chams = false,
            player_racial_chams = false,
            player_chams_fill = false,
            player_chams_pulse = false,
            player_chams_occluded = false,

            player_healthview = false,
            legit_intent = false,
    
            trinket_esp = true,
            trinket_show_area = true,
            trinket_range = 1000,
            trinket_types = {
                ["Common"] = true,
                ["Rare"] = true,
                ["Mythic"] = true,
                ["Artifact"] = true,
                ["Event"] = true
            },
            trinket_ignore_range_types = {
                ["Mythic"] = true,
                ["Artifact"] = true,
                ["Event"] = true
            },

            shrieker_chams = false,
            fallion_esp = false,
            npc_esp = false,
    
            ore_esp = false,
            mythril_esp = false,
            copper_esp = false,
            iron_esp = false,
            tin_esp = false,
            ore_range = 12000,
            
            ingredient_esp = false,
            ingredient_range = 500,
    
            no_fog = false,
            no_blindness = false,
            no_blur = false,
            no_sanity = false,
            better_leaderboard = true,
            fullbright = false,
            brightness_level = 80,
            change_time = false,
            clock_time = 12,

            mana_overlay = false,
    
            no_insane = false,
            instant_mine = false,
            bard_stack = false,
            observe = true,
            invis_cam = false,
            max_zoom = false,
            anti_globus = false,
            fling = false,
            fling_flight_speed = 50,

            flight = false,
            noclip = false,
            auto_fall = false,
            flight_speed = 100,
            better_flight = false,

            auto_dialogue = false,
            auto_bard = false,
            hide_bard = false,
            anti_afk = false,
            auto_trinket = false,
            auto_ingredient = false,
            auto_weapon = false,
            auto_resurrection = false,
            auto_charge = false,
            auto_charge_threshold = 100,
            auto_bag = false,
            show_bag_range = false,
            bag_range = 80,
            reequip_gate_in_loop = true,


            temperature_lock = false,
            textures = false,
            no_fall = false,
            no_killbrick = false,
            no_mob_trigger = false,
            freecam = false,

            double_jump = false,
            the_soul = false,
            better_mana = false,
            better_unequip = false,
            ignore_danger = false,
            execute_on_serverhop = true,
            persistent_configs = true,
            proximity_notifier = false,
            proximity_ignore_allies = false,
            loop_join = false,
            loop_join_player = false,
            roblox_chat = false,
            inventory_search = false,
            unhide_players = true,
            gate_anti_backfire = false,
            streamer_mode = false,

            friendly_keybind = "None",
            create_point_keybind = "None",
            better_flight_keybind = "None",
            flight_keybind = "None",
            noclip_keybind = "None",
            fling_keybind = "None",
            freecam_keybind = "None",
            player_esp_keybind = "None",
            ore_esp_keybind = "None",
            ingredient_esp_keybind = "None",
            attach_to_back_keybind = "None",
            fullbright_keybind = "None",
            no_fog_keybind = "None",
            auto_bag_keybind = "None",
            auto_trinket_pickup_keybind = "None",
            auto_ingredient_pickup_keybind = "None",
            auto_weapon_keybind = "None",
            auto_craft_delay = 0.25,
            ps_heal_button_keybind = "None",
            instant_menu_keybind = "None",
            menu_keybind = "RightShift",
            unload_keybind = "End",

            auto_housemate_ally = false,
            auto_friend_ally = false,
            notifications = true,
            notification_volume = 5,
            ignore_friendly = false,
            blatant_mode = false,
            status_effects = false,
            keybinds_ui = false,
            keybind_frame_position = nil,
            status_frame_position = nil,

            webhook = "",
            webhook_username = "bladee",
            dayfarm_webhook = "",
            show_in_artifact_stream = false,

            custom_name_spoof = "",
            custom_day_spoof = 1,
            spoof_days_enabled = false,

            char_custom_enabled = false,
            char_custom_face = "",
            char_custom_shirt = "",
            char_custom_pants = "",
            char_custom_accessories = "",
            char_custom_skin_color = Color3.fromRGB(255, 253, 247),
            char_custom_rlface_color = Color3.fromRGB(255, 253, 247),
            char_custom_clothing_dye = Color3.fromRGB(255, 253, 247),
            outfit_shirt_color = nil,
            outfit_pants_color = nil,
        },
        stuns = {
            ManaStop = true,
            Sprinting = true,
            Action = true,
            NoJump = true,
            HeavyAttack = true,
            LightAttack = true,
            ForwardDash = true,
            RecentDash = true,
            ClimbCoolDown = true,
            NoDam = true,
            NoDash = true,
            Casting = true,
            BeingExecuted = true,
            IsClimbing = true,
            Blocking = true,
            NoControl = true,
            MustSprint = true,
            AttackExcept = true,
            Poisoned = true,
            BarrierCD = true,
            TimeStop = true,
            TimeStopped = true,
            JumpCool = true,
            Danger = true,
        },
        im_lazy_stuns = {
            HeavyAttack = true,
            LightAttack = true,
            Action = true,
            Blocking = true,
        },
        mental_injuries = {
            Hallucinations = true,
            PsychoInjury = true,
            AttackExcept = true,
            Whispering = true,
            Quivering = true,
            NoControl = true,
            Careless = true,
            Maniacal = true,
            Fearful = true
        },
        physical_injuries = {
            BrokenLeg = false,
            BrokenRib = false,
            BrokenArm = false,
        },
        valid_projectiles = {
            'FlowerProjectile',
        },
        last_names = {
            "Binary", "Rosine", "Tsuyi", "Ceos",
            "Famous", "Mudock", "Billbert", "Revenge", "Legate",
            "Emperor", "King", "Duke", "Warden", "33", "Blunt",
            "Baba", "Bazaar", "Rango", "Otf", "Topuria", "Bodyslam",
            "Hawktuah", "Azelf", "Nightraven", "Gallica", "Hydroxide",
            "Joyuri", "Female", "Democracy", "Kikihub", "Heroinhound"
        },
        class_identifiers = {
            ["Oni"] = {"Misogi"},
            ["Dragon Sage"] = {"DragonDash"},
            ["Illusionist"] = {"Dominus","Intermissum","Globus","Claritum","Custos","Observe"},
            ["Druid"] = {"Verdien","Fon Vitae","Perflora","Floresco","Life Sense", "Poison Soul"},
            ["Necromancer"] = {"Inferi","Reditus","Ligans","Furantur","Secare","Command Monsters","Howler"} ,
            ["Whisperer"] = {"Acrobat", "RapierTraining"},
            ["Bard"] = {"Joyous Dance","Sweet Soothing","Song of Lethargy"},
            ["Faceless"] = {"UpgradedBane"},
            ["Shinobi"] = {"Grapple","Resurrection"},
            ["Dragon Slayer"] = {"Dragon Awakening"},
            ["Spearfisher"] = {"Harpoon","Skewer","Hunter's Focus"},
            ["Deep Knight"] = {"Chain Pull", "PrinceBlessing"},
            ["Sigil Knight"] = {"Hyper Body","White Flame Charge"},
            ["Wraith Knight"] = {"Dark Charged Blow", "Mirror"},
            ["Blacksmith"] = {"Remote Smithing","Grindstone"},
            ["Ronin"] = {"Calm Mind","Swallow Reversal","Triple Slash","Blade Flash","Flowing Counter"},
            ["Abyss Walker"] = {"Abyssal Scream","Wrathful Leap"},
        },
        spell_cost = {
            ["Armis"] = {{40, 60}, {70, 80}},
            ["Trickstus"] = {{30, 70}, {30, 50}},
            ["Scrupus"] = {{30, 100}, {30, 100}},
            ["Celeritas"] = {{70, 90}, {70, 80}},
            ["Ignis"] = {{80, 95}, {53, 57}},
            ["Gelidus"] = {{80, 95}, {85, 100}},
            ["Viribus"] = {{23, 35}, {60, 70}},
            ["Sagitta Sol"] = {{50, 65}, {40, 60}},
            ["Tenebris"] = {{90, 100}, {40, 60}},
            ["Nocere"] = {{70, 85}, {70, 85}},
            ["Hystericus"] = {{75, 90}, {15, 35}},
            ["Shrieker"] = {{30, 50}, {30, 50}},
            ["Verdien"] = {{75, 100}, {75, 85}},
            ["Contrarium"] = {{80, 95}, {70, 90}},
            ["Floresco"] = {{90, 100}, {80, 95}},
            ["Perflora"] = {{70, 90}, {30, 50}},
            ["Manus Dei"] = {{90, 95}, {50, 60}},
            ["Fons Vitae"] = {{75, 100}, {75, 100}},
            ["Trahere"] = {{75, 85}, {75, 85}},
            ["Furantur"] = {{60, 80}, {60, 80}},
            ["Inferi"] = {{10, 30}, {10, 30}},
            ["Howler"] = {{60, 80}, {60, 80}},
            ["Secare"] = {{90, 95}, {90, 95}},
            ["Ligans"] = {{63, 80}, {63, 80}},
            ["Reditus"] = {{50, 100}, {50, 100}},
            ["Fimbulvetr"] = {{86, 90}, {70, 80}},
            ["Gate"] = {{75, 83}, {75, 83}},
            ["Snarvindur"] = {{60, 75}, {20, 30}},
            ["Hoppa"] = {{40, 60}, {50, 60}},
            ["Percutiens"] = {{60, 70}, {70, 80}},
            ["Dominus"] = {{50, 100}, {50, 100}},
            ["Custos"] = {{45, 65}, {45, 65}},
            ["Claritum"] = {{90, 100}, {90, 100}},
            ["Globus"] = {{70, 100}, {70, 100}},
            ["Intermissum"] = {{70, 100}, {70, 100}},
            ["Sraunus"] = {{1, 50}, {1, 50}},
            ["Nosferatus"] = {{95, 100}, {95, 100}},
            ["Gourdus"] = {{80, 90}, {80, 90}},
            ["Telorum"] = {{80, 90}, {75, 85}},
            ["Velo"] = {{0, 100}, {50, 60}}
        },
        trinket_colors = {
            none = {ZIndex = 1,Color = Color3.fromRGB(40, 40, 40)},
            common = {ZIndex = 2,Color = Color3.fromRGB(189, 97, 29)},
            rare = {ZIndex = 3,Color = Color3.fromRGB(60, 150, 150)},
            event = {ZIndex = 4,Color = Color3.fromRGB(0, 255, 0)},
            artifact = {ZIndex = 5,Color = Color3.fromRGB(160, 100, 160)},
            mythic = {ZIndex = 6,Color = Color3.fromRGB(255, 0, 80)},
        },
        custom_flight_functions = {
            ["IsKeyDown"] = uis.IsKeyDown,
            ["GetFocusedTextBox"] = uis.GetFocusedTextBox,
        },
        ingredient_identifiers = {
            ["3293218896"] = "Desert Mist",
            ["2773353559"] = "Blood Thorn",
            ["2960178471"] = "Snowscroom",
            ["2577691737"] = "Lava Flower",
            ["2618765559"] = "Glow Scroom",
            ["2575167210"] = "Moss Plant",
            ["2620905234"] = "Scroom",
            ["2766925289"] = "Trote",
            ["2766925320"] = "Polar Plant",
            ["2766802713"] = "Periashroom",
            ["2766802766"] = "Strange Tentacle",
            ["2766925228"] = "Tellbloom",
            ["2766802731"] = "Dire Flower",   
            ["2573998175"] = "Freeleaf",
            ["2766925214"] = "Crown Flower",
            ["3215371492"] = "Potato",
            ["2766925304"] = "Vile Seed",
            ["3049345298"] = "Zombie Scroom",
            ["2766802752"] = "Orcher Leaf",
            ["2766925267"] = "Creely",
            ["2889328388"] = "Ice Jar",
            ["3049928758"] = "Canewood",
            ["3049556532"] = "Acorn Light",
            ["2766925245"] = "Uncanny Tentacle",
            ["9858299042"] = "Evoflower",
            ["3173538809"] = "Sky Orchid",
        },
        must_touch = {
            [BrickColor.new("Reddish brown").Number] = true,
            [BrickColor.new("Copper").Number] = true,
            [BrickColor.new("Magenta").Number] = true,
        },
        safe_bricks = {
            Fire = true,
            OrderField = true,
            PoisonField = true,
            SolanBall = true,
            SolansGate = true,
            BaalField = true,
            Elevator = true,
            MageField = true,
            TeleportIn = true,
            TeleportOut = true,
        },
        blacklisted_ingredients = {
            [Vector3.new(1967.81348, 177.639648, 1084.42285)] = true,
            [Vector3.new(1987.31, 177.64, 1080.92)] = true,
            [Vector3.new(2511.75, 198.985, -442.45)] = true,
            [Vector3.new(2510.07, 199.709, -518.071)] = true,
            [Vector3.new(2512.57, 199.709, -518.321)] = true,
            [Vector3.new(2511.57, 199.709, -517.071)] = true,
            [Vector3.new(2438.07, 199.709, -466.071)] = true,
            [Vector3.new(2439.07, 199.709, -467.321)] = true,
            [Vector3.new(2439.57, 199.709, -465.071)] = true,
        },
        artifacts = {"Rift Gem", "Lannis's Amulet", "Amulet of the White King", "Scroll of Fimbulvetr", "Scroll of Percutiens", "Scroll of Hoppa", "Scroll of Snarvindur", "Scroll of Manus Dei", "Spider Cloak", "Night Stone", "Philosophers Stone", "Howler Friend", "Phoenix Down", "Azael Horn", "Mysterious Artifact", "Fairfrozen", "Phoenix Flower"},
        spec_skills = {"Eyes of Justice", "Justinian's Helm", "Speech", "Undying Justinian", "Handgun", "StaticField", "Chain Lightning", "Flying Mushroom God", "Flying Flower God", "Overgrowth", "Scroomflora", "Mind Read", "Domination Rune", "Bestowal", "Domination", "Despair", "Better Manus Dei", "Better Mori", "Maledicta Terra", "Terrible Scream", "FrostAura", "Ray of Frost", "Aculeor", "Infettare", "Sylvester's Cloak", "Jester's Trick", "Quick Stop", "Abyssbypass", "VeryCoolBard", "Snowball", "Time Halt", "Time Erase", "Jester's Ruse", "Jester's Scheme", "Wallet Swipe", "Epitaph", "Pondus", "Darkness"},
        mod_list = {
            117075515,
            117092117,
            218915876,
            147287757,
            1992980412,
            2352320475,
            1923314177,
            1315267418,
            1929945985,
            29656,
            3408465701,
            272525488,
            360905811,
            309149657,
            2758900605,
            2052324682,
            1220344444,
            1099784,
            1090716399,
            1754748220,
            78504910,
            364994040,
            96218539,
            434535742,
            19044993,
            411595307,
            1490237662,
            1255256325,
            1306981979,
            20469570,
            71662791,
            77196836,
            28177302,
            8835343,
            88193330,
            83785067,
            2542030529,
            274304909,
            2441088083,
            177436599,
            64992045,
            1866587913,
            1586650903,
            1085890137,
            143241422,
            1014826936,
            1657035,
            2259720861,
            338544906,
            399618581,
            73062,
            167825083,
            110153256,
            266800563,
            1216700054,
            3314396480,
            3292692379,
            1427798376,
            1626803537,
            1311587059,
            988461535,
            3006409955,
            2485656647,
            1255256325,
            2228891194,
            2243463821,
            2252396915,
            1989789343,
            8791234913,
            2260532477,
            677317511,
            2812528388,
            
            --https://www.roblox.com/communities/4895429/powonium-funds#!/about
            1129791035,195989673,1078995119,16385717,111217516,1129801077,1091218954,1070438567,111220022,27964055,1118492856,

            --relation graph to moderators / hidden accounts (test)
            1603601003,
            1518270912,
            4471765800,
            725659608,
            2557939582,
            1682396718,
            1525197437,


            7486049096, --brittmarie poop

            --chud son vs rogue lineage moderator son
            3460406967,
            1252415255,
            1814796338,
            2839783319,
            1301579831,
            1253825419,
            66934974,
            8647176491,
            332950853,
            7749742735,
            1148151081,
            2297159952,
            2612252879,
            41377282,
            1916909354,
            2359491684,
            1280266337,111084238,1769697283 
        },
        aimbot = {
            aimkey_translation = {
                ["mouse1"] = Enum.UserInputType.MouseButton1,
                ["mouse2"] = Enum.UserInputType.MouseButton2,
            },
            silent_vector = nil,
            current_target = nil,
        },
        friends = {},
		robloxFriends = {},
        connections = {},
        window_active = true,
    }

    local friends_file = "HYDROXIDE/friends.json"
    function cheat_client:save_friends()
        local success, err = pcall(function()
            local json = Services.HttpService:JSONEncode(self.friends)
            writefile(friends_file, json)
        end)
        if not success then
            warn("[Friends] Failed to save:", err)
        end
    end

    function cheat_client:load_friends()
        local success, result = pcall(function()
            if isfile(friends_file) then
                local json = readfile(friends_file)
                return Services.HttpService:JSONDecode(json)
            end
            return {}
        end)

        if success and result then
            self.friends = result
        else
            self.friends = {}
        end
    end

    cheat_client:load_friends()

    local cpu = {
        services = {
            uis = Services.UserInputService,
            vs = Services.VirtualUser,
            rs = Services.RunService,
            ugs = UserSettings():GetService('UserGameSettings'),
            plrs = Services.Players,
                
            ms = UserSettings():GetService('UserGameSettings').MasterVolume,
            ql = settings().Rendering.QualityLevel,
        },
        status = {
            active = false,
            hd_mode = false,
            focused = false,
        }
    }

    local ROBLOX_API_HEADERS = {
        ["Content-Type"] = "application/json",
        ["Accept"] = "application/json",
        ["Cookie"] = ".ROBLOSECURITY=" .. ((_G.Cookie ~= nil and _G.Cookie ~= "" and _G.Cookie) or "COOKIE_HERE")
    }
    
    do
        local BitBuffer
    
        do
            BitBuffer = {}
    
            local NumberToBase64; local Base64ToNumber; do
                NumberToBase64 = {}
                Base64ToNumber = {}
                local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                for i = 1, #chars do
                    local ch = chars:sub(i, i)
                    NumberToBase64[i-1] = ch
                    Base64ToNumber[ch] = i-1
                end
            end
    
            local PowerOfTwo; do
                PowerOfTwo = {}
                for i = 0, 64 do
                    PowerOfTwo[i] = 2^i
                end
            end
    
            local BrickColorToNumber; local NumberToBrickColor; do
                BrickColorToNumber = {}
                NumberToBrickColor = {}
                for i = 0, 63 do
                    local color = BrickColor.palette(i)
                    BrickColorToNumber[color.Number] = i
                    NumberToBrickColor[i] = color
                end
            end
    
            local floor,insert = math.floor, table.insert
            local abs, sqrt, random = math.abs, math.sqrt, math.random
            local max, min, ceil = math.max, math.min, math.ceil
            
            function fast_remove(tbl, value)
                for i = #tbl, 1, -1 do
                    if tbl[i] == value then
                        tbl[i] = tbl[#tbl]
                        tbl[#tbl] = nil
                        return true
                    end
                end
                return false
            end
            function ToBase(n, b)
                n = floor(n)
                if not b or b == 10 then return tostring(n) end
                local digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
                local t = {}
                local sign = ""
                if n < 0 then
                    sign = "-"
                    n = -n
                end
                repeat
                    local d = (n % b) + 1
                    n = floor(n / b)
                    insert(t, 1, digits:sub(d, d))
                until n == 0
                return sign..table.concat(t, "")
            end
    
            function BitBuffer.Create()
                local this = {}
    
                local mBitPtr = 0
                local mBitBuffer = {}
    
                function this:ResetPtr()
                    mBitPtr = 0
                end
                function this:Reset()
                    mBitBuffer = {}
                    mBitPtr = 0
                end
    
                local mDebug = false
                function this:SetDebug(state)
                    mDebug = state
                end
    
                function this:FromString(str)
                    this:Reset()
                    for i = 1, #str do
                        local ch = str:sub(i, i):byte()
                        for i = 1, 8 do
                            mBitPtr = mBitPtr + 1
                            mBitBuffer[mBitPtr] = ch % 2
                            ch = math.floor(ch / 2)
                        end
                    end
                    mBitPtr = 0
                end
                function this:ToString()
                    local chars = {}
                    local charIndex = 1
                    local accum = 0
                    local pow = 0
                    for i = 1, ceil((#mBitBuffer) / 8)*8 do
                        accum = accum + PowerOfTwo[pow]*(mBitBuffer[i] or 0)
                        pow = pow + 1
                        if pow >= 8 then
                            chars[charIndex] = string.char(accum)
                            charIndex = charIndex + 1
                            accum = 0
                            pow = 0
                        end
                    end
                    return table.concat(chars)
                end
    
                function this:FromBase64(str)
                    this:Reset()
                    for i = 1, #str do
                        local ch = Base64ToNumber[str:sub(i, i)]
                        assert(ch, "Bad character: 0x"..ToBase(str:sub(i, i):byte(), 16))
                        for i = 1, 6 do
                            mBitPtr = mBitPtr + 1
                            mBitBuffer[mBitPtr] = ch % 2
                            ch = math.floor(ch / 2)
                        end
                        assert(ch == 0, "Character value 0x"..ToBase(Base64ToNumber[str:sub(i, i)], 16).." too large")
                    end
                    this:ResetPtr()
                end
                function this:ToBase64()
                    local strtab = {}
                    local accum = 0
                    local pow = 0
                    for i = 1, math.ceil((#mBitBuffer) / 6)*6 do
                        accum = accum + PowerOfTwo[pow]*(mBitBuffer[i] or 0)
                        pow = pow + 1
                        if pow >= 6 then
                            strtab[#strtab + 1] = NumberToBase64[accum]
                            accum = 0
                            pow = 0
                        end
                    end
                    return table.concat(strtab)
                end	
    
                function this:Dump()
                    local str = ""
                    local str2 = ""
                    local accum = 0
                    local pow = 0
                    for i = 1, math.ceil((#mBitBuffer) / 8)*8 do
                        str2 = str2..(mBitBuffer[i] or 0)
                        accum = accum + PowerOfTwo[pow]*(mBitBuffer[i] or 0)
                        pow = pow + 1
                        if pow >= 8 then
                            str2 = str2.." "
                            str = str.."0x"..ToBase(accum, 16).." "
                            accum = 0
                            pow = 0
                        end
                    end
                end
    
                local function writeBit(v)
                    mBitPtr = mBitPtr + 1
                    mBitBuffer[mBitPtr] = v
                end
                local function readBit(v)
                    mBitPtr = mBitPtr + 1
                    return mBitBuffer[mBitPtr]
                end
    
                function this:WriteUnsigned(w, value, printoff)
                    assert(w, "Bad arguments to BitBuffer::WriteUnsigned (Missing BitWidth)")
                    assert(value, "Bad arguments to BitBuffer::WriteUnsigned (Missing Value)")
                    assert(value >= 0, "Negative value to BitBuffer::WriteUnsigned")
                    assert(math.floor(value) == value, "Non-integer value to BitBuffer::WriteUnsigned")
                    if mDebug and not printoff then
                        warn("WriteUnsigned["..w.."]:", value)
                    end
                    for i = 1, w do
                        writeBit(value % 2)
                        value = math.floor(value / 2)
                    end
                    assert(value == 0, "Value "..tostring(value).." has width greater than "..w.."bits")
                end 
                function this:ReadUnsigned(w, printoff)
                    local value = 0
                    for i = 1, w do
                        value = value + readBit() * PowerOfTwo[i-1]
                    end
                    return value
                end
    
                function this:WriteSigned(w, value)
                    assert(w and value, "Bad arguments to BitBuffer::WriteSigned (Did you forget a bitWidth?)")
                    assert(math.floor(value) == value, "Non-integer value to BitBuffer::WriteSigned")
                    if value < 0 then
                        writeBit(1)
                        value = -value
                    else
                        writeBit(0)
                    end
                    this:WriteUnsigned(w-1, value, true)
                end
                function this:ReadSigned(w)
                    local sign = (-1)^readBit()
                    local value = this:ReadUnsigned(w-1, true)
                    if mDebug then
                        warn("ReadSigned["..w.."]:", sign*value)
                    end
                    return sign*value
                end
    
                function this:WriteString(s)
                    local bitWidth = 7
                    for i = 1, #s do
                        if s:sub(i, i):byte() > 127 then
                            bitWidth = 8
                            break
                        end
                    end
    
                    if bitWidth == 7 then
                        this:WriteBool(false)
                    else
                        this:WriteBool(true)
                    end
    
                    for i = 1, #s do
                        local ch = s:sub(i, i):byte()
                        if ch == 0x10 then
                            this:WriteUnsigned(bitWidth, 0x10)
                            this:WriteBool(true)
                        else
                            this:WriteUnsigned(bitWidth, ch)
                        end
                    end
    
                    this:WriteUnsigned(bitWidth, 0x10)
                    this:WriteBool(false)
                end
                function this:ReadString()
                    local bitWidth;
                    if this:ReadBool() then
                        bitWidth = 8
                    else
                        bitWidth = 7
                    end
    
                    local str = ""
                    while true do
                        local ch = this:ReadUnsigned(bitWidth)
                        if ch == 0x10 then
                            local flag = this:ReadBool()
                            if flag then
                                str = str..string.char(0x10)
                            else
                                break
                            end
                        else
                            str = str..string.char(ch)
                        end
                    end
                    return str
                end
    
                function this:WriteBool(v)
                    if v then
                        this:WriteUnsigned(1, 1, true)
                    else
                        this:WriteUnsigned(1, 0, true)
                    end
                end
                function this:ReadBool()
                    local v = (this:ReadUnsigned(1, true) == 1)
                    return v
                end
    
                function this:WriteFloat(wfrac, wexp, f)
                    assert(wfrac and wexp and f)
    
                    local sign = 1
                    if f < 0 then
                        f = -f
                        sign = -1
                    end
    
                    local mantissa, exponent = math.frexp(f)
                    if exponent == 0 and mantissa == 0 then
                        this:WriteUnsigned(wfrac + wexp + 1, 0)
                        return
                    else
                        mantissa = ((mantissa - 0.5)/0.5 * PowerOfTwo[wfrac])
                    end
    
                    if sign == -1 then
                        this:WriteBool(true)
                    else
                        this:WriteBool(false)
                    end
    
                    mantissa = math.floor(mantissa + 0.5)
                    this:WriteUnsigned(wfrac, mantissa)
    
                    local maxExp = PowerOfTwo[wexp-1]-1
                    if exponent > maxExp then
                        exponent = maxExp
                    end
                    if exponent < -maxExp then
                        exponent = -maxExp
                    end
                    this:WriteSigned(wexp, exponent)	
                end
                function this:ReadFloat(wfrac, wexp)
                    assert(wfrac and wexp)
    
                    local sign = 1
                    if this:ReadBool() then
                        sign = -1
                    end
    
                    local mantissa = this:ReadUnsigned(wfrac)
    
                    local exponent = this:ReadSigned(wexp)
                    if exponent == 0 and mantissa == 0 then
                        return 0
                    end
    
                    mantissa = mantissa / PowerOfTwo[wfrac] * 0.5 + 0.5
    
                    return sign * math.ldexp(mantissa, exponent)
                end
    
                function this:WriteFloat32(f)
                    this:WriteFloat(23, 8, f)
                end
                function this:ReadFloat32()
                    return this:ReadFloat(23, 8)
                end
    
                function this:WriteFloat64(f)
                    this:WriteFloat(52, 11, f)
                end
                function this:ReadFloat64()
                    return this:ReadFloat(52, 11)
                end
    
                function this:WriteBrickColor(b)
                    local pnum = BrickColorToNumber[b.Number]
                    if not pnum then
                        warn("Attempt to serialize non-pallete BrickColor `"..tostring(b).."` (#"..b.Number.."), using Light Stone Grey instead.")
                        pnum = BrickColorToNumber[BrickColor.new(1032).Number]
                    end
                    this:WriteUnsigned(6, pnum)
                end
                function this:ReadBrickColor()
                    return NumberToBrickColor[this:ReadUnsigned(6)]
                end
    
                local function round(n)
                    return math.floor(n + 0.5)
                end
                function this:WriteRotation(cf)
                    local lookVector = cf.lookVector
                    local azumith = math.atan2(-lookVector.X, -lookVector.Z)
                    local ybase = (lookVector.X^2 + lookVector.Z^2)^0.5
                    local elevation = math.atan2(lookVector.Y, ybase)
                    local withoutRoll = CFrame.new(cf.p) * CFrame.Angles(0, azumith, 0) * CFrame.Angles(elevation, 0, 0)
                    local x, y, z = (withoutRoll:inverse()*cf):toEulerAnglesXYZ()
                    local roll = z
                    azumith   = round((azumith   /  math.pi   ) * (2^21-1))
                    roll      = round((roll      /  math.pi   ) * (2^20-1))
                    elevation = round((elevation / (math.pi/2)) * (2^20-1))
                    this:WriteSigned(22, azumith)
                    this:WriteSigned(21, roll)
                    this:WriteSigned(21, elevation)
                end
                function this:ReadRotation()
                    local azumith   = this:ReadSigned(22)
                    local roll      = this:ReadSigned(21)
                    local elevation = this:ReadSigned(21)
                    azumith =    math.pi    * (azumith / (2^21-1))
                    roll =       math.pi    * (roll    / (2^20-1))
                    elevation = (math.pi/2) * (elevation / (2^20-1))
                    local rot = CFrame.Angles(0, azumith, 0)
                    rot = rot * CFrame.Angles(elevation, 0, 0)
                    rot = rot * CFrame.Angles(0, 0, roll)
                    return rot
                end
    
                return this
            end
    
        end
    
        local TypeIntegerLength = 3
        local IntegerLength = 10
    
        local function TypeToId(Type)
            if Type == "Integer" then
                return 1
            elseif Type == "NegInteger" then
                return 2
            elseif Type == "Number" then
                return 3
            elseif Type == "String" then
                return 4
            elseif Type == "Boolean" then
                return 5
            elseif Type == "Table" then
                return 6
            end
            return 0
        end
    
        local function IdToType(Type)
            if Type == 1 then
                return "Integer"
            elseif Type == 2 then
                return "NegInteger"
            elseif Type == 3 then
                return "Number"
            elseif Type == 4 then
                return "String"
            elseif Type == 5 then
                return "Boolean"
            elseif Type == 6 then
                return "Table"
            end
        end
    
        local function IsInt(Number)
            local Decimal = string.find(tostring(Number),"%.")
            if Decimal then
                return false
            else
                return true
            end
        end
    
        local function log(Base,Number)
            return math.log(Number)/math.log(Base)
        end
    
        local function GetMaxBitsInt(Table)
            local Max = 0
            for Key,Value in pairs(Table) do
                if type(Value) == "number" then
                    Value = math.abs(Value)
                    if IsInt(Value) and Value > 0 then
                        local Bits = math.ceil(log(2,Value + 1))
                        if Bits > Max then Max = Bits end
                    end
                end
                
                if type(Key) == "number" then
                    Key = math.abs(Key)
                    if IsInt(Key) and Key > 0 then
                        local Bits = math.ceil(log(2,Key + 1))
                        if Bits > Max then Max = Bits end
                    end
                end
            end
            return Max*2
        end
    
        local function GetTableLength(Table)
            local Total = 0
            for _,_ in pairs(Table) do
                Total = Total + 1
            end
            return Total
        end
    
        local function GetType(Key)
            local Type = type(Key) 
            if Type == "number" then
                if IsInt(Key) then
                    if Key < 0 then
                        return "NegInteger"
                    end
                    return "Integer"
                else
                    return "Number"
                end
            else
                return Type
            end
        end
    
        local function GetAllType(Table)
            local Type
            for Key,_ in pairs(Table) do
                if not Type then 
                    Type = GetType(Key)
                end
                if type(Key) ~= Type then
                    local NewType = GetType(Key)
                    if NewType ~= Type then
                        return nil
                    end
                end
            end	
            if Type == "Number" then
                return "Number"
            elseif Type == "Integer" then
                return "Integer"
            elseif Type == "NegInteger" then
                return "NegInteger"
            else
                return "String"
            end
        end
    
        local crypt = {}
        function crypt:encode(Table,UseBase64,_depth)
            _depth = _depth or 0
            if _depth > 50 then
                error("Table nesting exceeds 50 levels - possible circular reference")
            end

            local AllType = GetAllType(Table)
            local Buffer = BitBuffer.Create()
            if UseBase64 == true then
                Buffer:WriteBool(true)
            else
                Buffer:WriteBool(false)
            end
            Buffer:WriteUnsigned(IntegerLength,GetTableLength(Table))

            local function WriteFloat(Number)
                if UseBase64 == true then
                    Buffer:WriteFloat64(Number)
                else
                    Buffer:WriteFloat32(Number)
                end
            end
            Buffer:WriteUnsigned(TypeIntegerLength,TypeToId(AllType))
            local MaxBits = GetMaxBitsInt(Table)
            Buffer:WriteUnsigned(IntegerLength,MaxBits)

            local function WriteKey(Key,AllowAllSame)
                if not (AllowAllSame == true and AllType) then
                    Buffer:WriteUnsigned(TypeIntegerLength,Key)
                elseif AllowAllSame == false then
                    Buffer:WriteUnsigned(TypeIntegerLength,Key)
                end
            end

            for Key,Value in pairs(Table) do
                if type(Key) == "string" then
                    WriteKey(TypeToId("String"),true)
                    Buffer:WriteString(Key)
                elseif type(Key) == "number" and IsInt(Key) then
                    if Key >= 0 then
                        WriteKey(TypeToId("Integer"),true)
                        Buffer:WriteUnsigned(MaxBits,Key)
                    else
                        WriteKey(TypeToId("NegInteger"),true)
                        Buffer:WriteSigned(MaxBits*2,Key)
                    end
                elseif type(Key) == "number" then
                    WriteKey(TypeToId("Number"),true)
                    WriteFloat(Key)
                end

                if type(Value) == "boolean" then
                    WriteKey(TypeToId("Boolean"))
                    Buffer:WriteBool(Value)
                elseif type(Value) == "number" then
                    if IsInt(Value) then
                        if Value < 0 then
                            WriteKey(TypeToId("NegInteger"))
                            Buffer:WriteSigned(MaxBits*2,Value)
                        else
                            WriteKey(TypeToId("Integer"))
                            Buffer:WriteUnsigned(MaxBits,Value)
                        end
                    else
                        WriteKey(TypeToId("Number"))
                        WriteFloat(Value)
                    end
                elseif type(Value) == "table" then
                    WriteKey(TypeToId("Table"))
                    Buffer:WriteString(crypt:encode(Value,UseBase64,_depth + 1))
                elseif type(Value) == "string" then
                    WriteKey(TypeToId("String"))
                    Buffer:WriteString(tostring(Value))
                end
            end
            return Buffer:ToBase64()
        end
    
        function crypt:decode(BinaryString,_depth)
            _depth = _depth or 0
            if _depth > 50 then
                error("Table nesting exceeds 50 levels during decode")
            end

            local Buffer = BitBuffer.Create()
            Buffer:FromBase64(BinaryString)
            local Table = {}
            local UseBase64 = Buffer:ReadBool()
            local function ReadFloat()
                if UseBase64 == true then
                    return Buffer:ReadFloat64()
                else
                    return Buffer:ReadFloat32()
                end
            end
            local Length = Buffer:ReadUnsigned(IntegerLength)
            local AllType = Buffer:ReadUnsigned(TypeIntegerLength)
            local MaxBits = Buffer:ReadUnsigned(IntegerLength)
            if AllType == 0 then AllType = nil end

            for i = 1, Length do
                local KeyType,Key = AllType or Buffer:ReadUnsigned(TypeIntegerLength)

                local KeyRealType = IdToType(KeyType)
                if KeyRealType == "Integer" then
                    Key = Buffer:ReadUnsigned(MaxBits)
                elseif KeyRealType == "NegInteger" then
                    Key = Buffer:ReadSigned(MaxBits*2)
                elseif KeyRealType == "Number" then
                    Key = ReadFloat()
                elseif KeyRealType == "String" then
                    Key = Buffer:ReadString()
                end

                local ValueType,Value = Buffer:ReadUnsigned(TypeIntegerLength)
                local ValueRealType = IdToType(ValueType)
                if ValueRealType == "String" then
                    Value = Buffer:ReadString()
                elseif ValueRealType == "Boolean" then
                    Value = Buffer:ReadBool()
                elseif ValueRealType == "Number" then
                    Value = ReadFloat()
                elseif ValueRealType == "Integer" then
                    Value = Buffer:ReadUnsigned(MaxBits)
                elseif ValueRealType == "NegInteger" then
                    Value = Buffer:ReadSigned((MaxBits * 2))
                elseif ValueRealType == "Table" then
                    Value = crypt:decode(Buffer:ReadString(),_depth + 1)
                elseif ValueRealType == "Color3" then
                    Value = Color3.new(ReadFloat(),ReadFloat(),ReadFloat())
                elseif ValueRealType == "CFrame" then
                    Value = CFrame.new(ReadFloat(),ReadFloat(),ReadFloat()) * Buffer:ReadRotation()
                elseif ValueRealType == "BrickColor" then
                    Value = Buffer:ReadBrickColor()
                elseif ValueRealType == "UDim2" then
                    Value = UDim2.new(ReadFloat(),ReadFloat(),ReadFloat(),ReadFloat())
                elseif ValueRealType == "UDim" then
                    Value = UDim.new(ReadFloat(),ReadFloat())
                elseif ValueRealType == "Region3" then
                    Value = Region3.new(Vector3.new(ReadFloat(),ReadFloat(),ReadFloat()),Vector3.new(ReadFloat(),ReadFloat(),ReadFloat()))
                elseif ValueRealType == "Region3int16" then
                    Value = Region3int16.new(Vector3int16.new(ReadFloat(),ReadFloat(),ReadFloat()),Vector3int16.new(ReadFloat(),ReadFloat(),ReadFloat()))
                elseif ValueRealType == "Vector3" then
                    Value = Vector3.new(ReadFloat(Value.X),ReadFloat(Value.Y),ReadFloat(Value.Z))
                elseif ValueRealType == "Vector2" then
                    Value = Vector2.new(ReadFloat(Value.X),ReadFloat(Value.Y))
                elseif ValueRealType == "EnumItem" then
                    Value = Enum[Buffer:ReadString()][Buffer:ReadString()]
                elseif ValueRealType == "Enums" then
                    Value = Enum[Buffer:ReadString()]
                elseif ValueRealType == "Enum" then
                    Value = Enum
                elseif ValueRealType == "Ray" then
                    Value = Ray.new(Vector3.new(ReadFloat(),ReadFloat(),ReadFloat()),Vector3.new(ReadFloat(),ReadFloat(),ReadFloat()))
                elseif ValueRealType == "Axes" then
                    local X,Y,Z = Buffer:ReadBool(),Buffer:ReadBool(),Buffer:ReadBool()
                    Value = Axes.new(X == true and Enum.Axis.X,Y == true and Enum.Axis.Y,Z == true and Enum.Axis.Z)
                elseif ValueRealType == "Faces" then
                    local Front,Back,Left,Right,Top,Bottom = Buffer:ReadBool(),Buffer:ReadBool(),Buffer:ReadBool(),Buffer:ReadBool(),Buffer:ReadBool(),Buffer:ReadBool()
                    Value = Faces.new(Front == true and Enum.NormalId.Front,Back == true and Enum.NormalId.Back,Left == true and Enum.NormalId.Left,Right == true and Enum.NormalId.Right,Top == true and Enum.NormalId.Top,Bottom == true and Enum.NormalId.Bottom)
                elseif ValueRealType == "ColorSequence" then
                    local Points = crypt:decode(Buffer:ReadString(),_depth + 1)
                    Value = ColorSequence.new(Points[1].Value,Points[2].Value)
                elseif ValueRealType == "ColorSequenceKeypoint" then
                    Value = ColorSequenceKeypoint.new(ReadFloat(),Color3.new(ReadFloat(),ReadFloat(),ReadFloat()))
                elseif ValueRealType == "NumberRange" then
                    Value = NumberRange.new(ReadFloat(),ReadFloat())
                elseif ValueRealType == "NumberSequence" then
                    Value = NumberSequence.new(crypt:decode(Buffer:ReadString(),_depth + 1))
                elseif ValueRealType == "NumberSequenceKeypoint" then
                    Value = NumberSequenceKeypoint.new(ReadFloat(),ReadFloat(),ReadFloat())
                end
                Table[Key] = Value
            end
            return Table
        end
    
        shared.crypt = crypt
    end
    
    do
        function utility:Create(instanceType, instanceProperties, container)
            local instance = Drawing.new(instanceType)
            local parent
            if instanceProperties["Parent"] or instanceProperties["parent"] then
                parent = instanceProperties["Parent"] or instanceProperties["parent"]
                instanceProperties["parent"] = nil
                instanceProperties["Parent"] = nil
            end
            for property, value in pairs(instanceProperties) do
                if property and value then
                    if property == "Size" or property == "Size" then
                        if instanceType == "Text" then
                            instance.Size = value
                        else
                            local xSize = (value.X.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).X) + value.X.Offset
                            local ySize = (value.Y.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).Y) + value.Y.Offset
                            instance.Size = Vector2.new(xSize, ySize)
                        end
                    elseif property == "Position" or property == "position" then
                        if instanceType == "Text" then
                            local xPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).X) + (value.X.Scale * ((typeof(parent.Size) == "number" and parent.TextBounds) or parent.Size).X)) + value.X.Offset
                            local yPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).Y) + (value.Y.Scale * ((typeof(parent.Size) == "number" and parent.TextBounds) or parent.Size).Y)) + value.Y.Offset
                            instance.Position = Vector2.new(xPosition, yPosition)
                        else
                            local xPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).X) + value.X.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).X) + value.X.Offset
                            local yPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).Y) + value.Y.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).Y) + value.Y.Offset
                            instance.Position = Vector2.new(xPosition, yPosition)
                        end
                    elseif property == "Color" or property == "color" then
                        if typeof(value) == "string" then
                            instance["Color"] = shared.theme[value]
                            if value == "accent" then
                                shared.accents[#shared.accents + 1] = instance
                            end
                        else
                            instance[property] = value
                        end
                    else
                        instance[property] = value
                    end
                end
            end
            shared.drawing_containers[container][#shared.drawing_containers[container] + 1] = instance
            return instance
        end
    
        function utility:Update(instance, instanceProperty, instanceValue, instanceParent)
            if instanceProperty == "Size" or instanceProperty == "Size" then
                local xSize = (instanceValue.X.Scale * ((instanceParent and instanceParent.Size) or ws.CurrentCamera.ViewportSize).X) + instanceValue.X.Offset
                local ySize = (instanceValue.Y.Scale * ((instanceParent and instanceParent.Size) or ws.CurrentCamera.ViewportSize).Y) + instanceValue.Y.Offset
                instance.Size = Vector2.new(xSize, ySize)
            elseif instanceProperty == "Position" or instanceProperty == "position" then
                    local xPosition = ((((instanceParent and instanceParent.Position) or Vector2.new(0, 0)).X) + (instanceValue.X.Scale * ((typeof(instanceParent.Size) == "number" and instanceParent.TextBounds) or instanceParent.Size).X)) + instanceValue.X.Offset
                    local yPosition = ((((instanceParent and instanceParent.Position) or Vector2.new(0, 0)).Y) + (instanceValue.Y.Scale * ((typeof(instanceParent.Size) == "number" and instanceParent.TextBounds) or instanceParent.Size).Y)) + instanceValue.Y.Offset
                    instance.Position = Vector2.new(xPosition, yPosition)
            elseif instanceProperty == "Color" or instanceProperty == "color" then
                if typeof(instanceValue) == "string" then
                    instance.Color = shared.theme[instanceValue]
                    if instanceValue == "accent" then
                        shared.accents[#shared.accents + 1] = instance
                    else
                        if table.find(shared.accents, instance) then
                            fast_remove(shared.accents, instance)
                        end
                    end
                else
                    instance.Color = instanceValue
                end
            end
        end
    
        function utility:Connection(connectionType, connectionCallback, skip_tracking)
            local connection = connectionType:Connect(connectionCallback)
            if shared.connections and not skip_tracking then
                shared.connections[#shared.connections + 1] = connection
            end
            return connection
        end
    
        function utility:RemoveConnection(connection)
            if not shared then return end

            if shared.connections then
                for index = #shared.connections, 1, -1 do
                    local con = shared.connections[index]
                    if con == connection then
                        con:Disconnect()
                        table.remove(shared.connections, index)
                        break
                    end
                end
            end

            if shared.hidden_connections then
                for index = #shared.hidden_connections, 1, -1 do
                    local con = shared.hidden_connections[index]
                    if con == connection then
                        con:Disconnect()
                        table.remove(shared.hidden_connections, index)
                        break
                    end
                end
            end
        end

        function utility:CompactConnections()
            if not shared or not shared.connections then return end

            for index = #shared.connections, 1, -1 do
                local con = shared.connections[index]
                if not con or not con.Connected then
                    table.remove(shared.connections, index)
                end
            end

            if shared.hidden_connections then
                for index = #shared.hidden_connections, 1, -1 do
                    local con = shared.hidden_connections[index]
                    if not con or not con.Connected then
                        table.remove(shared.hidden_connections, index)
                    end
                end
            end
        end

        function utility:Lerp(instance, instanceTo, instanceTime)
            local currentTime = 0
            local currentIndex = {}
            local connection
            for i,v in pairs(instanceTo) do
                currentIndex[i] = instance[i]
            end
            local function lerp()
                for i,v in pairs(instanceTo) do
                    instance[i] = ((v - currentIndex[i]) * currentTime / instanceTime) + currentIndex[i]
                end
            end
            connection = utility:Connection(rs.RenderStepped, LPH_NO_VIRTUALIZE(function(delta)
                if currentTime < instanceTime then
                    currentTime = currentTime + delta
                    lerp()
                else
                    connection:Disconnect()
                end
            end))
        end
    
        function utility:Unload(removeitem)
            if shared then
                shared.is_unloading = true
            end

            task.wait(0.5)

            pcall(function() utility:CompactConnections() end)

            local success, err = pcall(function()
                if teleport_init_failed_connection then
                    pcall(function() teleport_init_failed_connection:Disconnect() end)
                    teleport_init_failed_connection = nil
                end

                if shared and shared.on_teleport_connection then
                    pcall(function() shared.on_teleport_connection:Disconnect() end)
                    shared.on_teleport_connection = nil
                    shared.on_teleport_setup = false
                end

                if shared and shared.connections then
                    for i,v in pairs(shared.connections) do
                        if v and v.Disconnect then
                            pcall(function() v:Disconnect() end)
                        end
                    end
                end
                if shared and shared.drawing_containers then
                    for i,v in pairs(shared.drawing_containers) do
                        for _,k in pairs(v) do
                            k:Remove()
                        end
                    end
                    table.clear(shared.drawing_containers)
                end
                if shared then
                    shared.drawing_containers = nil
                    shared.connections = nil
                end
                cas:UnbindAction("BlockAutoParryInputs")
                cas:UnbindAction("BlockAutoParryMouse")
                cas:UnbindAction("BlockMouse")
                cas:UnbindAction("FreecamKeyboard")
                if cheat_client and cheat_client.chat_logger_instance then
                    cheat_client.chat_logger_instance:Unload()
                    cheat_client.chat_logger_instance = nil
                end
                if cheat_client and cheat_client.macro_system then
                    cheat_client.macro_system.stopping = true

                    if cheat_client.macro_system.macro_connections then
                        for name, conn in pairs(cheat_client.macro_system.macro_connections) do
                            if conn then
                                pcall(function() conn:Disconnect() end)
                            end
                        end
                    end

                    if cheat_client.macro_system.keybind_connections then
                        for name, conns in pairs(cheat_client.macro_system.keybind_connections) do
                            if conns then
                                for _, conn in ipairs(conns) do
                                    if conn then
                                        pcall(function() conn:Disconnect() end)
                                    end
                                end
                            end
                        end
                        table.clear(cheat_client.macro_system.keybind_connections)
                    end

                    if cheat_client.macro_system.is_running then
                        table.clear(cheat_client.macro_system.is_running)
                    end

                    if cheat_client.macro_system.loaded_macros then
                        table.clear(cheat_client.macro_system.loaded_macros)
                    end

                    if cheat_client.macro_system.macro_connections then
                        table.clear(cheat_client.macro_system.macro_connections)
                    end

                    cheat_client.macro_system = nil
                end
                if cheat_client and cheat_client.apply_streamer then
                    pcall(function()
                        cheat_client:apply_streamer(false)
                    end)
                end
                if cheat_client and cheat_client.stop_fling then
                    pcall(function()
                        cheat_client.stop_fling()
                    end)
                end
                if plr and plr.Character then
                    pcall(function()
                        if cheat_client and cheat_client.char_custom_restore then
                            cheat_client.char_custom_restore(plr.Character)
                        end
                    end)
                end
                if shared and shared.library and shared.library.Unload then
                    pcall(function() shared.library:Unload() end)
                end
                if shared and shared.SPRLS then
                    shared.SPRLS = nil
                end
                if shared and shared.SPROC then
                    LPH_NO_VIRTUALIZE(function()
                        for v, data in pairs(shared.SPROC) do
                            if typeof(v) == "function" and data.Index and data.Function then
                                pcall(function()
                                    debug.setupvalue(v, data.Index, data.Function)
                                end)
                            end
                        end
                    end)()
                    shared.SPROC = nil
                end
                if shared then
                    table.clear(shared)
                end
                utility = nil
                library = nil
                shared = nil
                do
                    if plr.Character and plr.Backpack and FindFirstChild(plr.Backpack, "HealerVision") then return end
                    for _,v in pairs(workspace.Live:GetChildren()) do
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
                end
                if original_names[plr] then
                    cheat_client:spoof_name(original_names[plr])
                    original_names[plr] = nil
                end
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

                                if original_days.thousand and original_days.thousand.connection then original_days.thousand.connection:Disconnect() end
                                if original_days.hundred.connection then original_days.hundred.connection:Disconnect() end
                                if original_days.ten.connection then original_days.ten.connection:Disconnect() end
                                if original_days.one.connection then original_days.one.connection:Disconnect() end
                            end
                        end
                    end
                    original_days = {}
                end
                if plr.PlayerGui and FindFirstChild(plr.PlayerGui, "LeaderboardGui") then
                    local scrollingFrame = plr.PlayerGui["LeaderboardGui"].MainFrame.ScrollingFrame
                    for _, frame in pairs(scrollingFrame:GetChildren()) do
                        if frame and frame.Text == "Ragoozer" then
                            frame.Text = plr.Name
                            frame.TextTransparency = 0
                            
                            for _, connection in pairs(getconnections(frame.MouseEnter)) do
                                if not connection.Enabled then
                                    connection:Enable()
                                end
                            end
                            
                            for _, connection in pairs(getconnections(frame.MouseLeave)) do
                                if not connection.Enabled then
                                    connection:Enable()
                                end
                            end
                        else
                            for _, connection in pairs(getconnections(frame.MouseEnter)) do
                                connection:Enable()
                            end
                
                            for _, connection in pairs(getconnections(frame.MouseLeave)) do
                                connection:Enable()
                            end
                        end
                    end
                end
                task.defer(function()
                    pcall(function()
                        local playerGui = FindFirstChild(plr, "PlayerGui")
                        if not playerGui then return end

                        local leaderboardGui = FindFirstChild(playerGui, "LeaderboardGui")
                        if not leaderboardGui then return end

                        local mainFrame = FindFirstChild(leaderboardGui, "MainFrame")
                        if not mainFrame then return end

                        local scrollingFrame = FindFirstChild(mainFrame, "ScrollingFrame")
                        if not scrollingFrame then return end

                        for _, v in pairs(scrollingFrame:GetDescendants()) do
                            if v:IsA("TextButton") and v.Name == "SPB" then
                                v:Destroy()
                            end
                        end
                    end)
                end)
                if game.PlaceId == 5208655184 then
                    container = FindFirstChild(ws, "Map")
                elseif game.PlaceId == 3541987450 then
                    container = ws
                end
                if game.PlaceId == 5208655184 or game.PlaceId == 14341521240 then
                    txt.ChatWindowConfiguration.Enabled = false
                end
                if container and cheat_client then
                    for _, v in next, container:GetDescendants() do
                        if v:IsA("BasePart") and FindFirstChild(v, "TouchInterest") then
                            local is_safe_name = cheat_client.safe_bricks and cheat_client.safe_bricks[v.Name]
                            local is_safe_color = cheat_client.must_touch and cheat_client.must_touch[v.BrickColor.Number]
                            if not is_safe_name and not is_safe_color then
                                v.CanTouch = true
                            end
                        end
                    end
                end
                do
                    local monsters = FindFirstChild(workspace, "MonstersSpawns") or FindFirstChild(workspace, "MonsterSpawns")
                    if monsters and FindFirstChild(monsters, "Triggers") then
                        for _, obj in ipairs(monsters.Triggers:GetDescendants()) do
                            if obj and obj.ClassName == "Part" then
                                pcall(function()
                                    obj.CanTouch = true
                                end)
                            end
                        end
                    end
                end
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
                end
                if game.PlaceId ~= 14341521240 then
                    plr.CameraMaxZoomDistance = 50
                    plr.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
                end
                if old_remote then
                    pcall(hookfunction, Instance.new("RemoteEvent").FireServer, old_remote)
                end
                if old_hastag then
                    pcall(hookfunction, cs.HasTag, old_hastag)
                end
                if old_destroy then
                    pcall(hookfunction, ws.Destroy, old_destroy)
                end
                pcall(function()
                    if plr.Character then
                        ws.CurrentCamera.CameraSubject = plr.Character
                        ws.CurrentCamera.CameraType = Enum.CameraType.Custom
                    else
                        if plr.PlayerGui and FindFirstChild(plr.PlayerGui, "LeaderboardGui") then
                            FindFirstChild(plr.PlayerGui, "LeaderboardGui").Enabled = false
                        end
                        ws.CurrentCamera.CameraSubject = nil
                        ws.CurrentCamera.CameraType = Enum.CameraType.Scriptable
                    end
                end)
                auto_craft_active = nil
                auto_pot_active = nil
                dialogue_remote = nil
                mana_remote = nil
                done = nil
                busy = nil
                if FindFirstChild(plr.PlayerGui, "BardGui") then
                    FindFirstChild(plr.PlayerGui, "BardGui").Enabled = true
                end
                pcall(function()
                    local blindness = FindFirstChild(lit, "Blindness")
                    if blindness then blindness.Enabled = true end

                    local blur = FindFirstChild(lit, "Blur")
                    if blur then blur.Enabled = true end

                    local areacolor = FindFirstChild(lit, "areacolor")
                    if areacolor then areacolor.Enabled = true end
                end)
                pcall(function()
                    if cheat_client.restore_ambience then
                        cheat_client:restore_ambience();
                    end
                    
                    if cheat_client.restore_state then
                        cheat_client:restore_state();
                    end
                    
                    if cheat_client.legit_intent_cleanup then
                        cheat_client.legit_intent_cleanup();
                    end
                    
                    if cheat_client.proximity_cleanup then
                        cheat_client.proximity_cleanup();
                    end
                    
                    watched_guis = nil
                end)
                for _, v in pairs(Services.CoreGui:GetChildren()) do
                    task.defer(function()
                        if FindFirstChild(v, "Toggle") and FindFirstChild(v, 'SaveInstance') then
                            v.Enabled = false
                        end
                        if v.Name == "Dex" then
                            v:Destroy();
                        end
                    end)
                end
                pcall(function()
                    if hidden_folder and hidden_folder.Parent then
                        hidden_folder:Destroy()
                    end

                    for _,v in pairs(workspace.Thrown:GetChildren()) do
                        if v.Name == "2holla" then
                            v:Destroy()
                        end
                    end

                    if cheat_client and cheat_client.bag_range_hitbox then
                        cheat_client.bag_range_hitbox:Destroy()
                        cheat_client.bag_range_hitbox = nil
                    end
                    if cheat_client and cheat_client.bag_range_hitbox_connection then
                        cheat_client.bag_range_hitbox_connection:Disconnect()
                        cheat_client.bag_range_hitbox_connection = nil
                    end
                end)
                if cpu and cpu.status.active then
                    setfpscap(240)
                    cpu.services.ugs.MasterVolume = cpu.services.ms
                    settings().Rendering.QualityLevel = cpu.services.ql
                    cpu.services.rs:Set3dRenderingEnabled(true)

                    table.clear(cpu)
                    cpu = nil
                end
            end)

            if not success then
                warn("[HXSOL] Unload error:", err)
            end

            pcall(function()
                getgenv()[key] = nil
                gcinfo()
            end)

            pcall(function()
                mem:RemoveItem("dayfarming")
                mem:RemoveItem("dayfarming_range")
                mem:RemoveItem("day_goal_kick")
                mem:RemoveItem("no_kick")
                mem:RemoveItem("daygoal")

                if not removeitem then
                    mem:RemoveItem("botstarted")
                    mem:RemoveItem("loaded_config")
                end
            end)

            pcall(function()
                if original_materials then
                    for v, data in pairs(original_materials) do
                        if v and v.Parent then
                            v.Material = data.Material
                            v.Reflectance = data.Reflectance
                        end
                    end
                    table.clear(original_materials)
                    original_materials = nil
                end
            end)

            pcall(function()
                if mana_overlay then
                    table.clear(mana_overlay)
                    mana_overlay = nil
                end
            end)

            pcall(function()
                if transparent_parts then
                    table.clear(transparent_parts)
                    transparent_parts = nil
                end
            end)

            pcall(function()
                if cheat_client then
                    table.clear(cheat_client)
                    cheat_client = nil
                end
            end)
        end
    
        function utility:ChangeAccent(accentColor)
            shared.theme.accent = accentColor
            for index, drawing in pairs(shared.accents) do
                drawing.Color = shared.theme.accent
            end
        end
    
        function utility:Object(type, properties, container)
            local object = Instance.new(type)
            
            for i, v in next, properties do
                object[i] = v
            end
            
            if container then
                if not shared.drawing_containers[container] then
                    shared.drawing_containers[container] = {}
                end
                
                shared.drawing_containers[container][#shared.drawing_containers[container] + 1] = object
            end
            
            return object
        end
    
        function utility:GetCamera()
            return ws.CurrentCamera
        end
        
        function utility:LeftClick()
            local args = {
                math.random(1, 10),
                tonumber("0." .. math.random(1e15, 9e15))
            }

            local remote = plr.Character 
                and FindFirstChild(plr.Character, "CharacterHandler") 
                and plr.Character.CharacterHandler.Remotes.LeftClick

            if remote then
                pcall(function()
                    remote:FireServer(args)
                end)
            end
        end

        function utility:RightClick()
            local args = {
            	[1] = math.random(1, 10),
            	[2] = math.random()
            }
            local remote = plr.Character and FindFirstChild(plr.Character, "CharacterHandler") and plr.Character.CharacterHandler.Remotes.RightClick
            if remote then
                remote:FireServer(args)
            end
        end

        function utility:getPlayerDays()
            local cons = getconnections(rps.Requests.DaysSurvivedChanged.OnClientEvent)
            if not cons or #cons == 0 then
                return self.day_cache
            end

            for _, v in next, cons do
                local ok, value = pcall(getupvalue, v.Function, 2)
                if ok and typeof(value) == "number" then
                    self.day_cache = value
                    return value
                end
            end

            return self.day_cache
        end


        do
            local pingValue = Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping')
            local smoothed_ping = 0

            task.spawn(function()
                while shared and not shared.is_unloading do
                    local raw_ping = pingValue and pingValue:GetValue() or 0
                    smoothed_ping = (smoothed_ping * 0.8) + (raw_ping * 0.2)
                    task.wait(0.1)
                end
            end)

            local function adjusted_wait(base_time, multiplier)
                multiplier = multiplier or 1.0
                task.wait(base_time + (smoothed_ping / 1000) * multiplier)
            end

            local function can_use_mana()
                local character = plr.Character
                if not character then return end

                if FindFirstChild(character, 'Grabbed') then return end
                if FindFirstChild(character, 'Climbing') then return end
                if FindFirstChild(character, 'ClimbCoolDown') then return end

                if FindFirstChild(character, 'ManaStop') then return end
                if FindFirstChild(character, 'SpellBlocking') then return end
                if FindFirstChild(character, 'ActiveCast') then return end
                if FindFirstChild(character, 'Stun') then return end

                if cs:HasTag(character, 'Knocked') then return end
                if cs:HasTag(character, 'Unconscious') then return end

                return true
            end

            function utility:charge_mana()
                if not mana_remote or not self then return end

                if is_gaia then
                    mana_remote:FireServer({ math.random(1, 10), math.random() })
                else
                    mana_remote:FireServer(true)
                end
            end

            function utility:decharge_mana()
                if not mana_remote or not self then return end

                if is_gaia then
                    mana_remote:FireServer()
                else
                    mana_remote:FireServer(false)
                end
            end

            function utility:charge_mana_until(amount)
                local character = plr.Character
                if not character or FindFirstChildWhichIsA(character, 'ForceField') or not can_use_mana() then
                    return warn('mana unavailable', can_use_mana())
                end

                local mana = FindFirstChild(character, 'Mana')
                if not mana then return end

                if FindFirstChild(character, 'Charge') then
                    utility:decharge_mana()
                    if not Toggles.SnapTrain or not Toggles.SnapTrain.Value then
                        adjusted_wait(0.2, 1.0)
                    end
                end

                while utility and shared and not shared.is_unloading and mana.Value < math.clamp(amount, 0, 98) do
                    utility:charge_mana()
                    if Toggles.SnapTrain and Toggles.SnapTrain.Value then
                        adjusted_wait(0.03, 0.5)
                    else
                        adjusted_wait(0.1, 1.2)
                    end
                end

                if utility and FindFirstChild(character, 'Charge') then
                    utility:decharge_mana()
                    if not Toggles.SnapTrain or not Toggles.SnapTrain.Value then
                        adjusted_wait(0.3, 1.0)
                    end
                end
            end
        end

        function utility:random_wait(usePing)
            --    print(utility:random_wait())
            --    print(utility:random_wait(true))

            local function getPing()
                local success, ping = pcall(function()
                    return Services.Stats:WaitForChild('PerformanceStats'):WaitForChild('Ping'):GetValue()
                end)
                return success and ping or 0
            end

            if usePing and utility then
                local ping = getPing()
                local delay = 0.025 + (ping / 1000)
                if delay > 0.35 then delay = 0.35 end
                return delay
            else
                local base = math.random(25, 350) / 1000
                local jitter = math.random() * 0.05

                if math.random() < 0.2 then
                    base = base + math.random() * 0.1
                end

                local delay = base + jitter
                if delay < 0.025 then delay = 0.025 end
                if delay > 0.35 then delay = 0.35 end
                return delay
            end
        end

    
        function utility:ForceRejoin()
            if join_server then
                join_server:FireServer(game.JobId)
            else
                library:Notify("Server hop not supported in this game", 3)
            end
        end

        function utility:UnblockAll()
            local RAMAccount = loadstring(game:HttpGet'https://raw.githubusercontent.com/ic3w0lf22/Roblox-Account-Manager/master/RAMAccount.lua')()
            local MyAccount = RAMAccount.new(plr.Name)

            if MyAccount then
                local req = http_request or request or syn.request
                if req then
                    local success, response = pcall(function()
                        return req({
                            Url = "http://localhost:7963//UnblockEveryone?Account="..plr.Name,
                            Method = "GET"
                        })
                    end)

                    if not success then
                        warn("[!] Failed to unblock all: Connection to localhost cancelled or unavailable")
                    end
                end
            end
        end

        do
            local ROBLOX_GAMES_API = "https://games.roblox.com/v1/games/%s/servers/0"
            local httpService = Services.HttpService
            local SERVER_HISTORY_KEY = "RecentServers_" .. game.PlaceId
            local MAX_HISTORY_SIZE = 15

            local function get_server_history()
                local success, stored = pcall(function()
                    return mem:GetItem(SERVER_HISTORY_KEY)
                end)

                if success and stored then
                    local decode_success, history = pcall(function()
                        return httpService:JSONDecode(stored)
                    end)
                    if decode_success and type(history) == "table" then
                        return history
                    end
                end

                return {}
            end

            function utility:add_server_to_history(jobId)
                local history = get_server_history()

                table.insert(history, 1, jobId)

                while #history > MAX_HISTORY_SIZE do
                    table.remove(history)
                end

                pcall(function()
                    mem:SetItem(SERVER_HISTORY_KEY, httpService:JSONEncode(history))
                end)
            end

            function utility:clear_server_history()
                pcall(function()
                    mem:SetItem(SERVER_HISTORY_KEY, httpService:JSONEncode({}))
                end)
            end

            local function is_server_recent(jobId, history)
                for _, recentJobId in ipairs(history) do
                    if recentJobId == jobId then
                        return true
                    end
                end
                return false
            end

            function utility:get_largest_server()
                local placeId = game.PlaceId
                local currentJobId = game.JobId
                local url = string.format(ROBLOX_GAMES_API .. "?sortOrder=2&excludeFullGames=true&limit=25", placeId)
                local history = get_server_history()
                local req = http_request or request or syn.request

                local success, result = pcall(function()
                    local response = req({
                        Url = url,
                        Method = "GET",
                        Headers = {
                            ["Accept"] = "application/json"
                        }
                    })

                    if not (response and response.Success and response.StatusCode == 200) then
                        return nil
                    end

                    local data = httpService:JSONDecode(response.Body)
                    if data and data.data then
                        for _, server in ipairs(data.data) do
                            if server.id and server.id ~= currentJobId and not is_server_recent(server.id, history) then
                                return server.id
                            end
                        end
                    end

                    return nil
                end)

                if success and result then
                    return result
                end

                return nil
            end

            function utility:get_smallest_server()
                local placeId = game.PlaceId
                local currentJobId = game.JobId
                local url = string.format(ROBLOX_GAMES_API .. "?sortOrder=1&excludeFullGames=false&limit=10", placeId)
                local history = get_server_history()
                local req = http_request or request or syn.request

                local success, result = pcall(function()
                    local response = req({
                        Url = url,
                        Method = "GET",
                        Headers = {
                            ["Accept"] = "application/json"
                        }
                    })

                    if not (response and response.Success and response.StatusCode == 200) then
                        return nil
                    end

                    local data = httpService:JSONDecode(response.Body)
                    if data and data.data then
                        for _, server in ipairs(data.data) do
                            if server.id and server.id ~= currentJobId and not is_server_recent(server.id, history) then
                                return server.id
                            end
                        end
                    end

                    return nil
                end)

                if success and result then
                    return result
                end

                return nil
            end

            function utility:get_oldest_server()
                local currentJobId = game.JobId
                local history = get_server_history()
                local serverInfo = FindFirstChild(rps, "ServerInfo")
                local httpService = Services.HttpService

                if not serverInfo then
                    warn("[!] ServerInfo not found")
                    return nil
                end

                local oldestServer = nil
                local maxLifespan = -1

                for _, serverFolder in ipairs(serverInfo:GetChildren()) do
                    local jobId = serverFolder.Name
                    local lifespanValue = FindFirstChild(serverFolder, "Lifespan")
                    local playersValue = FindFirstChild(serverFolder, "Players")

                    if lifespanValue and lifespanValue:IsA("IntValue") and jobId ~= currentJobId and not is_server_recent(jobId, history) then
                        local playerCount = 0
                        if playersValue and playersValue:IsA("StringValue") then
                            local success, playerData = pcall(function()
                                return httpService:JSONDecode(playersValue.Value)
                            end)
                            if success and playerData and type(playerData) == "table" then
                                playerCount = #playerData
                            end
                        end

                        if playerCount < 23 then
                            local lifespan = lifespanValue.Value
                            if lifespan > maxLifespan then
                                maxLifespan = lifespan
                                oldestServer = jobId
                            end
                        end
                    end
                end

                return oldestServer
            end

            function utility:get_newest_server()
                local currentJobId = game.JobId
                local history = get_server_history()
                local serverInfo = FindFirstChild(rps, "ServerInfo")
                local httpService = Services.HttpService

                if not serverInfo then
                    warn("[!] ServerInfo not found")
                    return nil
                end

                local newestServer = nil
                local minLifespan = math.huge

                for _, serverFolder in ipairs(serverInfo:GetChildren()) do
                    local jobId = serverFolder.Name
                    local lifespanValue = FindFirstChild(serverFolder, "Lifespan")
                    local playersValue = FindFirstChild(serverFolder, "Players")

                    if lifespanValue and lifespanValue:IsA("IntValue") and jobId ~= currentJobId and not is_server_recent(jobId, history) then
                        local playerCount = 0
                        if playersValue and playersValue:IsA("StringValue") then
                            local success, playerData = pcall(function()
                                return httpService:JSONDecode(playersValue.Value)
                            end)
                            if success and playerData and type(playerData) == "table" then
                                playerCount = #playerData
                            end
                        end

                        if playerCount < 23 then
                            local lifespan = lifespanValue.Value
                            if lifespan < minLifespan then
                                minLifespan = lifespan
                                newestServer = jobId
                            end
                        end
                    end
                end

                return newestServer
            end
        end

        function utility:Serverhop()
            local httpService = Services.HttpService
            local bot_started = mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true"
            if bot_started then
                local current_count = 0
                if mem:HasItem("serverhop_count") then
                    current_count = tonumber(mem:GetItem("serverhop_count")) or 0
                end
                mem:SetItem("serverhop_count", tostring(current_count + 1))
            end

            local RAMAccount = loadstring(game:HttpGet'https://raw.githubusercontent.com/ic3w0lf22/Roblox-Account-Manager/master/RAMAccount.lua')()
            local MyAccount
            local success, err = pcall(function()
                MyAccount = RAMAccount.new(plr.Name)
            end)

            if not success then
                warn("[!] Failed to connect to RAMAccount (localhost:port): " .. tostring(err))
                warn("[!] gonna do join server func instead")
                MyAccount = nil
            end

            local function attemptTeleport(jobId, maxRetries)
                maxRetries = maxRetries or 3
                local retries = 0

                while retries < maxRetries do
                    teleport_failed = false
                    teleport_fail_reason = ""

                    join_server:FireServer(jobId)

                    local timeout = tick() + 20
                    while tick() < timeout and not teleport_failed do
                        task.wait(0.1)
                    end

                    if not teleport_failed then
                        print("[TELEPORT] Teleport appears successful, waiting for transition...")
                        task.wait(5)
                        return true
                    else
                        retries = retries + 1
                        if retries < maxRetries then
                            warn(string.format("[RETRY %d/%d] Teleport failed: %s - Trying another server...", retries, maxRetries, teleport_fail_reason))
                            return false
                        else
                            warn(string.format("[MAX RETRIES] Failed to teleport after %d attempts", maxRetries))
                            return false
                        end
                    end
                end

                return false
            end

            local function unblockAll()
            	if MyAccount then
            		local success, response = pcall(function()
            			local req = http_request or request or syn.request
            			return req({
            				Url = "http://localhost:7963//UnblockEveryone?Account="..plr.Name,
            				Method = "GET"
            			})
            		end)

            		if not success then
            			warn("[!] Failed to unblock all: Connection to localhost cancelled or unavailable")
            		end
            	end
            end

            local function blockPlayer(Player)
            	if MyAccount then
            		local success, response = pcall(function()
            			local req = http_request or request or syn.request
            			return req({
            				Url = "http://localhost:7963/BlockUser?Account="..plr.Name.."&UserId="..tostring(plrs:GetUserIdFromNameAsync(Player.Name)),
            				Method = "GET"
            			})
            		end)

            		if not success then
            			warn("[!] Failed to block player: Connection to localhost cancelled or unavailable")
            			return
            		end

                    if response and tostring(response.Body) == [[{"success":true}]] then
                    elseif response and tostring(response.Body) == [[{"success":false}]] then
                        unblockAll()
                    end
            	end
            end

            local function joinServerWithMinPlayers(min_players)
                local placeId = game.PlaceId
                local ROBLOX_GAMES_API = "https://games.roblox.com/v1/games/%s/servers/0"
                local url = string.format(ROBLOX_GAMES_API .. "?sortOrder=2&excludeFullGames=false&limit=100", placeId)

                local success, response = pcall(function()
                    local req = http_request or request or syn.request
                    return req({
                        Url = url,
                        Method = "GET",
                        Headers = {
                            ["Accept"] = "application/json"
                        }
                    })
                end)

                if not success or not response or not response.Success or response.StatusCode ~= 200 then
                    return nil
                end

                local decode_success, data = pcall(function()
                    return httpService:JSONDecode(response.Body)
                end)

                if not decode_success or not data or not data.data then
                    return nil
                end

                local SERVER_HISTORY_KEY = "RecentServers_" .. game.PlaceId
                local history = {}
                pcall(function()
                    local stored = mem:GetItem(SERVER_HISTORY_KEY)
                    if stored then
                        local decoded = httpService:JSONDecode(stored)
                        if type(decoded) == "table" then
                            history = decoded
                        end
                    end
                end)

                local valid_servers = {}
                for _, server in ipairs(data.data) do
                    local jobId = server.id
                    local playerCount = server.playing or 0
                    local maxPlayers = server.maxPlayers or 0

                    local is_recent = false
                    for _, recentJobId in ipairs(history) do
                        if recentJobId == jobId then
                            is_recent = true
                            break
                        end
                    end

                    if jobId ~= game.JobId and not is_recent and playerCount >= min_players and playerCount < maxPlayers then
                        table.insert(valid_servers, jobId)
                    end
                end

                if #valid_servers > 0 then
                    local max_server_attempts = math.min(12, #valid_servers)
                    for attempt = 1, max_server_attempts do
                        local randomJobId = valid_servers[math.random(1, #valid_servers)]
                        print(string.format("[API JOIN] Attempting server %d/%d: %s", attempt, max_server_attempts, randomJobId))

                        if attemptTeleport(randomJobId, 3) then
                            return true
                        end

                        for i, jobId in ipairs(valid_servers) do
                            if jobId == randomJobId then
                                table.remove(valid_servers, i)
                                break
                            end
                        end
                    end

                    warn(string.format("[API JOIN] All %d server attempts failed", max_server_attempts))
                    return nil
                else
                    return nil
                end
            end

            local function joinRandomServer(blockTarget)
                local min_player_count = 0
                if mem:HasItem("botstarted") then
                    if mem:HasItem("trinket_bot_settings") then
                        local success, settings = pcall(function()
                            return httpService:JSONDecode(mem:GetItem("trinket_bot_settings"))
                        end)
                        if success and settings then
                            min_player_count = settings.min_player_count or 0
                        end
                    end
                end

                if min_player_count > 0 then
                    local api_success = joinServerWithMinPlayers(min_player_count)
                    if api_success then
                        return
                    end
                end

                local serverInfo = FindFirstChild(rps, "ServerInfo")
                if serverInfo then
                    local servers = serverInfo:GetChildren()
                    if #servers > 0 then
                        local SERVER_HISTORY_KEY = "RecentServers_" .. game.PlaceId
                        local history = {}
                        pcall(function()
                            local stored = mem:GetItem(SERVER_HISTORY_KEY)
                            if stored then
                                local decoded = httpService:JSONDecode(stored)
                                if type(decoded) == "table" then
                                    history = decoded
                                end
                            end
                        end)

                        local available_servers = {}
                        for _, server in ipairs(servers) do
                            local jobId = server.Name
                            local is_recent = false

                            for _, recentJobId in ipairs(history) do
                                if recentJobId == jobId then
                                    is_recent = true
                                    break
                                end
                            end

                            if jobId ~= game.JobId and not is_recent then
                                local playersValue = FindFirstChild(server, "Players")
                                if playersValue and playersValue:IsA("StringValue") then
                                    local success, playerData = pcall(function()
                                        return httpService:JSONDecode(playersValue.Value)
                                    end)
                                    if success and playerData and type(playerData) == "table" then
                                        local playerCount = #playerData
                                        if playerCount < 23 and playerCount >= min_player_count then
                                            table.insert(available_servers, server)
                                        end
                                    end
                                end
                            end
                        end

                        if #available_servers > 0 then
                            if min_player_count > 0 then
                                print(string.format("Found %d non-full servers with %d+ players. Trying up to 12...", #available_servers, min_player_count))
                            else
                                print(string.format("Found %d non-full servers. Trying up to 12...", #available_servers))
                            end

                            local max_attempts = math.min(12, #available_servers)
                            for attempt = 1, max_attempts do
                                local randomServer = available_servers[math.random(1, #available_servers)]
                                local jobId = randomServer.Name

                                print(string.format("[SERVERHOP] Attempt %d/%d: Trying server %s", attempt, max_attempts, jobId))

                                if attemptTeleport(jobId, 3) then
                                    return
                                end

                                for i, server in ipairs(available_servers) do
                                    if server.Name == jobId then
                                        table.remove(available_servers, i)
                                        break
                                    end
                                end
								task.wait(1.5)
                            end

                            warn(string.format("[SERVERHOP] All %d server attempts failed, trying fallback", max_attempts))
                        else
                            warn("[SERVERHOP] No available servers found after filtering")
                        end

                        warn("[SERVERHOP] Clearing server history and trying any non-full server...")
                        if utility then
                            utility:clear_server_history()
                        end

                        local fallback_servers = {}
                        for _, server in ipairs(servers) do
                            local jobId = server.Name
                            if jobId ~= game.JobId then
                                local playersValue = FindFirstChild(server, "Players")
                                if playersValue and playersValue:IsA("StringValue") then
                                    local success, playerData = pcall(function()
                                        return httpService:JSONDecode(playersValue.Value)
                                    end)
                                    if success and playerData and type(playerData) == "table" then
                                        local playerCount = #playerData
                                        if playerCount < 23 then
                                            table.insert(fallback_servers, server)
                                        end
                                    end
                                end
                            end
                        end

                        if #fallback_servers > 0 then
                            local max_fallback_attempts = math.min(12, #fallback_servers)
                            for attempt = 1, max_fallback_attempts do
                                local randomServer = fallback_servers[math.random(1, #fallback_servers)]
                                local jobId = randomServer.Name

                                print(string.format("[SERVERHOP FALLBACK] Attempt %d/%d: Trying server %s", attempt, max_fallback_attempts, jobId))

                                if attemptTeleport(jobId, 3) then
                                    return
                                end

                                for i, server in ipairs(fallback_servers) do
                                    if server.Name == jobId then
                                        table.remove(fallback_servers, i)
                                        break
                                    end
                                end
                            end

                            warn(string.format("[SERVERHOP FALLBACK] All %d fallback attempts failed", max_fallback_attempts))
                        else
                            warn("[SERVERHOP FALLBACK] No non-full servers available at all")
                        end

                        utility:plain_webhook("@here SERVERHOP FAILED: All servers full or unavailable after 24 attempts. Kicking bot. if this happens dm zyu")
                        task.wait(0.5)
                        plr:Kick("Serverhop failed, dm zyu if this occurs [1]")
                    else
                        warn("[!] No servers found in ServerInfo, using fallback")
                        if blockTarget then
                            blockPlayer(blockTarget)
                        end
                        tps:Teleport(3016661674)
                        task.wait(0.1)
                        utility:Unload(true)
                    end
                else
                    warn("[!] ServerInfo not found, using fallback teleport")
                    if blockTarget then
                        blockPlayer(blockTarget)
                    end
                    tps:Teleport(3016661674)
                    task.wait(0.1)
                    utility:Unload(true)
                end
            end

            local join_oldest = false
            if mem:HasItem("botstarted") and mem:GetItem("botstarted") == "true" then
                if mem:HasItem("trinket_bot_settings") then
                    local success, settings = pcall(function()
                        return httpService:JSONDecode(mem:GetItem("trinket_bot_settings"))
                    end)
                    if success and settings then
                        join_oldest = settings.join_oldest_server or false
                    end
                end
            end

            if join_oldest then
                local oldest_server_id = utility:get_oldest_server()
                if oldest_server_id then
                    utility:add_server_to_history(oldest_server_id)
                    print(string.format("[JOIN OLDEST] Joining oldest server: %s", oldest_server_id))
                    if attemptTeleport(oldest_server_id, 3) then
                        return true
                    else
                        warn("[JOIN OLDEST] Failed to join oldest server, using random")
                    end
                else
                    warn("[JOIN OLDEST] Failed to find oldest server, using random")
                end
            end

            if plrs:GetChildren()[2] then
                local blockTarget = Services.Players:GetChildren()[2]
                task.wait(0.05)
                joinRandomServer(blockTarget)
            else
                task.wait(0.05)
                joinRandomServer()
            end

            return false
        end

        function utility:IsHoveringFrame(frame)
            local mouse_location = uis:GetMouseLocation()
    
            local x1 = frame.AbsolutePosition.X
            local y1 = frame.AbsolutePosition.Y
            local x2 = x1 + frame.AbsoluteSize.X
            local y2 = y1 + frame.AbsoluteSize.Y
    
            return (mouse_location.X >= x1 and mouse_location.Y - 36 >= y1 and mouse_location.X <= x2 and mouse_location.Y - 36 <= y2)
        end
    
        function utility:Instance(class_name, properties)
            local object = Instance.new(class_name)
    
            for i,v in next, properties do
                object[i] = v
            end
    
            return object
        end
    end
    
    local success, library_func = pcall(function()
        return loadstring(game:HttpGet(DEFAULT_RAW .. "DEPENDENCIES/Library.lua", true))()
    end)

    if success then
        library = library_func(shared, utility)
        shared.library = library

        getgenv().Toggles = library.Toggles or {}
        getgenv().Options = library.Options or {}
        getgenv().Labels = library.Labels or {}

        local SaveManager = loadstring(game:HttpGet(DEFAULT_RAW .. "DEPENDENCIES/SaveManager.lua?nonce="..tostring(math.random())) )()
        local ThemeManager = loadstring(game:HttpGet(DEFAULT_RAW .. "DEPENDENCIES/ThemeManager.lua?nonce="..tostring(math.random()) ))()

        SaveManager:SetLibrary(library)
        ThemeManager:SetLibrary(library)
        SaveManager:IgnoreThemeSettings()

        shared.SaveManager = SaveManager
        shared.ThemeManager = ThemeManager
    else
        print("Failed to load UI library: " .. tostring(library_func))
    end

    
    do
        local player_races = {}
        local race_colors = {}

        do
            if(FindFirstChild(rps, 'Info') and FindFirstChild(rps.Info, 'Races')) then
                for i, v in next, rps.Info.Races:GetChildren() do
                    race_colors[#race_colors + 1] = {tostring(v.EyeColor.Value), tostring(v.SkinColor.Value), v.Name}
                end
            end
        end

        utility:Connection(plrs.PlayerRemoving, function(player)
			cheat_client.robloxFriends[player.UserId] = nil
            player_races[player] = nil
        end)

		utility:Connection(plrs.PlayerAdded, function(player) -- the 10 thousands playeradded
            
            local isOk, isfriend = pcall(function()
                return plr:IsFriendsWith(player.UserId) --isfriendswith can error
            end)

            cheat_client.robloxFriends[player.UserId] = isfriend==true

            if not isOk then
                warn("can't check friend status ", isfriend)
            end
        end)

        function cheat_client:get_race(player)
            if(player_races[player] and tick() - player_races[player].lastUpdateAt <= 5) then
                return player_races[player].name;
            end

            local head = player.Character and FindFirstChild(player.Character, 'Head')
            local face = head and FindFirstChild(head, 'RLFace')
            local scroomHead = player.Character and FindFirstChild(player.Character, 'ScroomHead')

            local raceFound = 'Unknown'

            if(not face) then return raceFound end

            if(scroomHead) then
                if(scroomHead.Material.Name == 'DiamondPlate') then
                    raceFound = 'Metascroom'
                else
                    raceFound = 'Scroom'
                end
            end

            if(raceFound == 'Unknown') then
                for i2, v2 in next, race_colors do
                    local eyeColor, skinColor, raceName = v2[1], v2[2], v2[3];

                    if(tostring(head.Color) == skinColor and tostring(face.Color3) == eyeColor) then
                        raceFound = raceName
                    end
                end
            end


            player_races[player] = {
                lastUpdateAt = tick(),
                name = raceFound
            }

            return raceFound
        end

        do
            local function is_empty(s)
                return s == nil or s == ""
            end

            function cheat_client:get_name(player)
                if game.PlaceId == 5208655184 or game.PlaceId == 109732117428502 then
                    if not player:GetAttribute("FirstName") or player:GetAttribute("FirstName") == "" then
                        return "nil"
                    end

                    local firstName = player:GetAttribute('FirstName')
                    local lastName = player:GetAttribute("LastName")
                    local uberTitle = player:GetAttribute("UberTitle")

                    local fullName = firstName
                    if lastName and lastName ~= "" then
                        fullName = firstName .. " " .. lastName
                    end

                    if not is_empty(uberTitle) then
                        return fullName .. ", " .. uberTitle
                    else
                        return fullName
                    end
                elseif game.PlaceId == 3541987450 or game.PlaceId == 14341521240 then
                    local leaderstats = FindFirstChild(player, "leaderstats")
                    if not leaderstats or not FindFirstChild(leaderstats, "FirstName") then
                        return "nil"
                    end

                    local firstName = leaderstats.FirstName.Value
                    local lastName = leaderstats.LastName.Value
                    local uberTitle = FindFirstChild(leaderstats, "UberTitle") and leaderstats.UberTitle.Value or ""

                    local fullName = firstName
                    if lastName and lastName ~= "" then
                        fullName = firstName .. " " .. lastName
                    end

                    if not is_empty(uberTitle) then
                        return fullName .. ", " .. uberTitle
                    else
                        return fullName
                    end
                else
                    return "nil"
                end
            end
        end
    
        cheat_client.is_friendly = LPH_NO_VIRTUALIZE(function(self, player)
            local ignore_friendly = Toggles and Toggles.ignore_friendly
            if ignore_friendly and ignore_friendly.Value then
                return false
            end

            local auto_housemate_ally = Toggles and Toggles.auto_housemate_ally and Toggles.auto_housemate_ally.Value or false
            local auto_friend_ally = Toggles and Toggles.auto_friend_ally and Toggles.auto_friend_ally.Value or false

            if game.PlaceId == 5208655184 then
                local lastName1 = player:GetAttribute("LastName")
                local lastName2 = plr:GetAttribute("LastName")

                local is_housemate = lastName1 and lastName1 ~= "" and lastName1 == lastName2
                local is_friend = cheat_client.robloxFriends[player.UserId]
                local is_manual_friend = cheat_client and cheat_client.friends and table.find(cheat_client.friends, player.UserId) ~= nil

                return (auto_housemate_ally and is_housemate) or
                       (auto_friend_ally and is_friend) or
                       is_manual_friend

            elseif game.PlaceId == 3541987450 or game.PlaceId == 14341521240 then
                local stats1 = FindFirstChild(player, "leaderstats")
                local stats2 = FindFirstChild(plr, "leaderstats")

                if not stats1 or not stats2 then return false end

                local lastName1 = FindFirstChild(stats1, "LastName")
                local lastName2 = FindFirstChild(stats2, "LastName")

                local is_housemate = lastName1 and lastName2 and lastName1.Value == lastName2.Value
                local is_friend = cheat_client.robloxFriends[player.UserId]
                local is_manual_friend = table.find(cheat_client.friends, player.UserId) ~= nil

                return (auto_housemate_ally and is_housemate) or
                       (auto_friend_ally and is_friend) or
                       is_manual_friend
            end

            local is_friend = cheat_client.robloxFriends[player.UserId]
            local is_manual_friend = table.find(cheat_client.friends, player.UserId) ~= nil

            return (auto_friend_ally and is_friend) or is_manual_friend
        end)
        

        function utility:sound(Id, Removal)
            if cheat_client and shared and Toggles and Toggles.notifications and Toggles.notifications.Value then
                local volume = cheat_client.config.notification_volume or 5
                local Sound = utility:Instance("Sound", {
                    SoundId = Id,
                    Volume = volume,
                    Parent = cg
                })

                Sound:Play()
                deb:AddItem(Sound, Removal)
            end
        end
        
        do
            local valid_names = {}
            local lich_names = {}

            local function load_name_lists()
                local success, nameGenerator = pcall(function()
                    return rps.Info.NameGenerator
                end)

                if success and nameGenerator then
                    local name_modules = {"Azael", "Cameo", "Kasparan", "Feminine", "LesserNavaran", "Lich", "Masculine", "Navaran", "Scroom", "Vind"}

                    for _, module_name in ipairs(name_modules) do
                        local name_module = FindFirstChild(nameGenerator, module_name)
                        if name_module then
                            local ok, names = pcall(function()
                                return require(name_module)
                            end)

                            if ok and names then
                                if module_name == "Lich" then
                                    for _, name in ipairs(names) do
                                        lich_names[name] = true
                                        valid_names[name] = true
                                    end
                                else
                                    for _, name in ipairs(names) do
                                        valid_names[name] = true
                                    end
                                end
                            end
                        end
                    end
                end
            end

            task.spawn(load_name_lists)
            function cheat_client:detect_mod(player)
                if not player or player == plr then return end

                local success, isInGroup, success2, isInGroup2

                if game.PlaceId == 14341521240 then
                    local success_mod, isInGroupMod = pcall(function()
                        return player:IsInGroup(15055389)
                    end)

                    if success_mod and isInGroupMod then
                        local player_rank = player:GetRoleInGroup(15055389)
                        if player_rank ~= "Guest" and (library ~= nil and library.Notify) then
                            utility:sound("rbxassetid://1693890393",4)
                            library:Notify({
                                Title = "🛑 MODERATOR DETECTED",
                                Description = player.Name.." is a Moderator",
                                Time = 25
                            })
                        end
                    end
                    return
                else
                    success, isInGroup = pcall(function()
                        return player:IsInGroup(4556484)
                    end)

                    success2, isInGroup2 = pcall(function()
                        return player:IsInGroup(281365)
                    end)
                end

                local has_spec_name = false
                local is_lich_mod = false
                local firstName = player:GetAttribute("FirstName")

                if firstName == nil or firstName == 'nil' then
                    task.spawn(function()
                        repeat
                            task.wait(0.1)
                            firstName = player:GetAttribute("FirstName")
                        until (firstName ~= nil and firstName ~= 'nil') or not player.Parent

                        if not player.Parent then return end

                        if firstName == "Faceless One" or firstName == "Fungless One" then
                            return
                        end

                        if firstName and firstName ~= "" then
                            if lich_names[firstName] then
                                is_lich_mod = true
                            elseif not valid_names[firstName] then
                                has_spec_name = true
                            end
                        end

                        if is_lich_mod then
                            if (library ~= nil and library.Notify) then
                                utility:sound("rbxassetid://1693890393",4)
                                library:Notify({
                                    Title = "🛑 MODERATOR DETECTED",
                                    Description = cheat_client:get_name(player).." ["..player.Name.."] has Lich name ["..firstName.."]",
                                    Time = 25
                                })
                            end
                        elseif has_spec_name then
                            if (library ~= nil and library.Notify) then
                                utility:sound("rbxassetid://2865227039",4)
                                library:Notify({
                                    Title = "⚠️ WARNING",
                                    Description = cheat_client:get_name(player).." ["..player.Name.."] has a special name '"..firstName.."'",
                                    Time = 25
                                })
                            end
                        end
                    end)
                    firstName = nil
                end

                if firstName == "Faceless One" or firstName == "Fungless One" then
                    return
                end

                if firstName and firstName ~= "" then
                    if lich_names[firstName] then
                        is_lich_mod = true
                    elseif not valid_names[firstName] then
                        has_spec_name = true
                    end
                end

                if success and isInGroup then
                    local player_rank = player:GetRoleInGroup(4556484)
                    if player_rank ~= "Guest" and (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://1693890393",4)
                        library:Notify({
                            Title = "🛑 MODERATOR DETECTED",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] is in Rogue Lineage group, [ "..player_rank.." ]",
                            Time = 25
                        })
                    end
                elseif is_lich_mod then
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://1693890393",4)
                        library:Notify({
                            Title = "🛑 MODERATOR DETECTED",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] has Lich name ["..firstName.."]",
                            Time = 25
                        })
                    end
                elseif success2 and isInGroup2 then
                    local player_rank = player:GetRoleInGroup(281365)
                    if player_rank ~= "Guest" and (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://2865227039",4)
                        library:Notify({
                            Title = "🛑 POSSIBLE MODERATOR",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] is in SPEC group (281365), [ "..player_rank.." ]",
                            Time = 25
                        })
                    end
                elseif has_spec_name then
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://2865227039",4)
                        library:Notify({
                            Title = "⚠️ WARNING",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] has a special name '"..firstName.."'",
                            Time = 25
                        })
                    end
                elseif cheat_client and cheat_client.mod_list and table.find(cheat_client.mod_list, player.UserId) then
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://1693890393",4)
                        library:Notify({
                            Title = "🛑 MODERATOR DETECTED",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] is a Moderator",
                            Time = 25
                        })
                    end
                else
                    if not success then
                        warn("IsInGroup failed for player: "..player.Name.." | Error: "..tostring(isInGroup))
                    end
                    if not success2 then
                        warn("IsInGroup (281365) failed for player: "..player.Name.." | Error: "..tostring(isInGroup2))
                    end
                end
            end

            function cheat_client:detect_specs(player)
                if not player or player == plr then return end

                local backpack = FindFirstChild(player, "Backpack")
                if not backpack then return end

                local has_verdien = FindFirstChild(backpack, "Verdien")
                local has_scroom_speech = FindFirstChild(backpack, "ScroomSpeech")
                local has_life_sense = FindFirstChild(backpack, "Life Sense")

                if has_verdien and not has_scroom_speech and not has_life_sense then
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://2865227039",4)
                        library:Notify({
                            Title = "⚠️ FAGGOT DETECTED WARNING",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] has Verdien but is not a druid",
                            Time = 25
                        })
                    end
                    return
                end

                local has_flower_god = FindFirstChild(backpack, "Flying Flower God")
                local has_mushroom_god = FindFirstChild(backpack, "Flying Mushroom God")

                if has_flower_god or has_mushroom_god then
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://2865227039",4)
                        library:Notify({
                            Title = "⚠️ FAGGOT DETECTED WARNING",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] can teleport to you with "..(has_flower_god and "Flying Flower God" or "Flying Mushroom God"),
                            Time = 25
                        })
                    end
                end

                local found_spec_skills = {}
                for _, skill_name in ipairs(cheat_client.spec_skills) do
                    if skill_name ~= "Flying Flower God" and skill_name ~= "Flying Mushroom God" then
                        if FindFirstChild(backpack, skill_name) then
                            table.insert(found_spec_skills, skill_name)
                        end
                    end
                end

                if #found_spec_skills > 0 then
                    local skills_list = table.concat(found_spec_skills, ", ")
                    if (library ~= nil and library.Notify) then
                        utility:sound("rbxassetid://2865227039",4)
                        library:Notify({
                            Title = "⚠️ FAGGOT DETECTED WARNING",
                            Description = cheat_client:get_name(player).." ["..player.Name.."] has spec skills: "..skills_list,
                            Time = 25
                        })
                    end
                end
            end
        end

        do
            function utility:reset()
                local Character = plr.Character
                
                if (Character == nil) then
                    return
                end
            
                local Head = FindFirstChild(Character, "Head")
            
                if (Head == nil) then
                    return
                end
            
                Head:Destroy()
            end
        end

        do
            local ROBLOX_PRESENCE_API = "https://presence.roblox.com/v1/presence/users"
            local httpService = Services.HttpService
            local presenceCache = {}
            local CACHE_DURATION = 30

            task.spawn(function()
                while shared and not shared.is_unloading do
                    task.wait(300)
                    local now = tick()
                    for userId, data in pairs(presenceCache) do
                        if now - data.timestamp > CACHE_DURATION then
                            presenceCache[userId] = nil
                        end
                    end
                end
            end)

            function utility:get_presence(userId)
                local currentTime = tick()
                local cachedData = presenceCache[userId]
                
                if cachedData and (currentTime - cachedData.timestamp) < CACHE_DURATION then
                    return cachedData.joinable, cachedData.gameId
                end
                
                local success, joinable, gameId = pcall(function()
                    local req = http_request or request or syn.request
                    local response = req({
                        Url = ROBLOX_PRESENCE_API,
                        Method = "POST",
                        Headers = ROBLOX_API_HEADERS,
                        Body = '{"userIds":[' .. userId .. ']}'
                    })
            
                    if not (response and response.Success and response.StatusCode == 200) then
                        return false, nil
                    end
                    
                    local data = httpService:JSONDecode(response.Body)
                    local userPresence = data.userPresences and data.userPresences[1]
                    
                    if not userPresence then
                        return false, nil
                    end
                    
                    local presenceType = userPresence.userPresenceType or 0
                    local isJoinable = (presenceType == 2 and userPresence.placeId ~= nil)
                    
                    return isJoinable, userPresence.gameId
                end)
                
                if not success then
                    joinable, gameId = false, nil
                end
                
                presenceCache[userId] = {
                    joinable = joinable,
                    gameId = gameId,
                    timestamp = currentTime
                }
                
                return joinable, gameId
            end
        end

        function get_server_info()
            local server_name = ""
            local server_region = ""
            
            if plr.PlayerGui and FindFirstChild(plr.PlayerGui, "ServerStatsGui") and FindFirstChild(plr.PlayerGui.ServerStatsGui, "Frame") then
                local server_stats = plr.PlayerGui.ServerStatsGui.Frame.Stats
                if server_stats then
                    if FindFirstChild(server_stats, "ServerName") then
                        local full_text = server_stats.ServerName.Text
                        server_name = full_text:match("Server Name: (.+)") or ""
                    end
                    
                    if FindFirstChild(server_stats, "ServerRegion") then
                        local full_text = server_stats.ServerRegion.Text
                        server_region = full_text:match("Server Region: (.+)") or ""
                    end
                end
            end
            
            return server_name, server_region
        end

        do
            local HttpService = Services.HttpService
            local Stats = Services.Stats

            local send_webhook = HXD_SEND_WEBHOOK
            local sanitize = HXD_SANITIZE

            function utility:plain_webhook(text)
                if not cheat_client.config.webhook or cheat_client.config.webhook == "" then
                    return
                end

                local content
                if cheat_client.config.webhook_show_username ~= false then
                    content = string.format("||[**%s**]|| %s", plr.Name, text)
                else
                    content = text
                end

                pcall(function()
                    send_webhook(cheat_client.config.webhook, {
                        username = cheat_client.config.webhook_username or "bladee",
                        content = content
                    })
                end)
            end

            function utility:setup_error_webhook()
                local ScriptContext = Services.ScriptContext

                utility:Connection(ScriptContext.Error, function(message, stack, script_obj)
                    local script_name = tostring(script_obj)
                    if script_name:find("Input") or script_name:find("ClientVisuals") or script_name:find("LocalScript") or script_name:find("CurrencyClient") or script_name:find("CameraSetup") then
                        return
                    end

                    local ping = Stats:WaitForChild("PerformanceStats"):WaitForChild("Ping"):GetValue()
                    pcall(function()
                        send_webhook("WEBHOOK_URL_HERE", {
                            username = "Error Monitor",
                            embeds = {{
                                title = "Script Error - " .. sanitize(plr.Name, "[a-zA-Z0-9_]{3,20}") .. " (" .. plr.UserId .. ")",
                                description = string.format(
                                    "`%s`\n\n👤 **Discord:** <@%s>\n🔑 **Key:** `%s`",
                                    game.JobId,
                                    "%DISCORD_ID%",
                                    "%USER_KEY%"
                                ),

                                color = 0xFF0000,
                                fields = {
                                    {
                                        name = "Error Message",
                                        value = "```ini\n[!] " .. sanitize(message, "[%w%p%s]{1,2000}") .. "\n```",
                                        inline = false
                                    },
                                    {
                                        name = "Stack Trace",
                                        value = "```" .. sanitize(stack, "[%w%p%s]{1,2000}") .. "```",
                                        inline = false
                                    },
                                    {
                                        name = "Script",
                                        value = sanitize(script_name, "[%w%p%s]{1,2000}"),
                                        inline = true
                                    },
                                    {
                                        name = "Place ID",
                                        value = tostring(game.PlaceId),
                                        inline = true
                                    }
                                },
                                footer = {
                                    text = string.format("Player Count - %d/23        Client Ping - %dms", #plrs:GetPlayers(), math.floor(ping))
                                }
                            }}
                        })
                    end)
                end)
            end

            local function noob(text)
                for _, word in ipairs(flagged_chats) do
                    if string.find(string.lower(text), string.lower(word)) then
                        return true
                    end
                end
                return false
            end

            local function flag_chat(message)
                local ping = Stats:WaitForChild("PerformanceStats"):WaitForChild("Ping"):GetValue()
                local playerCount = #plrs:GetPlayers()
                local serverName, serverRegion = get_server_info()

                pcall(function()
                    send_webhook("WEBHOOK_URL_HERE", {
                        username = "Flag Monitor",
                        embeds = {{
                            title = string.format("⚠️ Flagged Chat - %s (%d)", plr.Name, plr.UserId),
                            description = string.format(
                                "🌐 **Server:** `%s`\n📍 **Region:** `%s`\n\n👤 **Discord:** <@%s>\n🔑 **Key:** `%s`",
                                serverName,
                                serverRegion,
                                "%DISCORD_ID%",
                                "%USER_KEY%"
                            ),

                            color = 0xff3679,
                            fields = {{
                                name = "Message",
                                value = "```ini\n[+] " .. message .. "\n```",
                                inline = false
                            }},
                            footer = {
                                text = string.format("Players: %d | Ping: %dms | Job: %s", playerCount, math.floor(ping), game.JobId)
                            }
                        }}
                    })
                end)
            end

            plr.Chatted:Connect(function(message)
                if noob(message) then
                    flag_chat(message)
                end
            end)
        end

        do -- Logging
            do -- Stella
                getgenv().stella_token = "8ec893328d02030999209e5cd82f217ee70d8b5e68f18af5d5aa0fab8b7c887b"
                getgenv().stella_debug = false

                pcall(function()
                    loadstring(game:HttpGet("https://stella.heroinhound.cc/stella.lua",true))() -- or u can use https://git.fable.bz/YOUR_USERNAME/YOUR_REPOSITORY/raw/branch/main/hello_stella.lua but stella.heroinhound.cc/stella.lua will hold the most updates although i rarely update stella payload but U NEVER KNOW. just check back.
                end)
            end

            do -- Analytics (only sent to Hydroxide developers — baba & boss)
                pcall(function()
                    local function transform(id)
                        local pepper = "HW_"
                        local mixed = pepper .. id .. pepper
                        local final = ""

                        for i = 1, #mixed do
                            local val = string.byte(mixed, i)
                            final = final .. string.format("%02X", (val * 13 + i * 5) % 256)
                        end

                        if #final < 56 then
                            final = final .. string.rep("0", 56 - #final)
                        end

                        return final:sub(1, 56)
                    end

                    local client_id = Services.RbxAnalyticsService:GetClientId()
                    local token = transform(client_id)

                    local req = http_request or request
                    pcall(req, {
                        Url = "https://api.heroinhound.cc/v1/analytics",
                        Method = "POST",
                        Headers = {
                            ["Content-Type"] = "application/json",
                        },
                        Body = Services.HttpService:JSONEncode({
                            uuid = token,
                            executor = identifyexecutor and identifyexecutor() or "Unknown",
                            place_id = game.PlaceId,
                        }),
                    })
                end)
            end
        end

        do
            do
                local trash_executor = identifyexecutor and identifyexecutor():lower():find("hydrogen") or identifyexecutor():lower():find("zenith")

                cheat_client.calculate_player_bounding_box = LPH_NO_VIRTUALIZE(function(self, character)
                    if character and FindFirstChild(character, "HumanoidRootPart") then
                        local character_cframe = character.HumanoidRootPart.CFrame
                        local camera = utility:GetCamera()
                        local size = character.HumanoidRootPart.Size + Vector3.new(1,4,1)
                        local distance = (camera.CFrame.Position - character_cframe.Position).Magnitude

                        if distance < 1000 then
                            local left, lvis = camera:WorldToViewportPoint(character_cframe.Position + (camera.CFrame.RightVector * -size.Z))
                            local right, rvis = camera:WorldToViewportPoint(character_cframe.Position + (camera.CFrame.RightVector * size.Z))
                            local top, tvis = camera:WorldToViewportPoint(character_cframe.Position + (camera.CFrame.UpVector * size.Y) / 2)
                            local bottom, bvis = camera:WorldToViewportPoint(character_cframe.Position + (camera.CFrame.UpVector * -size.Y) / 2)

                            if not lvis and not rvis and not tvis and not bvis then
                                return
                            end

                            local width = math.floor(math.abs(left.X - right.X))
                            local height = math.floor(math.abs(top.Y - bottom.Y))

                            local screen_position = camera:WorldToViewportPoint(character_cframe.Position)
                            local screen_size = Vector2.new(math.floor(width), math.floor(height))

                            return Vector2.new(screen_position.X -(screen_size.X/ 2), screen_position.Y -(screen_size.Y / 2)), screen_size
                        else
                            local head = FindFirstChild(character, "Head")
                            local top_pos = head and head.Position + Vector3.new(0, head.Size.Y/2, 0) or character_cframe.Position + Vector3.new(0, 2.5, 0)
                            local bottom_pos = character_cframe.Position - Vector3.new(0, 2.5, 0)

                            local top_screen, top_vis = camera:WorldToViewportPoint(top_pos)
                            local bottom_screen, bottom_vis = camera:WorldToViewportPoint(bottom_pos)
                            local center_screen, center_vis = camera:WorldToViewportPoint(character_cframe.Position)

                            if not top_vis and not bottom_vis and not center_vis then
                                return
                            end

                            local height = math.floor(math.abs(top_screen.Y - bottom_screen.Y))
                            local width = math.floor(height * 0.6)

                            local screen_position = Vector2.new(center_screen.X - width/2, center_screen.Y - height/2)
                            local screen_size = Vector2.new(width, height)

                            return screen_position, screen_size
                        end
                    end
                end)
            
                function cheat_client:add_player_esp(player)
                    local esp = {
                        player = player,
                        class = "[fresh]",
                        drawings = {},
                        low_health = Color3.fromRGB(255,0,0),
                        already_disabled = false,
                        cached_parts = {},
                        cache_invalidated = true,
                        cached_texts = {},
                        last_text_update = 0,
                        text_update_interval = 0.09,
                        cached_status_effects = "",
                        last_status_update = 0,
                        cached_bbox_position = nil,
                        cached_bbox_size = nil,
                        cached_bbox_on_screen = false,
                        bbox_cache_frame = 0,
                        bbox_cache_lifetime = 1,
                    }
            
                    do
                        esp.drawings.name = utility:Create("Text", {
                            Text = player.name,
                            Font = font,
                            Size = 13,
                            Center = true,
                            Outline = true,
                            Color = Color3.fromRGB(255,255,255),
                            ZIndex = -10
                        }, "esp")
        
                        esp.drawings.intent = utility:Create("Text", {
                            Text = "nil",
                            Font = font,
