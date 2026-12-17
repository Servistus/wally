// Wally.app: a window on the chat page, which the bundled Python serves from wally.py.
import AppKit
import WebKit

final class Wally: NSObject, NSApplicationDelegate {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 700),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    let page = WKWebView()
    let server = Process()
    let lifeline = Pipe() // the server stops when this closes, even if the app crashes
    var output = ""
    var quitting = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = menu()
        let wall = NSColor(name: nil) { look in // --wall in wally.html
            look.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(srgbRed: 0x14 / 255, green: 0x26 / 255, blue: 0x3a / 255, alpha: 1)
                : NSColor(srgbRed: 0xcb / 255, green: 0xdf / 255, blue: 0xec / 255, alpha: 1)
        }
        window.title = "Wally"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = wall
        window.minSize = NSSize(width: 380, height: 480)
        page.underPageBackgroundColor = wall
        page.isHidden = true // until it has loaded, to avoid a white flash
        page.navigationDelegate = self
        window.contentView = page
        window.center()
        window.setFrameAutosaveName("Wally")
        window.makeKeyAndOrderFront(nil)
        NSApp.activate()
        startServer()
    }

    func startServer() {
        let resources = Bundle.main.resourceURL!
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appending(path: Bundle.main.bundleIdentifier!)
        let out = Pipe()
        server.executableURL = resources.appending(path: "python/bin/python3.12")
        server.arguments = ["-I", "-B", resources.appending(path: "wally.py").path, "--app"]
        server.environment = ["HOME": NSHomeDirectory(), "TMPDIR": NSTemporaryDirectory(), "HF_HOME": caches.path, "HF_HUB_OFFLINE": "1"]
        server.standardInput = lifeline
        server.standardOutput = out
        server.standardError = out
        out.fileHandleForReading.readabilityHandler = { handle in
            let text = String(decoding: handle.availableData, as: UTF8.self)
            if text.isEmpty { handle.readabilityHandler = nil }
            DispatchQueue.main.async { self.read(text) }
        }
        server.terminationHandler = { _ in DispatchQueue.main.async { self.serverStopped() } }
        do { try server.run() } catch { output = error.localizedDescription; serverStopped() }
    }

    func read(_ text: String) {
        output = String((output + text).suffix(4000))
        if page.url == nil, let address = output.range(of: "http://localhost:[0-9]+", options: .regularExpression) {
            page.load(URLRequest(url: URL(string: String(output[address]))!))
        }
    }

    func serverStopped() {
        if quitting { return }
        let alert = NSAlert()
        alert.messageText = "Wally stopped working"
        alert.informativeText = "Open him again to start over.\n\n" + output.suffix(600)
        alert.addButton(withTitle: "Quit")
        alert.runModal()
        NSApp.terminate(nil)
    }

    @objc func newChat() { page.evaluateJavaScript("document.querySelector('#new').click()") }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationWillTerminate(_ notification: Notification) {
        quitting = true
        if server.isRunning { server.terminate() }
    }

    func menu() -> NSMenu {
        let bar = NSMenu()
        func add(_ title: String, _ items: [NSMenuItem]) {
            let menu = NSMenu(title: title), holder = NSMenuItem()
            items.forEach(menu.addItem)
            holder.submenu = menu
            bar.addItem(holder)
        }
        func item(_ title: String, _ action: Selector, _ key: String, _ modifiers: NSEvent.ModifierFlags = .command) -> NSMenuItem {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
            item.keyEquivalentModifierMask = modifiers
            return item
        }
        add("Wally", [
            item("About Wally", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""), .separator(),
            item("Hide Wally", #selector(NSApplication.hide(_:)), "h"),
            item("Hide Others", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]), .separator(),
            item("Quit Wally", #selector(NSApplication.terminate(_:)), "q"),
        ])
        add("File", [item("New Chat", #selector(newChat), "n"), .separator(), item("Close", #selector(NSWindow.performClose(_:)), "w")])
        add("Edit", [
            item("Undo", Selector(("undo:")), "z"), item("Redo", Selector(("redo:")), "z", [.command, .shift]), .separator(),
            item("Cut", #selector(NSText.cut(_:)), "x"), item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"), item("Select All", #selector(NSText.selectAll(_:)), "a"),
        ])
        add("Window", [item("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"), item("Zoom", #selector(NSWindow.performZoom(_:)), "")])
        return bar
    }
}

extension Wally: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        page.isHidden = false
        window.makeFirstResponder(page)
    }
}

let wally = Wally()
NSApplication.shared.setActivationPolicy(.regular)
NSApplication.shared.delegate = wally
NSApplication.shared.run()
