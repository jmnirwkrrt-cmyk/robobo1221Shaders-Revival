# P2 ALPHA update

Frame-driven urgent RGB updates, shared 8 ms budget, bulk copies and queue deduplication. Shaderpack P1 unchanged. See RELEASE_P2.md for scope and validation. **Fabric/Iris only; not a Forge/Oculus bridge.**

# Revival Iris Bridge — 1.20.1 P2 ALPHA

## Русский
Отдельная экспериментальная клиентская сборка для **Fabric 1.20.1**, Java 17+, Fabric Loader 0.16.10+, **Iris 1.7.6**, Sodium 0.5.x. Ad Astra 1.15.21 необязателен; при его установке нужны Fabric API и его обычные зависимости. Это не JAR для Forge 1.12.2 и не проверенная сборка для Oculus/Forge 1.20.1.

Скопируйте JAR из mods в mods своего профиля Fabric, ZIP из shaderpacks — в shaderpacks. Включите именно прилагаемый шейдерпак. **Не убирайте слово Revival из имени шейдерпака:** этим ограничена активация моста, чтобы захват неба не ломал другие шейдеры.

Реализованы подключение uniforms/3D-текстур через Iris, сканер 128³ с учётом новой высоты мира, RGB-источники, фильтрация стеклом, сохранение оттенка при затухании, приоритетный локальный пересчёт после изменения блока и частичные загрузки текстур. Учитывается смещение cameraPosition в Iris вдали от начала координат. Хуки Minecraft используют intermediary-имена 1.20.1; это сборка для обычного запуска Fabric, не named-среды разработки.

Ad Astra: чтение планеты/орбиты, кислорода, гравитации и температуры; изолированный захват его неба и небесных объектов. При плотности >=0.3 остаётся атмосфера robobo, нативное небо скрывается; в вакууме используется захваченный слой. Объекты над атмосферными планетами отдельно не извлекаются.

Ad Astra не даёт численные давление и влажность. Файл config/revival-atmospheres.properties содержит визуальные профили плотность,влажность. Начальные значения: Venus 4,0; Mars 0.006,0; Glacio 0.5,0.15. Это настраиваемые визуальные приближения, не измерения API. Для остальных планет по умолчанию oxygen=true означает 1,0.6, иначе 0,0; орбиты всегда 0,0. Для пользовательских планет задавайте профиль вручную. Java Properties экранирует двоеточие в ID — сохраняйте формат автоматически созданных строк.

**Статус ALPHA:** JAR скомпилирован; проверены целевые методы настоящих Iris 1.7.6 и Ad Astra 1.15.21, байткод и компиляция GLSL Mesa. Это не запуск Mixin в Minecraft. Совместное отображение неба, блоков и теней в игре ещё не проверено. Унаследованные определения материалов/предметов шейдерпака могут потребовать дополнительной адаптации к 1.20.1. Интеграции TechGuns/HBM/IC2/AR2/Galacticraft/WarpDrive из старой ветки сюда не перенесены.

При проверке нужны latest.log, ошибки Iris и результаты в Overworld, на Луне/орбите и на Венере. Для RGB: факел возле белой лампы, быстрое удаление, стекло между источником и стеной. Полноценную игровую совместимость эта сборка пока не подтверждает.

## English
Experimental **Fabric 1.20.1** client bridge. Requires Java 17+, Fabric Loader 0.16.10+, Iris 1.7.6 and Sodium 0.5.x. Optional Ad Astra 1.15.21 requires its normal dependencies. Install the included mods JAR and shaderpacks ZIP. Keep **Revival** in the shaderpack filename; this scopes bridge activation to this pack.

Implements Iris uniforms/samplers, 128-cubed RGB scans, stained-glass filtering, hue-preserving light propagation, priority block updates, partial texture uploads, camera-coordinate shifts, and an Ad Astra climate/sky adapter. Pressure/humidity are configurable visual profiles because Ad Astra does not expose numeric values. Native sky is restricted to density below 0.3; atmospheric celestial overlays are not separately extracted.

**ALPHA, not playtested.** Compiled against the real Iris release; target signatures and bytecode verified; GLSL compiled with Mesa. These are not runtime Mixin, Minecraft rendering or FPS tests. Legacy material/item mappings may need further 1.20.1 adaptation. No Oculus/Forge support is claimed, and the 1.12.2 mod adapters remain in the separate Forge build.

Sources: src/, resources/, shaderpack/, tests/. Run `python3 fetch_deps.py`, then `python3 build.py` with Java installed. Minecraft-dependent code uses production intermediary reflection, so no game JAR is redistributed. Dependency versions and SHA-256 are pinned in deps.lock.json.

Original bridge contributions: MIT. Upstream shader code/assets retain their original terms.
