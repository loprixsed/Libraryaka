# LooprixUI

A lightweight, code-styled Lua UI framework designed for Luau environments and custom Roblox Studio interfaces. It provides a draggable main window, two-column tab layouts, live RGB theming, local JSON profile serialization, a floating keybind overlay, a telemetry watermark (FPS/ping), toast notifications, deterministic cleanup via `Destroy()`, and an optional access-code modal.

## Table of Contents

- [Features](#features)
- [Repository Layout](#repository-layout)
- [Installation & Loading](#installation--loading)
- [Quick Start](#quick-start)
- [Configuration Options (`LooprixUI.new`)](#configuration-options-looprixuinew)
- [UI Components & Methods](#ui-components--methods)
- [Access Gate (`CreateKeySystem`)](#access-gate-createkeysystem)
- [JSON Profile System](#json-profile-system)
- [Structuring Application Logic](#structuring-application-logic)
- [Environment & Asset Notes](#environment--asset-notes)
- [Troubleshooting](#troubleshooting)

## Features

- **Resilient asset resolution:** Normalizes numeric asset IDs, `rbxassetid://` strings, and `rbxthumb://` URLs with `MarketplaceService` fallbacks for experience titles and icons.
- **Low-overhead runtime:** Reuses `TweenInfo` objects, skips redundant `UIScale` and watermark text updates, caps active toast cards, and tracks signal connections for clean teardown.
- **Live theme system:** Includes built-in accent presets, RGB sliders (`SetAccentRGB`), automatic `AccentDark` derivation, and an optional seasonal palette toggle (`ChristmasTheme`, enabled by default).
- **Persistent profiles:** Serializes and restores JSON profiles covering `Settings`, `UiState`, sliders, dropdowns, menu keybinds, and accent colors when local file APIs are exposed.
- **Overlay utilities:** Includes a minimizable pill with an active indicator dot, a draggable watermark, a live keybind indicator, a clipboard-ready community card, and `CreateKeySystem`.

## Repository Layout

```text
.
├── LooprixUI.lua   # UI framework module (returns LooprixUI)
└── README.md       # Documentation

Installation & Loading
 * Add LooprixUI.lua to your repository (or import it into a ModuleScript in Roblox Studio).
 * Require or load the module from your application entry point.
-- Roblox Studio / ModuleScript usage
local LooprixUI = require(script.Parent.LooprixUI)

-- Remote module loader usage (replace with your own raw URL if applicable)
-- local LooprixUI = loadstring(game:HttpGet("[https://raw.githubusercontent.com/](https://raw.githubusercontent.com/)<owner>/<repo>/<branch>/LooprixUI.lua"))()

Quick Start
local LooprixUI = require(script.Parent.LooprixUI)

local Settings = {
    AutoSync = false,
    Interval = 0.5,
}

local UI = LooprixUI.new({
    Title = "LOOPRIX",
    Subtitle = "v1.0 | interface framework",
    GamePlaceId = game.PlaceId,
    MenuKey = Enum.KeyCode.RightShift,
    ConfigFolder = "looprix",
    Settings = Settings,
    ActiveIndicator = function()
        return Settings.AutoSync
    end,
    WatermarkExtra = function()
        return Settings.AutoSync and "syncing" or ""
    end,
    OnDestroy = function()
        -- Stop background tasks, disconnect signals, and reset state here
    end,
})

local MainTab = UI:AddTab("Main", 1)
local Section = UI:AddSection(MainTab.left, "Automation")

local syncToggle = UI:AddToggle(Section, "Auto Sync", "AutoSync", function(enabled)
    UI:SetStatus(enabled and "auto sync enabled" or "auto sync disabled")
    return true
end)
UI:RegisterIndicator("AutoSync", "auto sync")

UI:AddSlider(Section, "Interval", "Interval (s)", Settings.Interval, 0.1, 5, 0.1, 1, function(value)
    Settings.Interval = value
end)

UI:AddButton(Section, "Run Once", function()
    UI:Notify("Action", "Executed once", UI.Theme.Success)
end)

UI:AddSettingsTab({ TabName = "Settings", LayoutOrder = 2 })

Configuration Options (LooprixUI.new)
| Option | Type | Default | Description |
|---|---|---|---|
| Title | string | "LOOPRIX" | Header title, pill label, and default watermark prefix. |
| Subtitle | string | "ui library" | Secondary header text (overridden by fetched place name unless set). |
| GameName | string | "Game" | Fallback name shown in the status bar card and watermark. |
| GamePlaceId | number | game.PlaceId | Place ID queried via MarketplaceService:GetProductInfo. |
| GameUniverseId | number | game.GameId | Universe ID used for GameIcon thumbnails. |
| Icon | number | string | nil | Custom icon ID or asset URL for the header and status card. |
| FetchGameInfo | boolean | true | Fetches place title and icon metadata asynchronously on startup. |
| ChristmasTheme | boolean | true | Uses the seasonal palette by default; set to false for the standard dark palette. |
| MenuKey | Enum.KeyCode | Enum.KeyCode.RightShift | Key that toggles window visibility. |
| ConfigFolder | string | "looprix" | Folder name used for saved JSON profile files. |
| Settings | table | {} | Shared table bound by default to toggles and saved in profiles. |
| Size | UDim2 | UDim2.fromOffset(700, 500) | Base window dimensions before UIScale viewport fitting. |
| GuiName | string | "Looprix" | Name of the main ScreenGui. |
| DisplayOrder | number | 999 | DisplayOrder for the main GUI (toasts use DisplayOrder + 2). |
| Watermark | boolean | true | Shows or hides the watermark on startup. |
| WatermarkText | string | Title:lower() | Brand segment displayed at the start of the watermark. |
| WatermarkX / WatermarkY | number | 1 / 1 | Initial watermark position in percentage scale (0–95). |
| WatermarkExtra | function | "" | Callback returning extra text appended to the watermark. |
| KeybindIndicator | boolean | false | Shows or hides the floating keybind/feature indicator. |
| ActiveIndicator | function | false | Callback controlling the minimized pill status dot color. |
| StatusText | function | nil | Custom formatter (self) -> string for the idle status bar text. |
| Notifications | boolean | true | Enables or disables toast notifications. |
| Theme | table | Built-in palette | Partial or full table overriding color roles. |
| ThemePresets | table | Built-in presets | List of { name, r, g, b } entries for the Settings theme dropdown. |
| OnDestroy | function | nil | Callback executed at the end of UI:Destroy(). |
UI Components & Methods
Tabs, Sections & Settings
 * UI:AddTab(name, layoutOrder) — Adds a tab button and returns { button, stroke, label, underline, page, left, right }.
 * UI:SelectTab(name) — Switches the active tab and resets contentArea.CanvasPosition.
 * UI:AddSection(column, title) — Creates a bordered section container inside tab.left or tab.right.
 * UI:AddSettingsTab(opts) — Builds Keybinds, Watermark, Theme (including Christmas Theme, presets, and RGB sliders), JSON Config controls, and optional Credits (Credits = false hides the credits section).
Controls
 * UI:AddToggle(content, title, key, onChange, store) — Binds to store[key] (defaulting to Settings). Returning false or throwing inside onChange rolls back the state. Returns { set(value, fire), get() }.
 * UI:AddButton(content, text, callback) — Creates a full-width button with press animation; callbacks run in task.spawn inside pcall.
 * UI:AddPair(content, textA, textB, callbackA, callbackB) — Places two buttons side by side; returns holder, left, right.
 * UI:AddSlider(content, id, title, defaultValue, minValue, maxValue, step, decimals, onCommit) — Adds a draggable slider with + and - steppers. Returns { set(value, fire), get() }.
 * UI:AddDropdown(content, options, defaultOption, callback, id) — Expandable dropdown; pass id to include it in JSON profiles. Returns { get(), set(option, fire), refresh(newOptions) }.
 * UI:AddInput(content, placeholder, default) — Returns the underlying TextBox.
 * UI:AddLabel(content, text, color, textSize) — Single-line truncated label.
 * UI:AddWrappedLabel(content, text, color, textSize) — Auto-sizing multi-line label.
 * UI:AddKeybind(content, title) — Interactive button for rebinding MenuKey (Esc cancels).
 * UI:AddDiscordCard(section, opts) — Community invite card with clipboard copy feedback and an optional Copy Invite button (IncludeButton = false omits it).
Feedback, Indicators & Lifecycle
 * UI:Notify(title, text, color) — Shows a toast notification and updates the status bar.
 * UI:Toast(title, text, color, duration) — Spawns a temporary top-right toast card (caps active cards at 6).
 * UI:SetStatus(text, color) — Overrides the bottom-left status bar for 3.5 seconds before restoring DefaultStatus().
 * UI:RegisterIndicator(key, label) / UI:UpdateIndicator() — Registers a Settings[key] boolean to appear in the keybind indicator when active.
 * UI:SetAccentRGB(r, g, b) — Updates Theme.Accent, Theme.AccentDark, bound properties, and refreshers.
 * UI:SetChristmasTheme(enabled) — Switches between the seasonal and standard palettes and syncs sliders/presets.
 * UI:SetMinimized(value) — Switches between the full window and the compact pill.
 * UI:SetMenuKey(keyCode) — Updates MenuKey, keybind button label, indicator, and status text.
 * UI:Destroy() — Disconnects all tracked signals, clears handles and toasts, destroys GUIs, and invokes OnDestroy.
Access Gate (CreateKeySystem)
LooprixUI:CreateKeySystem({
    Title = "looprix",
    Subtitle = "K E Y   S Y S T E M",
    Keys = { "example-access-code" },
    DiscordLink = "[https://discord.gg/yourinvite](https://discord.gg/yourinvite)",
    DiscordIcons = { 8248378219, 9750871486 },
    SaveFile = "looprix_key.txt",
}, function(acceptedKey)
    -- Initialize LooprixUI.new(...) and your application here
end)

 * Checks for a saved code via isfile/readfile when available and invokes onSuccess if it matches Keys.
 * Stores a LooprixKeyClose cleanup hook in getgenv() (or _G) so re-runs close any previous modal.
JSON Profile System
 * UI:ConfigSave(requireTyped) — Encodes Settings, UiState, sliders, non-internal dropdowns, and RGB theme to <ConfigFolder>/<name>.json.
 * UI:ConfigLoad() — Reads and applies a saved JSON profile.
 * UI:ConfigDelete() — Deletes the selected profile file (requires delfile).
Profile persistence requires local file APIs (writefile, readfile, isfile, listfiles); otherwise the status bar reports that file APIs are unavailable.
Structuring Application Logic
 * Keep gameplay systems, UI state callbacks, and data bindings decoupled from LooprixUI.lua.
 * Guard background loops with UI.Alive and your own alive flag, and use a busy guard so overlapping runs do not stack.
 * Prefer toggle.set(value) over mutating Settings alone so the checkbox, callback, and keybind indicator stay in sync.
 * Wrap external calls in pcall, and tear down threads and connections inside OnDestroy.
Environment & Asset Notes
 * Pass GamePlaceId as a numeric value (such as game.PlaceId).
 * Avoid mutating LooprixUI metatables or Enum.KeyCode values inside wrapper scripts.
 * If gethui() or CoreGui is unavailable in the current context, mountGui falls back to PlayerGui.
Troubleshooting
 * Window does not toggle: Confirm you are pressing the configured MenuKey (default RightShift) and check whether another handler consumes the input with processed = true.
 * Profiles do not save or list: Confirm your runtime exposes makefolder, isfolder, listfiles, writefile, readfile, and delfile.
 * Place icon stays generic: Ensure FetchGameInfo is not false and GamePlaceId is valid for the target experience.
