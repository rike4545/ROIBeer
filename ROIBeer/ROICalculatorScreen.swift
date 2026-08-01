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
                .background(AppTheme.ink)
                .foregroundStyle(.white)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
    }
}

// MARK: - Reusable blocks

fileprivate struct PremiumStepperRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer(minLength: 16)

            HStack(spacing: 10) {
                RoundStepButton(systemName: "minus") {
                    if value > range.lowerBound {
                        value -= 1
                        impact()
                    }
                }

                Text("\(value)")
                    .monospacedDigit()
                    .font(.headline)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(AppTheme.fieldFill)
                    .clipShape(Capsule())
                    .accessibilityValue(Text("\(value)"))

                RoundStepButton(systemName: "plus") {
                    if value < range.upperBound {
                        value += 1
                        impact()
                    }
                }
            }
        }
        .font(.callout)
    }

    private func impact() {
        appHaptic(.light)
    }
}

fileprivate struct GoldSwitchRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer(minLength: 16)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(AppTheme.gold)
                .accessibilityLabel(Text(title))
        }
        .font(.callout)
    }
}

fileprivate struct ResultStatusBadge: View {
    let isPositive: Bool

    var body: some View {
        Label(
            isPositive
            ? NSLocalizedString("hero_status_worth_it", comment: "")
            : NSLocalizedString("result_skip_it", comment: ""),
            systemImage: isPositive ? "checkmark.seal.fill" : "exclamationmark.triangle.fill"
        )
        .font(.footnote.weight(.bold))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background((isPositive ? Color.green : Color.orange).opacity(0.14), in: Capsule())
        .foregroundStyle(isPositive ? .green : .orange)
    }
}

fileprivate struct FloatingActionBar: View {
    @Environment(\.colorScheme) private var scheme
    let onSave: () -> Void
    let onCalc: () -> Void
    var neutralSave: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onSave) {
                Label(NSLocalizedString("button_save_entry", comment: ""),
                      systemImage: "square.and.arrow.down")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .tint(neutralSave ? Color.gray.opacity(0.20)
                              : AppTheme.gold.opacity(0.55))
            .foregroundStyle(.primary)
            .clipShape(Capsule())

            Button(action: onCalc) {
                Label(NSLocalizedString("button_calculate", comment: ""),
                      systemImage: "function")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.gold)
            .foregroundStyle(Color.black) // explicit to avoid HierarchicalStyle ambiguity
            .clipShape(Capsule())
            .shadow(color: AppTheme.gold.opacity(0.45),
                    radius: 10, x: 0, y: 6)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppTheme.barBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            scheme == .dark ? Color.white.opacity(0.08)
                                            : Color.black.opacity(0.06)
                        )
                )
                .shadow(color: .black.opacity(scheme == .dark ? 0.30 : 0.12),
                        radius: 24, x: 0, y: 12)
        )
        .padding(.horizontal)
    }
}

fileprivate struct QuickROIHero: View {
    @ObservedObject var vm: ROIViewModel
    let onViewBreakdown: () -> Void

    private var summary: ROIViewModel.ROISummary {
        vm.computeSummary(for: vm.currentEntry)
    }

    private var netIsPositive: Bool {
        summary.netValue >= 0
    }

    private var visitProgress: Double {
        if summary.neededVisits <= 0 { return 1 }
        return min(Double(summary.realizedVisits) / Double(summary.neededVisits), 1.0)
    }

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(NSLocalizedString("hero_live_roi", comment: ""))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)))
                            .font(AppTheme.Fonts.display(30, weight: .bold))
                            .foregroundStyle(netIsPositive ? .green : .red)
                    }

                    Spacer(minLength: 12)

                    Label(netIsPositive
                          ? NSLocalizedString("hero_status_worth_it", comment: "")
                          : NSLocalizedString("hero_status_needs_visits", comment: ""),
                          systemImage: netIsPositive ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background((netIsPositive ? Color.green : Color.orange).opacity(0.14),
                                    in: Capsule())
                        .foregroundStyle(netIsPositive ? .green : .orange)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("hero_visit_progress", comment: ""))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(String(
                            format: NSLocalizedString("hero_break_even_progress_fmt", comment: ""),
                            summary.realizedVisits,
                            summary.neededVisits
                        ))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: visitProgress)
                        .tint(netIsPositive ? .green : AppTheme.gold)
                }

                HStack(spacing: 10) {
                    MetricPill(
                        title: NSLocalizedString("hero_metric_per_visit", comment: ""),
                        value: summary.perVisitOutOfPocket.formatted(.currency(code: SettingsStore.currencyCode))
                    )
                    MetricPill(
                        title: NSLocalizedString("hero_metric_perks", comment: ""),
                        value: summary.perksValue.formatted(.currency(code: SettingsStore.currencyCode)),
                        accent: .green
                    )
                }

                Button(action: onViewBreakdown) {
                    Label(NSLocalizedString("hero_open_breakdown", comment: ""), systemImage: "chart.bar.doc.horizontal")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.gold)
            }
        }
    }
}

