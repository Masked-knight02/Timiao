import AppKit
import SwiftUI

// MARK: - SettingOverlayView (matches WPF SettingUiControl)

struct SettingOverlayView: View {
    @ObservedObject var appState: AppState

    @State private var isVolumePopupVisible = false
    @State private var isStaffHovered = false

    private let repoURL = URL(string: "https://github.com/Masked-knight02/Meowly-")!

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Full-card tap target to close settings (WPF CloseButton)
            Color.black.opacity(0.001)
                .frame(width: 394, height: 344)
                .onTapGesture {
                    AudioSystem.shared.play(.defaultButtonDown)
                    appState.isLanguageMenuOpen = false
                    appState.isSettingsOpen = false
                }

            // Decorative WavePoint 1 (220 x 276 at 10, 6)
            Image(nsImage: ResourceLoader.shared.nsImage("Image/Other/WavePoint.png"))
                .resizable()
                .interpolation(.high)
                .frame(width: 220, height: 276)
                .offset(x: 10, y: 6)
                .allowsHitTesting(false)

            // Settings floating card (228 x 286 at 148, 42)
            ZStack(alignment: .topLeading) {
                // Upward pointer arrow
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Icon/WhiteArrow.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 16, height: 11)
                    .offset(x: 141, y: -9)

                // White rounded background with drop shadow
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
                    .frame(width: 228, height: 286)
                    .shadow(color: Color(hex: 0x7A7A7A, alpha: 0.2), radius: 10, x: 0, y: 0)

                // Decorative WavePoint 2
                Image(nsImage: ResourceLoader.shared.nsImage("Image/Other/WavePoint.png"))
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 220, height: 276)
                    .offset(x: 4, y: 6)
                    .allowsHitTesting(false)

                // Top Half (brand, version, github, info)
                ZStack(alignment: .topLeading) {
                    Image(nsImage: ResourceLoader.shared.nsImage("Image/Other/DivideLine.png"))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 193, height: 72)
                        .offset(x: 20, y: 55)

                    Image(nsImage: ResourceLoader.shared.nsImage("Image/Icon/Logo.png"))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 115, height: 114)
                        .offset(x: 13, y: 17)

                    Image(nsImage: ResourceLoader.shared.nsImage("Image/Other/Version.png"))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 46, height: 18)
                        .offset(x: 132, y: 42)

                    // GitHub Button (43 x 43 at 126, 71)
                    CuteIconButton(
                        image: ResourceLoader.shared.nsImage("Image/Icon/Github.png"),
                        width: 43,
                        height: 43,
                        iconWidth: 43,
                        iconHeight: 43,
                        action: {
                            NSWorkspace.shared.open(repoURL)
                        }
                    )
                    .offset(x: 126, y: 71)

                    // AppInfo / Staff Button (42 x 43 at 172, 71)
                    CuteIconButton(
                        image: ResourceLoader.shared.nsImage("Image/Icon/AppInfo.png"),
                        width: 42,
                        height: 43,
                        iconWidth: 42,
                        iconHeight: 43,
                        action: {
                            isStaffHovered.toggle()
                        }
                    )
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.15)) {
                            isStaffHovered = hovering
                        }
                    }
                    .offset(x: 172, y: 71)
                }

                // Bottom Half (volume + language, offset y: 142 relative to card)
                ZStack(alignment: .topLeading) {
                    // Labels (Volume / Language)
                    Image(nsImage: ResourceLoader.shared.localizedTextImage("SettingTitle", language: appState.language))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 76, height: 64)
                        .offset(x: 28, y: 32)
                        .allowsHitTesting(false)

                    // Volume Slider
                    CuteVolumeSlider(
                        volume: $appState.volume,
                        isPopupVisible: $isVolumePopupVisible
                    )
                    .offset(x: 95, y: 38)

                    // Volume numeric badge popup
                    if isVolumePopupVisible {
                        ZStack {
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Color(hex: 0x696969))
                                .shadow(color: Color(hex: 0x7A7A7A, alpha: 0.25), radius: 5, x: 0, y: 0)

                            Text("\(appState.volume)")
                                .font(ResourceLoader.shared.spacingFont(size: 18))
                                .foregroundColor(Color(hex: 0xFFD700))
                        }
                        .frame(width: 46, height: 24)
                        .offset(x: 128, y: 10)
                        .allowsHitTesting(false)
                        .transition(.opacity)
                    }

                    // Language Toggle
                    CuteToggleButton(
                        image: ResourceLoader.shared.nsImage(
                            appState.language == .chinese
                                ? "Image/Text/Chinese/Chinese.png"
                                : "Image/Text/English/English.png"
                        ),
                        width: 80,
                        height: 28,
                        iconWidth: 71,
                        iconHeight: 24,
                        isChecked: $appState.isLanguageMenuOpen
                    )
                    .offset(x: 117, y: 70)

                    // Language dropdown popup (#FFCA00, 105 x 74)
                    if appState.isLanguageMenuOpen {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(hex: 0xFFCA00))
                                .shadow(color: Color(hex: 0x7A7A7A, alpha: 0.2), radius: 8, x: 0, y: 0)

                            VStack(spacing: 4) {
                                CuteIconButton(
                                    image: ResourceLoader.shared.nsImage("Image/Text/Chinese/Chinese.png"),
                                    width: 80,
                                    height: 28,
                                    iconWidth: 71,
                                    iconHeight: 24,
                                    action: {
                                        appState.language = .chinese
                                        appState.isLanguageMenuOpen = false
                                    }
                                )

                                CuteIconButton(
                                    image: ResourceLoader.shared.nsImage("Image/Text/English/English.png"),
                                    width: 80,
                                    height: 28,
                                    iconWidth: 71,
                                    iconHeight: 24,
                                    action: {
                                        appState.language = .english
                                        appState.isLanguageMenuOpen = false
                                    }
                                )
                            }
                        }
                        .frame(width: 105, height: 74)
                        .offset(x: 104, y: -7)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                }
                .offset(y: 142)

                // Staff / About card shown on hover over Info icon
                if isStaffHovered {
                    VStack(spacing: 6) {
                        Text("Timiao · 时喵")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(hex: 0x4A463C))
                        Text("macOS Native v1.0")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Color(hex: 0x8A8A8A))
                        Divider().padding(.vertical, 2)
                        Text(appState.language == .chinese
                             ? "致敬 Easy Cat Timer\n原版美术/程序：絮大王\nmacOS 复刻：Timiao"
                             : "Inspired by Easy Cat Timer\nOriginal Art: xudawang\nmacOS Port: Timiao")
                            .font(.system(size: 10))
                            .foregroundColor(Color(hex: 0x656565))
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                    }
                    .padding(10)
                    .frame(width: 142)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: Color(hex: 0x5B5B5B, alpha: 0.28), radius: 8, x: 0, y: 2)
                    )
                    .offset(x: -10, y: 120)
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }
            }
            .offset(x: 148, y: 37)
        }
        .frame(width: 394, height: 344, alignment: .topLeading)
        .onAppear {
            appState.isLanguageMenuOpen = false
        }
    }
}
