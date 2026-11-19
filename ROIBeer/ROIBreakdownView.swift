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

    private var displayName: String {
        computedEntry.name.isEmpty ? NSLocalizedString("untitled_club", comment: "") : computedEntry.name
    }

    private var isPositive: Bool {
        summary.netValue >= 0
    }

    private var progress: Double {
        if summary.neededVisits <= 0 { return 1 }
        return Double(summary.realizedVisits) / Double(summary.neededVisits)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .top, spacing: 12) {
                            AppIconBadge(
                                systemName: isPositive ? "checkmark.seal.fill" : "exclamationmark.triangle.fill",
                                color: isPositive ? .green : .orange,
                                size: 48
                            )

                            VStack(alignment: .leading, spacing: 6) {
                                Text(displayName)
                                    .font(AppTheme.Fonts.display(28, weight: .bold))
                                    .lineLimit(2)

                                Label(isPositive
                                      ? NSLocalizedString("hero_status_worth_it", comment: "")
                                      : NSLocalizedString("result_skip_it", comment: ""),
                                      systemImage: isPositive ? "checkmark.circle.fill" : "clock.badge.exclamationmark.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(isPositive ? .green : .orange)
                            }
                        }

                        Text(summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)))
                            .font(AppTheme.Fonts.display(38, weight: .bold))
                            .foregroundStyle(isPositive ? .green : .red)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .monospacedDigit()

                        Text(headlineText)
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        AppProgressMeter(
                            title: NSLocalizedString("hero_visit_progress", comment: ""),
                            valueText: String(
                                format: NSLocalizedString("hero_break_even_progress_fmt", comment: ""),
                                summary.realizedVisits,
                                summary.neededVisits
                            ),
                            progress: progress,
                            tint: isPositive ? .green : AppTheme.gold
                        )

                        HStack(spacing: 10) {
                            MetricPill(
                                title: NSLocalizedString("label_break_even", comment: ""),
                                value: "\(summary.neededVisits)"
                            )

                            MetricPill(
                                title: NSLocalizedString("hero_metric_per_visit", comment: ""),
                                value: summary.perVisitOutOfPocket.formatted(.currency(code: SettingsStore.currencyCode))
                            )
                        }
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("breakdown_what_matters", comment: ""))
                            .font(AppTheme.Fonts.title(16, weight: .semibold))

                        VStack(alignment: .leading, spacing: 10) {
                            detailRow(NSLocalizedString("hero_metric_per_visit", comment: ""), summary.perVisitOutOfPocket.formatted(.currency(code: SettingsStore.currencyCode)))
                            detailRow(NSLocalizedString("hero_metric_perks", comment: ""), summary.perksValue.formatted(.currency(code: SettingsStore.currencyCode)))

                            ForEach(perkItems) { item in
                                perkRow(item)
                            }

                            detailRow(NSLocalizedString("label_spend_without", comment: ""), summary.spendWithoutMembership.formatted(.currency(code: SettingsStore.currencyCode)))
                            detailRow(NSLocalizedString("label_membership_price", comment: ""), entry.membershipPrice.formatted(.currency(code: SettingsStore.currencyCode)))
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Label(NSLocalizedString("button_share_result", comment: "Share result"),
                          systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    private var perkItems: [ROIViewModel.PerkLineItem] {
        vm.perkBreakdown(for: entry)
    }

    private var shareText: String {
        if isPositive {
            return String(
                format: NSLocalizedString("share_positive_fmt", comment: ""),
                displayName,
                summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
            )
        }

        return String(
            format: NSLocalizedString("share_negative_fmt", comment: ""),
            displayName,
            summary.neededVisits
        )
    }

    private var headlineText: String {
        if summary.netValue >= 0 {
            return String(
                format: NSLocalizedString("breakdown_positive_headline_fmt", comment: ""),
                summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
            )
        }

        return String(
            format: NSLocalizedString("breakdown_negative_headline_fmt", comment: ""),
            summary.neededVisits
        )
    }

    private func perkTitle(_ item: ROIViewModel.PerkLineItem) -> String {
        switch item.kind {
        case .birthdayBeer:
            return NSLocalizedString("perk_birthday_beer", comment: "")
        case .merchSavings:
            return NSLocalizedString("breakdown_perk_merch", comment: "")
        case .extraPour:
            return NSLocalizedString("breakdown_perk_extra_pour", comment: "")
        case .loyalty:
            return String(
                format: NSLocalizedString("breakdown_perk_loyalty_fmt", comment: ""),
                item.freeDrinks
            )
        }
    }

    @ViewBuilder
    private func perkRow(_ item: ROIViewModel.PerkLineItem) -> some View {
        HStack {
            Label(perkTitle(item), systemImage: "arrow.turn.down.right")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
            Text(item.value.formatted(.currency(code: SettingsStore.currencyCode)))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.green)
                .monospacedDigit()
        }
        .padding(.leading, 12)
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
