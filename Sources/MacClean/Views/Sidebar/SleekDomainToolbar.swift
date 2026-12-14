import SwiftUI

struct SleekDomainToolbar: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selection: SidebarItem?
    let section: SidebarSection

    var body: some View {
        let accent = section.navigationTheme.accent(for: scheme)
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                OrbitModuleIcon(symbol: section.navigationTheme.orbitSymbol, size: 34)
                    .environment(\.sleekDomainTheme, section.navigationTheme)
                Text(section.navigationTitle).font(.system(size: 30, weight: .semibold))
                Spacer(minLength: 0)
            }
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: true) {
                    HStack(spacing: 6) {
                        ForEach(section.items) { item in
                            let active = selection == item
                            Button { if selection != item { selection = item } } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: item.icon).foregroundStyle(active ? accent : Color.secondary)
                                    Text(item.title).fontWeight(active ? .semibold : .medium).foregroundStyle(.primary)
                                }
                                .font(.system(size: 12))
                                .fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, 11).frame(minHeight: 34)
                                .background { RoundedRectangle(cornerRadius: 10).fill(accent.opacity(active ? 0.15 : 0)) }
                                .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(accent.opacity(active ? 0.42 : 0), lineWidth: 1) }
                                .contentShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(SleekNavigationButtonStyle())
                            .accessibilityAddTraits(active ? .isSelected : [])
                            .id(item)
                        }
                    }.padding(.bottom, 5)
                }
                .onChange(of: selection, initial: true) { _, item in
                    if let item, section.items.contains(item) {
                        withAnimation(reduceMotion ? nil : OrbitMotion.page) {
                            proxy.scrollTo(item, anchor: .center)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 26).padding(.top, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
