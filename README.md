# Plasma Classic Session

An Ubuntu 9.04-inspired Plasma 6 session applet using a real Qt Widgets QMenu and the installed Plasma Kicker SystemModel for session and power actions. The account name comes from KUser. Panel text and popup menus follow the active Qt application style. The power icon, account name visibility, panel icon size, menu icon visibility, dropdown icon size and relative dropdown font size are configurable. HumanQt supports the scoped menu icon metric; other styles may honor Qt's scoped icon-size hint.

The initial implementation preserves the session model's action order and availability rather than replacing Plasma's action backend. The historical visual details, popup placement and runtime behavior still require testing.

## Build and install

Requires Qt 6 Widgets and Quick, ECM, KF6 CoreAddons, Plasma development libraries, CMake and Ninja. Runtime requires Plasma's Kicker QML plugin and the KDE desktop Qt Quick style bridge.

```sh
bash build.sh
sudo cmake --install build
systemctl --user restart plasma-plasmashell.service
```

Add **Classic Session Menu** through the Plasma widget selector. The existing System menu is not modified.

GPL-2.0-or-later. Native menu heading adapted from plasma-gnome2-menubar.
