# Ice Menu Bar Manager Settings

Ice is a powerful menu bar manager for macOS. This directory contains the backup of Ice settings.

## Backup

To backup your current Ice settings:

```bash
defaults export com.jordanbaird.Ice ~/dotfiles/macos/ice/com.jordanbaird.Ice.plist
```

## Restore

To restore Ice settings from this backup:

```bash
defaults import com.jordanbaird.Ice ~/dotfiles/macos/ice/com.jordanbaird.Ice.plist
```

After restoring, restart Ice for the changes to take effect. You can do this by:
1. Quitting Ice from the menu bar
2. Relaunching Ice from Applications

## Notes

- Ice stores its settings in macOS user defaults under the domain `com.jordanbaird.Ice`
- The plist file contains all Ice configuration including:
  - Menu bar appearance settings
  - Hotkeys
  - Hidden/visible menu items configuration
  - IceBar settings
- Settings are automatically backed up when you run the backup command

## Links

- [Ice GitHub Repository](https://github.com/jordanbaird/Ice)
- [Ice Website](https://icemenubar.app/)
