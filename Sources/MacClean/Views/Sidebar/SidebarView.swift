import SwiftUI
import MacCleanKit

public enum SidebarItem: String, CaseIterable, Identifiable {
    // Main
    case smartScan = "智能扫描"

    // Cleanup
    case systemJunk = "系统垃圾"
    case mailAttachments = "邮件附件"
    case trashBins = "废纸篓"

    // Protection
    case malwareRemoval = "恶意软件清理"
    case privacy = "隐私清理"
    case wifiNetworks = "已保存的 Wi-Fi"
    case appPermissions = "权限总览"

    // Performance
    case optimization = "优化"
    case maintenance = "维护"

    // Applications
    case uninstaller = "卸载器"
    case unusedApps = "未使用的应用"
    case extensions = "扩展"
    case updater = "应用更新"

    // Files
    case spaceLens = "空间透视"
    case largeOldFiles = "大文件与旧文件"
    case duplicates = "重复文件"
    case shredder = "文件粉碎"
    case browserExtensions = "浏览器扩展"

    // Cleanup, declared last so the ⌘1…⌘9 shortcuts above keep their digits
    case diskHogs = "开发者磁盘占用"
    // Listed under Cleanup (see `section`); declared last so it doesn't
    // shift the Cmd+1...9 shortcuts of the items above.
    case projectJunk = "项目垃圾"
    // Cleanup (declared last so the ⌘1-⌘9 shortcuts, which follow
    // declaration order, keep pointing at the same modules)
    case cleanHistory = "清理历史"

    // Footer (pinned below the list, not rendered in any section)
    case settings = "设置"

    public var isSleekAvailable: Bool { self != .malwareRemoval }

    public var id: String { rawValue }
    public var title: String { L10n.tr(rawValue) }

    /// Stable slug used in `macclean://module/<id>` deep links.
    public var deepLinkID: String {
        switch self {
        case .smartScan: "smart-scan"
        case .systemJunk: "system-junk"
        case .mailAttachments: "mail-attachments"
        case .trashBins: "trash-bins"
        case .malwareRemoval: "malware"
        case .privacy: "privacy"
        case .wifiNetworks: "wifi-networks"
        case .appPermissions: "app-permissions"
        case .optimization: "optimization"
        case .maintenance: "maintenance"
        case .uninstaller: "uninstaller"
        case .extensions: "extensions"
        case .updater: "updater"
        case .spaceLens: "space-lens"
        case .largeOldFiles: "large-old-files"
        case .duplicates: "duplicates"
        case .shredder: "shredder"
        case .browserExtensions: "browser-extensions"
        case .diskHogs: "disk-hogs"
        case .projectJunk: "project-junk"
        case .cleanHistory: "clean-history"
        case .unusedApps: "unused-apps"
        case .settings: "settings"
        }
    }

    public init?(deepLinkID: String) {
        guard let match = Self.allCases.first(where: { $0.deepLinkID == deepLinkID }) else { return nil }
        self = match
    }

    public var icon: String {
        switch self {
        case .smartScan: "sparkle.magnifyingglass"
        case .systemJunk: "trash.circle"
        case .mailAttachments: "paperclip.circle"
        case .trashBins: "trash"
        case .malwareRemoval: "shield.lefthalf.filled"
        case .privacy: "hand.raised.fill"
        case .wifiNetworks: "wifi"
        case .appPermissions: "lock.shield"
        case .optimization: "gauge.with.dots.needle.67percent"
        case .maintenance: "wrench.and.screwdriver"
        case .uninstaller: "xmark.app"
        case .extensions: "puzzlepiece.extension"
        case .updater: "arrow.triangle.2.circlepath"
        case .spaceLens: "chart.pie"
        case .largeOldFiles: "doc.richtext"
        case .duplicates: "plus.square.on.square"
        case .shredder: "scissors"
        case .browserExtensions: "puzzlepiece"
        case .diskHogs: "externaldrive.badge.xmark"
        case .projectJunk: "shippingbox"
        case .cleanHistory: "arrow.uturn.backward.circle"
        case .unusedApps: "app.badge.checkmark"
        case .settings: "gearshape"
        }
    }

    public var theme: ModuleTheme {
        switch self {
        case .smartScan: .smartScan
        case .systemJunk, .mailAttachments, .trashBins, .projectJunk, .diskHogs, .cleanHistory: .cleanup
        case .malwareRemoval, .privacy, .browserExtensions, .wifiNetworks, .appPermissions: .protection
        case .optimization, .maintenance: .performance
        case .uninstaller, .unusedApps, .extensions, .updater: .applications
        case .spaceLens, .largeOldFiles, .duplicates, .shredder: .files
        case .settings: .settings
        }
    }

    public var section: SidebarSection {
        switch self {
        case .smartScan: .main
        case .systemJunk, .mailAttachments, .trashBins, .projectJunk, .diskHogs, .cleanHistory: .cleanup
        case .malwareRemoval, .privacy, .browserExtensions, .wifiNetworks, .appPermissions: .protection
        case .optimization, .maintenance: .performance
        case .uninstaller, .unusedApps, .extensions, .updater: .applications
        case .spaceLens, .largeOldFiles, .duplicates, .shredder: .files
        case .settings: .main
        }
    }

