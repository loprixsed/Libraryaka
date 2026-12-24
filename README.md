# Looprix UI

Библиотека интерфейса для Roblox (Luau): интро ∞, боковое меню с иконками, подвкладки, поиск, 7 тем, звуки, уведомления и конфиги.

## Возможности

- Темы: `Christmas`, `Standard`, `Halloween`, `Nightmare`, `Ocean`, `Sakura`, `Toxic`
- Декор: шапка Санты, шляпа ведьмы, тыква, обожжённые ветки с углями, частицы
- Элементы: кнопки, переключатели, слайдеры, дропдауны (одиночный и множественный), поля ввода, прогресс-бар, кейбинд
- Конфиги (сохранение, загрузка, удаление), ватермарка, список кейбиндов, уведомления, ключ-система

## Подключение

Из файла в папке `workspace` экзекутора:

```lua
local LooprixUI = loadstring(readfile("looprixlib.lua"))()
```

Из GitHub (подставь свою raw-ссылку):

```lua
local LooprixUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/looprixlib.lua"))()
```

## Быстрый старт

```lua
local Window = LooprixUI.new({
    Title = "LOOPRIX",
    Subtitle = "example",
    ThemeName = "Halloween",
    MenuKey = Enum.KeyCode.RightShift,
})

local Main = Window:AddTab("Main")
local Combat = Window:AddSection(Main.left, "Combat")
local Misc = Window:AddSection(Main.right, "Misc")

Window:AddToggle(Combat, "Auto Farm", "AutoFarm", function(enabled)
    print("AutoFarm:", enabled)
end)

Window:AddSlider(Combat, "Speed", "Speed", 16, 16, 100, 1, 0, function(value)
    print("Speed:", value)
end)

Window:AddButton(Misc, "Say Hello", function()
    Window:Notify("Looprix", "Hello!")
end)

Window:AddSettingsTab()
```

## Окно и вкладки

`AddTab(name, layoutOrder)` возвращает вкладку с двумя колонками: `tab.left` и `tab.right`.
`AddSection(column, title)` возвращает контейнер, в который добавляются элементы.
В левую колонку первой вкладки автоматически добавляется карточка Discord.

## Категории, иконки, подвкладки

```lua
Window:AddCategory("Activities")
local Farming = Window:AddTab("Farming", nil, "farming")

local Field = Window:AddSubTab(Farming, "Field")
local Tokens = Window:AddSubTab(Farming, "Tokens")

local Setup = Window:AddSection(Field.left, "Field setup")
Window:AddDropdown(Setup, { "Dandelion", "Sunflower" }, "Dandelion", function(field)
    print(field)
end, "Field", "Select Field")
```

Иконки: `home`, `farming`, `combat`, `quests`, `planters`, `toys`, `hive`, `ticket`, `stats`, `config`, `predictor`, `player`, `visuals`, `teleport`, `shop`, `misc`, `info`, `bell`, `check`, `star`. Можно передать и свой asset ID. Если иконку не указать, она подберётся по названию вкладки. ID иконок взяты из набора Lucide в библиотеке Fluent.

Интро и плавающая кнопка отключаются опциями `Intro = false` и `FloatButton = false`. Звук интро: `SoundIds = { whoosh = 9126228631 }`. Подпись внизу меню: `Version = "1.0"`.

## Элементы

| Метод | Что возвращает |
| --- | --- |
| `AddLabel(section, text, color, size)` | TextLabel |
| `AddWrappedLabel(section, text, color, size)` | TextLabel с переносом строк |
| `AddButton(section, text, callback)` | TextButton |
| `AddPair(section, textA, textB, callbackA, callbackB)` | контейнер и две кнопки |
| `AddToggle(section, title, key, onChange, store)` | `set(value, fire)`, `get()` |
| `AddSlider(section, id, title, default, min, max, step, decimals, onCommit)` | `set`, `get`, `setRange(min, max)` |
| `AddDropdown(section, options, default, callback, id, title)` | `set`, `get`, `refresh(options)` |
| `AddMultiDropdown(section, title, options, defaults, callback, id)` | `set`, `get`, `refresh(options)` |
| `AddInput(section, placeholder, default)` | TextBox |
| `AddProgressBar(section, title, value)` | `set(0..1)`, `get()` |
| `AddSeparator(section)` | Frame |
| `AddKeybind(section, title)` | кнопка смены клавиши меню |

