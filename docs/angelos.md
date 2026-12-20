# Архитектура AngelOS

Референс — https://github.com/MixaDoDs/AngelOS-Dotfiles (ветка main на момент обзора). Код этой версии AlykardOS написан с нуля.

- .config/niri/config.kdl подключает monitor.kdl, cfg/animation.kdl, autostart, keybinds, input, layout, rules, privacy-block, misc, angelos.kdl, game-mode и последним необязательный cfg/user.kdl. Для AlykardOS сохраняем разделение общей темы и личных настроек.
- .config/quickshell/angelos/shell.qml объединяет config, services и modules. Панель, фон, лаунчер, уведомления, блокировка и настройки разделены. Панель вынесена в Bar.qml. Следующий шаг — подключить рабочие пространства Niri.
- .local/bin и .local/share содержат утилиты и ресурсы. В packages лежат наборы пакетов, в data/apps-catalog.json — каталог приложений.
- install.sh выполняет шаги установки, ведёт журнал, поддерживает резервирование и проверку Niri. installer/tui.sh отвечает за интерфейс. scripts/check.sh тестирует установку. До автоматической замены конфигов AlykardOS потребуется протестировать восстановление из копии.
- Авторский код AngelOS под MIT. При переносе кода сохранить уведомление и лицензию. Для сторонних ресурсов отдельно сверяться с THIRD-PARTY.md.
