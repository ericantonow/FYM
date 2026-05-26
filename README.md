# FYM

FYM is a simple iOS timer app for the idea "free your mind."

## What the app does

1. When the app opens, it immediately starts counting minutes.
2. The Start Screen shows a green light and this text:

   `Time has begun. Your mind is free. Put down your phone.`

3. When the app returns after the phone was locked, or after the user left the app and came back, the timer stops.
4. The Stop Screen shows the minutes elapsed and this text:

   `Good work. Try not to lose your mind.`

5. The app saves a local log with duration, date, and time of day.

## How to open it

1. Open the `FYM` folder.
2. Double-click `FYM.xcodeproj`.
3. In Xcode, choose an iPhone simulator at the top of the window.
4. Press the Play button.

## How to test the core behavior

1. Launch the app. The timer starts immediately.
2. Press the simulator Home button, lock the simulator, or switch away from the app.
3. Return to FYM.
4. The app should show the Stop Screen and save that session.

## Where the important code lives

- `FYMApp.swift` starts the app.
- `ContentView.swift` draws the Start Screen and Stop Screen.
- `TimerStore.swift` controls the timer and saves logs.
- `SessionLog.swift` describes one saved timer session.

## Important iOS note

iOS does not give normal apps a direct "the phone was unlocked" event. This app uses the closest normal iOS behavior: it stops when FYM becomes active again after the user locked the phone, switched apps, or otherwise left FYM.
