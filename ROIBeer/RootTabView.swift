import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var vm: ROIViewModel
    @State private var selection: Tab = .calculator

    var body: some View {
        TabView(selection: $selection) {
            // Banner anchors to the stack (not the screen) so it stays put —
            // no unload/reload flicker when pushing Breakdown or Settings.
            NavigationStack { ROICalculatorScreen() }
                .adMobBannerPlacement()
                .tabItem { Label(NSLocalizedString(Tab.calculator.titleKey, comment: ""), systemImage: Tab.calculator.systemImage) }
                .tag(Tab.calculator)

            NavigationStack { MugClubListView() }
                .adMobBannerPlacement()
                .tabItem { Label(NSLocalizedString(Tab.saved.titleKey, comment: ""), systemImage: Tab.saved.systemImage) }
                .tag(Tab.saved)
                .badge(vm.savedEntries.isEmpty ? 0 : vm.savedEntries.count)

            NavigationStack { ToolsScreen() }
                .adMobBannerPlacement()
                .tabItem {
                    Label(
                        NSLocalizedString(Tab.tools.titleKey, value: Tab.tools.titleFallback, comment: ""),
                        systemImage: Tab.tools.systemImage
                    )
                }
                .tag(Tab.tools)
        }
    }
}
