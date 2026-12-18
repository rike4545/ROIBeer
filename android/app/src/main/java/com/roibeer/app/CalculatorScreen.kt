@file:OptIn(ExperimentalMaterial3Api::class)

package com.roibeer.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

/**
 * The calculator tab. The answer sits at the top so the result is visible while the user edits
 * the inputs below it.
 */
@Composable
fun CalculatorScreen(
    entry: MugClubEntry,
    currencyCode: String,
    snackbarHostState: SnackbarHostState,
    onChange: (MugClubEntry) -> Unit,
    onShowMath: () -> Unit,
    onSave: () -> Unit,
    onOpenSettings: () -> Unit
) {
    val summary = ROIEngine.computeSummary(entry)
    var perksOpen by rememberSaveable { mutableStateOf(false) }

    Scaffold(
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            TopAppBar(
                colors = appTopBarColors(),
                title = { Text("ROIBeer", fontWeight = FontWeight.Bold) },
                actions = {
                    IconButton(onClick = onOpenSettings) {
                        Icon(Icons.Filled.Settings, contentDescription = "Settings")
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
                VerdictCard(
                    summary = summary,
                    currencyCode = currencyCode,
                    incomplete = entry.membershipPrice <= 0.0
                )
            }
            item {
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    OutlinedButton(onClick = onShowMath, modifier = Modifier.weight(1f)) {
                        Text("Show the math")
                    }
                    Button(
                        onClick = onSave,
                        enabled = entry.membershipPrice > 0.0,
                        modifier = Modifier.weight(1f)
                    ) {
                        Text("Save club")
                    }
                }
            }
            item {
                SectionCard {
                    SectionTitle("Your club")
                    BaseFields(
                        entry = entry,
                        currencyCode = currencyCode,
                        full = false,
                        onChange = onChange
                    )
                }
            }
            item {
                ExpandableSection(
                    title = "Perks",
                    summary = perksSummary(entry),
                    expanded = perksOpen,
                    onToggle = { perksOpen = !perksOpen }
                ) {
                    PerkFields(
                        entry = entry,
                        currencyCode = currencyCode,
                        full = false,
                        onChange = onChange
                    )
                }
            }
        }
    }
}
