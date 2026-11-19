package com.roibeer.app

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import java.util.UUID

data class ROIBeerState(
    val currentEntry: MugClubEntry,
    val savedEntries: List<MugClubEntry>,
    val settings: AppSettings
)

class ROIBeerViewModel(application: Application) : AndroidViewModel(application) {
    private val storage = MugClubStorage(application)
    private val settingsStore = SettingsStore(application)
    private val initialSettings = settingsStore.load()

    private val _state = MutableStateFlow(
        ROIBeerState(
            currentEntry = storage.loadCurrent() ?: settingsStore.defaultEntry(initialSettings),
            savedEntries = storage.load().map { ROIEngine.computedEntry(it, initialSettings.effectiveCurrencyCode) },
            settings = initialSettings
        )
    )
    val state: StateFlow<ROIBeerState> = _state.asStateFlow()

    fun updateCurrent(transform: (MugClubEntry) -> MugClubEntry) {
        val nextEntry = transform(state.value.currentEntry)
        storage.saveCurrent(nextEntry)
        _state.update { it.copy(currentEntry = nextEntry) }
    }

    fun summary(entry: MugClubEntry = state.value.currentEntry): ROISummary = ROIEngine.computeSummary(entry)

    fun computedEntry(entry: MugClubEntry): MugClubEntry {
        return ROIEngine.computedEntry(entry, state.value.settings.effectiveCurrencyCode)
    }

    /** Saves the calculator's current numbers as a new row. The calculator itself is left as it is. */
    fun saveCurrentAsNew() {
        saveEntryCopy(state.value.currentEntry)
    }

    /** Saves a copy of [entry] as a new row, so saving never overwrites or collides with an existing row. */
    fun saveEntryCopy(entry: MugClubEntry) {
        val computed = computedEntry(entry.withNewId())
        val saved = state.value.savedEntries + computed
        storage.save(saved)
        _state.update { it.copy(savedEntries = saved) }
    }

    fun replace(entry: MugClubEntry) {
        val computed = computedEntry(entry)
        val saved = state.value.savedEntries.map { if (it.id == computed.id) computed else it }
        storage.save(saved)
        _state.update { it.copy(savedEntries = saved) }
    }

    fun deleteEntry(entry: MugClubEntry) {
        val saved = state.value.savedEntries.filterNot { it.id == entry.id }
        storage.save(saved)
        _state.update { it.copy(savedEntries = saved) }
    }

    fun duplicateEntry(entry: MugClubEntry) {
        val copy = computedEntry(entry.copy(id = UUID.randomUUID().toString()))
        val saved = listOf(copy) + state.value.savedEntries
        storage.save(saved)
        _state.update { it.copy(savedEntries = saved) }
    }

    fun clearAllEntries() {
        storage.save(emptyList())
        _state.update { it.copy(savedEntries = emptyList()) }
    }

    fun addSampleEntry() {
        val sample = computedEntry(
            MugClubEntry(
                name = "Downtown Mug Club",
                membershipPrice = 120.0,
                beerPrice = 7.0,
                numberOfVisits = 12,
                annualBeerConsumption = 12,
                tipPercentage = 20.0,
                taxPercentage = 8.625,
                includesTip = true,
                includesTax = true,
                oneDollarOffVisit = true,
                birthdayBeer = true,
                annualMerchSpend = 60.0,
                merchDiscountPercentage = 15.0,
                extraOunces = 2.0,
                unit = "oz"
            )
        )
        val saved = listOf(sample) + state.value.savedEntries
        storage.save(saved)
        _state.update { it.copy(savedEntries = saved) }
    }

    fun applyDefaultsToCurrentEntry() {
        val settings = state.value.settings
        updateCurrent {
            it.copy(
                unit = settings.defaultUnit,
                includesTip = settings.defaultIncludesTip,
                includesTax = settings.defaultIncludesTax,
                tipPercentage = settings.defaultTip,
                taxPercentage = settings.defaultTax
            )
        }
    }

    fun updateSettings(transform: (AppSettings) -> AppSettings) {
        val next = transform(state.value.settings)
        settingsStore.save(next)
        val recomputed = state.value.savedEntries.map { ROIEngine.computedEntry(it, next.effectiveCurrencyCode) }
        storage.save(recomputed)
        val current = ROIEngine.computedEntry(state.value.currentEntry, next.effectiveCurrencyCode)
        storage.saveCurrent(current)
        _state.update { it.copy(settings = next, savedEntries = recomputed, currentEntry = current) }
    }

    fun applyRegionProfile(profile: RegionProfile) {
        updateSettings {
            it.copy(
                regionProfileID = profile.id,
                currencyCode = if (it.useDeviceCurrency) it.currencyCode else profile.defaults.currencyCode,
                defaultUnit = profile.defaults.unit,
                defaultTip = profile.defaults.tip,
                defaultTax = profile.defaults.tax,
                defaultIncludesTip = profile.defaults.includesTip,
                defaultIncludesTax = profile.defaults.includesTax
            )
        }
    }
}
