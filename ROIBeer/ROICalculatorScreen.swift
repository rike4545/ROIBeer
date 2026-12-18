//
//  ROICalculatorScreen.swift
//  Mug Club ROI
//
//  Dark-mode readability pass: adaptive system surfaces, primary text, stronger field fills,
//  gold-accented segmented control, and clearer action bar.
//
//  Depends on: ROIViewModel, NumericFieldRow, PerkToggleField, SMTheme
//

import SwiftUI

// MARK: - Shared round step button (fixes misaligned minus)

fileprivate struct RoundStepButton: View {
    let systemName: String   // "minus" or "plus"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .bold))
                .frame(width: 32, height: 32)
                // Invert with the system foreground so the button stays visible on dark cards.
                .background(Color.primary)
                .foregroundStyle(Color(uiColor: .systemBackground))
                .clipShape(Circle())
                // Keep the visible circle at 32pt but give it a 44pt hit area.
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(systemName == "plus"
                                 ? NSLocalizedString("accessibility_increase", comment: "")
                                 : NSLocalizedString("accessibility_decrease", comment: "")))
    }
}

// MARK: - Simple Mode

fileprivate struct SimpleModePane: View {
    @ObservedObject var vm: ROIViewModel
    @State private var showExtras = false
    let onCalculate: () -> Void
    let onSave: () -> Void

    var body: some View {
        let summary = vm.computeSummary(for: vm.currentEntry)

        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(NSLocalizedString("quick_check_title", comment: ""))
                                .font(AppTheme.Fonts.display(28, weight: .bold))
                            Text(NSLocalizedString("quick_check_subtitle", comment: ""))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }

                        TextField(NSLocalizedString("field_club_name", comment: ""),
                                  text: $vm.currentEntry.name)
                            .textContentType(.organizationName)
                            .submitLabel(.done)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(AppTheme.fieldFill)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        LabeledMoneyField(
                            title: NSLocalizedString("field_membership_price",
                                                     comment: "Membership price"),
                            value: $vm.currentEntry.membershipPrice
                        )

                        LabeledMoneyField(
                            title: NSLocalizedString("field_beer_price",
                                                     comment: "Beer price"),
                            value: $vm.currentEntry.beerPrice
                        )

                        VStack(alignment: .leading, spacing: 10) {
                            Text(NSLocalizedString("section_presets", comment: ""))
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(.secondary)

                            ChipRow(values: [60, 120, 200], style: .currency) { v in
                                vm.currentEntry.membershipPrice = v
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(NSLocalizedString("simple_beers_per_year", comment: ""))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(vm.currentEntry.numberOfVisits)")
                                    .font(.title3.weight(.bold))
                                    .monospacedDigit()
                            }

                            HStack(spacing: 16) {
                                RoundStepButton(systemName: "minus") { adjustVisits(-1) }

                                Text("\(vm.currentEntry.numberOfVisits)")
                                    .monospacedDigit()
                                    .font(.system(.largeTitle, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(AppTheme.fieldFill)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                                RoundStepButton(systemName: "plus") { adjustVisits(+1) }
                            }

                            Text(String(
                                format: NSLocalizedString("simple_monthly_fmt", comment: "%@ visits a month"),
                                monthlyVisitText
                            ))
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        Toggle(NSLocalizedString("simple_price_includes_tip_tax", comment: ""), isOn: Binding(
                            get: { vm.currentEntry.includesTip || vm.currentEntry.includesTax },
                            set: {
                                vm.currentEntry.includesTip = $0
                                vm.currentEntry.includesTax = $0
                            }
                        ))
                        .tint(AppTheme.gold)
                        .accessibilityLabel(Text(NSLocalizedString("simple_include_tip_tax_accessibility", comment: "")))

                        DisclosureGroup(
                            NSLocalizedString(showExtras ? "button_hide_extras" : "button_add_perks", comment: ""),
                            isExpanded: $showExtras
                        ) {
                            VStack(spacing: 14) {
                                PerkToggleField(
                                    titleKey: "perk_one_off",
                                    isOn: $vm.currentEntry.oneDollarOffVisit,
                                    captionKey: "perk_one_off_caption"
                                )

                                PerkToggleField(
                                    titleKey: "perk_birthday_beer",
                                    isOn: $vm.currentEntry.birthdayBeer
                                )

                                NumericFieldRow(
                                    titleKey: "field_loyalty_every_x",
                                    value: Binding(
                                        get: { Double(max(vm.currentEntry.loyaltyFreeDrinkInterval, 0)) },
                                        set: { vm.currentEntry.loyaltyFreeDrinkInterval = max(0, Int($0.rounded())) }
                                    ),
                                    kind: .number,
                                    step: 1,
                                    range: 0...365
                                )

                                NumericFieldRow(
                                    titleKey: "field_extra_ounces",
                                    value: $vm.currentEntry.extraOunces,
                                    kind: .number,
                                    step: 1,
                                    range: 0...64
                                )
                            }
                            .padding(.top, 12)
                        }
                        .tint(AppTheme.gold)
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(NSLocalizedString(
                            summary.netValue >= 0 ? "hero_status_worth_it" : "verdict_skip",
                            comment: ""
                        ))
                            .font(AppTheme.Fonts.display(30, weight: .bold))
                            .foregroundStyle(summary.netValue >= 0 ? .green : .red)

                        Text(summaryLine(summary: summary))
                            .font(.body)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 10) {
                            MetricPill(
                                title: NSLocalizedString("metric_net", comment: ""),
                                value: summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)),
                                accent: summary.netValue >= 0 ? .green : .red
                            )
                            MetricPill(
                                title: NSLocalizedString("metric_break_even", comment: ""),
                                value: String(
                                    format: NSLocalizedString("metric_break_even_visits_fmt", comment: "%d visits"),
                                    summary.neededVisits
                                )
                            )
                        }

                        Button(action: {
                            onCalculate()
                            appHaptic(.rigid)
                        }) {
                            Text(NSLocalizedString("button_show_math", comment: ""))
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.gold)
                        .foregroundStyle(Color.black)
                    }
                }
                Button(action: {
                    onSave()
                    appHaptic(.light)
                }) {
                    Label(NSLocalizedString("button_save_entry", comment: ""),
                          systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.gold)
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
            .scrollIndicators(.hidden)
        }
    }

    private func adjustVisits(_ delta: Int) {
        let clamped = min(365, max(0, vm.currentEntry.numberOfVisits + delta))
        vm.currentEntry.numberOfVisits = clamped

        // Keep annual consumption in sync so ROI doesn't get "0 realized visits"
        if vm.currentEntry.annualBeerConsumption < clamped {
            vm.currentEntry.annualBeerConsumption = clamped
        }

        appHaptic(.rigid)
    }

    private var monthlyVisitText: String {
        let monthly = Double(vm.currentEntry.numberOfVisits) / 12.0
        if monthly < 1 {
            return NSLocalizedString("simple_less_than_one", comment: "")
        }
        // Locale-aware decimal separator (e.g. "1,5" in French).
        return monthly.formatted(.number.precision(.fractionLength(1)))
    }

    private func summaryLine(summary: ROIViewModel.ROISummary) -> String {
        if summary.netValue >= 0 {
            let net = summary.netValue.formatted(.currency(code: SettingsStore.currencyCode))
            return String(
                format: NSLocalizedString("simple_clear_summary_fmt", comment: "%@ net, %d visits"),
                net,
                summary.realizedVisits
            )
        }

        return String(
            format: NSLocalizedString("simple_short_summary_fmt", comment: "%d visits to break even"),
            summary.neededVisits
        )
    }
}

