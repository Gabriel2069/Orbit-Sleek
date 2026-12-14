import SwiftUI
import MacCleanKit

struct ContentView: View {
    @Environment(AppState.self) private var appState

    /// Module views the user has visited at least once. Once a view is here it
    /// stays in the hierarchy (hidden via opacity, NOT destroyed) when the user
    /// switches tabs — so in-flight scans keep running and large result lists
    /// don't re-render on every switch (fixes the switch-back lag and the
    /// mid-scan "cancel"). Views are created lazily on first visit so we don't
    /// front-load every module's `.task` (app discovery, login items, …) at
    /// launch.
    @State private var visited: Set<SidebarItem> = []
    @State private var updateCoordinator = UpdateCoordinator()
    @State private var selfUpdater = SelfUpdateController.shared
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Right-to-left applies inside the sidebar and the module panes, not to
    /// the outer window shell: keep the fixed sidebar on the left
    /// while individual panes respect the selected language.
    private var contentDirection: LayoutDirection {
        AppLanguage.current.isRightToLeft ? .rightToLeft : .leftToRight
    }

    var body: some View {
        @Bindable var state = appState

        // Click's fixed floating sidebar + independent detail surface.
        // Native Window/title bar remain; only the nested split layout is removed.
        HStack(spacing: 0) {
            SidebarView(selection: $state.selectedSidebarItem)
                .environment(\.layoutDirection, contentDirection)
                .padding(12)

            GeometryReader { detail in
                VStack(spacing: 8) {
                    if let current = appState.selectedSidebarItem, current != .settings, current.section != .main {
                        SleekDomainToolbar(selection: $state.selectedSidebarItem, section: current.section)
                            .id(current.section)
                    }

                    // Explicitly constrain EVERY retained pane to the visible
                    // viewport. Opacity alone does not remove a hidden view's
                    // minimum-size demand from a ZStack.
                    GeometryReader { pane in
                        ZStack(alignment: .topLeading) {
                            ForEach(SidebarItem.allCases, id: \.self) { item in
                                if visited.contains(item) || item == appState.selectedSidebarItem {
                                    let isSelected = item == appState.selectedSidebarItem
                                    moduleView(for: item)
                                        .frame(width: max(0, pane.size.width), height: max(0, pane.size.height))
                                        .clipped()
                                        .opacity(isSelected ? 1 : 0)
                                        .offset(y: isSelected || reduceMotion ? 0 : 7)
                                        .allowsHitTesting(isSelected)
                                        .accessibilityHidden(!isSelected)
                                        .zIndex(isSelected ? 1 : 0)
                                        .animation(reduceMotion ? nil : OrbitMotion.page, value: isSelected)
                                        .environment(\.moduleIsSelected, isSelected)
                                        .environment(\.sleekDomainTheme, item.theme)
                                        .tint(item.theme.accent(for: scheme))
                                }
                            }

                            if appState.selectedSidebarItem == nil {
                                Text(L10n.tr("请从侧边栏选择一个模块", "Select a module from the sidebar", "Выберите модуль на боковой панели"))
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        .frame(width: max(0, pane.size.width), height: max(0, pane.size.height))
                        .clipped()
                    }
                }
                .frame(width: max(0, detail.size.width), height: max(0, detail.size.height))
                .clipped()
            }
            .environment(\.layoutDirection, contentDirection)
        }
        .environment(\.layoutDirection, .leftToRight)
        .background {
            // One continuous field, not two independently sized split panes.
            GradientBackgroundView(theme: appState.selectedSidebarItem?.theme ?? .smartScan)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .tint(OrbitPalette.accent(scheme))
        .disabled(selfUpdater.isPreparingInstallation)
        .overlay {
            if selfUpdater.isPreparingInstallation {
                SelfUpdatePreparationOverlay(
                    canCancel: selfUpdater.canCancelPreparation,
                    onCancel: { selfUpdater.cancelPreparation() })
                .environment(\.layoutDirection, contentDirection)
            }
        }
        .navigationTitle(MCConstants.appName)
        // Mark the current selection visited (runs initially too) so its view
        // is created on first visit and then retained.
        .onChange(of: appState.selectedSidebarItem, initial: true) { _, newValue in
            if let newValue { visited.insert(newValue) }
        }
        // Automatic update check: ~3s after launch (never blocks startup) and
        // again whenever the app becomes active. UpdateCoordinator throttles to
        // once per day and one popup per session.
        .task {
            try? await Task.sleep(for: .seconds(3))
            if !selfUpdater.usesInAppUpdates { await updateCoordinator.runCheckIfDue() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { if !selfUpdater.usesInAppUpdates { await updateCoordinator.runCheckIfDue() } }
            }
        }
        .alert(
            L10n.tr("发现新版本", "Update available", "Доступно обновление"),
            isPresented: Binding(
                get: { updateCoordinator.pendingUpdate != nil },
                set: { if !$0 { updateCoordinator.dismiss() } }
            ),
            presenting: updateCoordinator.pendingUpdate
        ) { pending in
            switch pending.action {
            case .brewCommand:
                Button(L10n.tr("复制升级命令", "Copy Upgrade Command", "Скопировать команду обновления")) {
                    updateCoordinator.performPrimaryAction()
                }
            case .openRelease:
                Button(L10n.tr("手动安装", "Manual installation", "Ручная установка")) {
                    updateCoordinator.performPrimaryAction()
                }
            }
            Button(L10n.tr("跳过此版本", "Skip This Version", "Пропустить эту версию")) {
                updateCoordinator.skip(pending.version)
            }
            Button(L10n.tr("稍后", "Later", "Позже"), role: .cancel) {
                updateCoordinator.dismiss()
            }
        } message: { pending in
            switch pending.action {
            case .brewCommand(let cmd):
                Text(L10n.tr(
                    "Orbit Sleek \(pending.version) 已发布。使用 Homebrew 升级：\n\(cmd)",
                    "Orbit Sleek \(pending.version) is available. Upgrade with Homebrew:\n\(cmd)",
                    "Доступна версия Orbit Sleek \(pending.version). Обновите через Homebrew:\n\(cmd)"))
            case .openRelease:
                Text(L10n.tr(
                    "Orbit Sleek \(pending.version) 已发布。此版本未启用安全的应用内更新，需要手动安装。",
                    "Orbit Sleek \(pending.version) is available. This build has no verified in-app update configuration and requires manual installation.",
                    "Доступна версия Orbit Sleek \(pending.version). Эта сборка требует ручной установки."))
            }
        }
    }

    @ViewBuilder
    private func moduleView(for item: SidebarItem) -> some View {
        switch item {
        case .smartScan:
            SmartScanView()
        case .systemJunk:
            SystemJunkView()
        case .mailAttachments:
            MailAttachmentsView()
        case .trashBins:
            TrashBinsView()
        case .diskHogs:
            DiskHogsView()
        case .projectJunk:
            ProjectJunkView()
        case .cleanHistory:
            CleanHistoryView()
        case .malwareRemoval:
            MalwareView()
        case .privacy:
            PrivacyView()
        case .browserExtensions:
            BrowserExtensionsView()
        case .wifiNetworks:
            WiFiNetworksView()
        case .appPermissions:
            AppPermissionsView()
        case .optimization:
            OptimizationView()
        case .maintenance:
            MaintenanceView()
        case .uninstaller:
            UninstallerView()
        case .unusedApps:
            UnusedAppsView()
        case .extensions:
            ExtensionsView()
        case .updater:
            UpdaterView()
        case .spaceLens:
            SpaceLensView()
        case .largeOldFiles:
            LargeOldFilesView()
        case .duplicates:
            DuplicatesView()
        case .shredder:
            ShredderView()
        case .settings:
            SettingsPageView()
        }
    }
}
