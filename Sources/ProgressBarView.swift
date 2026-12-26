import SwiftUI

struct ProgressBarView: View {
    let title: String
    let progress: Double
    let color: Color

    var body: some View {
        let value = progress.isFinite ? min(max(progress, 0), 1) : 0

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                Spacer()
                Text(String(format: "%.2f%%", value * 100))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))

                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [color.opacity(0.8), color]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * value)
                }
            }
            .frame(height: 12)
        }
    }
}
