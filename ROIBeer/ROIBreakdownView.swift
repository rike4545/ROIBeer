import SwiftUI

struct ROIBreakdownView: View {
    @EnvironmentObject private var vm: ROIViewModel
    @State var entry: MugClubEntry

    init(entry: MugClubEntry) {
        _entry = State(initialValue: entry)
    }

    private var computedEntry: MugClubEntry {
        vm.computedEntry(entry)
    }

    private var summary: ROIViewModel.ROISummary {
        vm.computeSummary(for: entry)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(computedEntry.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : computedEntry.name)
                    .font(AppTheme.Fonts.display(28, weight: .bold))

                AppCard {
                    Label(NSLocalizedString(summary.netValue >= 0 ? "hero_status_worth_it" : "verdict_skip", comment: ""),
                          systemImage: computedEntry.isGoodDeal ? "checkmark.seal.fill" : "xmark.seal.fill")
                        .foregroundStyle(computedEntry.isGoodDeal ? .green : .red)
                        .font(.title2.weight(.bold))

                    Text(headlineText)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                AppCard {
                    HStack(spacing: 10) {
                        MetricPill(
                            title: NSLocalizedString("label_net_value", comment: ""),
                            value: summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)),
                            accent: summary.netValue >= 0 ? .green : .red
                        )

                        MetricPill(
                            title: NSLocalizedString("label_break_even", comment: ""),
                            value: "\(summary.neededVisits)"
                        )
                    }

                    Text(String(format: NSLocalizedString("breakdown_planned_visits_fmt", comment: "%d visits"),
                                summary.realizedVisits))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("breakdown_what_matters", comment: ""))
                            .font(AppTheme.Fonts.title(16, weight: .semibold))

                        VStack(alignment: .leading, spacing: 10) {
                            detailRow(NSLocalizedString("hero_metric_per_visit", comment: ""), summary.perVisitOutOfPocket.formatted(.currency(code: SettingsStore.currencyCode)))
                            detailRow(NSLocalizedString("hero_metric_perks", comment: ""), summary.perksValue.formatted(.currency(code: SettingsStore.currencyCode)))
                            detailRow(NSLocalizedString("breakdown_spend_without_membership", comment: ""), summary.spendWithoutMembership.formatted(.currency(code: SettingsStore.currencyCode)))
                            detailRow(NSLocalizedString("breakdown_membership_fee", comment: ""), entry.membershipPrice.formatted(.currency(code: SettingsStore.currencyCode)))
                        }
                    }
                }

                HStack(spacing: 12) {
                    NavigationLink {
                        EditMugClubView(entry: $entry)
                            .onDisappear {
                                var e = entry
                                vm.recompute(&e)
                                entry = e
                            }
                    } label: {
                        Label(NSLocalizedString("button_edit", comment: "Edit"), systemImage: "slider.horizontal.3")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.gold)

                    Button {
                        var toSave = entry
                        vm.recompute(&toSave)
                        vm.currentEntry = toSave
                        vm.saveCurrentAsNew()
                    } label: {
                        Label(NSLocalizedString("button_save_entry", comment: "Save Entry"), systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.gold)
                    .foregroundStyle(AppTheme.ink)
                }
            }
            .padding()
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headlineText: String {
        if summary.netValue >= 0 {
            return String(
                format: NSLocalizedString("breakdown_headline_ahead_fmt", comment: "%@ net value"),
                summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
            )
        }

        return String(
            format: NSLocalizedString("breakdown_headline_breakeven_fmt", comment: "%d visits"),
            summary.neededVisits
        )
    }

    @ViewBuilder
    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}
