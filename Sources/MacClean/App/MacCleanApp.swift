import SwiftUI
import AppKit
import MacCleanKit

@main
struct MacCleanApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var appState = AppState()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage(AppLanguage.defaultsKey, store: SharedAppState.defaults) private var appLanguageRaw = AppLanguage.system.rawValue
    @State private var showOnboarding = false

    init() {
        // Release smoke check uses the actual application executable and bundle.
        // It neither starts a window nor connects to the network.
        if CommandLine.arguments.contains("--verify-signed-updater") {
            guard SelfUpdateConfiguration.orbitSleek(
                infoDictionary: Bundle.main.infoDictionary ?? [:],
                bundleIdentifier: Bundle.main.bundleIdentifier) != nil else {
                FileHandle.standardError.write(Data("ERROR: packaged executable does not recognize the signed updater\n".utf8))
                exit(1)
            }
            print("Orbit Sleek packaged executable recognizes signed in-app update configuration")
            exit(0)
        }
        AppLanguage.registerDefault(.system)
    }

    private var appLanguage: AppLanguage {
        AppLanguage(rawValue: appLanguageRaw) ?? .fallback
    }

    var body: some Scene {
        // A single Window (not WindowGroup) so reopening the app, or following
        // a macclean:// deeplink from the menu bar while a window already
        // exists, reuses the one window instead of spawning a second. Combined
        // with LSMultipleInstancesProhibited in Info.plist (which keeps macOS
        // from launching a second process), the user never ends up with two
        // copies of the main window.
        Window(MCConstants.appName, id: "main") {
            ContentView()
                .environment(appState)
                .environment(\.locale, Locale(identifier: appLanguage.localeIdentifier))
                .id(appLanguage.rawValue)
                .frame(minWidth: 800, minHeight: 550)
                .sheet(isPresented: $showOnboarding) {
                    OnboardingView(isPresented: $showOnboarding)
                        .environment(\.locale, Locale(identifier: appLanguage.localeIdentifier))
                        .environment(\.layoutDirection, appLanguage.isRightToLeft ? .rightToLeft : .leftToRight)
                        .id(appLanguage.rawValue)
                }
                .onAppear {
                    if !hasCompletedOnboarding {
                        showOnboarding = true
                        hasCompletedOnboarding = true
                    }
                }
                .onOpenURL { url in
                    // Expect exactly macclean://module/<slug> — one path
                    // segment (pathComponents is ["/", "<slug>"]). Reject
                    // malformed multi-segment URLs rather than guessing.
                    guard url.scheme == "orbitsleek", url.host == "module",
                          url.pathComponents.count == 2,
                          let id = url.pathComponents.last,
                          let item = SidebarItem(deepLinkID: id), item.isSleekAvailable else { return }
                    appState.selectedSidebarItem = item
                }
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1100, height: 730)
        // Keep the standard "Settings…" menu item + Cmd-comma, but route
        // them to the in-app page (the separate Settings window is gone).
        .commands {
            CommandGroup(after: .appInfo) {
                if SelfUpdateController.shared.usesInAppUpdates {
                    Button(L10n.tr("检查更新…", "Check for Updates…", "Проверить обновления…")) {
                        SelfUpdateController.shared.checkForUpdates()
                    }
                    .disabled(!SelfUpdateController.shared.canRequestManualCheck)
                }
            }
            CommandGroup(replacing: .appSettings) {
                Button(L10n.tr("设置…", "Settings…", "Настройки…")) {
                    appState.selectedSidebarItem = .settings
                }
                .keyboardShortcut(",", modifiers: .command)
            }
            CommandGroup(after: .sidebar) {
                Button(L10n.tr("扫描", "Scan", "Сканировать")) {
                    appState.requestScanShortcut()
                }
                .keyboardShortcut("r", modifiers: .command)

                Button(L10n.tr("清理所选项目", "Clean Selected", "Очистить выбранное")) {
                    appState.requestCleanShortcut()
                }
                .keyboardShortcut("k", modifiers: .command)

                Divider()

                ForEach(1...9, id: \.self) { digit in
                    if let item = SidebarItem.item(forShortcutDigit: digit) {
                        Button(item.title) {
                            appState.selectedSidebarItem = item
                        }
                        .keyboardShortcut(KeyEquivalent(Character(String(digit))), modifiers: .command)
                    }
                }
            }
        }
    }

}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // Only a prepared installer needs update-specific Quit coordination;
        // ordinary Quit retains the application's existing behavior.
        return SelfUpdateController.shared.prepareForTermination(sender)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppearanceManager.applyStored()
        SelfUpdateController.shared.start()
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
