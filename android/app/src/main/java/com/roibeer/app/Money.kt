package com.roibeer.app

import java.text.NumberFormat
import java.util.Currency
import java.util.Locale

fun Double.asMoney(currencyCode: String): String {
    val format = NumberFormat.getCurrencyInstance()
    runCatching { format.currency = Currency.getInstance(currencyCode) }
    return format.format(this)
}

fun Double.asPresetMoney(currencyCode: String): String {
    val format = NumberFormat.getCurrencyInstance()
    runCatching { format.currency = Currency.getInstance(currencyCode) }
    format.maximumFractionDigits = 0
    format.minimumFractionDigits = 0
    return format.format(this)
}

fun deviceCurrencyCode(): String {
    return runCatching { Currency.getInstance(Locale.getDefault()).currencyCode }.getOrDefault("USD")
}
