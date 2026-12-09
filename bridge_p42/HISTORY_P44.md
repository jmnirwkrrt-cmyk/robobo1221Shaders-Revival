# Robobo1221 Revival P44 — Forge 1.12.2

P44 включает изменения P43 и приоритетное обновление RGB после изменения блока.

## Новое в P44
- После клиентского уведомления об установке/удалении блока список прямых источников и материал ячейки обновляются сразу, без ожидания полного обхода. Это также учитывает замену цветного стекла и стен.
- Свет за углами пересчитывается локально: затронутая область до 31³ ячеек, область расчёта 64³ с запасом для соседних источников. Публикация результата целиком, без частично рассчитанного освещения.
- Работа выполняется с ограничением времени: в клиентском тике до 6 мс, при ожидающем локальном задании дополнительно до 3 мс в начале кадра. Прямой свет виден со следующего обновления программы; рассеянному свету могут понадобиться несколько кадров. На первом входе в мир нужно дождаться первого общего снимка.
- На видеокарту передаётся только изменённый прямоугольный участок, а не каждый раз две полные текстуры 128³. Обычный полный обход остаётся резервным обновлением.
- Повторные уведомления объединяются. Быстрая установка/удаление отменяет устаревшее локальное задание. Незавершённый общий обход перезапускается, чтобы не затереть свежие изменения. Очередь ограничена 32 участками; массовые изменения дополнительно исправляются общим обходом.
- F3 показывает очередь priority lights, число немедленных обновлений и завершённых локальных расчётов.

## Проверки P44
Локальный результат побайтно совпал с полным пересчётом во всём объёме 128³ для установки факела рядом с белой лампой, удаления, замены стекла и быстрой установки/удаления. Проверены упаковка частичного обновления текстур, границы, объединение областей и сброс при смене мира. Проверены внедрения уведомлений для MCP/SRG-имён на тестовых классах и сохранность прежних хуков на настоящих AR2 P14c/OptiFine G5. Игровой запуск и FPS не проверялись; измеренное число вызовов локального расчёта на тестовых данных не является обещанием задержки в модпаке.

## P44 English
Client block notifications immediately update direct RGB emitters and voxel material. Diffuse lighting is rebuilt in a bounded local region, preserving nearby sources with a halo. Placement, removal, glass and wall changes use the same path. Full scans remain a fallback. Direct lighting no longer waits for a full scan after the initial world snapshot; indirect light may take several frames. Work is bounded to 6 ms per tick plus up to 3 ms per rendered frame while urgent work is pending. Partial texture uploads avoid re-uploading the entire 128-cubed volume for each edit. The queue is bounded to 32 regions, with full scans covering bulk changes.

Byte-for-byte comparisons against full recomputation passed for placement, removal, glass changes and rapid place/remove. Upload packing and bytecode-hook checks passed. No Minecraft playtest or FPS measurement was performed.

---

## Изменения, унаследованные от P43

## Установка
Замените старый JAR моста в mods и шейдерпак в shaderpacks. Не оставляйте два моста. Целевая версия OptiFine: 1.12.2 HD U G5. Мост только клиентский; дополнительные моды необязательны. Миры и механики модов не изменяются.

