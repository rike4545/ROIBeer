@file:OptIn(ExperimentalMaterial3Api::class)

package com.roibeer.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import kotlin.math.min

/**
 * One club's full math. The view mode explains the number; the edit mode reuses the calculator's
 * form so both screens stay in step.
 */
@Composable
fun BreakdownScreen(
    entry: MugClubEntry,
    currencyCode: String,
    editMode: Boolean,
    snackbarHostState: SnackbarHostState,
    onChange: (MugClubEntry) -> Unit,
    onToggleEdit: () -> Unit,
    onSaveCopy: () -> Unit,
    onBack: () -> Unit
) {
    val summary = ROIEngine.computeSummary(entry)
    val money: (Double) -> String = { it.asMoney(currencyCode) }
    val worthIt = summary.netValue >= 0
    val accent = verdictColors(worthIt).accent

    Scaffold(
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            TopAppBar(
                colors = appTopBarColors(),
                title = {
                    Text(
                        text = if (editMode) "Edit club" else entry.name.ifBlank { "Untitled club" },
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                    }
                },
                actions = {
                    TextButton(onClick = onToggleEdit) {
                        Text(if (editMode) "Done" else "Edit", fontWeight = FontWeight.SemiBold)
                    }
                }
            )
        },
        bottomBar = {
            if (!editMode) {
                Surface(tonalElevation = 3.dp) {
                    Box(Modifier.navigationBarsPadding().padding(16.dp)) {
                        Button(onClick = onSaveCopy, modifier = Modifier.fillMaxWidth()) {
                            Text("Save a copy to Saved")
                        }
                    }
                }
            }
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
            contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            if (editMode) {
                item {
                    SectionCard {
                        SectionTitle("Club")
                        BaseFields(entry = entry, currencyCode = currencyCode, full = true, onChange = onChange)
                    }
                }
                item {
                    SectionCard {
                        SectionTitle("Perks")
                        PerkFields(entry = entry, currencyCode = currencyCode, full = true, onChange = onChange)
                    }
                }
            } else {
                item { VerdictCard(summary = summary, currencyCode = currencyCode) }
                item {
                    SectionCard {
                        SectionTitle("The math")
                        MathLine("Price per visit", money(summary.perVisitOutOfPocket))
                        MathLine("Visits you'll use", "${summary.realizedVisits}")
                        MathLine("Spend without the club", money(summary.spendWithoutMembership))
                        MathLine("Perks value", money(summary.perksValue))
                        MathLine("Membership fee", money(entry.membershipPrice))
                        HorizontalDivider()
                        MathLine(
                            label = "Net for the year",
                            value = money(summary.netValue),
                            emphasized = true,
                            accent = accent
                        )
                    }
                }
                item {
                    val fraction = if (summary.neededVisits <= 0) {
                        1f
                    } else {
                        min(1f, summary.realizedVisits / summary.neededVisits.toFloat())
                    }
                    SectionCard {
                        SectionTitle("Break-even")
                        Text(
                            text = "You need ${summary.neededVisits} visits to cover the fee and perks.",
                            style = MaterialTheme.typography.bodyMedium
                        )
                        LinearProgressIndicator(
                            progress = { fraction },
                            modifier = Modifier.fillMaxWidth(),
                            color = accent
                        )
                        Text(
                            text = "Planned ${summary.realizedVisits} of ${summary.neededVisits} visits",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                item {
                    SectionCard {
                        SectionTitle("Perks")
                        Text(
                            text = perksSummary(entry),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun MathLine(
    label: String,
    value: String,
    emphasized: Boolean = false,
    accent: Color = Color.Unspecified
) {
    val style = if (emphasized) MaterialTheme.typography.titleMedium else MaterialTheme.typography.bodyLarge
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
    ) {
        Text(
            text = label,
            modifier = Modifier.weight(1f),
            style = style,
            fontWeight = if (emphasized) FontWeight.Bold else FontWeight.Normal
        )
        Text(
            text = value,
            style = style,
            fontWeight = FontWeight.SemiBold,
            color = if (accent == Color.Unspecified) MaterialTheme.colorScheme.onSurface else accent
        )
    }
}