// Simple money field used by SimpleModePane
fileprivate struct LabeledMoneyField: View {
    let title: String
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .foregroundStyle(.secondary)

            TextField("", value: $value, format: .number)
                .keyboardType(.decimalPad)
                .font(.title3.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(AppTheme.fieldFill)
                .clipShape(RoundedRectangle(cornerRadius: 16,
                                            style: .continuous))
                .accessibilityLabel(Text(title))
        }
    }
}

// MARK: - Screen

@MainActor
struct ROICalculatorScreen: View {
    @EnvironmentObject private var vm: ROIViewModel

    @State private var showBreakdown = false
    @State private var didSaveToast = false

    private func recomputeNow() {
        var entry = vm.currentEntry
        vm.recompute(&entry)
        vm.currentEntry = entry
    }

    private func showCurrentBreakdown() {
        recomputeNow()
        showBreakdown = true
    }

    var body: some View {
        ZStack {
            AppBackground()

            SimpleModePane(
                vm: vm,
                onCalculate: showCurrentBreakdown,
                onSave: {
                    recomputeNow()
                    vm.saveCurrentAsNew()
                    didSaveToast = true
                }
            )
            .safeAreaPadding(.top, 8)
        }
        .navigationTitle(NSLocalizedString("title_calculator", comment: ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsScreen()
                } label: {
                    Label(NSLocalizedString("title_settings", comment: ""), systemImage: "gearshape")
                }
            }
        }
        .navigationDestination(isPresented: $showBreakdown) {
            ROIBreakdownView(entry: vm.currentEntry)
        }
        .alert(NSLocalizedString("title_saved", comment: ""),
               isPresented: $didSaveToast) {
            Button(NSLocalizedString("button_ok", comment: ""), role: .cancel) {
                didSaveToast = false
            }
        } message: {
            Text(NSLocalizedString("toast_saved_message",
                                   comment: "Saved to your list."))
        }
    }
}
