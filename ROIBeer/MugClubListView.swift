import SwiftUI

struct MugClubListView: View {
    private enum SavedFilter: String, CaseIterable, Identifiable {
        case all, worthIt, needsVisits

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return NSLocalizedString("filter_all", comment: "")
            case .worthIt: return NSLocalizedString("filter_worth_it", comment: "")
            case .needsVisits: return NSLocalizedString("filter_needs_visits", comment: "")
            }
        }
    }

    private enum SavedSort: String, CaseIterable, Identifiable {
        case bestNet, breakEven, name

        var id: String { rawValue }

        var title: String {
            switch self {
            case .bestNet: return NSLocalizedString("sort_best_net", comment: "")
            case .breakEven: return NSLocalizedString("sort_break_even", comment: "")
            case .name: return NSLocalizedString("sort_name", comment: "")
            }
        }
    }

    @EnvironmentObject private var vm: ROIViewModel
    @State private var searchText: String = ""
    @State private var filter: SavedFilter = .all
    @State private var sort: SavedSort = .bestNet
    @State private var showClearConfirm = false

    private var filteredEntries: [MugClubEntry] {
        let filtered = vm.savedEntries.filter { entry in
            let matchesSearch = searchText.isEmpty || entry.name.localizedCaseInsensitiveContains(searchText)
            let summary = vm.computeSummary(for: entry)
            let matchesFilter: Bool
            switch filter {
            case .all:
                matchesFilter = true
            case .worthIt:
                matchesFilter = summary.netValue >= 0
            case .needsVisits:
                matchesFilter = summary.netValue < 0
            }
            return matchesSearch && matchesFilter
        }

        return filtered.sorted { lhs, rhs in
            switch sort {
            case .bestNet:
                return vm.computeSummary(for: lhs).netValue > vm.computeSummary(for: rhs).netValue
            case .breakEven:
                return vm.computeSummary(for: lhs).neededVisits < vm.computeSummary(for: rhs).neededVisits
            case .name:
                let left = lhs.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : lhs.name
                let right = rhs.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : rhs.name
                return left.localizedCaseInsensitiveCompare(right) == .orderedAscending
            }
        }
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
                    HStack(alignment: .top, spacing: 12) {
                        AppIconBadge(systemName: "tray.full.fill", size: 46)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(NSLocalizedString("saved_clubs_title", comment: ""))
                                .font(AppTheme.Fonts.display(28, weight: .bold))

                            Text(summaryText)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if stats.count > 0 {
                        HStack(spacing: 10) {
                            MetricPill(
                                title: NSLocalizedString("saved_good_deals", comment: ""),
                                value: "\(stats.good)"
                            )
                            MetricPill(
                                title: NSLocalizedString("saved_average_net", comment: ""),
                                value: stats.avgNet.formatted(.currency(code: SettingsStore.currencyCode)),
                                accent: stats.avgNet >= 0 ? .green : .red
                            )
                        }
                    }

                    if let strongestEntry {
                        Text(String(
                            format: NSLocalizedString("saved_best_bet_fmt", comment: ""),
                            strongestEntry.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : strongestEntry.name
                        ))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Picker(NSLocalizedString("saved_show_filter", comment: ""), selection: $filter) {
                        ForEach(SavedFilter.allCases) { filter in
                            Text(filter.title).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(AppTheme.gold)

                    Menu {
                        Picker(NSLocalizedString("saved_sort_label", comment: ""), selection: $sort) {
                            ForEach(SavedSort.allCases) { sort in
                                Text(sort.title).tag(sort)
                            }
                        }
                    } label: {
                        Label(String(format: NSLocalizedString("saved_sort_current_fmt", comment: ""), sort.title),
                              systemImage: "arrow.up.arrow.down")
                            .font(.subheadline.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.gold)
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
                            SavedClubRow(entry: computed, summary: summary)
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
                                Label(NSLocalizedString("button_duplicate", comment: ""), systemImage: "plus.square.on.square")
                            }
                            .tint(AppTheme.gold)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .automatic))
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(NSLocalizedString("title_saved", comment: ""))
        .background(AppBackground())
        .toolbar {
            if !vm.savedEntries.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) { showClearConfirm = true } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
        .confirmationDialog(NSLocalizedString("confirm_clear_title", comment: ""),
                            isPresented: $showClearConfirm) {
            Button(NSLocalizedString("button_clear_saved", comment: ""), role: .destructive) {
                vm.clearAllEntries()
            }
            Button(NSLocalizedString("button_cancel", comment: ""), role: .cancel) {}
        }
    }

    private var summaryText: String {
        guard stats.count > 0 else {
            return NSLocalizedString("saved_empty_summary", comment: "")
        }

        return String(
            format: NSLocalizedString("saved_summary_fmt", comment: ""),
            stats.count,
            stats.good,
            stats.avgNet.formatted(.currency(code: SettingsStore.currencyCode))
        )
    }
}

private struct SavedClubRow: View {
    @Environment(\.colorScheme) private var scheme
    let entry: MugClubEntry
    let summary: ROIViewModel.ROISummary

    private var displayName: String {
        entry.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : entry.name
    }

    private var isPositive: Bool {
        summary.netValue >= 0
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            AppIconBadge(
                systemName: isPositive ? "checkmark" : "clock",
                color: isPositive ? .green : .orange,
                size: 40
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(displayName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Label(
                    isPositive
                    ? NSLocalizedString("hero_status_worth_it", comment: "")
                    : NSLocalizedString("result_skip_it", comment: ""),
                    systemImage: isPositive ? "checkmark.circle.fill" : "clock.badge.exclamationmark.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isPositive ? .green : .orange)

                Text(String(
                    format: NSLocalizedString("saved_visit_net_fmt", comment: ""),
                    summary.realizedVisits,
                    summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
                ))
                .font(.callout)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 6) {
                Text(summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)))
                    .font(.headline.weight(.bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.74)
                    .foregroundStyle(isPositive ? .green : .orange)

                Text(String(format: NSLocalizedString("visits_count_fmt", comment: ""), summary.neededVisits))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(AppTheme.surfaceElevated, in: Capsule())
            }
            .frame(width: 104, alignment: .trailing)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                )
        )
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
