import Combine
import SwiftUI

// MARK: - Exact SineEaseInOut Rope Sway Driver (0% CPU when idle, pauses cleanly on cat bite)

@MainActor
final class RopeSwayDriver: ObservableObject {
    @Published var currentX: CGFloat

    private let minX: CGFloat
    private let maxX: CGFloat
    private let restX: CGFloat
    private let halfPeriod: TimeInterval = 2.0

    private var timer: Timer?
    private var elapsed: TimeInterval = 0
    private var lastTick: Date?
    private var isPaused: Bool = false

    init(minX: CGFloat, maxX: CGFloat, restX: CGFloat) {
        self.minX = minX
        self.maxX = maxX
        self.restX = restX
        self.currentX = restX
    }

    func start() {
        stop()
        elapsed = 0
        isPaused = false
        currentX = minX
        lastTick = Date()
        let t = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.step()
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func pause() {
        isPaused = true
        lastTick = nil
    }

    func resume() {
        guard timer != nil else { return }
        isPaused = false
        lastTick = Date()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        lastTick = nil
        isPaused = false
        currentX = restX
    }

    private func step() {
        guard !isPaused else { return }
        let now = Date()
        if let prev = lastTick {
            elapsed += now.timeIntervalSince(prev)
        }
        lastTick = now
        // Exact SineEaseInOut oscillating minX <-> maxX every 2.0s
        let t = 0.5 - 0.5 * cos((elapsed / halfPeriod) * .pi)
        currentX = minX + (maxX - minX) * CGFloat(t)
    }
}

// MARK: - BlackCatView (Right Cat: Reset Timer)

struct BlackCatView: View {
    @ObservedObject var appState: AppState

    @State private var isHovered = false
    @State private var isMouthPressed = false
    @StateObject private var ropeSway = RopeSwayDriver(minX: 289, maxX: 302, restX: 297)

    // WPF QuarticEase approximations
    private var quarticOut25: Animation { .timingCurve(0.16, 1.0, 0.3, 1.0, duration: 0.25) }
    private var quarticIn25: Animation { .timingCurve(0.7, 0.0, 0.84, 0.0, duration: 0.25) }
    private var quarticOut35: Animation { .timingCurve(0.16, 1.0, 0.3, 1.0, duration: 0.35) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Black Cat Body + Mouth (233 x 215, left: 182, top: 250 -> 134)
            ZStack {
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/BlackCat-Body.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 233, height: 215)

                if isHovered {
                    // Open mouth button (96 x 81, offset y: +15 inside 233x215)
                    CuteIconButton(
                        image: ResourceLoader.shared.nsImage("Image/Cat/BlackCat-OpenMouth.png"),
                        width: 96,
                        height: 81,
                        iconWidth: 96,
                        iconHeight: 81,
                        showHoverBackground: false,
                        action: {
                            isHovered = false
                            isMouthPressed = false
                            ropeSway.stop()
                            appState.resetToSetting()
                            AudioSystem.shared.play(.defaultButtonUp)
                        },
                        onPressChanged: { pressed in
                            isMouthPressed = pressed
                            if pressed {
                                ropeSway.pause()
                            } else {
                                ropeSway.resume()
                            }
                        }
                    )
                    .opacity(isMouthPressed ? 0 : 1)
                    .offset(y: 15)
                }

                if isMouthPressed {
                    Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/BlackCat-CloseMouth.png"))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 96, height: 81)
                        .offset(y: 15)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: 233, height: 215)
            .contentShape(Rectangle())
            .onHover { hovering in
                guard appState.phase != .setting else { return }
                if hovering && !isHovered {
                    isHovered = true
                    AudioSystem.shared.play(.catUp)
                    ropeSway.start()
                } else if !hovering && isHovered {
                    isHovered = false
                    isMouthPressed = false
                    ropeSway.stop()
                    if appState.phase != .setting {
                        AudioSystem.shared.play(.catDown)
                    }
                }
            }
            .offset(x: 182, y: isHovered ? 134 : 250)
            .animation(isHovered ? quarticOut25 : quarticIn25, value: isHovered)

            // Black Cat Rope (8 x 257, top: -320 -> -19) + Reset label (71 x 55)
            ZStack(alignment: .topLeading) {
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/BlackCat-Rope.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 8, height: 257)

                Image(nsImage: ResourceLoader.shared.localizedTextImage("Reset", language: appState.language))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 71, height: 55)
                    .offset(x: -30, y: 250)
            }
            .frame(width: 8, height: 257, alignment: .topLeading)
            .offset(x: ropeSway.currentX, y: isHovered ? -19 : -320)
            .animation(quarticOut35, value: isHovered)
            .allowsHitTesting(false)
        }
        .frame(width: 394, height: 344, alignment: .topLeading)
        .onChange(of: appState.phase) { newPhase in
            if newPhase == .setting {
                isHovered = false
                isMouthPressed = false
                ropeSway.stop()
            }
        }
        .onDisappear {
            ropeSway.stop()
        }
    }
}