## Изменения
- Лимит работы сканера увеличен с 8192 до 24576 ячеек за вызов (×3). Проверка загрузки чанка кешируется внутри вызова; воздух обрабатывается сокращённым путём. Бюджет остаётся 6 мс: на тяжёлых модовых блоках точное ускорение ×3 не гарантировано. Объём 128×128×128, то есть примерно 64 блока от камеры в каждую сторону; это не радиус 128.
- Затухание RGB использует общий уровень света вместо независимого вычитания из каналов. Устранён воспроизводимый красный хвост тёплого света. Снимки по-прежнему публикуются целиком; новые блоки появляются после обновления объёма.
- TechGuns lamp0: yellow/yellow_lantern — тёплые, white/white_lantern — белые. Факелы теплее. Светящиеся блоки с mushroom/glowshroom/glowing_fungus в ID получают слабый зелёно-бирюзовый цвет; не светящиеся обычные грибы не становятся лампами.
- Старые пользовательские lightColors сохраняются. Значения, совпадающие с прежними стандартными цветами, заменяются новой палитрой lightColorsP43. Для TechGuns доступны отдельные .yellow/.white настройки.
- HBM WFE: экспериментальная синяя подсветка открытых активных топливных колонн РБМК по hasRod/fluxOut, источник у верхнего отверстия. Закрытые колонны не подсвечиваются через крышку. IC2 2.8.222: активный реактор с положительным выходом энергии. Это RGB-подсветка, не объёмные частицы и не физическая модель излучения. Другие семейства реакторов HBM пока не подключены.
- Очень слабый зелёный акцент у размещённых HBM-блоков, у которых статическая запись HazardSystem содержит радиацию >=100 без динамических модификаторов. Не охватывает содержимое инвентарей, выброшенные предметы и радиационный фон чанков. Параметры effects.nuclearGlow и radioactiveGlowThreshold. Неподдерживаемый API отключает эффект, а не включает его по имени блока.
- Galacticraft Legacy: чтение состава/плотности атмосферы и наличия осадков; захват SkyProvider в отдельный буфер. WarpDrive MC1.12: чтение небесного объекта и hasAtmosphere; захват RenderSpaceSky. Для WarpDrive булевый признак атмосферы отображается в условные плотности 0/1. Нативное небо используется при air<0.3, при air>=0.3 сохраняется небо robobo. Отдельные планеты поверх атмосферного неба пока не извлекаются.
- Iris/Ad Astra не входят в этот JAR: для них требуется отдельный порт на 1.20.1.

## Проверки и ограничения
Сборка Java 8; тесты сканера, RGB за поворотом/через стекло, сохранения оттенка, цветов ламп, адаптеров атмосферы и активности реакторов. Проверены реальные преобразованные классы AR2 P14c и OptiFine G5. Новые хуки Galacticraft/WarpDrive проверены на ASM-фикстурах с сигнатурами из исходников, не в запущенной игре. 372 варианта GLSL (72 уникальных) скомпилированы/слинкованы Mesa EGL; GPU-тесты стекла и слабого свечения прошли. Minecraft здесь не запускался; FPS и новые интеграции в сборке пользователя не проверены.

## English
P43 targets Forge 1.12.2 with OptiFine HD U G5. Replace both bridge JAR and shader ZIP; remove older bridge copies. Client-only, optional integrations.

The scan cell quota is tripled while retaining the 6 ms budget; per-slice chunk checks and an air fast path reduce CPU work. This is a 128-cubed volume, not a 128-block radius. Actual refresh speed depends on mod block costs. RGB propagation now attenuates channels proportionally, preserving warm light hue. TechGuns lamp states distinguish yellow from white. Torches are warmer; emissive mushrooms use a subdued cyan-green palette. Custom legacy colors are preserved unless equal to old defaults; lightColorsP43 provides the new defaults.

Experimental nuclear accent lights cover open, active HBM WFE RBMK fuel columns and active IC2 reactors with positive output. Static, unmodified HBM block hazard entries >=100 receive a very faint green accent. This does not cover all reactor types, inventories or ambient chunk radiation. Unknown state fails closed. Disable with effects.nuclearGlow.

Galacticraft Legacy atmosphere and sky capture, plus WarpDrive MC1.12 celestial-object atmosphere and sky capture adapters are included. Native skies remain restricted to air<0.3. Separate planetary overlays in atmospheric skies are not implemented. WarpDrive supplies a boolean atmosphere flag, mapped to 0/1 visual density. Iris/Ad Astra require the separate Minecraft 1.20.1 port.

Java and GLSL/GL tests passed; no Minecraft playtest or FPS benchmark was performed. New mod render hooks were tested using signature fixtures, not full running modpacks. See tests/ in the source archive. Original contributions use MIT; upstream code/assets retain their existing terms.
