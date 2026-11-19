import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var vm: ROIViewModel
    @EnvironmentObject private var theme: ThemeManager
    @EnvironmentObject private var consentManager: AdMobConsentManager

    @AppStorage("settings.useDeviceCurrency") private var useDeviceCurrency: Bool = true
    @AppStorage("settings.currencyCode") private var currencyCode: String = SettingsStore.defaultRegionalDefaults.currencyCode
    @AppStorage("settings.regionProfile") private var regionProfileID: String = SettingsStore.defaultRegionProfileID

    @AppStorage("settings.defaultUnit") private var defaultUnit: String = SettingsStore.defaultRegionalDefaults.unit
    @AppStorage("settings.defaultTip") private var defaultTip: Double = SettingsStore.defaultRegionalDefaults.tip
    @AppStorage("settings.defaultTax") private var defaultTax: Double = SettingsStore.defaultRegionalDefaults.tax
    @AppStorage("settings.defaultIncludesTip") private var defaultIncludesTip: Bool = SettingsStore.defaultRegionalDefaults.includesTip
    @AppStorage("settings.defaultIncludesTax") private var defaultIncludesTax: Bool = SettingsStore.defaultRegionalDefaults.includesTax
#if DEBUG
    @AppStorage(AdMobTesting.adsEnabledKey) private var debugAdsEnabled: Bool = true
    @AppStorage(AdMobTesting.showPlaceholderKey) private var debugShowAdPlaceholder: Bool = true
    @AppStorage(AdMobTesting.testDeviceIDsKey) private var debugAdTestDeviceIDs: String = ""
