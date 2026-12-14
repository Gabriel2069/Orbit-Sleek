import SwiftUI
import Foundation
import MacCleanKit

/// Finite system diagnostics. The view is retained by ContentView, so
/// visibility participates in task identity and cancels work on navigation.
struct SystemHealthView: View {
    @Environment(\.moduleIsSelected) private var visible
    @State private var collector = SystemStatsCollector()
    @State private var snapshot: SystemStatsCollector.SystemStats?
    @State private var sampledAt: Date?
    @State private var thermalState: ProcessInfo.ThermalState = .nominal
    @State private var request = 0
    @State private var busy = false

    private struct SampleKey: Equatable {
        let visible: Bool
        let request: Int
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    OrbitModuleIcon(symbol: "waveform.path.ecg", size: 52)
                    VStack(alignment: .leading) {
                        Text(L10n.tr("系统状态", "System Health", "Состояние системы")).font(.system(size: 27, weight: .semibold))
                        if let sampledAt {
                            Text(sampledAt.formatted(date: .omitted, time: .standard))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    if busy { ProgressView().controlSize(.small) }
                    Button { request &+= 1 } label: {
                        Label(L10n.tr("刷新", "Refresh", "Обновить"), systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(OrbitActionStyle(prominent: true))
                    .disabled(busy)
                }
                if let s = snapshot {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 12)], spacing: 12) {
                        metricCard(label: "CPU", symbol: "cpu", fraction: s.cpuUsage)
                        metricCard(label: "GPU", symbol: "gpu", fraction: s.gpuUsage)
                        metricCard(label: L10n.tr("内存", "Memory", "Память"), symbol: "memorychip",
                                   fraction: s.memoryTotal > 0 ? Double(s.memoryUsed) / Double(s.memoryTotal) : nil)
                        metricCard(label: L10n.tr("电池", "Battery", "Батарея"), symbol: "battery.75percent", fraction: s.batteryLevel)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        row("CPU", percent(s.cpuUsage))
                        row("GPU", percent(s.gpuUsage))
                        row(L10n.tr("内存", "Memory", "Память"), s.memoryUsed > 0 ? "\(bytes(s.memoryUsed)) / \(bytes(s.memoryTotal))" : unavailable)
                        row("Swap", bytes(s.swapUsed))
                        row(L10n.tr("可用空间", "Free storage", "Свободное место"), s.diskTotal > 0 ? "\(bytes(s.diskFree)) / \(bytes(s.diskTotal))" : unavailable)
                        row(L10n.tr("电池", "Battery", "Батарея"), percent(s.batteryLevel))
                        row(L10n.tr("电池健康", "Battery health", "Здоровье батареи"), percent(s.batteryHealth))
                        row(L10n.tr("电池循环次数", "Battery cycles", "Циклы батареи"), s.batteryCycleCount.map { String($0) } ?? unavailable)
                        row(L10n.tr("电池温度", "Battery temperature", "Температура батареи"), s.batteryTemperature.map { String(format: "%.1f °C", $0) } ?? unavailable)
                        row(L10n.tr("温度状态", "Thermal state", "Тепловое состояние"), thermalDescription)
                    }
                    .padding(17)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(OrbitGlassSurface(radius: 19))
                } else if !busy {
                    Text(unavailable).foregroundStyle(.secondary)
                }
                Text(L10n.tr("按需采样，不进行持续监控。", "On-demand sampling; no continuous monitoring.", "Выборка по запросу, без постоянного мониторинга."))
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .task(id: SampleKey(visible: visible, request: request)) {
            guard visible else { busy = false; return }
            busy = true
            // Prime CPU tick counters; the second sample represents the interval.
            _ = await collector.collect()
            do { try await Task.sleep(for: .milliseconds(800)) }
            catch { return }
            guard !Task.isCancelled else { return }
            let value = await collector.collect()
            guard !Task.isCancelled else { return }
            snapshot = value
            thermalState = ProcessInfo.processInfo.thermalState
            sampledAt = Date()
            busy = false
        }
    }

    private func metricCard(label: String, symbol: String, fraction: Double?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                OrbitModuleIcon(symbol: symbol, size: 34)
                Text(label).font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            SleekProgressDial(fraction: fraction, size: 108)
                .frame(maxWidth: .infinity)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OrbitGlassSurface(radius: 19))
    }
    private func row(_ label: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(label).foregroundStyle(.secondary).fixedSize(horizontal: true, vertical: false)
                Spacer(minLength: 8)
                Text(value).monospacedDigit().fixedSize(horizontal: true, vertical: false)
            }
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(label).foregroundStyle(.secondary)
                Text(value).monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private var unavailable: String { L10n.tr("不可用", "Unavailable", "Недоступно") }
    private func percent(_ fraction: Double?) -> String {
        guard let fraction, fraction.isFinite, (0...1).contains(fraction) else { return unavailable }
        return fraction.formatted(.percent.precision(.fractionLength(0)))
    }
    private func bytes(_ value: UInt64) -> String { FileSizeFormatter.format(value) }
    private var thermalDescription: String {
        switch thermalState {
        case .nominal: L10n.tr("正常", "Nominal", "Норма")
        case .fair: L10n.tr("轻度升高", "Fair", "Умеренно")
        case .serious: L10n.tr("高", "Serious", "Высокое")
        case .critical: L10n.tr("严重", "Critical", "Критическое")
        @unknown default: unavailable
        }
    }
}
