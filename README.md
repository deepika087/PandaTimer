## PandaTimer
A minimal macOS countdown timer that lives floating above all your windows. When time is up, a panda crashes the party.

<img width="907" height="755" alt="Screenshot 2026-03-18 at 12 40 09 PM" src="https://github.com/user-attachments/assets/a039a304-4ea1-414f-b871-654470d742fb" />


## ✨ Features
- Compact always-on-top window — stays visible over all apps and spaces
- Type a time directly (MM:SS format via keyboard)
- Red countdown when 10 seconds remain
- Full-screen panda animation on completion — auto-dismisses after 5 seconds or on click
- `Cmd+R` toggles the timer window show/hide
- No Dock icon — runs as a menu-bar-less accessory app

## 🛠 Prerequisites
Mac running macOS 12.0 or later.

Xcode (installed via Mac App Store).

## 🚀 Setup Instructions
Create Project: Open Xcode and create a new macOS SwiftUI App named 'PandaTimer'

Delete the PandaTimerApp.swift would have created and copy paste all the .swift files in the repository

## Run

Press Cmd + R to test locally.

## ✨ Build for Production:
Go to Product > Archive.

Select Distribute App > Custom > Copy App.

Move the exported .app to your /Applications folder.

## ⚙️ Launch as you need
Press cmd+spacebar and type PandaTimer to launch the timer

## 🛑 How to Quit
Since the app is hidden from the Dock:

Find the Clock icon in the top-right macOS Menu Bar.

Select Quit PandaTimer.

Alternatively: Open Terminal and type killall PandaTimer.
