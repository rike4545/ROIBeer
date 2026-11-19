package com.roibeer.app

import java.util.Locale

private val thousandsGrouped = Regex("""^\d{1,3}(,\d{3})+(\.\d+)?$""")

/**
 * Parses a price, percentage or count typed by the user.
 *
 * Accepts "." or "," as the decimal separator. A comma followed by exactly three digits in a
 * grouped number ("1,200" or "1,200.50") is read as a thousands separator, so "1,200" is 1200
 * rather than 1.2. Returns null when the text is not a finite number.
 */
internal fun parseDecimalInput(text: String): Double? {
    val trimmed = text.trim()
    if (trimmed.isEmpty()) return null
    val normalized = if (thousandsGrouped.matches(trimmed)) {
        trimmed.replace(",", "")
    } else {
        trimmed.replace(',', '.')
    }
    if (normalized.count { it == '.' } > 1) return null
    return normalized.toDoubleOrNull()?.takeIf { it.isFinite() }
}

/**
 * Formats a stored value for an input field. Zero becomes an empty field so the user can type
 * a fresh number without deleting a leading "0".
 */
internal fun formatDecimalInput(value: Double): String {
    if (value == 0.0) return ""
    return if (value % 1.0 == 0.0) {
        value.toLong().toString()
    } else {
        String.format(Locale.getDefault(), "%.2f", value).trimEnd('0').trimEnd(',', '.')
    }
}

/** Percentage label such as "20%" or "8.63%". Zero is shown as "0%" rather than blank. */
internal fun Double.percentLabel(): String = formatDecimalInput(this).ifEmpty { "0" } + "%"
