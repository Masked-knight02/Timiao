import AppKit
import SwiftUI

// MARK: - NotificationView (matches WPF NotificationWindow 490 x 141)

struct NotificationContentView: View {
    let language: AppLanguage
    let onClose: () -> Void

    @State var slideOffsetX: CGFloat = 490
    let controller: NotificationSlideState

    var body: some View {
        NotificationSlideWrapper(language: language, state: controller, onClose: onClose)
            .frame(width: 490, height: 141)
            .background(Color.clear)
    }
}

@MainActor
final class NotificationSlideState: ObservableObject {
    @Published var offsetX: CGFloat = 490
}

struct NotificationSlideWrapper: View {
    let language: AppLanguage
    @ObservedObject var state: NotificationSlideState
    let onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            // White rounded card (460 x 100, centered horizontally, margin top ~27)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white)
                .frame(width: 460, height: 100)
                .shadow(color: Color(hex: 0x5B5B5B, alpha: 0.25), radius: 10, x: 0, y: 0)
                .offset(x: 15, y: 27)

            // Peeking Notification Cat (160 x 128 at left: 15, top: 0)
            Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/NotificationCat.png"))
                .resizable()
                .interpolation(.high)
                .frame(width: 160, height: 128)
                .offset(x: 15, y: 0)
                .allowsHitTesting(false)

            // Notification Text Image (221 x 64 at left: 200, top: 51)
            Image(nsImage: ResourceLoader.shared.localizedTextImage("Notification", language: language))
                .resizable()
                .interpolation(.high)
                .frame(width: 221, height: 64)
                .offset(x: 200, y: 51)
                .allowsHitTesting(false)

            // Close Button (24 x 24 at left: 434, top: 33)
            CuteIconButton(
                image: ResourceLoader.shared.nsImage("Image/Icon/Close.png"),
                width: 24,
                height: 24,
                iconWidth: 16,
                iconHeight: 18,
                showHoverBackground: true,
                action: onClose
            )
            .offset(x: 434, y: 33)
        }
        .frame(width: 490, height: 141, alignment: .topLeading)
        .offset(x: state.offsetX)
    }
}

// MARK: - NotificationManager (matches WPF NotificationSystem + NotificationWindow)

@MainActor
final class NotificationManager {
    private final class ActiveNotification {
        let panel: NSPanel
        let slideState: NotificationSlideState
        let bottomY: CGFloat
        var autoCloseTask: Task<Void, Never>?
        var isClosing: Bool = false

        init(panel: NSPanel, slideState: NotificationSlideState, bottomY: CGFloat) {
            self.panel = panel
            self.slideState = slideState
            self.bottomY = bottomY
        }
    }

    private var activeNotifications: [ActiveNotification] = []
    private let windowWidth: CGFloat = 490
    private let windowHeight: CGFloat = 141
    private let horizontalSpacing: CGFloat = 10
    private let verticalSpacing: CGFloat = 10
    private let animationDuration: Double = 0.35

    func showNotification(language: AppLanguage) {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let visibleFrame = screen.visibleFrame

        // Calculate bottom-right stacked Y position (AppKit Y grows upward)
        var bottomY = visibleFrame.minY + 45
        while activeNotifications.contains(where: { abs($0.bottomY - bottomY) < 1 }) {
            bottomY += windowHeight + verticalSpacing
        }
        if bottomY + windowHeight > visibleFrame.maxY {
            bottomY = visibleFrame.minY + 45
        }

        let originX = visibleFrame.maxX - windowWidth - horizontalSpacing
        let frame = NSRect(x: originX, y: bottomY, width: windowWidth, height: windowHeight)

        let panel = NSPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.ignoresMouseEvents = false

        let slideState = NotificationSlideState()
        let entry = ActiveNotification(panel: panel, slideState: slideState, bottomY: bottomY)

        let rootView = NotificationSlideWrapper(language: language, state: slideState) { [weak self, weak entry] in
            guard let self, let entry else { return }
            self.closeNotification(entry)
        }
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.frame = NSRect(origin: .zero, size: frame.size)
        panel.contentView = hostingView

        activeNotifications.append(entry)
        panel.orderFrontRegardless()

        // Play completion chime
        AudioSystem.shared.play(.complete)

        // Slide in from right (0.35s SineEase)
        DispatchQueue.main.async {
            withAnimation(.timingCurve(0.37, 0.0, 0.63, 1.0, duration: self.animationDuration)) {
                slideState.offsetX = 0
            }
        }

        // Auto-dismiss after completeAudioLength + 2.0s (exact match to original)
        let showTime = AudioSystem.shared.completeAudioLength + 2.0
        entry.autoCloseTask = Task { @MainActor [weak self, weak entry] in
            try? await Task.sleep(nanoseconds: UInt64(showTime * 1_000_000_000))
            guard !Task.isCancelled, let self, let entry else { return }
            self.closeNotification(entry)
        }
    }

    func closeAllNotifications() {
        let snapshot = activeNotifications
        for entry in snapshot {
            closeNotification(entry)
        }
    }

    private func closeNotification(_ entry: ActiveNotification) {
        guard !entry.isClosing else { return }
        entry.isClosing = true
        entry.autoCloseTask?.cancel()
        entry.autoCloseTask = nil

        AudioSystem.shared.stop(.complete)

        withAnimation(.timingCurve(0.37, 0.0, 0.63, 1.0, duration: animationDuration)) {
            entry.slideState.offsetX = windowWidth
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration + 0.05) { [weak self, weak entry] in
            guard let self, let entry else { return }
            entry.panel.orderOut(nil)
            entry.panel.close()
            self.activeNotifications.removeAll { $0 === entry }
        }
    }
}
