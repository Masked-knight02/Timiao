import SwiftUI

// MARK: - TimingView (matches WPF TimingControl)

struct TimingView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Solid white card background
            Color.white
                .frame(width: 394, height: 344)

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

            // Colon ":" (FontSize 240, #656565, left: 185, top: 40)
            Text(":")
                .font(ResourceLoader.shared.numberFont(size: 240))
                .foregroundColor(Color(hex: 0x656565))
                .offset(x: 185, y: 12)
                .allowsHitTesting(false)

            // Minute TextBox (150 x 200 clipped, left: 36, top: 62)
            NumericDigitField(
                text: $appState.minuteText,
                maxValue: 99,
                onScrollDelta: { delta in
                    appState.adjustMinute(delta)
                    AudioSystem.shared.play(.defaultButtonDown)
                },
                onSubmit: {
                    AudioSystem.shared.play(.defaultButtonUp)
                    appState.startTimer()
                }
            )
            .frame(width: 150, height: 220)
            .offset(y: -20)
            .frame(width: 150, height: 200, alignment: .top)
            .clipped()
            .offset(x: 36, y: 62)

            // Second TextBox (150 x 200 clipped, right: 36 -> left: 208, top: 62)
            NumericDigitField(
                text: $appState.secondText,
                maxValue: 59,
                onScrollDelta: { delta in
                    appState.adjustSecond(delta)
                    AudioSystem.shared.play(.defaultButtonDown)
                },
                onSubmit: {
                    AudioSystem.shared.play(.defaultButtonUp)
                    appState.startTimer()
                }
            )
            .frame(width: 150, height: 220)
            .offset(y: -20)
            .frame(width: 150, height: 200, alignment: .top)
            .clipped()
            .offset(x: 208, y: 62)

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