// MARK: - YellowCatView (Left Cat: Pause / Resume Timer)

struct YellowCatView: View {
    @ObservedObject var appState: AppState

    @State private var isHovered = false
    @State private var isMouthPressed = false
    @StateObject private var ropeSway = RopeSwayDriver(minX: 97, maxX: 109, restX: 105)

    private var quarticOut25: Animation { .timingCurve(0.16, 1.0, 0.3, 1.0, duration: 0.25) }
    private var quarticIn25: Animation { .timingCurve(0.7, 0.0, 0.84, 0.0, duration: 0.25) }
    private var quarticOut35: Animation { .timingCurve(0.16, 1.0, 0.3, 1.0, duration: 0.35) }

    var body: some View {
        let isPaused = appState.phase == .paused

        ZStack(alignment: .topLeading) {
            // Yellow Cat Body + Mouth + Hand (256 x 224, (-35, 246) -> (-36, 126))
            ZStack {
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/YellowCat-Body.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 256, height: 224)

                if isHovered {
                    // Open mouth button (111 x 99, Margin="21,62,0,0" -> offset x: 10.5, y: 31)
                    CuteIconButton(
                        image: ResourceLoader.shared.nsImage("Image/Cat/YellowCat-OpenMouth.png"),
                        width: 111,
                        height: 99,
                        iconWidth: 111,
                        iconHeight: 99,
                        showHoverBackground: false,
                        action: {
                            appState.togglePauseResume()
                            AudioSystem.shared.play(.defaultButtonUp)
                        },
                        onPressChanged: { pressed in
                            isMouthPressed = pressed
                            if pressed {
                                ropeSway.pause()
                            } else {
                                ropeSway.resume()
                            }
                        }
                    )
                    .opacity(isMouthPressed ? 0 : 1)
                    .offset(x: 10.5, y: 31)
                }

                if isMouthPressed {
                    Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/YellowCat-CloseMouth.png"))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 111, height: 99)
                        .offset(x: 10.5, y: 31)
                        .allowsHitTesting(false)
                }

                // Hand layered over mouth (158 x 44, Margin="28,80,0,0" -> offset x: 14, y: 40)
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/YellowCat-Hand.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 158, height: 44)
                    .offset(x: 14, y: 40)
                    .allowsHitTesting(false)
            }
            .frame(width: 256, height: 224)
            .contentShape(Rectangle())
            .onHover { hovering in
                guard appState.phase != .setting else { return }
                if hovering && !isHovered {
                    isHovered = true
                    AudioSystem.shared.play(.catUp)
                    ropeSway.start()
                } else if !hovering && isHovered {
                    isHovered = false
                    isMouthPressed = false
                    ropeSway.stop()
                    if appState.phase != .setting {
                        AudioSystem.shared.play(.catDown)
                    }
                }
            }
            .offset(x: isHovered ? -36 : -35, y: isHovered ? 126 : 246)
            .animation(isHovered ? quarticOut25 : quarticIn25, value: isHovered)

            // Yellow Cat Rope (15 x 278, top: -350 -> -11) + Pause/Resume label (68 x 48)
            ZStack(alignment: .topLeading) {
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Cat/YellowCat-Rope.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 15, height: 278)

                Image(nsImage: ResourceLoader.shared.localizedTextImage("Pause", language: appState.language))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 68, height: 48)
                    .opacity(isPaused ? 0 : 1)
                    .offset(x: -35.2, y: 258)

                Image(nsImage: ResourceLoader.shared.localizedTextImage("Resume", language: appState.language))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 68, height: 48)
                    .opacity(isPaused ? 1 : 0)
                    .offset(x: -33, y: 258)
            }
            .frame(width: 15, height: 278, alignment: .topLeading)
            .offset(x: ropeSway.currentX, y: isHovered ? -11 : -350)
            .animation(quarticOut35, value: isHovered)
            .allowsHitTesting(false)
        }
        .frame(width: 394, height: 344, alignment: .topLeading)
        .onChange(of: appState.phase) { newPhase in
            if newPhase == .setting {
                isHovered = false
                isMouthPressed = false
                ropeSway.stop()
            }
        }
        .onDisappear {
            ropeSway.stop()
        }
    }
}
