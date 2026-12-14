import SwiftUI
import MacCleanKit

public struct ProgressGauge: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let progress: Double
    let label: String
    let detail: String?
    let theme: ModuleTheme

    public init(progress: Double, label: String, detail: String? = nil, theme: ModuleTheme = .smartScan) {
        self.progress = progress
        self.label = label
        self.detail = detail
        self.theme = theme
    }

    public var body: some View {
        VStack(spacing: 16) {
            SleekProgressDial(fraction: progress, size: 164)
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)

            if let detail {
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

public struct SizeDisplay: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let size: UInt64
    let label: String

    public init(size: UInt64, label: String = L10n.tr("待清理", "to clean up", "к очистке")) {
        self.size = size
        self.label = label
    }

    public var body: some View {
        let parts = FileSizeFormatter.shortFormat(size)
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(parts.value)
                    .font(.system(size: 52, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(reduceMotion ? nil : OrbitMotion.page, value: parts.value)
                Text(parts.unit)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
        }
    }
}
