import AppKit
import SwiftUI

class PandaWindowController {
    static let shared = PandaWindowController()
    private var window: NSWindow?
    private weak var mainWindow: NSWindow?
    private var autoDismissItem: DispatchWorkItem?
    private var clickMonitor: Any?

    func show(onDismiss: @escaping () -> Void) {
        guard window == nil else { return }
        guard let screen = NSScreen.main else { return }

        mainWindow = NSApp.windows.first(where: { $0 !== window })

        let win = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.maximumWindow)))
        win.backgroundColor = .clear
        win.isOpaque = false
        win.hasShadow = false
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        win.ignoresMouseEvents = false
        win.contentView = NSHostingView(rootView: PandaView())
        win.makeKeyAndOrderFront(nil)
        self.window = win

        // Handle click at AppKit level — no SwiftUI gesture involved
        clickMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            guard let self, event.window === self.window else { return event }
            self.dismiss(onDismiss: onDismiss)
            return nil
        }

        // Auto-dismiss after 5s
        let item = DispatchWorkItem { [weak self] in
            self?.dismiss(onDismiss: onDismiss)
        }
        autoDismissItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0, execute: item)
    }

    func dismiss(onDismiss: @escaping () -> Void) {
        guard let win = window else { return }
        window = nil

        autoDismissItem?.cancel()
        autoDismissItem = nil

        if let monitor = clickMonitor {
            NSEvent.removeMonitor(monitor)
            clickMonitor = nil
        }

        // Hide immediately — no NSAnimationContext, which can create dangling
        // retain/release pairs with the NSHostingView during teardown.
        win.orderOut(nil)

        // Restore focus right away
        onDismiss()
        NSApp.activate(ignoringOtherApps: true)
        mainWindow?.makeKeyAndOrderFront(nil)

        // Defer actual deallocation until all SwiftUI animations inside the
        // (now invisible) window have had time to complete and unwind cleanly.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            win.close()
        }
    }
}
