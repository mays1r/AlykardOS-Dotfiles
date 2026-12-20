# AlykardOS · Nocturne
**mays1r**  /  CachyOS + Niri  /  Quickshell  /  RU · EN

![Eclipse, Nocturne](Pictures/Alykard/Eclipse.jpg)

Fork of [AngelOS by MixaDoDs](https://github.com/MixaDoDs/AngelOS-Dotfiles/tree/58216c915228ff14fb7e1d63889cfc2cdc87ab7e) · [MIT](LICENSE) · [Third-party notices](THIRD-PARTY.md)

[Проверки Arch Linux, Niri и Quickshell](https://github.com/mays1r/AlykardOS-Dotfiles/actions/runs/50606883134) · [Desktop checks](https://github.com/mays1r/AlykardOS-Dotfiles/actions/runs/50606883134)

## Установка для тестирования

Это полная оболочка. Перед запуском сохрани свои dotfiles. Если стоит прототип 0.2, убери из своего Niri его автозапуск `spawn-at-startup "qs" "-c" "alykard"`. Не запускай обе панели одновременно.

```bash
git clone --branch nocturne-import https://github.com/mays1r/AlykardOS-Dotfiles.git Alykard-Nocturne
cd Alykard-Nocturne
bash install.sh --check
bash install.sh
```

Запускай из терминала от своего пользователя. Проверка --check не устанавливает пакеты. Полный установщик может обновить систему, установить пакеты и изменить конфиги Niri, приложений и автозапуск. Прочитай сводку перед подтверждением. Установка SDDM, замена оболочки входа на fish и переход на angel-niri по умолчанию отключены в этой редакции. Обычный Niri поддерживает базовый рабочий стол. Для функций форка, включая специальные эффекты курсора и сворачивание, задай ANGEL_NIRI=1 при установке.

Для Nocturne выбери классический рабочий стол. В настройках доступны четыре стороны панели и язык RU/EN. Если был установлен AngelOS, его настройки сохраняются. Для применения нового облика выбери «Пресеты → Nocturne» и обои Pictures/Alykard/Eclipse.jpg. Технические пути ~/.config/angelos, ~/.config/quickshell/angelos и сервис angelos сохранены для совместимости. Установщик использует собственные резервные копии. Запускать два полных профиля одновременно нельзя.

Дополнительно можно включить доступ к устройствам через DEVICE_ACCESS=1. По умолчанию установщик не добавляет пользователя в группу input и не меняет sysctl. Без доступа к input часть функций одиночного нажатия Meta и обработки мыши может быть недоступна. Для открытия настроек используй Mod+S.

### Производительность

На i3-1215U с графикой Intel настройки создаются по запросу, а лаунчер остаётся готовым при достаточной памяти. На гибридной машине с NVIDIA действует прежняя логика Qt/EGL. Для всех платформ Nocturne оставляет анимацию интерфейса и тени, убирает постоянные эффекты сцены и предлагает статичный фон. Эффекты можно вернуть в настройках. Нет принудительной смены драйверов, разгона или глобального ограничения FPS.

```bash
~/.local/bin/alykard hardware
~/.local/bin/alykard settings
~/.local/bin/alykard perf 30
```

Сравнивай CPU и PSS после прогрева в одной и той же сессии с одинаковыми мониторами и приложениями. Цифры в perf-budget.json — ориентиры upstream, не замеры на твоём ПК. Для диагностики можно задать ALYKARD_PROFILE=standard или intel-uhd в окружении процесса оболочки. Явное ANGELOS_SETTINGS_WARM=0 или 1 важнее автопрофиля.

### Обновление

В каталоге клона выполни `git pull --ff-only`, затем `bash install.sh`. Для старого прототипа сохранена ветка [prototype-0.2](https://github.com/mays1r/AlykardOS-Dotfiles/tree/prototype-0.2). Оригинальные инструкции AngelOS для справки лежат в README.upstream.md и README.ru.upstream.md.

## English

Full desktop fork for testing. Back up your dotfiles and disable the old 0.2 panel autostart first. Use the commands above as a regular user. The installer can upgrade the system, install packages and change Niri, startup and application settings. Review its summary before accepting. SDDM, fish as login shell and the optional compositor fork are off by default. Pick the classic desktop, then Nocturne in Presets. Existing AngelOS settings and technical paths are shared. Use the hardware and perf commands above to check the selected profile and measure the running desktop.

## Credits

AlykardOS modifications, Nocturne theme and Eclipse artwork © 2026 mays1r, MIT. Upstream code © 2026 MixaDoDs and respective contributors, with all original notices retained. Three wallpapers and four samples marked as unverified upstream are excluded. The four sound cues are synthesized locally during assembly. The upstream CI definition is preserved as documentation. No private upstream owner tools are bundled.