#endif

    @State private var showClearConfirm = false
    @State private var showResetDefaultsConfirm = false

    private var effectiveCurrency: String {
        useDeviceCurrency ? SettingsStore.currencyCode : currencyCode
    }

    private var selectedRegionProfile: SettingsStore.RegionProfile {
        SettingsStore.profile(for: regionProfileID)
    }

    var body: some View {
        Form {
            Section(NSLocalizedString("section_appearance", value: "Appearance", comment: "")) {
                Picker(NSLocalizedString("setting_theme", value: "Theme", comment: ""), selection: $theme.kind) {
                    ForEach(AppThemeKind.allCases) { kind in
                        Text(kind.displayName).tag(kind)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 12) {
                    Image(systemName: theme.kind.symbol)
                        .foregroundStyle(AppTheme.gold)
                    Text(theme.kind.subtitle)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .font(.subheadline)
            }

            Section(NSLocalizedString("settings_profile_section", comment: "")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(NSLocalizedString("settings_current_defaults", comment: ""))
                        .font(.subheadline.weight(.semibold))
                    Text(String(
                        format: NSLocalizedString("settings_region_profile_fmt", comment: ""),
                        selectedRegionProfile.name
                    ))
                        .foregroundStyle(.secondary)
                    Text(String(
                        format: NSLocalizedString("settings_currency_unit_fmt", comment: ""),
                        effectiveCurrency,
                        defaultUnit
                    ))
                        .foregroundStyle(.secondary)
                    Text(String(
                        format: NSLocalizedString("settings_tip_tax_fmt", comment: ""),
                        defaultTip,
                        defaultTax
                    ))
                        .foregroundStyle(.secondary)
                    Text(String(
                        format: NSLocalizedString("settings_applies_tip_tax_fmt", comment: ""),
                        defaultIncludesTip
                        ? NSLocalizedString("common_yes", comment: "")
                        : NSLocalizedString("common_no", comment: ""),
                        defaultIncludesTax
                        ? NSLocalizedString("common_yes", comment: "")
                        : NSLocalizedString("common_no", comment: "")
                    ))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section(NSLocalizedString("section_preferences", comment: "")) {
                NavigationLink {
                    RegionProfilePickerView(selectedProfileID: $regionProfileID)
                } label: {
                    HStack {
                        Text(NSLocalizedString("setting_region_profile", comment: ""))
                        Spacer()
                        Text(selectedRegionProfile.name)
                            .foregroundStyle(.secondary)
                    }
                }

                Toggle(NSLocalizedString("setting_use_device_currency", comment: ""), isOn: $useDeviceCurrency)

                NavigationLink {
                    CurrencyPickerView(selectedCode: $currencyCode)
                } label: {
                    HStack {
                        Text(NSLocalizedString("setting_currency", comment: ""))
                        Spacer()
                        Text(useDeviceCurrency ? SettingsStore.currencyCode : currencyCode)
                            .foregroundStyle(.secondary)
                    }
                }
                .disabled(useDeviceCurrency)

                Picker(NSLocalizedString("setting_default_unit", comment: ""), selection: $defaultUnit) {
                    Text(NSLocalizedString("unit_oz", comment: "")).tag("oz")
                    Text(NSLocalizedString("unit_ml", comment: "")).tag("ml")
                }
                .pickerStyle(.segmented)
            }

            Section(NSLocalizedString("section_defaults", comment: "")) {
                Toggle(NSLocalizedString("toggle_includes_tip", comment: ""), isOn: $defaultIncludesTip)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("setting_default_tip", comment: ""))
                        Spacer()
                        Text("\(defaultTip, specifier: "%.1f")%")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $defaultTip, in: 0...30, step: 0.5)
                }

                Toggle(NSLocalizedString("toggle_includes_tax", comment: ""), isOn: $defaultIncludesTax)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(NSLocalizedString("setting_default_tax", comment: ""))
                        Spacer()
                        Text("\(defaultTax, specifier: "%.2f")%")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $defaultTax, in: 0...15, step: 0.25)
                }

                Button(NSLocalizedString("button_apply_defaults", comment: "")) {
                    vm.applyDefaultsToCurrentEntry()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.gold)
                .foregroundStyle(AppTheme.ink)

                Button(role: .destructive) {
                    showResetDefaultsConfirm = true
                } label: {
                    Text(NSLocalizedString("button_reset_defaults", comment: ""))
                }
            }

            Section(NSLocalizedString("section_data", comment: "")) {
                Button(NSLocalizedString("button_add_sample", comment: "")) {
                    vm.addSampleEntry()
                }

                Button(role: .destructive) {
                    showClearConfirm = true
                } label: {
                    Text(NSLocalizedString("button_clear_saved", comment: ""))
                }
            }

            Section("Privacy & advertising") {
                HStack {
                    Text("Tracking permission")
                    Spacer()
                    Text(consentManager.trackingAuthorizationStatusText)
                        .foregroundStyle(.secondary)
                }

                if consentManager.isReady && consentManager.isPrivacyOptionsRequired {
                    Button {
                        Task { await consentManager.presentPrivacyOptions() }
                    } label: {
                        Label("Privacy choices", systemImage: "hand.raised")
                    }
                } else if !consentManager.isReady {
                    Text("Checking available privacy choices…")
                        .foregroundStyle(.secondary)
                }

                Text("Ad requests respect the privacy choices available for your region. Core calculator features remain available if tracking is not allowed.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if let error = consentManager.lastConsentError {
                    Text("Privacy status could not be refreshed: \(error)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section(NSLocalizedString("section_about", comment: "")) {
                HStack {
                    Text(NSLocalizedString("label_version", comment: ""))
                    Spacer()
                    Text("\(appVersion) (\(appBuild))")
                        .foregroundStyle(.secondary)
                }
                ShareLink(NSLocalizedString("button_share_app", comment: ""),
                          item: NSLocalizedString("app_title", comment: ""))
            }
#if DEBUG
            Section("AdMob (Debug)") {
                Toggle("Show AdMob banner", isOn: $debugAdsEnabled)
                Toggle("Show no-fill placeholder", isOn: $debugShowAdPlaceholder)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Extra test device IDs (comma-separated)")
                    TextField("ABC123, DEF456", text: $debugAdTestDeviceIDs)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.caption.monospaced())
                }

                Text("Applies Google test ads in DEBUG. Includes SIMULATOR automatically.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack {
                    Text("Mode")
                    Spacer()
                    Text(AdMobConfig.isUsingTestAds ? "Test ads" : "Live ads")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Ad unit")
                    Spacer()
                    Text(AdMobConfig.bannerAdUnitID)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Native unit")
                    Spacer()
                    Text(AdMobConfig.nativeAdUnitID)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Interstitial")
                    Spacer()
                    Text(AdMobConfig.isUsingTestAds
                         ? InterstitialAdManager.testAdUnitID
                         : InterstitialAdManager.productionAdUnitID)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                Button("Open Ad Inspector") {
                    AdMobDebugTools.openAdInspector()
                }
            }
#endif
        }
        .formStyle(.grouped)
        .navigationTitle(NSLocalizedString("title_settings", comment: ""))
        .scrollContentBackground(.hidden)
        .background(AppBackground())
        .confirmationDialog(NSLocalizedString("confirm_clear_title", comment: ""),
                            isPresented: $showClearConfirm) {
            Button(NSLocalizedString("button_clear_saved", comment: ""), role: .destructive) {
                vm.clearAllEntries()
            }
            Button(NSLocalizedString("button_cancel", comment: ""), role: .cancel) {}
        }
        .confirmationDialog(NSLocalizedString("confirm_reset_defaults_title", comment: ""), isPresented: $showResetDefaultsConfirm) {
            Button(NSLocalizedString("button_reset", comment: ""), role: .destructive) {
                applyRegionProfileDefaults()
            }
            Button(NSLocalizedString("button_cancel", comment: ""), role: .cancel) {}
        } message: {
            Text(NSLocalizedString("confirm_reset_defaults_message", comment: ""))
        }
        .onChange(of: regionProfileID) {
            applyRegionProfileDefaults()
            vm.refreshComputedEntries()
        }
        .onChange(of: useDeviceCurrency) {
            vm.refreshComputedEntries()
        }
        .onChange(of: currencyCode) {
            guard SettingsStore.isValidCurrencyCode(currencyCode) else {
                currencyCode = SettingsStore.defaultCurrencyCode
                return
            }

            if !useDeviceCurrency {
                vm.refreshComputedEntries()
            }
        }
        .onAppear {
            sanitizeCurrencyCode()
        }
