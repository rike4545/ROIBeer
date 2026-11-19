package com.roibeer.app

import android.content.Context
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken

class MugClubStorage(context: Context) {
    private val prefs = context.getSharedPreferences("roi_beer_entries", Context.MODE_PRIVATE)
    private val gson = Gson()

    fun load(): List<MugClubEntry> {
        val raw = prefs.getString(KEY_ENTRIES, null) ?: return emptyList()
        return runCatching {
            val type = object : TypeToken<List<MugClubEntry>>() {}.type
            gson.fromJson<List<MugClubEntry>>(raw, type)
        }.getOrDefault(emptyList())
    }

    fun save(entries: List<MugClubEntry>) {
        prefs.edit().putString(KEY_ENTRIES, gson.toJson(entries)).apply()
    }

    fun loadCurrent(): MugClubEntry? {
        val raw = prefs.getString(KEY_CURRENT_ENTRY, null) ?: return null
        return runCatching { gson.fromJson(raw, MugClubEntry::class.java) }.getOrNull()
    }

    fun saveCurrent(entry: MugClubEntry) {
        prefs.edit().putString(KEY_CURRENT_ENTRY, gson.toJson(entry)).apply()
    }

    companion object {
        private const val KEY_ENTRIES = "saved_mug_club_entries_v1"
        private const val KEY_CURRENT_ENTRY = "current_mug_club_entry_v1"
    }
}
