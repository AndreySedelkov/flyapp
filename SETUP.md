# Как собрать в Xcode

## 1. Создать проект

1. Xcode → **File → New → Project**
2. Выбрать **iOS → App**
3. Заполнить:
   - Product Name: `FlightTracker`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Minimum Deployments: **iOS 16.0**
4. Сохранить куда угодно (старую папку проекта можно удалить потом)

## 2. Добавить файлы

Скопировать все файлы из этой папки в созданный проект:

| Куда тащить | Что |
|-------------|-----|
| корень группы `FlightTracker` | `FlightTrackerApp.swift`, `ContentView.swift` |
| новая группа `Models` | `Models/*.swift` |
| новая группа `ViewModels` | `ViewModels/*.swift` |
| новая группа `Views` | `Views/*.swift` |
| новая группа `Services` | `Services/*.swift` |
| новая группа `Extensions` | `Extensions/*.swift` |
| группа `Resources` (или корень) | `Resources/MFX5539.csv` |

При вставке файлов Xcode спросит — выбирать **"Copy items if needed"** и **"Add to target: FlightTracker"**.

> Удалить автоматически созданные Xcode файлы `ContentView.swift` и `<AppName>App.swift` — заменяются нашими.

## 3. Добавить CSV в Bundle Resources

1. В Project Navigator кликнуть на `MFX5539.csv`
2. В правой панели → **Target Membership** → поставить галочку на `FlightTracker`

Или проверить: Project → FlightTracker (target) → **Build Phases → Copy Bundle Resources** — файл должен быть там.

## 4. Запустить

1. Выбрать свой iPhone как устройство (или симулятор)
2. **⌘R** — Run
3. Если первый раз на реальном устройстве: **Settings → VPN & Device Management → Developer App → Trust**

---

## Что уже работает

- Встроенный рейс MFX5539 (Ташкент → Да Нанг)
- Авто-play при открытии
- Play / Pause / Reset
- Скорости 1×, 10×, 60×, 180×, 600×
- Скруббер
- Инфо-карточка: позывной, UTC, lat/lon, высота (м), скорость (км/ч), курс
- Тёмная карта MapKit
- Полный маршрут (тусклый) + пройденный путь (яркий)
- Самолётик ✈ с поворотом по курсу
- Сохранение позиции в UserDefaults
- Загрузка дополнительных CSV через кнопку `+`
- Сайдбар: показать/скрыть каждый рейс, удалить

---

## Следующий шаг — Dynamic Island

Когда решишь добавить Dynamic Island:
1. **File → New → Target → Widget Extension** (выбрать Live Activity)
2. Добавить `ActivityKit` в imports PlaybackViewModel
3. Создать `FlightActivityAttributes: ActivityAttributes` с полями callsign, altitude, speed, progress
4. Вызывать `updateLiveActivity()` в `tick()` (точка входа уже закомментирована в PlaybackViewModel)

Минимальная версия для Dynamic Island — **iOS 16.1, iPhone 14 Pro+**.
