# 03:17 / Кисараги · 0.68

Ветка разработки Unity для Windows. [Скачать игру](https://github.com/asdyiu20/03-17/archive/refs/heads/main.zip) · [Зафиксированная сборка 0.68](https://github.com/asdyiu20/03-17/archive/2f385798abd7d5612466bbf4d9b2bf8e639131ce.zip)

Для разработки открой папку [Unity](Unity/) в Unity Hub. Проект рассчитан на Unity 6000.6.12f1 и Built-in Render Pipeline. Сцена создаётся при запуске. Ресурсы уже подготовлены, Godot не требуется.

### Парный рейс · бета

Выбери героиню и нажми F6. Это отдельный бой с Машинистом на двоих по LAN или VPN. [Инструкция и ограничения](Unity/README.md).

### Проверка

Для полного экспорта с редактором используй [инструкцию проекта](Unity/README.md). Для проверки C# на готовом Windows-плеере понадобится .NET SDK. Распакуй отдельную копию сборки 0.68 в папку Game рядом с Unity так, чтобы получился путь `Game/Kisaragi.exe`. Скрипт заменит игровую DLL в этой копии и запустит тест.

```powershell
./CheckLocal.ps1 -Mode echo67 -Folder Lab
./CheckLocal.ps1 -Mode street66 -Folder Motion
./CheckLocal.ps1 -Mode nightTest -Folder Full
```

Для проверки без перекомпиляции распакуй сборку в FromZip и добавь к команде `-Player FromZip`.

В [Tests](Tests/) есть два консольных теста. Собери `RelayChecks.cs` вместе с `Unity/Assets/Relay68.cs` в отдельную программу для проверки соединения на loopback. Собери `MotionChecks.cs` отдельно и передай ему путь к `Game/Kisaragi_Data/Managed/Assembly-CSharp.dll`. Эти тесты запускаются под Mono без графики.
