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

/** Symbol for a currency code, such as "$" for USD or "€" for EUR. Falls back to the code itself. */
fun currencySymbol(currencyCode: String): String {
    return runCatching { Currency.getInstance(currencyCode).getSymbol(Locale.getDefault()) }
        .getOrDefault(currencyCode)
}

fun isKnownCurrencyCode(code: String): Boolean {
    return code.length == 3 && runCatching { Currency.getInstance(code) }.isSuccess
}

fun deviceCurrencyCode(): String {
    return runCatching { Currency.getInstance(Locale.getDefault()).currencyCode }.getOrDefault("USD")
}
