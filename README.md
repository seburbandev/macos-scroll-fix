# ScrollFix

A tiny macOS menu bar app that gives your **mouse** traditional scrolling while your **trackpad** keeps natural scrolling.

macOS has a Natural Scrolling switch in both the Mouse and Trackpad settings, but the two are linked: change one and the other changes too. ScrollFix separates them.

![Two panels comparing a mouse and a trackpad. Rolling the mouse wheel down moves the page content up. Swiping down on the trackpad moves the page content down.](docs/how-it-works.png)

*Each device scrolls the way you expect.*

## Features

- Reverses mouse wheel scrolling, both vertical and horizontal
- Leaves trackpad scrolling and momentum alone
- Turns on and off from the menu bar
- Can start at login
- No Dock icon, no network access, no data collection
- Two short Swift files and no dependencies

## Install

You need macOS 13 or later and Apple's Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/seburbandev/macos-scroll-fix.git
cd macos-scroll-fix
./build.sh
```

Move `ScrollFix.app` to your Applications folder and open it.

## Set up

1. Keep **Natural Scrolling on** in System Settings. ScrollFix does nothing while it is off.
2. Give ScrollFix Accessibility access. macOS asks on first launch; you can also choose **Grant Accessibility Access…** from the ScrollFix menu.

![The ScrollFix menu with Grant Accessibility Access highlighted, above the Accessibility settings with ScrollFix switched on.](docs/permission.png)

*macOS requires Accessibility access for any app that changes scroll events. ScrollFix starts working a couple of seconds after you grant it.*

## Use

Click the mouse icon in the menu bar.

![The ScrollFix menu, showing Reverse Mouse Scrolling and Start at Login both ticked, and Quit ScrollFix.](docs/menu.png)

| Menu item | What it does |
| --- | --- |
| **Reverse Mouse Scrolling** | Turns the reversal on or off |
| **Start at Login** | Opens ScrollFix when you log in |
| **Quit ScrollFix** | Quits the app and restores the normal macOS behaviour |

*The images on this page are illustrations; details may look different on your version of macOS.*

## How it works

ScrollFix listens for scroll events with a [`CGEventTap`](https://developer.apple.com/documentation/coregraphics/cgevent/tapcreate(tap:place:options:eventsofinterest:callback:userinfo:)). Trackpad events carry a gesture or momentum phase and mouse wheel events don't, so it flips only the events with no phase. It listens to scroll events only, not keystrokes or clicks.

- [`Scroll.swift`](Scroll.swift): tells mouse from trackpad and reverses events
- [`main.swift`](main.swift): menu bar app, permission handling and event tap

## Troubleshooting

**The mouse still scrolls the wrong way.** Check that Natural Scrolling is on and that ScrollFix has Accessibility access. Other scroll tools, such as Scroll Reverser or the scroll direction setting in Logi Options+, can cancel ScrollFix out.

**It stopped working after a rebuild.** Without a code signing certificate, each build looks like a new app to macOS. Remove ScrollFix from the Accessibility list, then add it again.

**Magic Mouse isn't reversed.** This is a known limitation: a Magic Mouse sends the same kind of events as a trackpad.
