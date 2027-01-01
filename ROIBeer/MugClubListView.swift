import SwiftUI

struct MugClubListView: View {
    @EnvironmentObject private var vm: ROIViewModel
    @State private var searchText: String = ""

    private var filteredEntries: [MugClubEntry] {
        vm.savedEntries.enumerated().filter { _, entry in
            if searchText.isEmpty { return true }
            return entry.name.localizedCaseInsensitiveContains(searchText)
        }.map { $0.element }
    }

    private var stats: (count: Int, good: Int, avgNet: Double) {
        let entries = vm.savedEntries
        guard !entries.isEmpty else { return (0, 0, 0) }
        let summaries = entries.map { vm.computeSummary(for: $0) }
        let goodCount = summaries.filter { $0.netValue >= 0 }.count
        let avgNet = summaries.map(\.netValue).reduce(0, +) / Double(summaries.count)
        return (entries.count, goodCount, avgNet)
    }

    private var strongestEntry: MugClubEntry? {
        vm.savedEntries.max {
            vm.computeSummary(for: $0).netValue < vm.computeSummary(for: $1).netValue
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            AppCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text(NSLocalizedString("list_saved_clubs", comment: ""))
                        .font(AppTheme.Fonts.display(28, weight: .bold))

                    Text(summaryText)
                        .font(.callout)
                        .foregroundStyle(.secondary)

                    if let strongestEntry {
                        Text(String(
                            format: NSLocalizedString("list_best_bet_fmt", comment: "%@ club name"),
                            strongestEntry.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : strongestEntry.name
                        ))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal)

            List {
                if filteredEntries.isEmpty {
                    ContentUnavailableView {
                        Label(NSLocalizedString("empty_saved", comment: ""), systemImage: "tray")
                    } actions: {
                        Button(NSLocalizedString("button_add_sample", comment: "")) {
                            vm.addSampleEntry()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.gold)
                        .foregroundStyle(AppTheme.ink)
                    }
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredEntries, id: \.id) { entry in
                        let computed = vm.computedEntry(entry)
                        let summary = vm.computeSummary(for: computed)
                        NavigationLink {
                            ROIBreakdownView(entry: computed)
                        } label: {
                            AppCard {
                                HStack(alignment: .center, spacing: 12) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(computed.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : computed.name)
                                            .font(.headline)

                                        Text(NSLocalizedString(summary.netValue >= 0 ? "hero_status_worth_it" : "verdict_skip", comment: ""))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(summary.netValue >= 0 ? .green : .red)

                                        Text(String(
                                            format: NSLocalizedString("list_visits_net_fmt", comment: "%d visits, %@ net"),
                                            summary.realizedVisits,
                                            summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
                                        ))
                                            .font(.callout)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer(minLength: 8)

                                    Text("\(summary.neededVisits)")
                                        .font(.title3.bold())
                                        .monospacedDigit()
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(AppTheme.surfaceElevated)
                                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                vm.deleteEntry(entry)
                            } label: {
                                Label(NSLocalizedString("button_delete", comment: ""), systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button {
                                vm.duplicateEntry(entry)
                            } label: {
                                Label(NSLocalizedString("button_save_entry", comment: ""), systemImage: "plus.square.on.square")
                            }
                            .tint(AppTheme.gold)
                        }
                    }

                    if NativeAdStore.shared.isReady("clubs") {
                        AppCard {
                            NativeAdCard(slot: "clubs", drawsBackground: false)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                }
            }
            .listStyle(.plain)
            .claimsNativeAd("clubs", when: !filteredEntries.isEmpty)
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .automatic))
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(NSLocalizedString("title_saved", comment: ""))
        .background(AppBackground())
        .toolbar {
            if !vm.savedEntries.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) { vm.clearAllEntries() } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
    }

    private var summaryText: String {
        guard stats.count > 0 else {
            return "Save a few clubs so you can compare them later."
        }

        return "\(stats.count) saved, \(stats.good) worth keeping, average net \(stats.avgNet.formatted(.currency(code: SettingsStore.currencyCode)))."
    }
}
