@file:OptIn(ExperimentalMaterial3Api::class)

package com.roibeer.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.selection.selectable
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp

@Composable
fun SettingsScreen(
    settings: AppSettings,
    onBack: () -> Unit,
    onUpdate: ((AppSettings) -> AppSettings) -> Unit,
    onPickRegion: (RegionProfile) -> Unit,
    onApplyDefaults: () -> Unit,
    onAddSample: () -> Unit,
    onClearAll: () -> Unit
) {
    var regionsOpen by rememberSaveable { mutableStateOf(false) }
    var confirmClear by rememberSaveable { mutableStateOf(false) }
    val region = SettingsStore.profile(settings.regionProfileID)

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Settings", fontWeight = FontWeight.Bold) },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                }
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
            contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            item {
                SectionCard {
                    SectionTitle("Region")
                    Text(region.name, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold)
                    Text(
                        text = "Sets the starting currency, unit, tip and tax for new clubs.",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    OutlinedButton(onClick = { regionsOpen = true }, modifier = Modifier.fillMaxWidth()) {
                        Text("Change region")
                    }
                }
            }

            item {
                SectionCard {
                    SectionTitle("Money and units")
                    SwitchRow(
                        title = "Use device currency",
                        subtitle = "Currently ${settings.effectiveCurrencyCode}",
                        checked = settings.useDeviceCurrency,
                        onCheckedChange = { value -> onUpdate { it.copy(useDeviceCurrency = value) } }
                    )
                    if (!settings.useDeviceCurrency) {
                        CurrencyCodeField(
                            value = settings.currencyCode,
                            onValueChange = { code -> onUpdate { it.copy(currencyCode = code) } }
                        )
                    }
                    Text("Default unit", style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    UnitSegments(
                        selected = settings.defaultUnit,
                        onSelect = { unit -> onUpdate { it.copy(defaultUnit = unit) } }
                    )
                }
            }

            item {
                SectionCard {
                    SectionTitle("Defaults for new clubs")
                    SwitchRow(
                        title = "Price includes tip",
                        checked = settings.defaultIncludesTip,
                        onCheckedChange = { value -> onUpdate { it.copy(defaultIncludesTip = value) } }
                    )
                    if (settings.defaultIncludesTip) {
                        PercentSlider(
                            label = "Default tip",
                            value = settings.defaultTip,
                            range = 0f..30f,
                            onCommit = { value -> onUpdate { it.copy(defaultTip = value) } }
                        )
                    }
                    SwitchRow(
                        title = "Price includes tax",
                        checked = settings.defaultIncludesTax,
                        onCheckedChange = { value -> onUpdate { it.copy(defaultIncludesTax = value) } }
                    )
                    if (settings.defaultIncludesTax) {
                        PercentSlider(
                            label = "Default tax",
                            value = settings.defaultTax,
                            range = 0f..15f,
                            onCommit = { value -> onUpdate { it.copy(defaultTax = value) } }
                        )
                    }
                    OutlinedButton(onClick = onApplyDefaults, modifier = Modifier.fillMaxWidth()) {
                        Text("Apply these to the calculator")
                    }
                }
            }

            item {
                SectionCard {
                    SectionTitle("Saved clubs")
                    OutlinedButton(onClick = onAddSample, modifier = Modifier.fillMaxWidth()) {
                        Text("Add a sample club")
                    }
                    TextButton(onClick = { confirmClear = true }, modifier = Modifier.fillMaxWidth()) {
                        Text("Clear saved clubs", color = MaterialTheme.colorScheme.error)
                    }
                }
            }

            item {
                Text(
                    text = "ROIBeer for Android. Paid and ad-free. Your data stays on this device.",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.fillMaxWidth().padding(8.dp)
                )
            }
        }
    }

    if (regionsOpen) {
        AlertDialog(
            onDismissRequest = { regionsOpen = false },
            title = { Text("Region profile") },
            text = {
                LazyColumn(modifier = Modifier.heightIn(max = 420.dp)) {
                    SettingsStore.regionProfileCountryOrder.forEach { country ->
                        item(key = "header-$country") {
                            Text(
                                text = country,
                                style = MaterialTheme.typography.titleSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                                modifier = Modifier.padding(top = 12.dp, bottom = 4.dp)
                            )
                        }
                        items(
                            items = SettingsStore.regionProfiles.filter { it.countryCode == country },
                            key = { it.id }
                        ) { profile ->
                            val selected = profile.id == settings.regionProfileID
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .heightIn(min = 48.dp)
                                    .selectable(
                                        selected = selected,
                                        role = Role.RadioButton,
                                        onClick = {
                                            onPickRegion(profile)
                                            regionsOpen = false
                                        }
                                    )
                                    .padding(horizontal = 4.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(profile.name, modifier = Modifier.weight(1f))
                                if (selected) {
                                    Icon(Icons.Filled.Check, contentDescription = "Selected")
                                }
                            }
                        }
                    }
                }
            },
            confirmButton = { TextButton(onClick = { regionsOpen = false }) { Text("Close") } }
        )
    }

    if (confirmClear) {
        AlertDialog(
            onDismissRequest = { confirmClear = false },
            title = { Text("Clear saved clubs?") },
            text = { Text("This removes every saved club from this device. It can't be undone.") },
            confirmButton = {
                TextButton(onClick = {
                    onClearAll()
                    confirmClear = false
                }) { Text("Clear all", color = MaterialTheme.colorScheme.error) }
            },
            dismissButton = { TextButton(onClick = { confirmClear = false }) { Text("Cancel") } }
        )
    }
}

@Composable
private fun CurrencyCodeField(value: String, onValueChange: (String) -> Unit) {
    var text by rememberSaveable { mutableStateOf(value) }
    val invalid = text.length == 3 && !isKnownCurrencyCode(text)
    OutlinedTextField(
        value = text,
        onValueChange = { raw ->
            val cleaned = raw.filter { it.isLetter() }.uppercase().take(3)
            text = cleaned
            if (isKnownCurrencyCode(cleaned)) onValueChange(cleaned)
        },
        label = { Text("Currency code") },
        supportingText = {
            Text(if (invalid) "Use a valid ISO currency code, such as USD or EUR." else "For example USD, EUR or CAD.")
        },
        isError = invalid,
        singleLine = true,
        modifier = Modifier.fillMaxWidth()
    )
}
