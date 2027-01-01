# 03:17 / Кисараги · 0.67

Ветка разработки Unity для Windows. [Скачать игру](https://github.com/asdyiu20/03-17/archive/refs/heads/main.zip) · [Зафиксированная сборка 0.67](https://github.com/asdyiu20/03-17/archive/ae170fff84695510e8029403ea30c21f643de772.zip)

Для разработки открой папку [Unity](Unity/) в Unity Hub. Проект рассчитан на Unity 6000.6.12f1 и Built-in Render Pipeline. Сцена создаётся при запуске. Ресурсы уже подготовлены, Godot не требуется.

### Проверка

Для полного экспорта с редактором используй [инструкцию проекта](Unity/README.md). Для проверки C# на готовом Windows-плеере понадобится .NET SDK. Распакуй отдельную копию сборки 0.67 в папку Game рядом с Unity так, чтобы получился путь `Game/Kisaragi.exe`. Скрипт заменит игровую DLL в этой копии и запустит тест.

```powershell
./CheckLocal.ps1 -Mode echo67 -Folder Lab
./CheckLocal.ps1 -Mode street66 -Folder Motion
./CheckLocal.ps1 -Mode nightTest -Folder Full
```

Для проверки без перекомпиляции распакуй сборку в FromZip и добавь к команде `-Player FromZip`.
