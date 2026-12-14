import SwiftUI

// MARK: - MainCardView (matches WPF MainWindow 434x384 outer / 394x344 inner card)

struct MainCardView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        ZStack {
            // Card Background + Soft Drop Shadow (matching WPF DropShadowEffect BlurRadius=20 Opacity=0.25 #5B5B5B)
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white)
                .frame(width: 394, height: 344)
                .shadow(color: Color(hex: 0x5B5B5B, alpha: 0.25), radius: 10, x: 0, y: 0)

            // Clipped Content Layers (exact Z-order from MainWindow.xaml)
            ZStack(alignment: .topLeading) {
                // Base native drag surface so dragging works anywhere on the card
                WindowDragView()
                    .frame(width: 394, height: 344)

                // Layer 1: Giant Countdown Clock
                ClockView(timeText: appState.formattedRemainingTime)

                // Layer 2: Paused Overlay
                if appState.phase == .paused {
                    PausedOverlayView(
                        timeText: appState.formattedRemainingTime,
                        language: appState.language
                    )
                }

                // Layer 3: Interactive Cats (Black Cat = Reset, Yellow Cat = Pause/Resume)
                if appState.phase != .setting {
                    BlackCatView(appState: appState)
                    YellowCatView(appState: appState)
                }

                // Layer 4: Time Setup Screen
                if appState.phase == .setting {
                    TimingView(appState: appState)
                }

                // Layer 5: Settings Overlay
                if appState.isSettingsOpen {
                    SettingOverlayView(appState: appState)
                }

                // Layer 6: Top Title Bar (draggable strip + Setting, Tuck to Menu Bar, Quit)
                ZStack(alignment: .topTrailing) {
                    WindowDragView()
                        .frame(width: 394, height: 40)

                    HStack(spacing: 2) {
                        Spacer()

                        CuteToggleButton(
                            image: ResourceLoader.shared.nsImage("Image/Icon/Setting.png"),
                            width: 52,
                            height: 24,
                            iconWidth: 41,
                            iconHeight: 21,
                            iconOffset: CGSize(width: 0, height: 2),
                            isChecked: $appState.isSettingsOpen
                        )

                        CuteIconButton(
                            image: ResourceLoader.shared.nsImage("Image/Icon/Minimum.png"),
                            width: 24,
                            height: 24,
                            iconWidth: 17,
                            iconHeight: 6,
                            showHoverBackground: true,
                            action: {
                                appState.onMinimizeToMenuBar?()
                            }
                        )
                        .help(appState.language == .chinese ? "收纳到顶部状态栏" : "Hide to Menu Bar")

                        CuteIconButton(
                            image: ResourceLoader.shared.nsImage("Image/Icon/Close.png"),
                            width: 24,
                            height: 24,
                            iconWidth: 16,
                            iconHeight: 18,
                            showHoverBackground: true,
                            action: {
                                appState.onQuitApp?()
                            }
                        )
                        .help(appState.language == .chinese ? "退出时喵" : "Quit Timiao")
                    }
                    .padding(.top, 8)
                    .padding(.trailing, 17)
                }
                .frame(width: 394, height: 40, alignment: .topTrailing)
            }
            .frame(width: 394, height: 344)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .frame(width: 434, height: 384)
        .background(Color.clear)
    }
}
