import Foundation

enum SettingsStore {
    struct RegionalDefaults: Hashable {
        let currencyCode: String
        let unit: String
        let tip: Double
        let tax: Double
        let includesTip: Bool
        let includesTax: Bool
    }

    struct RegionProfile: Identifiable, Hashable {
        let id: String
        let countryCode: String
        let name: String
        let defaults: RegionalDefaults
    }

    // Keys
    private static let useDeviceCurrencyKey = "settings.useDeviceCurrency"
    private static let currencyCodeKey = "settings.currencyCode"
    private static let regionProfileKey = "settings.regionProfile"
    private static let defaultUnitKey = "settings.defaultUnit"
    private static let defaultTipKey = "settings.defaultTip"
    private static let defaultTaxKey = "settings.defaultTax"
    private static let defaultIncludesTipKey = "settings.defaultIncludesTip"
    private static let defaultIncludesTaxKey = "settings.defaultIncludesTax"

    private static var regionCode: String {
        Locale.current.region?.identifier.uppercased() ?? "US"
    }

    private static let fallbackDefaults = RegionalDefaults(
        currencyCode: "USD",
        unit: "oz",
        tip: 20,
        tax: 8.625,
        includesTip: true,
        includesTax: true
    )

    private static let allProfiles: [RegionProfile] = [
        RegionProfile(
            id: "us_default",
            countryCode: "US",
            name: "United States",
            defaults: RegionalDefaults(currencyCode: "USD", unit: "oz", tip: 20, tax: 8.625, includesTip: true, includesTax: true)
        ),

        RegionProfile(
            id: "ca_national",
            countryCode: "CA",
            name: "Canada - National Average",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 13, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_ab",
            countryCode: "CA",
            name: "Canada - Alberta",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 5, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_bc",
            countryCode: "CA",
            name: "Canada - British Columbia",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 12, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_mb",
            countryCode: "CA",
            name: "Canada - Manitoba",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 12, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_nb",
            countryCode: "CA",
            name: "Canada - New Brunswick",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 15, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_nl",
            countryCode: "CA",
            name: "Canada - Newfoundland and Labrador",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 15, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_ns",
            countryCode: "CA",
            name: "Canada - Nova Scotia",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 14, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_nt",
            countryCode: "CA",
            name: "Canada - Northwest Territories",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 5, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_nu",
            countryCode: "CA",
            name: "Canada - Nunavut",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 5, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_on",
            countryCode: "CA",
            name: "Canada - Ontario",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 13, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_pe",
            countryCode: "CA",
            name: "Canada - Prince Edward Island",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 15, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_qc",
            countryCode: "CA",
            name: "Canada - Quebec",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 14.975, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_sk",
            countryCode: "CA",
            name: "Canada - Saskatchewan",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 11, includesTip: true, includesTax: true)
        ),
        RegionProfile(
            id: "ca_yt",
            countryCode: "CA",
            name: "Canada - Yukon",
            defaults: RegionalDefaults(currencyCode: "CAD", unit: "ml", tip: 15, tax: 5, includesTip: true, includesTax: true)
        ),

        RegionProfile(
            id: "cn_standard",
            countryCode: "CN",
            name: "China Mainland - Standard (No Service Charge)",
            defaults: RegionalDefaults(currencyCode: "CNY", unit: "ml", tip: 0, tax: 0, includesTip: false, includesTax: false)
        ),
        RegionProfile(
            id: "cn_service_10",
            countryCode: "CN",
            name: "China Mainland - Service Charge 10%",
            defaults: RegionalDefaults(currencyCode: "CNY", unit: "ml", tip: 10, tax: 0, includesTip: true, includesTax: false)
        ),
        RegionProfile(
            id: "cn_service_15",
            countryCode: "CN",
            name: "China Mainland - Service Charge 15%",
            defaults: RegionalDefaults(currencyCode: "CNY", unit: "ml", tip: 15, tax: 0, includesTip: true, includesTax: false)
        ),

        RegionProfile(
            id: "jp_standard",
            countryCode: "JP",
            name: "Japan - Standard (Tax Included Pricing)",
            defaults: RegionalDefaults(currencyCode: "JPY", unit: "ml", tip: 0, tax: 0, includesTip: false, includesTax: false)
        ),
        RegionProfile(
            id: "jp_tax_plus_10",
            countryCode: "JP",
            name: "Japan - Add 10% Consumption Tax",
            defaults: RegionalDefaults(currencyCode: "JPY", unit: "ml", tip: 0, tax: 10, includesTip: false, includesTax: true)
        ),
        RegionProfile(
            id: "jp_service_10",
            countryCode: "JP",
            name: "Japan - Add 10% Service Charge",
            defaults: RegionalDefaults(currencyCode: "JPY", unit: "ml", tip: 10, tax: 0, includesTip: true, includesTax: false)
        ),

