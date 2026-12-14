import AppKit
import SwiftUI

// MARK: - CuteIconButton (matches WPF ButtonControl)

struct CuteIconButton: View {
    let image: NSImage
    let width: CGFloat
    let height: CGFloat
    let iconWidth: CGFloat
    let iconHeight: CGFloat
    var showHoverBackground: Bool = false
    var iconOffset: CGSize = .zero
    var enableLongPressRepeat: Bool = false
    var playDownSound: Bool = true
    var action: () -> Void
    var onRepeatTick: (() -> Void)? = nil
    var onPressChanged: ((Bool) -> Void)? = nil

    @State private var isHovered = false
    @State private var isPressed = false
    @State private var repeatTask: Task<Void, Never>?
    @State private var didRepeat = false

    var body: some View {
        ZStack {
            if showHoverBackground && (isHovered || isPressed) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color(hex: 0xE3E3E3))
            }

            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .frame(width: iconWidth, height: iconHeight)
                .offset(iconOffset)
        }
        .frame(width: width, height: height)
        .contentShape(Rectangle())
        .scaleEffect(isPressed ? 0.75 : 1.0)
        .animation(.easeOut(duration: 0.1), value: isPressed)
        .onHover { hovering in
            isHovered = hovering
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !isPressed {
                        isPressed = true
                        didRepeat = false
                        onPressChanged?(true)
                        if playDownSound {
                            AudioSystem.shared.play(.defaultButtonDown)
                        }
                        if enableLongPressRepeat {
                            startLongPressLoop()
                        }
                    }
                    // Cancel repeat if dragged far outside button
                    let inside = CGRect(x: -10, y: -10, width: width + 20, height: height + 20)
                        .contains(value.location)
                    if !inside {
                        stopLongPressLoop()
                    }
                }
                .onEnded { value in
                    let wasPressed = isPressed
                    isPressed = false
                    onPressChanged?(false)
                    stopLongPressLoop()

                    let inside = CGRect(x: -6, y: -6, width: width + 12, height: height + 12)
                        .contains(value.location)

                    if wasPressed && inside {
                        if didRepeat {
                            AudioSystem.shared.play(.defaultButtonUp)
                        } else {
                            action()
                        }
                    } else if didRepeat {
                        AudioSystem.shared.play(.defaultButtonUp)
                    }
                    didRepeat = false
                }
        )
        .onDisappear {
            stopLongPressLoop()
            if isHovered {
                NSCursor.pop()
                isHovered = false
            }
        }
    }

    private func startLongPressLoop() {
        stopLongPressLoop()
        repeatTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 750_000_000)
            while !Task.isCancelled && isPressed {
                didRepeat = true
                onRepeatTick?()
                AudioSystem.shared.play(.addOrLessNumber)
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
        }
    }

    private func stopLongPressLoop() {
        repeatTask?.cancel()
        repeatTask = nil
    }
}

// MARK: - CuteToggleButton (matches WPF ToggleControl)

struct CuteToggleButton: View {
    let image: NSImage
    let width: CGFloat
    let height: CGFloat
    let iconWidth: CGFloat
    let iconHeight: CGFloat
    var iconOffset: CGSize = .zero
    @Binding var isChecked: Bool

    @State private var isHovered = false
    @State private var isPressed = false

    var body: some View {
        ZStack {
            if isChecked {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color(hex: 0xE3E3E3))
            } else if isHovered || isPressed {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color.white.opacity(0.6))
            }

            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .frame(width: iconWidth, height: iconHeight)
                .offset(iconOffset)
        }
        .frame(width: width, height: height)
        .contentShape(Rectangle())
        .scaleEffect(x: isPressed ? 0.85 : 1.0, y: isPressed ? 0.75 : 1.0)
        .animation(.easeOut(duration: 0.1), value: isPressed)
        .onHover { hovering in
            isHovered = hovering
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        AudioSystem.shared.play(.defaultButtonDown)
                    }
                }
                .onEnded { value in
                    isPressed = false
                    let inside = CGRect(x: -6, y: -6, width: width + 12, height: height + 12)
                        .contains(value.location)
                    if inside {
                        isChecked.toggle()
                    }
                }
        )
        .onDisappear {
            if isHovered {
                NSCursor.pop()
                isHovered = false
            }
        }
    }
}

// MARK: - CuteVolumeSlider (matches WPF CuteSliderStyle)

struct CuteVolumeSlider: View {
    @Binding var volume: Int
    @Binding var isPopupVisible: Bool

    @State private var isDragging = false
    @State private var isHovered = false

    private let trackWidth: CGFloat = 112
    private let thumbDiameter: CGFloat = 15

