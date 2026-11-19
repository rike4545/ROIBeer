package com.roibeer.app

import android.content.Context
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken
import java.util.UUID

private val entryGson = Gson()

/**
 * Decodes the saved list. Anything unreadable becomes an empty list, and each entry is repaired so
 * a missing or null field from an older save cannot crash the UI (for example a null unit or id).
 */
internal fun decodeMugClubEntries(raw: String?): List<MugClubEntry> {
    if (raw.isNullOrBlank()) return emptyList()
    return runCatching {
        val type = object : TypeToken<List<MugClubEntry?>>() {}.type
        entryGson.fromJson<List<MugClubEntry?>>(raw, type).orEmpty()
            .filterNotNull()
            .map { it.repaired() }
    }.getOrDefault(emptyList())
}

internal fun decodeMugClubEntry(raw: String?): MugClubEntry? {
    if (raw.isNullOrBlank()) return null
    return runCatching { entryGson.fromJson(raw, MugClubEntry::class.java) }
        .getOrNull()
        ?.repaired()
}

/** Gson skips Kotlin defaults for explicit JSON nulls, so re-check non-null fields here. */
private fun MugClubEntry.repaired(): MugClubEntry {
    val rawId: String? = id
    val rawName: String? = name
    val rawUnit: String? = unit
    return copy(
        id = rawId?.takeIf { it.isNotBlank() } ?: UUID.randomUUID().toString(),
        name = rawName ?: "",
        unit = if (rawUnit == "ml") "ml" else "oz"
    )
}

class MugClubStorage(context: Context) {
    private val prefs = context.getSharedPreferences("roi_beer_entries", Context.MODE_PRIVATE)

    fun load(): List<MugClubEntry> = decodeMugClubEntries(prefs.getString(KEY_ENTRIES, null))

    fun save(entries: List<MugClubEntry>) {
        prefs.edit().putString(KEY_ENTRIES, entryGson.toJson(entries)).apply()
    }

    fun loadCurrent(): MugClubEntry? = decodeMugClubEntry(prefs.getString(KEY_CURRENT_ENTRY, null))

    fun saveCurrent(entry: MugClubEntry) {
        prefs.edit().putString(KEY_CURRENT_ENTRY, entryGson.toJson(entry)).apply()
    }

    companion object {
        private const val KEY_ENTRIES = "saved_mug_club_entries_v1"
        private const val KEY_CURRENT_ENTRY = "current_mug_club_entry_v1"
    }
}
