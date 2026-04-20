import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var vm: ROIViewModel
    @State private var selection: Tab = .calculator

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { ROICalculatorScreen().adMobBannerPlacement() }
                .tabItem { Label(NSLocalizedString(Tab.calculator.titleKey, comment: ""), systemImage: Tab.calculator.systemImage) }
                .tag(Tab.calculator)

            NavigationStack { MugClubListView().adMobBannerPlacement() }
                .tabItem { Label(NSLocalizedString(Tab.saved.titleKey, comment: ""), systemImage: Tab.saved.systemImage) }
                .tag(Tab.saved)
                .badge(vm.savedEntries.isEmpty ? 0 : vm.savedEntries.count)
        }
    }
}
