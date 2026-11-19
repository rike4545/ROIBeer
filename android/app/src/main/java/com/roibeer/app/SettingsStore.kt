package com.roibeer.app

import android.content.Context
import java.util.Locale

data class RegionalDefaults(
    val currencyCode: String,
    val unit: String,
    val tip: Double,
    val tax: Double,
    val includesTip: Boolean,
    val includesTax: Boolean
)

data class RegionProfile(
    val id: String,
    val countryCode: String,
    val name: String,
    val defaults: RegionalDefaults
)

data class AppSettings(
    val useDeviceCurrency: Boolean = true,
    val currencyCode: String = "USD",
    val regionProfileID: String = "us_default",
    val defaultUnit: String = "oz",
    val defaultTip: Double = 20.0,
    val defaultTax: Double = 8.625,
    val defaultIncludesTip: Boolean = true,
    val defaultIncludesTax: Boolean = true
) {
    val effectiveCurrencyCode: String
        get() = if (useDeviceCurrency) deviceCurrencyCode() else currencyCode
}

class SettingsStore(context: Context) {
    private val prefs = context.getSharedPreferences("roi_beer_settings", Context.MODE_PRIVATE)

    fun load(): AppSettings {
        val defaultProfile = defaultRegionProfile()
        val defaults = profile(defaultProfile).defaults
        return AppSettings(
            useDeviceCurrency = prefs.getBoolean(KEY_USE_DEVICE_CURRENCY, true),
            currencyCode = prefs.getString(KEY_CURRENCY_CODE, defaults.currencyCode) ?: defaults.currencyCode,
            regionProfileID = prefs.getString(KEY_REGION_PROFILE, defaultProfile) ?: defaultProfile,
            defaultUnit = prefs.getString(KEY_DEFAULT_UNIT, defaults.unit) ?: defaults.unit,
            defaultTip = prefs.getFloat(KEY_DEFAULT_TIP, defaults.tip.toFloat()).toDouble(),
            defaultTax = prefs.getFloat(KEY_DEFAULT_TAX, defaults.tax.toFloat()).toDouble(),
            defaultIncludesTip = prefs.getBoolean(KEY_DEFAULT_INCLUDES_TIP, defaults.includesTip),
            defaultIncludesTax = prefs.getBoolean(KEY_DEFAULT_INCLUDES_TAX, defaults.includesTax)
        )
    }

    fun save(settings: AppSettings) {
        prefs.edit()
            .putBoolean(KEY_USE_DEVICE_CURRENCY, settings.useDeviceCurrency)
            .putString(KEY_CURRENCY_CODE, settings.currencyCode)
            .putString(KEY_REGION_PROFILE, settings.regionProfileID)
            .putString(KEY_DEFAULT_UNIT, settings.defaultUnit)
            .putFloat(KEY_DEFAULT_TIP, settings.defaultTip.toFloat())
            .putFloat(KEY_DEFAULT_TAX, settings.defaultTax.toFloat())
            .putBoolean(KEY_DEFAULT_INCLUDES_TIP, settings.defaultIncludesTip)
            .putBoolean(KEY_DEFAULT_INCLUDES_TAX, settings.defaultIncludesTax)
            .apply()
    }

    fun defaultEntry(settings: AppSettings = load()): MugClubEntry {
        return MugClubEntry(
            unit = settings.defaultUnit,
            includesTip = settings.defaultIncludesTip,
            includesTax = settings.defaultIncludesTax,
            tipPercentage = settings.defaultTip,
            taxPercentage = settings.defaultTax
        )
    }