    /// Modules jumpable via ⌘1…⌘9 (Settings excluded). Order matches
    /// `CaseIterable` / sidebar listing.
    public static var keyboardShortcutItems: [SidebarItem] {
        Array(allCases.filter { $0 != .settings && $0.isSleekAvailable }.prefix(9))
    }

    /// 1-based digit → sidebar item for ⌘1…⌘9. Returns nil out of range.
    public static func item(forShortcutDigit digit: Int) -> SidebarItem? {
        let items = keyboardShortcutItems
        guard digit >= 1, digit <= items.count else { return nil }
        return items[digit - 1]
    }
}

public enum SidebarSection: String, CaseIterable, Identifiable {
    case main = ""
    case cleanup = "清理"
    case protection = "防护"
    case performance = "性能"
    case applications = "应用"
    case files = "文件"

    public var id: String { rawValue }
    public var title: String { L10n.tr(rawValue) }

    public var items: [SidebarItem] {
        // .settings is pinned to the footer; it never renders inside a section.
        SidebarItem.allCases.filter { $0.section == self && $0 != .settings && $0.isSleekAvailable }
    }
}

extension SidebarSection {
    var navigationTitle: String { self == .main ? SidebarItem.smartScan.title : title }
    var navigationTheme: ModuleTheme {
        switch self {
        case .main: .smartScan
        case .cleanup: .cleanup
        case .protection: .protection
        case .performance: .performance
        case .applications: .applications
        case .files: .files
        }
    }
}

public struct SidebarView: View {
    @Binding var selection: SidebarItem?
    @Environment(\.colorScheme) private var scheme
    @State private var lastTool: [SidebarSection: SidebarItem] = [:]

    public init(selection: Binding<SidebarItem?>) { self._selection = selection }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                SleekBrandMark().frame(width: 43, height: 43)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ORBIT").font(.system(size: 10, weight: .semibold)).tracking(2.4)
                        .foregroundStyle(OrbitPalette.accent(scheme))
                    Text("Sleek").font(.system(size: 25, weight: .semibold))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 13).padding(.vertical, 18)
            .accessibilityElement(children: .combine)
            ScrollView {
                VStack(spacing: 5) {
                    ForEach(SidebarSection.allCases) { section in
                        let active = selection != .settings && selection?.section == section
                        Button {
                            if !active { selection = lastTool[section] ?? section.items.first }
                        } label: {
                            SleekNavigationLabel(title: section.navigationTitle,
                                symbol: section.navigationTheme.orbitSymbol,
                                accent: section.navigationTheme.accent(for: scheme), active: active)
                        }
                        .buttonStyle(SleekNavigationButtonStyle())
                        .accessibilityAddTraits(active ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 10)
            }
            .scrollBounceBehavior(.basedOnSize)
            Rectangle().fill(OrbitPalette.edge(scheme)).frame(height: 1).padding(.horizontal, 15)
            Button { selection = .settings } label: {
                SleekNavigationLabel(title: SidebarItem.settings.title, symbol: "gearshape",
                    accent: OrbitPalette.accent(scheme), active: selection == .settings)
            }
            .buttonStyle(SleekNavigationButtonStyle())
            .accessibilityAddTraits(selection == .settings ? .isSelected : [])
            .padding(.horizontal, 10).padding(.top, 8)
            Text("v\(SelfUpdateController.shared.installedVersion)")
                .font(.system(size: 10, design: .monospaced)).foregroundStyle(.tertiary)
                .padding(.horizontal, 23).padding(.vertical, 12)
        }
        .frame(minWidth: 198, idealWidth: 220, maxHeight: .infinity, alignment: .topLeading)
        .background(OrbitGlassSurface(radius: 22, material: true))
        .padding(8)
        .onChange(of: selection, initial: true) { _, item in
            if let item, item != .settings, item.isSleekAvailable { lastTool[item.section] = item }
        }
    }
}

private struct SleekNavigationLabel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let symbol: String
    let accent: Color
    let active: Bool

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2).fill(accent)
                .frame(width: 3, height: 22).opacity(active ? 1 : 0)
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [accent.opacity(0.25), accent.opacity(0.08)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: symbol).font(.system(size: 17, weight: .medium)).foregroundStyle(accent)
            }.frame(width: 34, height: 34)
            Text(title).font(.system(size: 14, weight: active ? .semibold : .medium))
                .foregroundStyle(.primary).lineLimit(2)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8).frame(minHeight: 49)
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [accent.opacity(0.20), accent.opacity(0.055)],
                                     startPoint: .leading, endPoint: .trailing))
                .opacity(active ? 1 : 0)
        }
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(accent.opacity(active ? 0.40 : 0), lineWidth: 1) }
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: active)
    }
}

// No scaling or row expansion: stable text and hit targets.
struct SleekNavigationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(SleekNavigationHover(pressed: configuration.isPressed))
    }
}
private struct SleekNavigationHover: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var enabled
    @State private var hovered = false
    let pressed: Bool
    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.primary.opacity(enabled ? (pressed ? 0.10 : hovered ? 0.055 : 0) : 0))
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        .onHover { hovered = $0 }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.13), value: hovered)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.09), value: pressed)
    }
}
