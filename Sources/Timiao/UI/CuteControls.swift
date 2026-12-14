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

// MARK: - NumericDigitField (Editable + Scroll Wheel Digits Box)

final class ScrollableDigitTextField: NSTextField {
    var onScrollDelta: ((Int) -> Void)?
    var onReturnPressed: (() -> Void)?

    private var accumulatedDelta: CGFloat = 0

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

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 36 || event.keyCode == 76 { // Return / Enter
            onReturnPressed?()
            return
        }
        super.keyDown(with: event)
    }
}

final class TwoDigitNumberFormatter: Formatter {
    var maxValue: Int = 99

    override func string(for obj: Any?) -> String? {
        return obj as? String
    }

    override func getObjectValue(
        _ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?,
        for string: String,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        obj?.pointee = string as NSString
        return true
    }

    override func isPartialStringValid(
        _ partialString: String,
        newEditingString newString: AutoreleasingUnsafeMutablePointer<NSString?>?,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        if partialString.isEmpty { return true }
        guard partialString.count <= 2 else { return false }
        guard partialString.allSatisfy({ $0.isASCII && $0.isNumber }) else { return false }
        return true
    }
}

struct NumericDigitField: NSViewRepresentable {
    @Binding var text: String
    let maxValue: Int
    let onScrollDelta: (Int) -> Void
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> ScrollableDigitTextField {
        let field = ScrollableDigitTextField()
        field.isBordered = false
        field.isBezeled = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.alignment = .center
        field.textColor = NSColor(srgbRed: 0x65 / 255.0, green: 0x65 / 255.0, blue: 0x65 / 255.0, alpha: 1.0)
        field.font = ResourceLoader.shared.numberNSFont(size: 240)
        field.lineBreakMode = .byClipping
        field.usesSingleLineMode = true
        field.cell?.isScrollable = false
        field.cell?.wraps = false

        let formatter = TwoDigitNumberFormatter()
        formatter.maxValue = maxValue
        field.formatter = formatter
        field.delegate = context.coordinator
        field.stringValue = text
        field.onScrollDelta = onScrollDelta
        field.onReturnPressed = onSubmit
        return field
    }

    func updateNSView(_ nsView: ScrollableDigitTextField, context: Context) {
        if nsView.stringValue != text {
            nsView.stringValue = text
        }
        nsView.onScrollDelta = onScrollDelta
        nsView.onReturnPressed = onSubmit
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: NumericDigitField

        init(_ parent: NumericDigitField) {
            self.parent = parent
        }

        func controlTextDidChange(_ obj: Notification) {
            guard let field = obj.object as? NSTextField else { return }
            let filtered = String(field.stringValue.filter { $0.isASCII && $0.isNumber }.prefix(2))
            if field.stringValue != filtered {
                field.stringValue = filtered
            }
            parent.text = filtered
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            if commandSelector == #selector(NSResponder.insertNewline(_:)) {
                parent.onSubmit()
                return true
            }
            return false
        }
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