    var body: some View {
        let ratio = CGFloat(max(0, min(100, volume))) / 100.0
        let usableWidth = trackWidth - thumbDiameter
        let thumbCenterX = thumbDiameter / 2 + ratio * usableWidth

        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(hex: 0xC2C2C2))
                .frame(width: trackWidth - 10, height: 5)
                .offset(x: 5)

            Circle()
                .fill(isDragging ? Color(hex: 0x49463D) : Color(hex: 0x767676))
                .frame(width: thumbDiameter, height: thumbDiameter)
                .offset(x: thumbCenterX - thumbDiameter / 2)
        }
        .frame(width: trackWidth, height: 20)
        .contentShape(Rectangle())
        .onHover { hovering in
            isHovered = hovering
            isPopupVisible = hovering || isDragging
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isDragging = true
                    isPopupVisible = true
                    let clampedX = max(thumbDiameter / 2, min(trackWidth - thumbDiameter / 2, value.location.x))
                    let rawRatio = (clampedX - thumbDiameter / 2) / usableWidth
                    let snapped = Int((rawRatio * 5.0).rounded()) * 20
                    if snapped != volume {
                        volume = snapped
                        if snapped > 0 {
                            AudioSystem.shared.play(.defaultButtonDown)
                        }
                    }
                }
                .onEnded { _ in
                    isDragging = false
                    isPopupVisible = isHovered
                }
        )
        .onDisappear {
            if isHovered {
                NSCursor.pop()
                isHovered = false
            }
        }
    }
}

// MARK: - WindowDragView (Guaranteed 120Hz native macOS window dragging inside SwiftUI)

final class DraggableBackgroundNSView: NSView {
    override var mouseDownCanMoveWindow: Bool { true }

    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}

struct WindowDragView: NSViewRepresentable {
    func makeNSView(context: Context) -> DraggableBackgroundNSView {
        let view = DraggableBackgroundNSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.clear.cgColor
        return view
    }

    func updateNSView(_ nsView: DraggableBackgroundNSView, context: Context) {}
}

// MARK: - InteractiveDigitBox (Always-visible SwiftUI Digits + Native Keyboard & Scroll Handling)

final class DigitInputNSView: NSView {
    var onFocusChanged: ((Bool) -> Void)?
    var onDigitPressed: ((Int) -> Void)?
    var onBackspace: (() -> Void)?
    var onArrowVertical: ((Int) -> Void)?
    var onSwitchSide: (() -> Void)?
    var onScrollDelta: ((Int) -> Void)?
    var onReturnPressed: (() -> Void)?

    private var accumulatedDelta: CGFloat = 0
    private var mouseDownEvent: NSEvent?
    private var mouseDownLocation: NSPoint = .zero
    private var didStartDrag: Bool = false

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        mouseDownEvent = event
        mouseDownLocation = event.locationInWindow
        didStartDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard !didStartDrag else { return }
        let dx = event.locationInWindow.x - mouseDownLocation.x
        let dy = event.locationInWindow.y - mouseDownLocation.y
        if hypot(dx, dy) >= 4.0, let downEvent = mouseDownEvent {
            didStartDrag = true
            window?.performDrag(with: downEvent)
        }
    }

    override func mouseUp(with event: NSEvent) {
        if !didStartDrag {
            window?.makeFirstResponder(self)
        }
        mouseDownEvent = nil
        didStartDrag = false
    }

    override func becomeFirstResponder() -> Bool {
        onFocusChanged?(true)
        return true
    }

    override func resignFirstResponder() -> Bool {
        onFocusChanged?(false)
        return true
    }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 36, 76: // Return / Enter
            onReturnPressed?()
            return
        case 51, 117: // Backspace / Delete
            onBackspace?()
            return
        case 48, 123, 124: // Tab / Left / Right
            onSwitchSide?()
            return
        case 126: // Up Arrow
            onArrowVertical?(1)
            return
        case 125: // Down Arrow
            onArrowVertical?(-1)
            return
        case 53: // Escape -> unfocus
            window?.makeFirstResponder(nil)
            return
        default:
            break
        }

        if let chars = event.charactersIgnoringModifiers,
           let first = chars.first,
           first.isASCII,
           let digit = Int(String(first)) {
            onDigitPressed?(digit)
            return
        }
    }

    override func scrollWheel(with event: NSEvent) {
        let delta = event.scrollingDeltaY
        guard delta != 0 else { return }

        if event.hasPreciseScrollingDeltas {
            accumulatedDelta += delta
            if accumulatedDelta >= 12 {
                accumulatedDelta = 0
                onScrollDelta?(1)
            } else if accumulatedDelta <= -12 {
                accumulatedDelta = 0
                onScrollDelta?(-1)
            }
        } else {
            onScrollDelta?(delta > 0 ? 1 : -1)
        }
    }
}

