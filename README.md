# ScrollFix

A tiny macOS menu bar app that gives your **mouse** traditional scrolling while your **trackpad** keeps natural scrolling.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/stats-dark.svg">
  <img alt="277 KB app size, 13 MB memory when idle, 0 dependencies" src="docs/stats-light.svg">
</picture>

<sub>Measured with version 1.1 on macOS 27 with Apple silicon. Memory is after launch, before opening Settings.</sub>

macOS has a Natural Scrolling switch in both the Mouse and Trackpad settings, but the two are linked: change one and the other changes too. ScrollFix separates them.

![Two panels comparing a mouse and a trackpad. Rolling the mouse wheel down moves the page content up. Swiping down on the trackpad moves the page content down.](docs/how-it-works.png)

*Each device scrolls the way you expect.*

## Features

- Reverse the mouse and trackpad separately, each vertically, horizontally or both
- Make each notch of the mouse wheel scroll further
- Turn everything on or off from the menu bar
- Start at login, and hide the menu bar icon if you like
- No Dock icon, no network access, no data collection
- A few short Swift files and no dependencies

## Install

You need macOS 13 or later and Apple's Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/seburbandev/macos-scroll-fix.git
cd macos-scroll-fix
./build.sh
```

Move `ScrollFix.app` to your Applications folder and open it.

## Set up

Give ScrollFix Accessibility access. macOS asks on first launch; you can also choose **Grant Accessibility Access…** from the ScrollFix menu.

Leave **Natural Scrolling on** in System Settings. ScrollFix starts with the mouse reversed and the trackpad left alone, so you get traditional scrolling on one and natural scrolling on the other.

![The ScrollFix menu with Grant Accessibility Access highlighted, above the Accessibility settings with ScrollFix switched on.](docs/permission.png)

*macOS requires Accessibility access for any app that changes scroll events. ScrollFix starts working a couple of seconds after you grant it.*

## Use

Click the mouse icon in the menu bar to turn ScrollFix on or off, or to open Settings.

![The ScrollFix menu: Enable ScrollFix (ticked), Settings, About ScrollFix and Quit ScrollFix.](docs/menu.png)

### Settings

![The Settings window. Mouse is ticked for vertical and horizontal, trackpad for neither. Below are a step size slider and switches for starting at login and showing the menu bar icon.](docs/settings.png)

| Setting | What it does |
| --- | --- |
| **Enable ScrollFix** | Turns all changes to scrolling on or off |
| **Reverse scrolling** | Chooses which directions to reverse for each device |
| **Step size** | Makes each notch of the mouse wheel scroll up to five times further |
| **Start at login** | Opens ScrollFix when you log in |
| **Show icon in menu bar** | Shows or hides the icon. If it is hidden, open ScrollFix again to get back to Settings |

"Reverse" means the opposite of your macOS setting. If you turn Natural Scrolling off, untick Mouse and tick Trackpad to get the same result.

### About

The About window shows the version, a link to this repository and my other apps.

![The About window, with the version, a View on GitHub link, and links to Trajecta and All Renewals.](docs/about.png)

*The menu and permission images are illustrations; details may look different on your version of macOS.*

## How it works

ScrollFix listens for scroll events with a [`CGEventTap`](https://developer.apple.com/documentation/coregraphics/cgevent/tapcreate(tap:place:options:eventsofinterest:callback:userinfo:)). Trackpad events carry a gesture or momentum phase and mouse wheel events don't, so ScrollFix can tell them apart and apply the right settings to each. It listens to scroll events only, not keystrokes or clicks.

- [`Scroll.swift`](Scroll.swift): tells mouse from trackpad, and reverses or scales events
- [`Settings.swift`](Settings.swift): the settings and how they apply to an event
- [`Views.swift`](Views.swift): the Settings and About windows
- [`main.swift`](main.swift): the menu bar app, permission handling and event tap

## Troubleshooting

**The mouse still scrolls the wrong way.** Check that ScrollFix has Accessibility access and that the right boxes are ticked in Settings. Other scroll tools, such as Scroll Reverser or the scroll direction setting in Logi Options+, can cancel ScrollFix out.

**It stopped working after a rebuild.** Without a code signing certificate, each build looks like a new app to macOS. Remove ScrollFix from the Accessibility list, then add it again.

**Magic Mouse follows the Trackpad settings.** This is a known limitation: a Magic Mouse sends the same kind of events as a trackpad.

## Ideas for later

Not built yet:

- **Per-app exceptions:** a list of apps, such as games, remote desktops and virtual machines, where ScrollFix leaves scrolling alone.
- **Even wheel speed:** an option to scroll the same distance for every notch, however fast you spin the wheel.

## License

[MIT](LICENSE)

The Trajecta and All Renewals names and logos are not covered by this license.