    companion object {
        private const val KEY_USE_DEVICE_CURRENCY = "settings.useDeviceCurrency"
        private const val KEY_CURRENCY_CODE = "settings.currencyCode"
        private const val KEY_REGION_PROFILE = "settings.regionProfile"
        private const val KEY_DEFAULT_UNIT = "settings.defaultUnit"
        private const val KEY_DEFAULT_TIP = "settings.defaultTip"
        private const val KEY_DEFAULT_TAX = "settings.defaultTax"
        private const val KEY_DEFAULT_INCLUDES_TIP = "settings.defaultIncludesTip"
        private const val KEY_DEFAULT_INCLUDES_TAX = "settings.defaultIncludesTax"

        val regionProfiles = listOf(
            RegionProfile("us_default", "US", "United States", RegionalDefaults("USD", "oz", 20.0, 8.625, true, true)),
            RegionProfile("ca_national", "CA", "Canada - National Average", RegionalDefaults("CAD", "ml", 15.0, 13.0, true, true)),
            RegionProfile("ca_ab", "CA", "Canada - Alberta", RegionalDefaults("CAD", "ml", 15.0, 5.0, true, true)),
            RegionProfile("ca_bc", "CA", "Canada - British Columbia", RegionalDefaults("CAD", "ml", 15.0, 12.0, true, true)),
            RegionProfile("ca_mb", "CA", "Canada - Manitoba", RegionalDefaults("CAD", "ml", 15.0, 12.0, true, true)),
            RegionProfile("ca_nb", "CA", "Canada - New Brunswick", RegionalDefaults("CAD", "ml", 15.0, 15.0, true, true)),
            RegionProfile("ca_nl", "CA", "Canada - Newfoundland and Labrador", RegionalDefaults("CAD", "ml", 15.0, 15.0, true, true)),
            RegionProfile("ca_ns", "CA", "Canada - Nova Scotia", RegionalDefaults("CAD", "ml", 15.0, 14.0, true, true)),
            RegionProfile("ca_nt", "CA", "Canada - Northwest Territories", RegionalDefaults("CAD", "ml", 15.0, 5.0, true, true)),
            RegionProfile("ca_nu", "CA", "Canada - Nunavut", RegionalDefaults("CAD", "ml", 15.0, 5.0, true, true)),
            RegionProfile("ca_on", "CA", "Canada - Ontario", RegionalDefaults("CAD", "ml", 15.0, 13.0, true, true)),
            RegionProfile("ca_pe", "CA", "Canada - Prince Edward Island", RegionalDefaults("CAD", "ml", 15.0, 15.0, true, true)),
            RegionProfile("ca_qc", "CA", "Canada - Quebec", RegionalDefaults("CAD", "ml", 15.0, 14.975, true, true)),
            RegionProfile("ca_sk", "CA", "Canada - Saskatchewan", RegionalDefaults("CAD", "ml", 15.0, 11.0, true, true)),
            RegionProfile("ca_yt", "CA", "Canada - Yukon", RegionalDefaults("CAD", "ml", 15.0, 5.0, true, true)),
            RegionProfile("cn_standard", "CN", "China Mainland - Standard (No Service Charge)", RegionalDefaults("CNY", "ml", 0.0, 0.0, false, false)),
            RegionProfile("cn_service_10", "CN", "China Mainland - Service Charge 10%", RegionalDefaults("CNY", "ml", 10.0, 0.0, true, false)),
            RegionProfile("cn_service_15", "CN", "China Mainland - Service Charge 15%", RegionalDefaults("CNY", "ml", 15.0, 0.0, true, false)),
            RegionProfile("jp_standard", "JP", "Japan - Standard (Tax Included Pricing)", RegionalDefaults("JPY", "ml", 0.0, 0.0, false, false)),
            RegionProfile("jp_tax_plus_10", "JP", "Japan - Add 10% Consumption Tax", RegionalDefaults("JPY", "ml", 0.0, 10.0, false, true)),
            RegionProfile("jp_service_10", "JP", "Japan - Add 10% Service Charge", RegionalDefaults("JPY", "ml", 10.0, 0.0, true, false)),
            RegionProfile("tw_standard", "TW", "Taiwan - Standard (Tax Included Pricing)", RegionalDefaults("TWD", "ml", 0.0, 0.0, false, false)),
            RegionProfile("tw_service_10", "TW", "Taiwan - Restaurant Service Charge 10%", RegionalDefaults("TWD", "ml", 10.0, 0.0, true, false))
        )

        val regionProfileCountryOrder: List<String> = regionProfiles.map { it.countryCode }.distinct()

        fun defaultRegionProfile(): String = when (Locale.getDefault().country.uppercase()) {
            "US" -> "us_default"
            "CA" -> "ca_national"
            "CN" -> "cn_standard"
            "JP" -> "jp_standard"
            "TW" -> "tw_standard"
            else -> "us_default"
        }

        fun profile(id: String): RegionProfile {
            return regionProfiles.firstOrNull { it.id == id }
                ?: regionProfiles.first { it.id == "us_default" }
        }
    }
}
