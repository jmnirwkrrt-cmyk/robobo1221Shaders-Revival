# Robobo1221 Revival + Forge Bridge

**Minecraft Java Edition 1.12.2 · Forge · OptiFine HD U G5 · P42**

[Русский](#русский) | [English](#english)

## Русский

### О проекте

Robobo1221 Revival — модифицированный шейдерпак на основе robobo1221 Extreme Realism и клиентский Forge-мост для Minecraft 1.12.2. Проект развивает цветное освещение, атмосферу и облака, а также экспериментальную интеграцию с Advanced Rocketry / AR2.

Шейдерпак отвечает за изображение. Мост получает данные мира и передаёт их шейдеру: источники света, свойства блоков для фильтрации света, параметры атмосферы и данные захвата неба AR2. Это самостоятельная модификация, а не официальный релиз robobo1221 или Advanced Rocketry.

### Возможности

- RGB-освещение: цвета источников, прямой свет и распространение цвета по свободным блокам, в том числе за углы.
- Фильтрация света ламп через цветное стекло; непрозрачные блоки перекрывают его распространение.
- Сканирование области **128×128×128 блоков**, примерно по 64 блока от центра по каждой оси. Это размер области, а не радиус освещения лампы.
- До 16 ближайших ламп в расчёте прямого света; распространённый RGB учитывает все источники, найденные в готовом снимке области.
- Три слоя облаков: два объёмных и перистые. Покрытие и структура зависят от атмосферных условий; при плотности ≥2,0 заполняется нижний слой, при ≥2,5 — верхний.
- Параметры атмосферы AR2, видимость звёзд при слабом рассеянии и переход к космическому небу.
- Солнечный диск и теневая камера, согласованные по времени мира в режимах источника Солнца 1/2.
- Эффекты воды, дождя, отражений, радуги, полярного сияния и Энда. Их доступность и вид зависят от настроек и измерения.

### Требования

| Компонент | Требование |
| --- | --- |
| Игра | Minecraft Java Edition 1.12.2 |
| Загрузчик | Minecraft Forge для 1.12.2 |
| Шейдеры | OptiFine 1.12.2 HD U G5 — целевая версия |
| Java | Мост собирается в байткод Java 8 |
| Видеосистема | Поддержка функций OpenGL, необходимых OptiFine и пакету; для моста — не менее 19 слотов текстур фрагментного шейдера |
| AR2 | Нужен для интеграции атмосферы и небесных объектов; совместимость зависит от конкретной сборки мода |

Полноценные возможности RGB требуют **обоих компонентов**: моста и шейдерпака. Совместимость с другими версиями Minecraft, OptiFine и альтернативными загрузчиками шейдеров не заявлена.

### Установка

1. Установите Forge и OptiFine для Minecraft 1.12.2.
2. Удалите предыдущий JAR Revival Bridge из папки `mods`.
3. Поместите `robobo-revival-bridge-1.12.2-P42.jar` в `mods`.
4. Поместите `Robobo1221_Revival_P42_1.12.2.zip` в `shaderpacks`, не распаковывая архив.
5. Запустите игру и выберите новый пакет в настройках шейдеров.
6. Дождитесь загрузки чанков и завершения первого RGB-сканирования. Его состояние отображается в F3.

Не устанавливайте одновременно несколько версий моста. При обновлении используйте соответствующие друг другу версии JAR и шейдерпака.

### Настройки и диагностика

- `REVIVAL_SUN_SOURCE = 2` — стандартное положение Солнца по времени мира.
- `REVIVAL_BRIDGE_RGB_MODE = 1` — обычное RGB с препятствиями и стеклом.
- `REVIVAL_BRIDGE_RGB_MODE = 2` — диагностика прямого света без перекрытия стенами; после проверки верните `1`.
- `REVIVAL_BRIDGE_DEBUG = 0`, `REVIVAL_RGB_PROBE = 0` — обычное изображение без диагностических режимов.
- JVM-аргумент `-Drevival.bridge.glDebug=true` включает дополнительные проверки OpenGL моста. В P42 они выключены по умолчанию для снижения накладных расходов.

### Производительность P42

P42 сокращает повторный выбор ламп и передачу неизменившихся параметров, ускоряет доступ к блокам при сканировании, повторно использует хранилище 3D-текстур и пропускает скрытые поверхностью точки расчёта облаков. Настройки качества, размер области RGB и число облачных слоёв не уменьшены.

Первое сканирование 128³ и последующие обновления требуют времени. До готовности нового снимка используется предыдущий. Передача объёмных текстур остаётся синхронной и может вызывать задержки. Прирост FPS относительно P41 или Complementary **не измерен в пользовательской сборке**.

### Известные ограничения

- Интеграция AR2 экспериментальная. При локальной плотности воздуха ≥0,3 скрывается весь захваченный слой AR2, включая попавшие в него изображения планет. Отдельный слой небесных объектов ещё не реализован.
- Выбор ярчайшей звезды двойной системы для теневой камеры не реализован. Используется единственная карта теней и часовая модель положения основного светила.
- `shadowTranslucent=false` — обход ошибки OpenGL 1281 в проходе `shadow translucent`. Цветные солнечные тени стекла в этом проходе отключены; RGB-фильтрация света ламп через стекло работает независимо.
- Распространение RGB по соседним блокам — приближение, а не физически точная трассировка многократных отражений.
- Синий огонь BoP поддерживается; распознавание банки в руках требует проверки конкретной версии BoP. Разные цвета источников в двух руках отдельно не смешиваются.
- Эффекты, вдохновлённые Complementary / Euphoria Patches, не являются полным переносом этих проектов.

### Исходники и проверка

В архиве `Robobo_Revival_P42_SOURCE.zip` находятся каталог шейдеров `p42`, изменённые классы моста, тесты и сборочный скрипт `bridge_p42/build.py`. Сборка моста использует базовый JAR P38 и заменяет изменённые классы — это пакет исходников патча, а не независимая полная сборка всей истории проекта.

Для включённого скрипта используйте Linux/WSL, Python 3 и Java, способную запускать приложенный ECJ:

```bash
python3 bridge_p42/build.py
```

Проверены компиляция и линковка 372 вариантов GLSL, сканирование 128³, распространение цвета, фильтрация стеклом и совпадение выбора ближайших ламп. Эти проверки не заменяют запуск Minecraft с конкретной сборкой модов.

При сообщении об ошибке приложите версии моста, пакета, OptiFine и AR2, `latest.log`, модель CPU/GPU, разрешение, настройки и способ воспроизведения. Для сравнения FPS используйте одинаковые место, направление камеры, погоду и дальность чанков после завершения начальной загрузки.

### Авторы и лицензия

Оригинальный шейдерпак: **robobo1221**. Forge, OptiFine, Advanced Rocketry, Biomes O’ Plenty, Complementary и Euphoria Patches — отдельные проекты их авторов. Упоминание не означает официального сотрудничества или одобрения.

Оригинальные дополнения и изменения Robobo1221 Revival распространяются по [MIT License](LICENSE). Эта лицензия **не изменяет лицензии исходного robobo1221, заимствованных фрагментов, ресурсов и сторонних зависимостей**. Сохраняйте их исходные уведомления об авторстве и условиях использования. MIT здесь не является заявлением о возможности перелицензировать весь составной шейдерпак.

---

## English

### About

Robobo1221 Revival combines a modified shaderpack based on robobo1221 Extreme Realism with a client-side Forge bridge for Minecraft 1.12.2. The project extends coloured lighting, atmosphere and clouds, with experimental Advanced Rocketry / AR2 integration.

The shaderpack renders the image. The bridge reads world data and supplies light sources, block properties for light filtering, atmospheric parameters and AR2 sky-capture data. This is an independent modification, not an official robobo1221 or Advanced Rocketry release.

### Features

- RGB lighting with source colours, direct illumination and colour propagation through open blocks, including around corners.
- Stained-glass filtering of lamp light; opaque blocks obstruct propagation.
- A **128×128×128-block** scan volume, approximately 64 blocks from its centre along each axis. This is the scan extent, not a lamp’s lighting radius.
- Up to 16 nearest lamps for direct lighting; propagated RGB includes all emitters found in the completed volume snapshot.
- Three cloud layers: two volumetric decks and cirrus. Coverage and structure respond to atmospheric conditions; the lower deck fills at density ≥2.0 and the upper deck at ≥2.5.
- AR2 atmospheric parameters, star visibility under weak scattering and transitions to a space sky.
- A solar disc and shadow camera aligned to world time in sun-source modes 1/2.
- Water, rain, reflection, rainbow, aurora and End effects. Availability and appearance depend on settings and dimension.

### Requirements

| Component | Requirement |
| --- | --- |
| Game | Minecraft Java Edition 1.12.2 |
| Mod loader | Minecraft Forge for 1.12.2 |
| Shader loader | OptiFine 1.12.2 HD U G5 — target version |
| Java | The bridge targets Java 8 bytecode |
| Graphics | OpenGL functionality required by OptiFine and the pack; the bridge needs at least 19 fragment-shader texture units |
| AR2 | Required for atmosphere and celestial integration; compatibility depends on the specific mod build |

Full RGB functionality requires **both components**: the bridge and shaderpack. Support for other Minecraft versions, OptiFine versions or alternative shader loaders is not claimed.

### Installation

1. Install Forge and OptiFine for Minecraft 1.12.2.
2. Remove the previous Revival Bridge JAR from `mods`.
3. Place `robobo-revival-bridge-1.12.2-P42.jar` in `mods`.
4. Place `Robobo1221_Revival_P42_1.12.2.zip` in `shaderpacks` without extracting it.
5. Launch the game and select the new pack in the shader settings.
6. Allow chunks to load and the initial RGB scan to finish. Scan status appears in F3.

Do not install multiple bridge versions simultaneously. Update the JAR and shaderpack as a matching pair.

### Settings and diagnostics

- `REVIVAL_SUN_SOURCE = 2`: default world-time-based solar position.
- `REVIVAL_BRIDGE_RGB_MODE = 1`: normal RGB with obstacles and glass filtering.
- `REVIVAL_BRIDGE_RGB_MODE = 2`: direct-light diagnostic mode that ignores walls; restore `1` after testing.
- `REVIVAL_BRIDGE_DEBUG = 0`, `REVIVAL_RGB_PROBE = 0`: normal rendering without diagnostic views.
- The JVM argument `-Drevival.bridge.glDebug=true` enables additional bridge OpenGL checks. P42 disables these by default to reduce overhead.

### P42 performance

P42 avoids repeated lamp selection and unchanged uniform uploads, accelerates block access during scanning, reuses 3D texture storage and skips cloud samples hidden behind terrain. Quality settings, RGB volume size and cloud-layer count are unchanged.

The initial 128³ scan and subsequent updates take time. The previous completed snapshot remains active while a new one is built. Volume texture uploads are still synchronous and may cause stalls. FPS gains over P41 or Complementary **have not been measured in the user’s modpack**.

### Known limitations

- AR2 integration is experimental. At local air density ≥0.3, the entire captured AR2 layer is hidden, including planetary images within that layer. A separate celestial-object layer is not yet implemented.
- Selecting the brightest star in a binary system to drive the shadow camera is not implemented. The pack uses one shadow map and a clock-based primary-light model.
- `shadowTranslucent=false` works around OpenGL error 1281 in the `shadow translucent` pass. Coloured sunlight shadows from glass are disabled in that pass; RGB filtering of lamp light is independent.
- Neighbour-based RGB propagation is an approximation, not physically accurate multi-bounce ray tracing.
- BoP blue fire is supported; held-jar detection needs testing with the particular BoP version. Different light colours in the two hands are not mixed separately.
- Effects inspired by Complementary / Euphoria Patches are not a complete port of those projects.

### Source and validation

`Robobo_Revival_P42_SOURCE.zip` contains the `p42` shader directory, modified bridge classes, tests and `bridge_p42/build.py`. The bridge build uses a P38 baseline JAR and replaces modified classes: this is a patch-source package, not an independent full build of the project’s entire history.

Use Linux/WSL, Python 3 and a Java runtime capable of running the bundled ECJ compiler:

```bash
python3 bridge_p42/build.py
```

Validation covers compilation and linking of 372 GLSL variants, 128³ scanning, colour propagation, glass filtering and nearest-light selection equivalence. These checks do not replace testing inside Minecraft with a specific modpack.

When reporting an issue, include bridge, pack, OptiFine and AR2 versions, `latest.log`, CPU/GPU models, resolution, settings and reproduction steps. For FPS comparisons, keep location, camera direction, weather and chunk distance identical after initial loading completes.

### Credits and license

Original shaderpack: **robobo1221**. Forge, OptiFine, Advanced Rocketry, Biomes O’ Plenty, Complementary and Euphoria Patches are separate projects by their respective authors. Mentioning them does not imply official affiliation or endorsement.

Original Robobo1221 Revival additions and modifications are provided under the [MIT License](LICENSE). This license **does not replace the licenses of the original robobo1221 shaderpack, borrowed code, assets or third-party dependencies**. Retain their original attribution and license notices. The MIT grant here does not claim to relicense the entire combined shaderpack.
