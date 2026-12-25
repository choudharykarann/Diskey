import AppKit
import DiskeyCore
import SwiftUI

@main
struct DiskeyApp: App {
    @StateObject private var session = DiskeySession()
    @NSApplicationDelegateAdaptor(DiskeyAppDelegate.self) private var delegate
    var body: some Scene {
        Window("Diskey", id: "main") {
            WorkspaceView(session: session)
                .onAppear { delegate.session = session }
                .frame(minWidth: 980, minHeight: 660)
        }
        .defaultSize(width: 1120, height: 760)
        .windowToolbarStyle(.unified)

        Settings { InterfaceSettings() }
    }
}

@MainActor
final class DiskeyAppDelegate: NSObject, NSApplicationDelegate {
    weak var session: DiskeySession?
    func applicationDidFinishLaunching(_ notification: Notification) {
        // macOS adds a backing plate to bundle icons that are not a full rounded square.
        // An image set at runtime is shown in the Dock as drawn.
        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "png"), let icon = NSImage(contentsOf: url) {
            NSApplication.shared.applicationIconImage = icon
        }
    }
    func applicationWillTerminate(_ notification: Notification) { session?.shutdown() }
}
