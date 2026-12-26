import SwiftUI
import AppKit

@main
struct SwiftTimeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var settings = AppSettings()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .preferredColorScheme(settings.theme.colorScheme)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(replacing: .appInfo) {
                Button(settings.t(.aboutApp)) {
                    openWindow(id: "about")
                }
            }
        }

        // Custom About window, opened from the app menu.
        Window(settings.t(.aboutApp), id: "about") {
            AboutView()
                .environmentObject(settings)
                .preferredColorScheme(settings.theme.colorScheme)
        }
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(.suppressed)
        .defaultPosition(.center)

        // Standard app menu: SwiftTime ▸ Settings… (⌘,)
        Settings {
            SettingsView(showsDoneButton: false)
                .environmentObject(settings)
                .preferredColorScheme(settings.theme.colorScheme)
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        if let window = NSApp.windows.first {
            let visible = (window.screen ?? NSScreen.main)?.visibleFrame
                ?? NSRect(x: 0, y: 0, width: 1200, height: 900)
            window.setContentSize(NSSize(
                width: min(1200, visible.width),
                height: min(900, visible.height)
            ))
            window.contentMinSize = NSSize(width: 860, height: 620)
            window.makeKeyAndOrderFront(nil)
            window.center()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
