# Revival P45 — обновление RGB перед каждым кадром

## Forge 1.12.2
Замените только JAR моста P44 на P45. **Шейдерпак P44 менять не нужно**: формат данных и GLSL не изменились. OptiFine HD U G5 остаётся целевой версией. Удалите предыдущий JAR, чтобы не было двух мостов.

Локальные изменения света теперь обрабатываются в начале каждого кадра, а не в клиентском тике. За кадр очередь выполняет столько заданий, сколько помещается в общий бюджет; ограничение «одно задание за вызов» снято. Фоновый сканер остаётся периодическим. Это обновление поставленных/удалённых блоков, стен и стекла по клиентским уведомлениям, не полный пересчёт 2 миллионов блоков каждый кадр и не универсальный трекер света сущностей.

Перенос данных выполняется целыми строками, временные 64³-буферы используются повторно. В очереди распространения не дублируются уже ожидающие ячейки. Частичные загрузки RGB-текстур сохранены. В покое срочная очередь не выполняет расчётов.

Параметр `bridge.realtimeLightBudgetMs` в конфиге моста: по умолчанию **8 мс**, диапазон 1–24. Это мягкий бюджет CPU: проверки времени дискретны, выделение памяти, JVM/GC, публикация и GPU-загрузка могут увеличить фактическую длительность кадра. Большое число одновременных изменений может занять несколько кадров. После входа в мир по-прежнему нужен начальный общий снимок. Модовые источники, меняющие свет без уведомления об изменении блока, обнаруживаются фоновым обходом.

F3 показывает очередь, завершённые задания за последний вызов кадра и заданный бюджет. Отсутствие прироста FPS от прежней оптимизации само по себе не доказывает, что можно пересчитывать весь объём без ограничений.

## Fabric 1.20.1 / Iris P2 ALPHA
Аналогичная обработка локальной очереди перенесена в `FrameUpdateNotifier.onNewFrame`; бюджет 8 мс. Применены те же улучшения очереди и копирования. JAR P2 заменяет P1, шейдерпак P1 остаётся прежним. Остальные требования P1 сохранены: Fabric Loader 0.16.10+, Java 17+, Iris 1.7.6, Sodium 0.5.x; Ad Astra 1.15.21 необязателен со своими зависимостями. В имени шейдерпака должно остаться Revival. P2 не является Forge/Oculus-сборкой.

## Проверки
- 16 случайных сцен с разными RGB-источниками, стенами и фильтрами: оптимизированная очередь совпала с алгоритмом P44 побайтно.
- Локальные установка/удаление/стекло/быстрая смена состояния совпали с полным пересчётом.
- В отдельном тесте кадров: 23/24 изменений завершились за первый вызов кадра, одно — за второй; максимальный вызов около 10.1 мс при заданном бюджете 8 мс. Это синтетические данные, не Minecraft и не замер FPS; результат зависит от JVM и нагрузки.
- Проверены упаковка частичной текстуры и Java-сборки обеих веток. Новый Iris-хук сопоставлен с настоящим JAR.
- В этом запуске реальные AR2/OptiFine JAR не восстанавливались: повторный тест их преобразования пропущен; код Transformer не менялся. GLSL не менялся. Minecraft/Mixin и совместный рендеринг в игре не запускались.

Oculus 1.8.0 исследован отдельно: текущий Fabric-мост напрямую не работает из-за загрузчика и имён Minecraft-хуков. Совпадение основных Iris API позволяет планировать адаптацию, но не заменяет Forge-порт. Подробности в приложенном отчёте.

## English
P45 updates urgent local RGB work before each rendered frame, draining as many jobs as the shared time budget permits. It uses bulk row copies, reusable local buffers and deduplicated propagation queues. Background volume scans remain periodic. Default Forge budget: `bridge.realtimeLightBudgetMs=8` (1–24 ms). This is a soft CPU budget, not a guaranteed frame time or FPS improvement. Bursts can span multiple frames; the initial world snapshot is still required. Silent mod light changes without block notifications still rely on the background scan.

Replace only the Forge bridge JAR; keep shaderpack P44. Fabric/Iris P2 ALPHA receives the same urgent scheduling improvements and uses the unchanged P1 shaderpack. It is not a Forge/Oculus build.

Randomized propagation equivalence, local-versus-full recomputation, update/removal and upload-layout tests passed. The synthetic frame test completed 23/24 changes in one call and one in two calls. No Minecraft runtime or FPS validation was performed. Existing AR2/OptiFine bytecode tests were skipped in this run because those external JARs were not restored; their transformer was unchanged.