// MARK: - Pro Mode (full form)

fileprivate struct ProModeBody: View {
    @ObservedObject var vm: ROIViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AppCard(title: NSLocalizedString("section_presets", comment: "")) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(NSLocalizedString("field_membership_price", comment: ""))
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        ChipRow(values: SettingsStore.PricePresets.membership(), style: .currency) { v in
                            vm.currentEntry.membershipPrice = v
                        }

                        Text(NSLocalizedString("field_beer_price", comment: ""))
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        ChipRow(values: SettingsStore.PricePresets.beer(), style: .currency) { v in
                            vm.currentEntry.beerPrice = v
                        }

                        Text(NSLocalizedString("field_visits", comment: ""))
                            .font(.callout)
                            .foregroundStyle(.secondary)

                        ChipRow(values: [6, 12, 18, 24], style: .number) { v in
                            vm.currentEntry.numberOfVisits = Int(v)
                            vm.currentEntry.annualBeerConsumption = max(vm.currentEntry.annualBeerConsumption,
                                                                        Int(v))
                        }
                    }
                }

                // BASICS
                AppCard(title: NSLocalizedString("section_basics", comment: "")) {
                    TextField(NSLocalizedString("field_club_name", comment: ""),
                              text: $vm.currentEntry.name)
                        .textContentType(.organizationName)
                        .submitLabel(.done)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(AppTheme.fieldFill)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    NumericFieldRow(
                        titleKey: "field_membership_price",
                        value: $vm.currentEntry.membershipPrice,
                        kind: .currency,
                        step: 5,
                        range: 0...10_000,
                        accessibilityID: "membershipPriceField"
                    )
                }

                // BEER & VISITS
                AppCard(title: NSLocalizedString("section_beer", comment: "")) {
                    NumericFieldRow(
                        titleKey: "field_beer_price",
                        value: $vm.currentEntry.beerPrice,
                        kind: .currency,
                        step: 0.5,
                        range: 0...100,
                        accessibilityID: "beerPriceField"
                    )

                    PremiumStepperRow(
                        title: String(
                            format: NSLocalizedString("field_visits_fmt",
                                                      comment: "%d visits planned"),
                            vm.currentEntry.numberOfVisits
                        ),
                        value: $vm.currentEntry.numberOfVisits,
                        range: 0...365
                    )

                    PremiumStepperRow(
                        title: String(
                            format: NSLocalizedString("field_annual_beers_fmt",
                                                      comment: "%d beers per year"),
                            vm.currentEntry.annualBeerConsumption
                        ),
                        value: $vm.currentEntry.annualBeerConsumption,
                        range: 0...10_000
                    )

                    GoldSwitchRow(
                        title: NSLocalizedString("toggle_includes_tip", comment: ""),
                        isOn: $vm.currentEntry.includesTip
                    )

                    NumericFieldRow(
                        titleKey: "field_tip_percent",
                        value: $vm.currentEntry.tipPercentage,
                        kind: .percent,
                        step: 1,
                        range: 0...100
                    )

                    GoldSwitchRow(
                        title: NSLocalizedString("toggle_includes_tax", comment: ""),
                        isOn: $vm.currentEntry.includesTax
                    )

                    NumericFieldRow(
                        titleKey: "field_tax_percent",
                        value: $vm.currentEntry.taxPercentage,
                        kind: .percent,
                        step: 0.25,
                        range: 0...30
                    )
                }

                // PERKS
                AppCard(title: NSLocalizedString("section_perks", comment: "")) {
                    PerkToggleField.visitDiscount(isOn: $vm.currentEntry.oneDollarOffVisit)

                    PerkToggleField(
                        titleKey: "perk_birthday_beer",
                        isOn: $vm.currentEntry.birthdayBeer
                    )

                    PerkToggleField(
                        titleKey: "perk_included_merch",
                        isOn: $vm.currentEntry.includedMerch
                    )

                    // Loyalty program: every X drinks, 1 free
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
                        titleKey: "field_merch_spend",
                        value: Binding(
                            get: { vm.currentEntry.annualMerchSpend ?? 0 },
                            set: { vm.currentEntry.annualMerchSpend = $0 }
                        ),
                        kind: .currency,
                        step: 5,
                        range: 0...10_000
                    )

                    NumericFieldRow(
                        titleKey: "field_merch_discount_percent",
                        value: $vm.currentEntry.merchDiscountPercentage,
                        kind: .percent,
                        step: 1,
                        range: 0...100
                    )

                    NumericFieldRow(
                        titleKey: "field_extra_ounces",
                        value: $vm.currentEntry.extraOunces,
                        kind: .number,
                        step: 1,
                        range: 0...64
                    )

                    Picker(NSLocalizedString("field_unit", comment: ""),
                           selection: $vm.currentEntry.unit) {
                        Text(NSLocalizedString("unit_oz", comment: "")).tag("oz")
                        Text(NSLocalizedString("unit_ml", comment: "")).tag("ml")
                    }
                    .pickerStyle(.segmented)
                    .tint(AppTheme.gold)
                    .accessibilityLabel(
                        Text(NSLocalizedString("field_unit", comment: ""))
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 120) // space for bottom bar
        }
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
        let progress = breakEvenProgress(summary: summary)
        let progressText = String(
            format: NSLocalizedString("hero_break_even_progress_fmt", comment: ""),
            summary.realizedVisits,
            summary.neededVisits
        )

        ScrollView {
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(alignment: .top, spacing: 12) {
                            AppIconBadge(systemName: "mug.fill", size: 46)

                            VStack(alignment: .leading, spacing: 6) {
                                Text(NSLocalizedString("simple_quick_check_title", comment: ""))
                                    .font(AppTheme.Fonts.display(28, weight: .bold))
                                Text(NSLocalizedString("simple_quick_check_subtitle", comment: ""))
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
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

                            ChipRow(values: Array(SettingsStore.PricePresets.membership().prefix(3)),
                                    style: .currency) { v in
                                vm.currentEntry.membershipPrice = v
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(NSLocalizedString("simple_annual_beers_prompt", comment: ""))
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
                                    .font(.system(size: 34, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(AppTheme.fieldFill)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                                RoundStepButton(systemName: "plus") { adjustVisits(+1) }
                            }

                            Text(String(
                                format: NSLocalizedString("simple_per_month_fmt",
                                                          comment: "e.g. '1.5 a month'"),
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

                        DisclosureGroup(showExtras
                                        ? NSLocalizedString("simple_hide_extras", comment: "")
                                        : NSLocalizedString("simple_add_club_perks", comment: ""),
                                        isExpanded: $showExtras) {
                            VStack(spacing: 14) {
                                PerkToggleField.visitDiscount(isOn: $vm.currentEntry.oneDollarOffVisit)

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
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(NSLocalizedString("simple_metric_net", comment: ""))
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)

                                Text(summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)))
                                    .font(AppTheme.Fonts.display(34, weight: .bold))
                                    .foregroundStyle(summary.netValue >= 0 ? .green : .red)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.72)
                            }

                            Spacer(minLength: 12)

                            ResultStatusBadge(isPositive: summary.netValue >= 0)
                        }

                        Text(summaryLine(summary: summary))
                            .font(.body)
                            .foregroundStyle(.secondary)

                        AppProgressMeter(
                            title: NSLocalizedString("hero_visit_progress", comment: ""),
                            valueText: progressText,
                            progress: progress,
                            tint: summary.netValue >= 0 ? .green : AppTheme.gold
                        )

                        HStack(spacing: 10) {
                            MetricPill(
                                title: NSLocalizedString("simple_metric_break_even", comment: ""),
                                value: String(format: NSLocalizedString("visits_count_fmt", comment: ""), summary.neededVisits)
                            )
                            MetricPill(
                                title: NSLocalizedString("hero_metric_per_visit", comment: ""),
                                value: summary.perVisitOutOfPocket.formatted(.currency(code: SettingsStore.currencyCode))
                            )
                        }

                        Button(action: {
                            onCalculate()
                            appHaptic(.rigid)
                        }) {
                            Label(NSLocalizedString("simple_show_math", comment: ""),
                                  systemImage: "chart.bar.doc.horizontal")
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
            .padding(.bottom, 24) // banner reserves its own safe-area inset
            .scrollIndicators(.hidden)
        }
    }

    private func breakEvenProgress(summary: ROIViewModel.ROISummary) -> Double {
        if summary.neededVisits <= 0 { return 1 }
        return Double(summary.realizedVisits) / Double(summary.neededVisits)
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
        return String(format: "%.1f", monthly)
    }

    private func summaryLine(summary: ROIViewModel.ROISummary) -> String {
        if summary.netValue >= 0 {
            return String(
                format: NSLocalizedString("simple_positive_summary_fmt", comment: ""),
                summary.netValue.formatted(.currency(code: SettingsStore.currencyCode)),
                summary.realizedVisits
            )
        }

        return String(
            format: NSLocalizedString("simple_negative_summary_fmt", comment: ""),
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

            HStack(spacing: 8) {
                Text(SettingsStore.currencyCode)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)

                TextField("0", value: $value, format: .number)
                    .keyboardType(.decimalPad)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppTheme.fieldFill)
            .clipShape(RoundedRectangle(cornerRadius: 16,
                                        style: .continuous))
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text(title))
        }
    }
}

// MARK: - Screen

@MainActor
struct ROICalculatorScreen: View {
    @EnvironmentObject private var vm: ROIViewModel
    @EnvironmentObject private var interstitialAdManager: InterstitialAdManager

    @State private var showBreakdown = false
    @State private var didSaveToast = false

    private func recomputeNow() {
        var entry = vm.currentEntry
        vm.recompute(&entry)
        vm.currentEntry = entry
    }

    private func showCurrentBreakdown() {
        recomputeNow()
        interstitialAdManager.showBreakdownInterstitialIfAppropriate {
            showBreakdown = true
        }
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
