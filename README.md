<div align="center">

# Define Hub

**Open-source, modular Luau script hub with a clean interface and flexible configuration system.**

[![License: GPL v3](https://shields.io)](LICENSE)
[![Language](https://shields.io)]()
[![Status](https://shields.io)]()

[Features](#-features) • [Quick Start](#-quick-start) • [Structure](#-project-structure) • [Contributing](#-contributing)

</div>

---

## ✨ Features

- **100% Open Source:** Transparent, readable Luau codebase with zero obfuscation.
- **Modular Architecture:** Cleanly separated UI, core utilities, and feature modules for easy scaling.
- **Modern UI:** Responsive interface with custom themes, keybinds, search, and notifications.
- **Config Manager:** Save, load, and auto-load user profiles locally.
- **Lightweight & Optimized:** Minimal memory footprint and clean event lifecycle handling.

## 🖼️ Preview

> *Add screenshots or a short GIF of your UI here:*
> ```markdown
> ![Define Hub UI](assets/preview.png)
> ```

## 🚀 Quick Start

Run the Define Hub loader directly via `loadstring`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Anton1234123/Define-hub/main/loader.lua"))()
```

The loader displays the splash screen, fetches the current Define Hub build, and starts it automatically.

## 📁 Project Structure

```text
Define-Hub/
├── src/
│   ├── core/              # Loader, event manager & config system
│   ├── ui/                # UI library, components & themes
│   └── modules/           # Standalone utility & feature modules
├── dist/                  # Bundled single-file release build
├── assets/                # Screenshots, icons & media
├── LICENSE                # GNU General Public License v3.0
└── README.md
```

## 🛠️ Building from Source

If you edit modules inside `src/`, bundle them into `dist/DefineHub.lua` before pushing a release (using a Lua bundler such as **Darklua** or a custom build script).

## 🤝 Contributing

Contributions, bug reports, and UI suggestions are welcome!

1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/new-module`).
3. Commit your changes (`git commit -m "Add new module"`).
4. Push to the branch and open a **Pull Request**.

## 📄 License

Distributed under the **GNU General Public License v3.0 (GPL-3.0)**. Any fork or derivative work must also remain open-source under the same license. See [`LICENSE`](LICENSE) for more details.

## ⚠️ Disclaimer

This repository is intended strictly for educational purposes, UI design reference, and Luau software architecture study. Please respect platform Terms of Service.
