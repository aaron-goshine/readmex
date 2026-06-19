# CLAUDE.md — MarkVault (Swift macOS Markdown Reader)

> Native macOS Markdown reader built with Swift + WKWebView. Opens `.md` files from the desktop, Finder, CLI, or double-click. Renders beautifully. Global theme configurable. Zero npm, zero Node, zero Electron.

---

## What This App Does

- Opens any `.md` file passed via CLI, Finder double-click, or "Open With"
- Renders it in a native macOS window using WKWebView
- Applies a configurable global theme (light / dark / custom)
- Registers itself as the system default `.md` file opener
- Nothing else — fast, focused, native

---

## Tech Stack

| Concern | Tool |
|---|---|
| Language | Swift 5.9+ |
| UI framework | AppKit (NSWindow, NSView) |
| Web renderer | WKWebView (WebKit — built into macOS) |
| Markdown parsing | [Ink](https://github.com/JohnSundell/Ink) (pure Swift, single dependency) |
| Theme storage | `UserDefaults` (no external persistence library needed) |
| Packaging | Xcode → Archive → `.app` bundle |
| Default file handler | `Info.plist` CFBundleDocumentTypes + `LSSetDefaultRoleHandlerForContentType` |

**Total external dependencies: 1** (Ink — Swift Package Manager)

---

## Project Structure

```
MarkVault/
├── CLAUDE.md                        # ← this file
├── MarkVault.xcodeproj/
├── MarkVault/
│   ├── App/
│   │   ├── AppDelegate.swift        # NSApplication entry, file open handling
│   │   └── Info.plist               # File associations, bundle ID, app metadata
│   │
│   ├── Window/
│   │   └── MainWindowController.swift  # NSWindowController, hosts the WKWebView
│   │
│   ├── Renderer/
│   │   ├── MarkdownRenderer.swift   # Converts .md content → full HTML page string
│   │   └── HTMLTemplate.swift       # HTML/CSS shell that WKWebView loads
│   │
│   ├── Theme/
│   │   ├── Theme.swift              # Theme struct + built-in theme definitions
│   │   └── ThemeManager.swift       # Reads/writes active theme via UserDefaults
│   │
│   └── Resources/
│       └── Assets.xcassets          # App icon
│
└── Package.swift                    # SPM: declares Ink dependency
```

---

## Core Files

### AppDelegate.swift

Handles the two ways a file arrives:

1. **CLI / double-click on launch** — read from `CommandLine.arguments`
2. **"Open With" while app is already running** — via `application(_:open:)`

```swift
@main
class AppDelegate: NSObject, NSApplicationDelegate {

    var windowController: MainWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // CLI: `markvault README.md` or Finder open on cold launch
        if let path = CommandLine.arguments.dropFirst().first {
            openFile(at: URL(fileURLWithPath: path))
        }
    }

    // Called when file is opened while app is already running
    func application(_ application: NSApplication, open urls: [URL]) {
        if let url = urls.first {
            openFile(at: url)
        }
    }

    func openFile(at url: URL) {
        if windowController == nil {
            windowController = MainWindowController()
        }
        windowController?.load(url: url)
        windowController?.showWindow(nil)
    }
}
```

---

### MainWindowController.swift

Hosts the `WKWebView`. Receives rendered HTML and loads it.

```swift
class MainWindowController: NSWindowController {

    var webView: WKWebView!

    override func windowDidLoad() {
        super.windowDidLoad()
        webView = WKWebView(frame: window!.contentView!.bounds)
        webView.autoresizingMask = [.width, .height]
        window?.contentView?.addSubview(webView)
        window?.title = "MarkVault"
        window?.setContentSize(NSSize(width: 900, height: 700))
        window?.center()
    }

    func load(url: URL) {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return }
        let theme = ThemeManager.shared.activeTheme
        let html = MarkdownRenderer.render(markdown: content, theme: theme)
        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        window?.title = url.lastPathComponent
    }
}
```

---

### MarkdownRenderer.swift

Converts raw Markdown to a complete HTML page string using Ink.

```swift
import Ink

struct MarkdownRenderer {
    static func render(markdown: String, theme: Theme) -> String {
        let parser = MarkdownParser()
        let body = parser.html(from: markdown)
        return HTMLTemplate.wrap(body: body, theme: theme)
    }
}
```

---

### HTMLTemplate.swift

The HTML shell loaded into WKWebView. CSS variables drive the theme.

```swift
struct HTMLTemplate {
    static func wrap(body: String, theme: Theme) -> String {
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          :root {
            --bg:          \(theme.background);
            --text:        \(theme.text);
            --heading:     \(theme.heading);
            --link:        \(theme.link);
            --code-bg:     \(theme.codeBg);
            --code-text:   \(theme.codeText);
            --blockquote:  \(theme.blockquote);
            --border:      \(theme.border);
            --font-body:   \(theme.fontBody);
            --font-mono:   \(theme.fontMono);
            --font-size:   \(theme.fontSize)px;
            --line-height: \(theme.lineHeight);
            --max-width:   \(theme.maxWidth)px;
          }

          * { box-sizing: border-box; margin: 0; padding: 0; }

          body {
            background: var(--bg);
            color: var(--text);
            font-family: var(--font-body);
            font-size: var(--font-size);
            line-height: var(--line-height);
            padding: 48px 24px;
          }

          .content { max-width: var(--max-width); margin: 0 auto; }

          h1, h2, h3, h4, h5, h6 { color: var(--heading); margin: 1.5em 0 0.5em; }
          h1 { font-size: 2em; } h2 { font-size: 1.5em; } h3 { font-size: 1.25em; }

          p  { margin: 0.75em 0; }
          a  { color: var(--link); }

          code {
            background: var(--code-bg);
            color: var(--code-text);
            font-family: var(--font-mono);
            padding: 0.15em 0.4em;
            border-radius: 4px;
            font-size: 0.9em;
          }

          pre {
            background: var(--code-bg);
            border-radius: 8px;
            padding: 1em 1.25em;
            overflow-x: auto;
            margin: 1em 0;
          }
          pre code { background: none; padding: 0; }

          blockquote {
            border-left: 4px solid var(--blockquote);
            padding-left: 1em;
            color: var(--blockquote);
            margin: 1em 0;
          }

          table { border-collapse: collapse; width: 100%; margin: 1em 0; }
          th, td { border: 1px solid var(--border); padding: 0.5em 0.75em; text-align: left; }
          th { background: var(--code-bg); }

          hr { border: none; border-top: 1px solid var(--border); margin: 2em 0; }

          img { max-width: 100%; border-radius: 6px; }
        </style>
        </head>
        <body>
          <div class="content">
            \(body)
          </div>
        </body>
        </html>
        """
    }
}
```

---

## Theme System

### Theme.swift

```swift
struct Theme: Codable {
    var id: String
    var name: String

    // Colours (CSS colour strings: hex, rgb, oklch — anything valid in CSS)
    var background: String
    var text: String
    var heading: String
    var link: String
    var codeBg: String
    var codeText: String
    var blockquote: String
    var border: String

    // Typography
    var fontBody: String
    var fontMono: String
    var fontSize: Int        // px
    var lineHeight: Double
    var maxWidth: Int        // px

    // Built-in themes
    static let light = Theme(
        id: "light", name: "Light",
        background: "#ffffff", text: "#1a1a1a", heading: "#111111",
        link: "#0066cc", codeBg: "#f5f5f5", codeText: "#d63384",
        blockquote: "#888888", border: "#e0e0e0",
        fontBody: "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.7, maxWidth: 740
    )

    static let dark = Theme(
        id: "dark", name: "Dark",
        background: "#1c1c1e", text: "#e5e5e7", heading: "#ffffff",
        link: "#4da3ff", codeBg: "#2c2c2e", codeText: "#ff6b9d",
        blockquote: "#8e8e93", border: "#38383a",
        fontBody: "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.7, maxWidth: 740
    )

    static let solarized = Theme(
        id: "solarized", name: "Solarized",
        background: "#fdf6e3", text: "#657b83", heading: "#586e75",
        link: "#268bd2", codeBg: "#eee8d5", codeText: "#d33682",
        blockquote: "#93a1a1", border: "#ddd6c1",
        fontBody: "Georgia, 'Times New Roman', serif",
        fontMono: "'SF Mono', Menlo, monospace",
        fontSize: 16, lineHeight: 1.75, maxWidth: 700
    )

    static let all: [Theme] = [.light, .dark, .solarized]
}
```

### ThemeManager.swift

```swift
class ThemeManager {
    static let shared = ThemeManager()
    private let key = "activeThemeId"

    var activeTheme: Theme {
        get {
            let id = UserDefaults.standard.string(forKey: key) ?? "light"
            return Theme.all.first { $0.id == id } ?? .light
        }
        set {
            UserDefaults.standard.set(newValue.id, forKey: key)
        }
    }
}
```

Theme switching is in the macOS menu bar — no settings UI needed at this stage.

---

## macOS Menu Bar

Add a **View → Theme** submenu to `NSMenu` in `AppDelegate`:

```swift
func buildMenu() {
    let themeMenu = NSMenu(title: "Theme")
    for theme in Theme.all {
        let item = NSMenuItem(
            title: theme.name,
            action: #selector(switchTheme(_:)),
            keyEquivalent: ""
        )
        item.representedObject = theme
        themeMenu.addItem(item)
    }
    let themeItem = NSMenuItem(title: "Theme", action: nil, keyEquivalent: "")
    themeItem.submenu = themeMenu

    let viewMenu = NSMenu(title: "View")
    viewMenu.addItem(themeItem)
    // ... add to NSApp.mainMenu
}

@objc func switchTheme(_ sender: NSMenuItem) {
    guard let theme = sender.representedObject as? Theme else { return }
    ThemeManager.shared.activeTheme = theme
    windowController?.reload()   // re-render current file with new theme
}
```

---

## Registering as Default `.md` Opener

### Info.plist entries (Xcode handles the XML — set these in the target's Info tab)

```
CFBundleDocumentTypes:
  - CFBundleTypeName: Markdown Document
    CFBundleTypeRole: Viewer
    LSHandlerRank: Owner
    LSItemContentTypes:
      - net.daringfireball.markdown
      - public.plain-text
    CFBundleTypeExtensions:
      - md
      - markdown

UTImportedTypeDeclarations:
  - UTTypeIdentifier: net.daringfireball.markdown
    UTTypeDescription: Markdown Document
    UTTypeConformsTo: [public.plain-text]
    UTTypeTagSpecification:
      public.filename-extension: [md, markdown]
      public.mime-type: text/markdown
```

### Setting MarkVault as the system default (one-time, after first build)

```bash
# Option A — duti (brew install duti)
duti -s com.yourname.markvault .md all

# Option B — swiftDefaultApps (GUI tool)
# brew install --cask swiftdefaultappsprefpane

# Option C — prompt the user on first launch (see AppDelegate)
# Opens System Settings > General > Default Applications
NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preferences.general")!)
```

---

## CLI Usage (after install)

Add a symlink so you can open files from Terminal:

```bash
# In your shell profile (.zshrc / .bashrc)
alias markvault="open -a MarkVault"

# Usage
markvault README.md
markvault ~/notes/todo.md
```

Or ship a standalone CLI shim:

```bash
#!/bin/bash
# /usr/local/bin/markvault
open -a "MarkVault" "$1"
```

---

## Build & Run

```bash
# Open in Xcode
open MarkVault.xcodeproj

# Or build from CLI
xcodebuild -scheme MarkVault -configuration Release -derivedDataPath build

# The .app lands at:
build/Build/Products/Release/MarkVault.app

# Install to Applications
cp -r build/Build/Products/Release/MarkVault.app /Applications/
```

---

## What Claude Code Should Implement First

Work in this order:

1. `Info.plist` — file associations (needed before anything else)
2. `AppDelegate.swift` — CLI + Finder file open handling
3. `Theme.swift` + `ThemeManager.swift` — theme definitions
4. `HTMLTemplate.swift` — the CSS shell
5. `MarkdownRenderer.swift` — Ink integration
6. `MainWindowController.swift` — WKWebView window
7. Menu bar theme switcher
8. CLI symlink instructions

---

## Constraints & Rules

- No storyboards — build the window programmatically in `MainWindowController`
- No SwiftUI — AppKit only for full control
- No third-party UI frameworks — just Ink for Markdown parsing
- `UserDefaults` only for persistence — no Core Data, no SQLite
- Keep `HTMLTemplate.swift` as the single source of truth for all styling
- All theme tokens are CSS custom properties — never hardcode colours in the HTML template body
