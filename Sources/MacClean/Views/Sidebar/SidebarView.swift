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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var navigationSelection
    @State private var lastTool: [SidebarSection: SidebarItem] = [:]

    public init(selection: Binding<SidebarItem?>) { self._selection = selection }

    private var navigationKey: String {
        selection == .settings ? "settings" : (selection?.section.rawValue ?? "none")
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 11) {
                SleekBrandMark()
                    .padding(5)
                    .frame(width: 42, height: 42)
                    .background(OrbitGlassSurface(radius: 11, selected: true))
                VStack(alignment: .leading, spacing: 2) {
                    Text("ORBIT").font(.system(size: 10, weight: .semibold)).tracking(2.4)
                    Text("Sleek").font(.system(size: 23, weight: .semibold))
                }
            }
            .padding(.leading, 4)
            .padding(.bottom, 13)
            .accessibilityElement(children: .combine)

            ScrollView {
                VStack(alignment: .leading, spacing: 9) {
                    ForEach(SidebarSection.allCases) { section in
                        let active = selection != .settings && selection?.section == section
                        navigationRow(title: section.navigationTitle,
                                      symbol: section.navigationTheme.orbitSymbol,
                                      theme: section.navigationTheme, active: active) {
                            if !active { selection = lastTool[section] ?? section.items.first }
                        }
                    }
                    Rectangle().fill(OrbitPalette.edge(scheme))
                        .frame(height: 1).padding(.vertical, 7)
                    navigationRow(title: SidebarItem.settings.title, symbol: "gearshape",
                                  theme: .settings, active: selection == .settings) {
                        if selection != .settings { selection = .settings }
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)

            VStack(alignment: .leading, spacing: 6) {
                Text("Orbit Midnight").font(.caption).foregroundStyle(.secondary)
                Text("v\(SelfUpdateController.shared.installedVersion)")
                    .font(.caption2.monospacedDigit()).foregroundStyle(.tertiary)
            }
            .padding(10)
        }
        .padding(14)
        .frame(width: AppLanguage.current.resolved == .de ? 220 : 190)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(OrbitGlassSurface(radius: 22, material: true))
        .animation(reduceMotion ? nil : OrbitMotion.page, value: navigationKey)
        .onChange(of: selection, initial: true) { _, item in
            if let item, item != .settings, item.isSleekAvailable { lastTool[item.section] = item }
        }
    }

    private func navigationRow(title: String, symbol: String, theme: ModuleTheme,
                               active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                OrbitModuleIcon(symbol: symbol, size: 27)
                    .environment(\.sleekDomainTheme, theme)
                Text(title).font(.system(size: 13, weight: active ? .semibold : .regular))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Capsule().fill(OrbitPalette.accent(scheme))
                    .frame(width: 3, height: 17)
                    .opacity(active ? 1 : 0)
            }
            .padding(7)
            .background {
                if active {
                    OrbitGlassSurface(radius: 12, selected: true)
                        .matchedGeometryEffect(id: "orbit-navigation", in: navigationSelection)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(OrbitCardButtonStyle(radius: 12))
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}

// Preserve this style for the existing secondary domain navigation.
struct SleekNavigationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(OrbitHoverFeedback(radius: 10, pressed: configuration.isPressed))
    }
}