struct DigitInputCaptureView: NSViewRepresentable {
    @Binding var isFocused: Bool
    var focusRequestToken: Int
    let onDigitPressed: (Int) -> Void
    let onBackspace: () -> Void
    let onArrowVertical: (Int) -> Void
    let onSwitchSide: () -> Void
    let onScrollDelta: (Int) -> Void
    let onReturnPressed: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> DigitInputNSView {
        let view = DigitInputNSView()
        bindCallbacks(view)
        return view
    }

    func updateNSView(_ nsView: DigitInputNSView, context: Context) {
        bindCallbacks(nsView)
        if context.coordinator.lastFocusToken != focusRequestToken {
            context.coordinator.lastFocusToken = focusRequestToken
            if focusRequestToken > 0 {
                DispatchQueue.main.async {
                    nsView.window?.makeFirstResponder(nsView)
                }
            }
        }
    }

    private func bindCallbacks(_ view: DigitInputNSView) {
        view.onFocusChanged = { focused in
            DispatchQueue.main.async {
                if self.isFocused != focused {
                    self.isFocused = focused
                }
            }
        }
        view.onDigitPressed = onDigitPressed
        view.onBackspace = onBackspace
        view.onArrowVertical = onArrowVertical
        view.onSwitchSide = onSwitchSide
        view.onScrollDelta = onScrollDelta
        view.onReturnPressed = onReturnPressed
    }

    final class Coordinator {
        var lastFocusToken: Int = 0
    }
}

struct InteractiveDigitBox: View {
    @Binding var text: String
    let maxValue: Int
    @Binding var isFocused: Bool
    let focusRequestToken: Int
    let onAdjust: (Int) -> Void
    let onSwitchSide: () -> Void
    let onSubmit: () -> Void

    @State private var typedDigitsCount: Int = 0

    var body: some View {
        ZStack {
            // Subtle focus indicator bar underneath digits when active
            if isFocused {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color(hex: 0x656565, alpha: 0.45), lineWidth: 2)
                    .frame(width: 132, height: 168)
            }

            // Always-visible crisp MaybeCuteFont digits (never clipped or hidden!)
            Text(displayText)
                .font(ResourceLoader.shared.numberFont(size: 215))
                .foregroundColor(Color(hex: 0x656565))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: true)
                .allowsHitTesting(false)

            // Native transparent input & scroll capture overlay
            DigitInputCaptureView(
                isFocused: $isFocused,
                focusRequestToken: focusRequestToken,
                onDigitPressed: { digit in
                    handleDigit(digit)
                },
                onBackspace: {
                    handleBackspace()
                },
                onArrowVertical: { delta in
                    typedDigitsCount = 0
                    onAdjust(delta)
                    AudioSystem.shared.play(.defaultButtonDown)
                },
                onSwitchSide: onSwitchSide,
                onScrollDelta: { delta in
                    typedDigitsCount = 0
                    onAdjust(delta)
                    AudioSystem.shared.play(.defaultButtonDown)
                },
                onReturnPressed: onSubmit
            )
        }
        .frame(width: 146, height: 176)
        .contentShape(Rectangle())
        .onChange(of: isFocused) { focused in
            if focused {
                typedDigitsCount = 0
            } else {
                normalizeValue()
            }
        }
    }

    private var displayText: String {
        let digits = text.filter { $0.isASCII && $0.isNumber }
        if digits.isEmpty { return "00" }
        if digits.count == 1 { return "0" + digits }
        return String(digits.prefix(2))
    }

    private func handleDigit(_ digit: Int) {
        let current = Int(displayText) ?? 0
        let newValue: Int
        if typedDigitsCount == 0 {
            newValue = digit
            typedDigitsCount = 1
        } else if typedDigitsCount == 1 {
            let combined = (current % 10) * 10 + digit
            newValue = min(maxValue, combined)
            typedDigitsCount = 2
        } else {
            // Starting a fresh 2-digit entry after 2 digits were already typed
            newValue = digit
            typedDigitsCount = 1
        }
        text = String(format: "%02d", min(maxValue, max(0, newValue)))
        AudioSystem.shared.play(.addOrLessNumber)
    }

    private func handleBackspace() {
        let current = Int(displayText) ?? 0
        let reduced = current / 10
        text = String(format: "%02d", reduced)
        typedDigitsCount = reduced > 0 ? 1 : 0
        AudioSystem.shared.play(.defaultButtonDown)
    }

    private func normalizeValue() {
        let val = min(maxValue, max(0, Int(displayText) ?? 0))
        text = String(format: "%02d", val)
    }
}

// MARK: - Color Hex Helper

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
