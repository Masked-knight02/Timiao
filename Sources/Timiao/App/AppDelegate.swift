import AppKit
import SwiftUI

// MARK: - Custom Draggable Borderless Floating Window

final class TimiaoWindow: NSPanel {
    var onReturnKeyInSetting: (() -> Void)?
    var onMinimizeShortcut: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags == .command, let chars = event.charactersIgnoringModifiers?.lowercased() {
            switch chars {
            case "m", "h":
                onMinimizeShortcut?()
                return true
            case "q":
                NSApp.terminate(nil)
                return true
            default:
                break
            }
        }
        return super.performKeyEquivalent(with: event)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 36 || event.keyCode == 76 {
            onReturnKeyInSetting?()
            return
        }
        super.keyDown(with: event)
    }
}

// MARK: - AppDelegate (Menu Bar Status Item + Lightweight Floating Window Lifecycle)

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let appState = AppState()
    private let notificationManager = NotificationManager()

    private var statusItem: NSStatusItem!
    private var mainWindow: TimiaoWindow!
    private var hostingView: NSHostingView<MainCardView>?
    private var isWindowVisible: Bool = false

    private let windowWidth: CGFloat = 434
    private let windowHeight: CGFloat = 384

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Load custom fonts early
        _ = ResourceLoader.shared

        // Run as lightweight accessory app (lives in Menu Bar + floating card, no Dock clutter)
        NSApp.setActivationPolicy(.accessory)

        wireCallbacks()
        setupStatusBarItem()
        setupMainWindow()
        showMainWindow(activate: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        notificationManager.closeAllNotifications()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow(activate: true)
        return true
    }

    // MARK: - Wiring

    private func wireCallbacks() {
        appState.onTimerCompleted = { [weak self] in
            guard let self else { return }
            self.notificationManager.showNotification(language: self.appState.language)
        }
        appState.onCloseNotifications = { [weak self] in
            self?.notificationManager.closeAllNotifications()
        }
        appState.onStatusChanged = { [weak self] in
            self?.updateStatusBarDisplay()
        }
        appState.onAlwaysOnTopChanged = { [weak self] onTop in
            self?.applyWindowLevel(alwaysOnTop: onTop)
        }
        appState.onMinimizeToMenuBar = { [weak self] in
            self?.hideToMenuBar()
        }
        appState.onQuitApp = {
            NSApp.terminate(nil)
        }
    }

    // MARK: - Menu Bar Status Item

    private func setupStatusBarItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = statusItem.button else { return }

        button.image = createMenuBarCatIcon()
        button.imagePosition = .imageLeading
        button.target = self
        button.action = #selector(statusItemClicked(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.toolTip = "Timiao · 时喵"

        updateStatusBarDisplay()
    }

    private func updateStatusBarDisplay() {
        guard let button = statusItem?.button else { return }
        if let timeText = appState.statusBarTimeText {
            let font = NSFont.monospacedDigitSystemFont(ofSize: 12.5, weight: .medium)
            let attrs: [NSAttributedString.Key: Any] = [.font: font]
            button.attributedTitle = NSAttributedString(string: " " + timeText, attributes: attrs)
        } else {
            button.attributedTitle = NSAttributedString(string: "")
        }
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else {
            toggleMainWindow()
            return
        }

        if event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            showContextMenu()
        } else {
            toggleMainWindow()
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()
        let isCN = appState.language == .chinese

        let toggleTitle = isWindowVisible
            ? (isCN ? "收纳到状态栏" : "Hide to Menu Bar")
            : (isCN ? "显示时喵窗口" : "Show Timiao")
        let toggleItem = NSMenuItem(title: toggleTitle, action: #selector(menuToggleWindow), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)

        let snapItem = NSMenuItem(
            title: isCN ? "停靠到状态栏下方" : "Snap Below Menu Bar",
            action: #selector(menuSnapBelowMenuBar),
            keyEquivalent: ""
        )
        snapItem.target = self
        menu.addItem(snapItem)

        let centerItem = NSMenuItem(
            title: isCN ? "窗口居中" : "Center Window",
            action: #selector(menuCenterWindow),
            keyEquivalent: ""
        )
        centerItem.target = self
        menu.addItem(centerItem)

        menu.addItem(.separator())

        let onTopItem = NSMenuItem(
            title: isCN ? "窗口始终置顶" : "Always on Top",
            action: #selector(menuToggleAlwaysOnTop),
            keyEquivalent: ""
        )
        onTopItem.target = self
        onTopItem.state = appState.alwaysOnTop ? .on : .off
        menu.addItem(onTopItem)

        if appState.phase != .setting {
            menu.addItem(.separator())

            let pauseTitle = appState.phase == .paused
                ? (isCN ? "继续计时" : "Resume Timer")
                : (isCN ? "暂停计时" : "Pause Timer")
            let pauseItem = NSMenuItem(title: pauseTitle, action: #selector(menuTogglePause), keyEquivalent: "")
            pauseItem.target = self
            menu.addItem(pauseItem)

            let resetItem = NSMenuItem(
                title: isCN ? "重置计时器" : "Reset Timer",
                action: #selector(menuResetTimer),
                keyEquivalent: ""
            )
            resetItem.target = self
            menu.addItem(resetItem)
        }

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: isCN ? "退出时喵" : "Quit Timiao",
            action: #selector(menuQuit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func menuToggleWindow() {
        toggleMainWindow()
    }

    @objc private func menuSnapBelowMenuBar() {
        snapWindowBelowStatusItem()
        showMainWindow(activate: true)
    }

    @objc private func menuCenterWindow() {
        mainWindow.center()
        showMainWindow(activate: true)
    }

    @objc private func menuToggleAlwaysOnTop() {
        appState.alwaysOnTop.toggle()
    }

    @objc private func menuTogglePause() {
        appState.togglePauseResume()
        AudioSystem.shared.play(.defaultButtonUp)
    }

    @objc private func menuResetTimer() {
        appState.resetToSetting()
        AudioSystem.shared.play(.defaultButtonUp)
    }

    @objc private func menuQuit() {
        NSApp.terminate(nil)
    }

    // MARK: - Main Floating Window

    private func setupMainWindow() {
        let rect = NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight)
        mainWindow = TimiaoWindow(
            contentRect: rect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        mainWindow.title = "Timiao"
        mainWindow.isOpaque = false
        mainWindow.backgroundColor = .clear
        mainWindow.hasShadow = false
        mainWindow.isMovableByWindowBackground = true
        mainWindow.hidesOnDeactivate = false
        mainWindow.becomesKeyOnlyIfNeeded = false
        mainWindow.isReleasedWhenClosed = false
        mainWindow.center()

        mainWindow.onReturnKeyInSetting = { [weak self] in
            guard let self, self.appState.phase == .setting else { return }
            AudioSystem.shared.play(.defaultButtonUp)
            self.appState.startTimer()
        }
        mainWindow.onMinimizeShortcut = { [weak self] in
            self?.hideToMenuBar()
        }

        applyWindowLevel(alwaysOnTop: appState.alwaysOnTop)
    }

    private func applyWindowLevel(alwaysOnTop: Bool) {
        if alwaysOnTop {
            mainWindow.level = .floating
            mainWindow.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        } else {
            mainWindow.level = .normal
            mainWindow.collectionBehavior = [.managed]
        }
    }

    private func toggleMainWindow() {
        if isWindowVisible && mainWindow.isVisible {
            hideToMenuBar()
        } else {
            showMainWindow(activate: true)
        }
    }

    private func showMainWindow(activate: Bool) {
        // Lazily attach SwiftUI hosting view only while visible to keep memory ultra-low
        if hostingView == nil {
            let hosting = NSHostingView(rootView: MainCardView(appState: appState))
            hosting.frame = NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight)
            hosting.autoresizingMask = [.width, .height]
            mainWindow.contentView = hosting
            hostingView = hosting
        }

        mainWindow.orderFrontRegardless()
        mainWindow.makeKeyAndOrderFront(nil)
        if activate {
            NSApp.activate(ignoringOtherApps: true)
        }
        isWindowVisible = true
    }

    private func hideToMenuBar() {
        mainWindow.orderOut(nil)
        isWindowVisible = false
        // Free SwiftUI backing textures, decoded bitmap cache, and idle audio buffers while tucked in menu bar!
        hostingView = nil
        mainWindow.contentView = NSView(frame: NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight))
        ResourceLoader.shared.clearImageCache()
        AudioSystem.shared.releaseIdlePlayers()
    }

    private func snapWindowBelowStatusItem() {
        guard let button = statusItem.button,
              let buttonWindow = button.window else {
            mainWindow.center()
            return
        }
        let buttonRect = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil))
        let screenFrame = (buttonWindow.screen ?? NSScreen.main)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        var x = buttonRect.midX - windowWidth / 2
        x = max(screenFrame.minX + 6, min(screenFrame.maxX - windowWidth - 6, x))
        let y = buttonRect.minY - windowHeight + 12
        mainWindow.setFrameOrigin(NSPoint(x: x, y: max(screenFrame.minY + 6, y)))
    }

    // MARK: - Original Cute Yellow Cat Icon for macOS Menu Bar

    private func createMenuBarCatIcon() -> NSImage {
        let source = ResourceLoader.shared.nsImage("Image/Icon/AppIcon.png")
        let targetSize = NSSize(width: 18, height: 18)
        let resized = NSImage(size: targetSize, flipped: false) { rect in
            NSGraphicsContext.current?.imageInterpolation = .high
            source.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1.0)
            return true
        }
        resized.isTemplate = false
        return resized
    }
}
