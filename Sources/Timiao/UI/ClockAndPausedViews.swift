import SwiftUI

// MARK: - ClockView (matches WPF ClockControl)

struct ClockView: View {
    let timeText: String

    var body: some View {
        // WPF: Margin="15,0,17,0" inside 394x344 -> 362x344 Viewbox
        Text(timeText)
            .font(ResourceLoader.shared.numberFont(size: 270))
            .foregroundColor(Color(hex: 0x656565))
            .lineLimit(1)
            .minimumScaleFactor(0.2)
            .frame(width: 362, height: 344, alignment: .center)
            .padding(.leading, 15)
            .padding(.trailing, 17)
            .offset(y: -8)
            .allowsHitTesting(false)
    }
}

// MARK: - PausedOverlayView (matches WPF PausedUiControl)

struct PausedOverlayView: View {
    let timeText: String
    let language: AppLanguage

    var body: some View {
        ZStack {
            Color(hex: 0x898989)

            // WPF: Width="311" Height="101" Margin="-5,-170,0,0"
            Image(nsImage: ResourceLoader.shared.localizedTextImage("Paused", language: language))
                .resizable()
                .interpolation(.high)
                .frame(width: 311, height: 101)
                .offset(x: -2.5, y: -85)

            // WPF: Viewbox Width="110" Height="100" Margin="195,35,0,0"
            Text(timeText)
                .font(ResourceLoader.shared.numberFont(size: 82))
                .foregroundColor(Color(hex: 0x656565))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .frame(width: 110, height: 100)
                .offset(x: 97.5, y: 17.5)
        }
        .frame(width: 394, height: 344)
        .allowsHitTesting(false)
    }
}
