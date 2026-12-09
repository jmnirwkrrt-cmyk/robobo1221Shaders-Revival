# Проверка Oculus 1.20.1 — 2026-12-09

**Результат: Fabric-мост Revival Iris P1/P2 нельзя непосредственно использовать с Forge + Oculus.**

Проверены реальные JAR Iris 1.7.6 и Oculus 1.8.0 для Minecraft 1.20.1. Это проверка структуры пакетов, интерфейсов и целевых методов, не запуск игры.

| Часть | Результат |
| --- | --- |
| UniformHolder, SamplerHolder | Наборы имён и дескрипторов методов совпадают. |
| CommonUniforms.addNonDynamicUniforms | Сигнатура совпадает. |
| ProgramSamplers.Builder.build | Сигнатура совпадает. |
| CameraPositionTracker.getCurrentCameraPosition | Сигнатура совпадает. |
| FrameUpdateNotifier.onNewFrame | Сигнатура совпадает. |
| ExtendedShader | Fabric-хук method_34586 отсутствует в Oculus; используются Forge/SRG-имена. |
| Загрузчик моста | Fabric-мост содержит fabric.mod.json, требует Fabric Loader и обращается к его API. Forge-загрузки в нём нет. |
| Minecraft-хуки/сканер | Используют net.minecraft.class_310, class_638 и method_*; это Fabric intermediary, не Forge/SRG. |
| Сам шейдерпак | Совместимость полного рендеринга с Oculus в игре не проверялась. Совпадение GLSL-интерфейсов не доказывает работу моста. |

Для поддержки Oculus нужна отдельная Forge-сборка: метаданные/инициализация FML, замена Fabric API для конфигурации, корректные имена Minecraft-классов/полей/методов и хуков Shader/ClientWorld, затем проверка Mixin и неба Ad Astra в игре. Замены требования iris на oculus в метаданных недостаточно. Наличие provides=[iris] в Oculus не делает Fabric-мод Forge-модом.

Работающий Forge/Oculus-мост в этот выпуск не включён; экспериментальный P2 по-прежнему предназначен для Fabric/Iris. Сравнение API показывает возможность адаптации, но не является готовым портом.

## English
The current Fabric bridge is **not directly compatible with Forge/Oculus**. Real Iris 1.7.6 and Oculus 1.8.0 JARs were inspected. Uniform/sampler interfaces and several Iris hooks match, but loader metadata, Fabric Loader dependencies, Minecraft intermediary mappings and the ExtendedShader hook differ. A dedicated Forge adapter and runtime tests are required. The shaderpack itself has not been playtested with Oculus. No Forge/Oculus bridge is claimed in this release.

## Reproduction
`research/class_audit.py` reads classfile method descriptors without loading or running the mods. Full results are in oculus-api-audit.json. Upstream release: https://modrinth.com/mod/oculus/version/iQ1SwGc3 ; repository: https://github.com/Asek3/Oculus .

SHA-256 Oculus JAR: `0945df0cba0f62b3901dd80c3268e5311b770ece78c78037a45db12ac0425fef`
