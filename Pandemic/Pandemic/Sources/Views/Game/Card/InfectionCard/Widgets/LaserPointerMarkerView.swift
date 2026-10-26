import SwiftUI

struct LaserPointerMarkerView: View {
    var size: CGFloat = 32

    private let pink = Color(
        red: 1.0,
        green: 0.25,
        blue: 0.48
    )

    var body: some View {
        ZStack {
            // 広範囲に広がる淡い光
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            pink.opacity(0.35),
                            pink.opacity(0.16),
                            pink.opacity(0.04),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .blur(radius: size * 0.12)

            // 中心付近の強い発光
            Circle()
                .fill(pink.opacity(0.55))
                .frame(
                    width: size * 0.42,
                    height: size * 0.42
                )
                .blur(radius: size * 0.13)

            // 明るい中心点
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            .white.opacity(0.95),
                            pink.opacity(0.9),
                            pink.opacity(0.45)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.13
                    )
                )
                .frame(
                    width: size * 0.22,
                    height: size * 0.22
                )
                .blur(radius: size * 0.025)
        }
        .frame(width: size, height: size)
        // 地図操作のタッチを妨げない
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