Заметки:

- Значение переключателя лежит в `Window.Settings[key]`. Если `onChange` вернёт `false`, переключатель не изменится.
- Дропдаун попадает в конфиг только если указан `id`.
- Поиск в дропдауне появляется, когда вариантов больше 8.

```lua
local Targets = Window:AddMultiDropdown(Misc, "Targets", { "A", "B", "C" }, { "A" }, function(list)
    print(table.concat(list, ", "))
end, "Targets")

local Progress = Window:AddProgressBar(Misc, "Loading", 0)
Progress.set(0.5)
```

## Темы

```lua
Window:SetTheme("Nightmare")
Window:SetAccentRGB(120, 200, 255)
```

Тему также можно переключить кнопкой с палитрой в шапке окна или в Settings.

| Тема | Декор | Частицы |
| --- | --- | --- |
| Christmas | шапка Санты | снег |
| Standard | нет | нет |
| Halloween | шляпа ведьмы, тыква | летучие мыши |
| Nightmare | обожжённая шляпа, тыква, ветки | угли |
| Ocean | нет | пузыри |
| Sakura | анимированные ветки с цветами | лепестки |
| Toxic | капающая слизь, бочка с пузырями | пузыри |

## Asset ID

| Что | ID | Опция для замены |
| --- | --- | --- |
| Witch Hat (Roblox) | 1165248 | `WitchHatId` |
| Scorched Witch Hat (Roblox) | 103071013278332 | `ScorchedHatId` |
| Eerie Pumpkin Head (Roblox) | 1158416 | `PumpkinId` |
| Шапка Санты | 1098277 | `SantaHatId` |
| Снежинка | 304777685 | `SnowflakeId` |

Ветки рисуются кодом и не требуют ассетов.

## Звуки

```lua
local Window = LooprixUI.new({
    Sounds = true,
    SoundVolume = 0.5,
    SoundIds = { loaded = { Sakura = 1234567890, Halloween = { 291895335 } } },
})

Window:PlaySound("notify")
Window:PlayLoaded()
```

После загрузки играет звук темы. Если аудио не загрузилось или для темы его нет (`Standard`, `Sakura`), играет своя короткая мелодия. Длинные звуки обрываются через 5 секунд. `1234567890` в примере замени на ID своего аудио.

| Тема | ID по умолчанию |
| --- | --- |
| Christmas | 8010610426, 8178141232, 8178258143 |
| Halloween | 291895335 |
| Nightmare | 1835337424 |
| Ocean | 9125409840 |
| Toxic | 9113601503, 3569647923 |

## Опции `new`

| Группа | Опции |
| --- | --- |
| Тексты | `Title`, `Subtitle`, `GameName`, `WatermarkText`, `WatermarkExtra`, `StatusText` |
| Игра | `GamePlaceId`, `GameUniverseId`, `FetchGameInfo`, `Icon` |
| Внешний вид | `ThemeName`, `ChristmasTheme`, `Theme`, `ThemePresets`, `Particles`, `Decorations` |
| Окно | `Size`, `UIScale`, `AutoFitScale`, `GuiName`, `DisplayOrder` |
| Поведение | `MenuKey`, `ConfigFolder`, `Settings`, `Notifications`, `ActiveIndicator`, `OnDestroy` |
| Оверлеи | `Watermark`, `WatermarkX`, `WatermarkY`, `KeybindIndicator` |
| Звуки | `Sounds`, `SoundVolume`, `SoundIds` |

## Уведомления и управление

```lua
Window:Notify("Title", "Text")
Window:Toast("Title", "Text", Color3.fromRGB(80, 200, 120), 6)
Window:SetStatus("ready")
Window:RegisterIndicator("AutoFarm", "Auto Farm")
Window:SetMinimized(true)
Window:SetWindowSize(720, 500)
Window:SelectTab("Main")
Window:Destroy()
```

## Ключ-система

```lua
LooprixUI:CreateKeySystem({
    Title = "looprix",
    Keys = { "my-key" },
    ThemeName = "Nightmare",
}, function(key)
    print("key accepted")
end)
```

Ключи проверяются на стороне клиента, поэтому это не надёжная защита.

## Конфиги

Для них экзекутор должен поддерживать `writefile`, `readfile`, `isfile` и `listfiles`; для удаления нужен `delfile`.