#if DEBUG
        .onAppear {
            AdMobConfig.configureRequestSettings()
        }
        .onChange(of: debugAdTestDeviceIDs) { _, _ in
            AdMobConfig.configureRequestSettings()
        }
#endif
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var appBuild: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    private func applyRegionProfileDefaults() {
        let defaults = SettingsStore.profile(for: regionProfileID).defaults
        defaultUnit = defaults.unit
        defaultTip = defaults.tip
        defaultTax = defaults.tax
        defaultIncludesTip = defaults.includesTip
        defaultIncludesTax = defaults.includesTax
        if !useDeviceCurrency {
            currencyCode = defaults.currencyCode
        }
    }

    private func sanitizeCurrencyCode() {
        if !SettingsStore.isValidCurrencyCode(currencyCode) {
            currencyCode = SettingsStore.defaultCurrencyCode
        }
    }
}

private struct CurrencyPickerView: View {
    @Binding var selectedCode: String
    private let codes = Locale.commonISOCurrencyCodes.sorted()

    var body: some View {
        List {
            ForEach(codes, id: \.self) { code in
                let name = Locale.current.localizedString(forCurrencyCode: code) ?? code
                Button {
                    selectedCode = code
                } label: {
                    HStack {
                        Text("\(name) (\(code))")
                        Spacer()
                        if selectedCode == code {
                            Image(systemName: "checkmark")
                                .foregroundStyle(AppTheme.gold)
                        }
                    }
                }
            }
        }
        .navigationTitle(NSLocalizedString("title_currency", comment: ""))
    }
}

private struct RegionProfilePickerView: View {
    @Binding var selectedProfileID: String

    var body: some View {
        List {
            ForEach(SettingsStore.regionProfileCountryOrder, id: \.self) { countryCode in
                let profiles = SettingsStore.regionProfiles(for: countryCode)
                Section(Locale.current.localizedString(forRegionCode: countryCode) ?? countryCode) {
                    ForEach(profiles) { profile in
                        Button {
                            selectedProfileID = profile.id
                        } label: {
                            HStack {
                                Text(profile.name)
                                Spacer()
                                if selectedProfileID == profile.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(AppTheme.gold)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(NSLocalizedString("title_region_profile", comment: ""))
    }
}
