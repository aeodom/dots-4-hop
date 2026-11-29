# aeon@nixos

Personal NixOS configuration and dotfiles.

A modular, flake-based NixOS setup using Home Manager, with a customized Wayland desktop environment.

> **Disclaimer:** This README was generated with the assistance of AI.

## Repository Structure

```text
dots-4-hop/
│
├── dots/
│   └── config/
│       ├── floorp/
│       │   ├── chrome/
│       │   └── extensions/
│       │
│       ├── noctalia/
│       │   ├── palettes/
│       │   ├── plugins/
│       │   │   ├── desktop-icons/
│       │   │   │   ├── lib/
│       │   │   │   └── translations/
│       │   │   ├── start-menu/
│       │   │   │   ├── lib/
│       │   │   │   └── translations/
│       │   │   └── star-workspaces/
│       │   │       ├── lib/
│       │   │       └── translations/
│       │   └── templates/
│       │
│       └── systemd/
│
└── nixos/
    ├── flake.lock
    ├── flake.nix
    ├── hardware-configuration.nix
    │
    ├── home/
    │   ├── config/
    │   │   ├── fastfetch/
    │   │   ├── floorp/
    │   │   ├── ghostty/
    │   │   ├── gtk-4.0/
    │   │   ├── mpv-seed/
    │   │   └── umbriel/
    │   │       ├── animation.nix
    │   │       ├── appearance.nix
    │   │       ├── autostart.nix
    │   │       ├── events.nix
    │   │       ├── input.nix
    │   │       ├── key.nix
    │   │       ├── layer-rule.nix
    │   │       ├── layout.nix
    │   │       ├── outputs.nix
    │   │       ├── overview.nix
    │   │       ├── rules.nix
    │   │       └── workspaces.nix
    │   │
    │   ├── default.nix
    │   ├── desktop-entries.nix
    │   ├── fastfetch.nix
    │   ├── fish.nix
    │   ├── floorp.nix
    │   ├── ghostty.nix
    │   ├── gtk.nix
    │   ├── lazyvim.nix
    │   ├── mpv.nix
    │   ├── starship.nix
    │   └── umbriel.nix
    │
    └── modules/
        ├── core/
        │   ├── boot.nix
        │   ├── home-manager.nix
        │   ├── locale.nix
        │   ├── memory.nix
        │   ├── networking.nix
        │   ├── nix.nix
        │   ├── system.nix
        │   └── users.nix
        │
        ├── desktop/
        │   ├── files.nix
        │   ├── fonts.nix
        │   ├── portals.nix
        │   ├── sddm.nix
        │   ├── shell.nix
        │   └── theming.nix
        │
        ├── hardware/
        │   ├── audio.nix
        │   ├── graphics.nix
        │   ├── peripherals.nix
        │   └── power.nix
        │
        ├── programs/
        │   ├── apps.nix
        │   ├── cli.nix
        │   ├── compat.nix
        │   └── python.nix
        │
        └── default.nix
```

## NixOS

A flake-based NixOS configuration with system-level settings separated into reusable modules.

- **Core:** Boot configuration, Home Manager integration, locale, memory, networking, Nix settings, system configuration, and user management.
- **Desktop:** Display manager, desktop shell, portals, fonts, file management, and theming.
- **Hardware:** Audio, graphics, peripherals, and power management.
- **Programs:** Applications, command-line tools, compatibility layers, and Python.

## Home Manager

User-level configuration is managed independently from the system modules.

- **Shell:** Fish and Starship.
- **Terminal:** Ghostty, including custom GLSL cursor shaders.
- **Editor:** LazyVim.
- **Browser:** Floorp, with custom CSS.
- **Media:** mpv with the mpv-seed OSC interface.
- **Desktop:** Umbriel configuration split into separate Nix modules for animations, appearance, autostart, events, input, keybindings, layer rules, layout, outputs, overview, window rules, and workspaces.
- **Utilities:** Fastfetch, GTK theming, and desktop entries.

## Dotfiles

The `dots/` directory contains additional application configurations and custom desktop components.

### Floorp

Contains browser customizations, including Chrome-related resources and Aether, a custom Firefox new-tab extension.

### Noctalia

Contains Noctalia settings, custom color palettes, templates, and plugins.

Three custom plugins are included:

- **Desktop Icons:** Desktop icon management, including its own model, menu, and service components.
- **Start Menu:** A custom application launcher with a panel, widget, and supporting utilities.
- **Star Workspaces:** Workspace visualization using custom star-based symbols.