        RegionProfile(
            id: "tw_standard",
            countryCode: "TW",
            name: "Taiwan - Standard (Tax Included Pricing)",
            defaults: RegionalDefaults(currencyCode: "TWD", unit: "ml", tip: 0, tax: 0, includesTip: false, includesTax: false)
        ),
        RegionProfile(
            id: "tw_service_10",
            countryCode: "TW",
            name: "Taiwan - Restaurant Service Charge 10%",
            defaults: RegionalDefaults(currencyCode: "TWD", unit: "ml", tip: 10, tax: 0, includesTip: true, includesTax: false)
        )
    ]

    static var regionProfiles: [RegionProfile] {
        allProfiles
    }

    static func regionProfiles(for countryCode: String) -> [RegionProfile] {
        allProfiles.filter { $0.countryCode == countryCode }
    }

    static var regionProfileCountryOrder: [String] {
        var seen: Set<String> = []
        return allProfiles.compactMap { profile in
            if seen.contains(profile.countryCode) {
                return nil
            }
            seen.insert(profile.countryCode)
            return profile.countryCode
        }
    }

    static var defaultRegionProfileID: String {
        switch regionCode {
        case "US": return "us_default"
        case "CA": return "ca_national"
        case "CN": return "cn_standard"
        case "JP": return "jp_standard"
        case "TW": return "tw_standard"
        default: return "us_default"
        }
    }

    static func profile(for id: String) -> RegionProfile {
        allProfiles.first(where: { $0.id == id })
        ?? allProfiles.first(where: { $0.id == defaultRegionProfileID })
        ?? RegionProfile(id: "us_default", countryCode: "US", name: "United States", defaults: fallbackDefaults)
    }

    static var regionProfileID: String {
        let stored = UserDefaults.standard.string(forKey: regionProfileKey) ?? ""
        if allProfiles.contains(where: { $0.id == stored }) {
            return stored
        }
        return defaultRegionProfileID
    }

    static var regionalDefaults: RegionalDefaults {
        profile(for: regionProfileID).defaults
    }

    static var defaultRegionalDefaults: RegionalDefaults {
        profile(for: defaultRegionProfileID).defaults
    }

    static var defaultCurrencyCode: String { regionalDefaults.currencyCode }
    static var regionalDefaultUnit: String { regionalDefaults.unit }
    static var regionalDefaultTip: Double { regionalDefaults.tip }
    static var regionalDefaultTax: Double { regionalDefaults.tax }
    static var regionalDefaultIncludesTip: Bool { regionalDefaults.includesTip }
    static var regionalDefaultIncludesTax: Bool { regionalDefaults.includesTax }

    // Currency
    static var useDeviceCurrency: Bool {
        UserDefaults.standard.object(forKey: useDeviceCurrencyKey) as? Bool ?? true
    }

    static var currencyCode: String {
        if useDeviceCurrency {
            return Locale.current.currency?.identifier ?? defaultRegionalDefaults.currencyCode
        }
        let code = UserDefaults.standard.string(forKey: currencyCodeKey) ?? ""
        return isValidCurrencyCode(code) ? code : defaultCurrencyCode
    }

    static func isValidCurrencyCode(_ code: String) -> Bool {
        Locale.commonISOCurrencyCodes.contains(code.uppercased())
    }

    // Defaults
    static var defaultUnit: String {
        UserDefaults.standard.string(forKey: defaultUnitKey) ?? regionalDefaultUnit
    }

    static var defaultTip: Double {
        let value = UserDefaults.standard.object(forKey: defaultTipKey) as? Double
        return value ?? regionalDefaultTip
    }

    static var defaultTax: Double {
        let value = UserDefaults.standard.object(forKey: defaultTaxKey) as? Double
        return value ?? regionalDefaultTax
    }

    static var defaultIncludesTip: Bool {
        UserDefaults.standard.object(forKey: defaultIncludesTipKey) as? Bool ?? regionalDefaultIncludesTip
    }

    static var defaultIncludesTax: Bool {
        UserDefaults.standard.object(forKey: defaultIncludesTaxKey) as? Bool ?? regionalDefaultIncludesTax
    }

    /// Quick-preset amounts scaled to the effective currency so CNY/JPY/TWD/KRW
    /// users see realistic prices instead of US-dollar magnitudes.
    enum PricePresets {
        static func membership(for code: String = SettingsStore.currencyCode) -> [Double] {
            switch code.uppercased() {
            case "CNY": return [200, 400, 600, 1_000]
            case "JPY": return [3_000, 5_000, 8_000, 12_000]
            case "TWD": return [1_000, 2_000, 3_000, 5_000]
            case "KRW": return [30_000, 50_000, 80_000, 120_000]
            default: return [60, 120, 200, 300]
            }
        }

        static func beer(for code: String = SettingsStore.currencyCode) -> [Double] {
            switch code.uppercased() {
            case "CNY": return [15, 30, 45, 60]
            case "JPY": return [500, 700, 900, 1_200]
            case "TWD": return [120, 180, 250, 350]
            case "KRW": return [5_000, 7_000, 9_000, 12_000]
            default: return [5, 7, 9, 12]
            }
        }

        static func defaultBeerPrice(for code: String = SettingsStore.currencyCode) -> Double {
            beer(for: code)[1]
        }

        /// Value of the "small discount per visit" perk (historically "$1 off").
        static func visitDiscount(for code: String = SettingsStore.currencyCode) -> Double {
            switch code.uppercased() {
            case "CNY": return 5
            case "JPY": return 100
            case "TWD": return 20
            case "KRW": return 1_000
            default: return 1
            }
        }

        static func visitDiscountText(for code: String = SettingsStore.currencyCode) -> String {
            visitDiscount(for: code)
                .formatted(.currency(code: code).precision(.fractionLength(0)))
        }
    }

    static func applyDefaults(to entry: inout MugClubEntry) {
        entry.unit = defaultUnit
        entry.includesTip = defaultIncludesTip
        entry.includesTax = defaultIncludesTax
        entry.tipPercentage = defaultTip
        entry.taxPercentage = defaultTax
    }
}

extension MugClubEntry {
    static func defaultFromSettings() -> MugClubEntry {
        var entry = MugClubEntry()
        SettingsStore.applyDefaults(to: &entry)
        entry.beerPrice = SettingsStore.PricePresets.defaultBeerPrice()
        return entry
    }
}
