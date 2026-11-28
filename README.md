# Dave Hub UI Library

A tabbed Roblox UI library, based on the Aztup Hub UI library and patched to run without Synapse, as a single file (`library.lua`).

## Loading

```lua
-- Executor: use the raw URL of library.lua in your repository
local library = loadstring(game:HttpGet('https://raw.githubusercontent.com/YOU/REPO/main/library.lua'))();

-- Studio: put library.lua in a ModuleScript and require it from a LocalScript
local library = require(path.to.ModuleScript);
```

## Quick start

```lua
library.gameName = 'My Game'; -- optional, set before Init

local tab = library:AddTab('Main');
local column = tab:AddColumn();
local section = column:AddSection('Player');

section:AddToggle({text = 'Fly', callback = function(state) print(state) end});
section:AddSlider({text = 'Speed', min = 16, max = 200, value = 16});

library:Init();
```

Add all your controls, then call `Init` once. Add at least one tab of your own. A Settings tab is added for you. Left Alt opens and closes the menu by default. `library:Init(true)` starts with the menu hidden.

## Layout

| Call | Returns |
|---|---|
| `library:AddTab(title)` | tab |
| `tab:AddColumn()` | column |
| `column:AddSection(title)` | section |
| `section:SetTitle(title)` | |

## Controls

All are methods on a section and take a table, except labels and dividers.

Common fields: `text`, `flag`, `tip` (hover text), `callback`.

| Method | Extra fields | Callback receives |
|---|---|---|
| `AddToggle` | `state`, `style = 2` (round) | `boolean` |
| `AddSlider` | `min`, `max`, `value`, `float` (step, default 1), `suffix`, `textpos = 2` | `number` |
| `AddList` | `values`, `value`, `multiselect`, `playerOnly`, `max` (visible rows, default 8) | selected value, or a `{name = boolean}` table if `multiselect` |
| `AddBox` | `value` | `string, enterPressed` |
| `AddColor` | `color`, `trans` (0 to 1), `calltrans` | `Color3` (`calltrans` gets the number) |
| `AddBind` | `key` (name or `Enum.KeyCode`), `mode`, `nomouse` | see below |
| `AddButton` | | nothing |
| `AddLabel(text)` | set `.Text` to change it | |
| `AddDivider(text, tip)` | | |

Sliders with a negative `min` always start at 0.

### Keybinds

A bind attached to a toggle controls that toggle, so you only need the toggle's callback:

```lua
section:AddToggle({text = 'Fly', callback = fly}):AddBind({key = 'F'});
```

- `mode = 'toggle'` (default): each press flips the toggle.
- `mode = 'hold'`: the toggle is on only while the key is held.
- Its flag defaults to the toggle's name plus `Bind` (`Fly` becomes `flyBind`).

A standalone bind (`section:AddBind`) only runs its own callback: `callback(newState, 0)` on each press in toggle mode. In hold mode, `callback(nil, deltaTime)` runs every frame while held, then `callback(true, 0)` on release.

### Keybind visualizer

A panel on the right listing toggles that are on and have a key assigned. Turn it off or recolor it under Settings.

While rebinding, press Backspace to clear the key.

### Attaching controls to a control

| Parent | Can attach |
|---|---|
| Toggle | `AddColor`, `AddBind`, `AddList`, `AddSlider` |
| Button | `AddButton`, `AddBind`, `AddColor` |
| Slider, List | `AddColor`, `AddBind` |
| Color | `AddColor` |

```lua
section:AddToggle({text = 'ESP'}):AddColor({flag = 'ESP Color'});
```

## Flags

Every control's value is stored in `library.flags`. The name comes from `flag`, or `text` if there is no flag, lowercased and then camel cased: `'ESP Color'` becomes `espColor`.

- Flags must be unique. Give attached controls their own `flag`.
- Color transparency is stored as `<flag>Transparency`, as `1 - trans`.
- Set `skipflag = true` or `noSave = true` to leave a control out of configs.
- Avoid the built-in Settings flags, such as `configList`, `configName`, `uiToggle` and `menuAccentColor`.

## Configs

- **default** is built in and read only. Loading it restores the values written in your script. Changes made while it is loaded are **not saved**.
- **Auto load** is the config applied at startup. It is `default` until you choose another. Loading or saving does not change it.
- **Auto Save Changes** writes changes to the loaded config about every 2 seconds, and on unload.

### In the menu

| Control | Action |
|---|---|
| Load | Load the selected config |
| Save | Overwrite the selected config with current settings |
| Delete | Delete it. If it was the auto load, that resets to `default` |
| Set As Auto Load | Load the selected config on every start |
| Create From Current Settings | Make a new config and switch to it |
| Import Selected | Copy a config from another profile (local mode only) |
| Switch to Local/Global Config | Share configs between accounts, or keep them per account. Relaunch to apply |

To keep your setup: type a name, press **Create From Current Settings**, then **Set As Auto Load**.

### From code

Use these after `Init`.

| Method | Description |
|---|---|
| `library:GetConfigs()` | List of names, `default` first |
| `library:CreateConfig(name)` | Create and switch to it |
| `library:LoadConfig(name)` | Load |
| `library:SaveConfig(name)` | Write current settings (never `default`) |
| `library:DeleteConfig(name)` | Delete |
| `library:SetAutoLoad(name)` / `GetAutoLoad()` | Startup config |
| `library:SetAutoSave(bool)` / `GetAutoSave()` | Stored setting. Does not update the menu toggle |
| `library.loadedConfig` | Name of the loaded config |
| `library.OnConfigChanged:Connect(fn)` | Runs with the name after a load |

Names may use letters, numbers, spaces, `_` and `-`, up to 40 characters.

### Notes

- Files are stored in `Dave Hub V2/configs/`.
- Settings are kept separately for each `library.gameName` (default `Universal`).
- `playerOnly` lists are not saved.
- Existing config files still appear in the list. The old "last used" record is ignored, so the first start uses `default`.
- Without file functions (such as in Studio), configs last only until the session ends.

## Backgrounds

**Custom Background** takes a direct PNG or JPEG link and is saved in configs. While it is filled in, it overrides the **Background** dropdown. Clear the box to use a preset again.

## Other methods

| Method | Description |
|---|---|
| `library:SetTitle(text)` | Change the title, after `Init` |
| `library:Close()` | Toggle the menu open or closed |
| `library:ShowMessage(text)` | Popup with OK. Yields |
| `library:ShowConfirm(text)` | Yes/No popup. Yields and returns a boolean |
| `library:Unload()` | Save, turn toggles off and remove the UI |

## Requirements

Everything executor-specific is optional.

| Feature | Needs |
|---|---|
| Configs that persist | `isfile`, `isfolder`, `makefolder`, `listfiles`, `readfile`, `writefile`, `delfile` |
| Custom background | file functions, `request`, `getcustomasset` |
| Copy Discord Invite | `setclipboard` (otherwise shows the invite) |
| Join Discord | `request` |
