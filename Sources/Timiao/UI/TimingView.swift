import SwiftUI

// MARK: - TimingView (matches WPF TimingControl)

struct TimingView: View {
    @ObservedObject var appState: AppState

    @State private var isMinuteFocused = false
    @State private var isSecondFocused = false
    @State private var minuteFocusToken = 0
    @State private var secondFocusToken = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Solid white card background (non-hit-testing so base WindowDragView handles drag!)
            Color.white
                .frame(width: 394, height: 344)
                .allowsHitTesting(false)

            // Second card (#e2e2e2, 139 x 177, left: 193, top: 82)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(hex: 0xE2E2E2))
                .frame(width: 139, height: 177)
                .offset(x: 193, y: 82)
                .allowsHitTesting(false)

            // Minute card (#ffcd2f, 139 x 177, left: 60, top: 64)
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(hex: 0xFFCD2F))
                .frame(width: 139, height: 177)
                .offset(x: 60, y: 64)
                .allowsHitTesting(false)

            // Colon ":" baseline-aligned with both minute and second boxes
            Text(":")
                .font(ResourceLoader.shared.numberFont(size: 215))
                .foregroundColor(Color(hex: 0x656565))
                .fixedSize()
                .frame(width: 24, height: 176)
                .offset(x: 185, y: 68)
                .allowsHitTesting(false)

            // Minute Interactive Digit Box (always displays 00..99 clearly)
            InteractiveDigitBox(
                text: $appState.minuteText,
                maxValue: 99,
                isFocused: $isMinuteFocused,
                focusRequestToken: minuteFocusToken,
                onAdjust: { delta in
                    appState.adjustMinute(delta)
                },
                onSwitchSide: {
                    secondFocusToken += 1
                },
                onSubmit: {
                    AudioSystem.shared.play(.defaultButtonUp)
                    appState.startTimer()
                }
            )
            .offset(x: 38, y: 68)

            // Second Interactive Digit Box (always displays 00..59 clearly)
            InteractiveDigitBox(
                text: $appState.secondText,
                maxValue: 59,
                isFocused: $isSecondFocused,
                focusRequestToken: secondFocusToken,
                onAdjust: { delta in
                    appState.adjustSecond(delta)
                },
                onSwitchSide: {
                    minuteFocusToken += 1
                },
                onSubmit: {
                    AudioSystem.shared.play(.defaultButtonUp)
                    appState.startTimer()
                }
            )
            .offset(x: 208, y: 68)

            // Minute Up Button (20 x 20, left: 102, top: 36)
            CuteIconButton(
                image: ResourceLoader.shared.nsImage("Image/Icon/UpDownButton-Up.png"),
                width: 28,
                height: 28,
                iconWidth: 20,
                iconHeight: 20,
                enableLongPressRepeat: true,
                action: { appState.adjustMinute(1) },
                onRepeatTick: { appState.adjustMinute(1) }
            )
            .offset(x: 98, y: 32)

            // Minute Down Button (20 x 20, left: 102, top: 261)
            CuteIconButton(
                image: ResourceLoader.shared.nsImage("Image/Icon/UpDownButton-Down.png"),
                width: 28,
                height: 28,
                iconWidth: 20,
                iconHeight: 20,
                enableLongPressRepeat: true,
                action: { appState.adjustMinute(-1) },
                onRepeatTick: { appState.adjustMinute(-1) }
            )
            .offset(x: 98, y: 257)

            // Second Up Button (20 x 20, left: 270, top: 36)
            CuteIconButton(
                image: ResourceLoader.shared.nsImage("Image/Icon/UpDownButton-Up.png"),
                width: 28,
                height: 28,
                iconWidth: 20,
                iconHeight: 20,
                enableLongPressRepeat: true,
                action: { appState.adjustSecond(1) },
                onRepeatTick: { appState.adjustSecond(1) }
            )
            .offset(x: 266, y: 32)

            // Second Down Button (20 x 20, left: 270, top: 261)
            CuteIconButton(
                image: ResourceLoader.shared.nsImage("Image/Icon/UpDownButton-Down.png"),
                width: 28,
                height: 28,
                iconWidth: 20,
                iconHeight: 20,
                enableLongPressRepeat: true,
                action: { appState.adjustSecond(-1) },
                onRepeatTick: { appState.adjustSecond(-1) }
            )
            .offset(x: 266, y: 257)

            // Start Button (85 x 39, right: 48 -> left: 261, top: 283)
            CuteIconButton(
                image: ResourceLoader.shared.localizedTextImage("Start", language: appState.language),
                width: 85,
                height: 39,
                iconWidth: 85,
                iconHeight: 39,
                action: {
                    appState.startTimer()
                }
            )
            .offset(x: 261, y: 283)
        }
        .frame(width: 394, height: 344, alignment: .topLeading)
    }
}
