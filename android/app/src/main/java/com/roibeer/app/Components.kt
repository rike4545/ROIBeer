@file:OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)

package com.roibeer.app

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.KeyboardArrowUp
import androidx.compose.material3.AssistChip
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.Icon as MaterialIcon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Slider
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBarColors
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import java.util.Locale
import kotlin.math.roundToInt

/**
 * Top bars take the page's cream background instead of Material's default white, so the bar reads
 * as part of the page rather than a separate band.
 */
@Composable
fun appTopBarColors(): TopAppBarColors = TopAppBarDefaults.topAppBarColors(
    containerColor = MaterialTheme.colorScheme.background,
    scrolledContainerColor = MaterialTheme.colorScheme.background
)

/** Rounded surface with a hairline border. Used for every grouped block of content. */
@Composable
fun SectionCard(
    modifier: Modifier = Modifier,
    color: Color = MaterialTheme.colorScheme.surface,
    content: @Composable ColumnScope.() -> Unit
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.large,
        color = color,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant)
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
            content = content
        )
    }
}

@Composable
fun SectionTitle(text: String, modifier: Modifier = Modifier) {
    Text(
        text = text,
        modifier = modifier,
        style = MaterialTheme.typography.titleMedium,
        fontWeight = FontWeight.SemiBold
    )
}

/**
 * The answer block: worth it or not, the yearly net, and the break-even visit count.
 * When [incomplete] is true (no membership price yet) it shows a neutral prompt instead of a verdict,
 * so an empty calculator does not claim a club is "Worth it".
 */
@Composable
fun VerdictCard(
    summary: ROISummary,
    currencyCode: String,
    modifier: Modifier = Modifier,
    incomplete: Boolean = false
) {
    if (incomplete) {
        Surface(
            modifier = modifier.fillMaxWidth(),
            shape = MaterialTheme.shapes.extraLarge,
            color = MaterialTheme.colorScheme.surfaceVariant
        ) {
            Column(
                modifier = Modifier.padding(20.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = "Enter the membership price",
                    style = MaterialTheme.typography.headlineSmall,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )
                Text(
                    text = "Add the price and what a beer costs, and the answer appears here.",
                    style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
        return
    }
    val worthIt = summary.netValue >= 0
    val colors = verdictColors(worthIt)
    val net = summary.netValue.asMoney(currencyCode)
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.extraLarge,
        color = colors.container
    ) {
        Column(
            modifier = Modifier.padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(
                text = if (worthIt) "Worth it" else "Not worth it",
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold,
                color = colors.onContainer
            )
            Text(
                text = if (worthIt) {
                    "You come out $net ahead over the year."
                } else {
                    "You'd need about ${summary.neededVisits} visits to break even."
                },
                style = MaterialTheme.typography.bodyLarge,
                color = colors.onContainer
            )
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                StatTile("Net for the year", net, colors, Modifier.weight(1f))
                StatTile("Break-even", "${summary.neededVisits} visits", colors, Modifier.weight(1f))
            }
            Text(
                text = whyLine(summary, currencyCode),
                style = MaterialTheme.typography.bodyMedium,
                color = colors.onContainer
            )
        }
    }
}

/** One line on what drives the answer: the perks, or the visits alone. */
internal fun whyLine(summary: ROISummary, currencyCode: String): String {
    val perks = summary.perksValue
    return if (perks > 0.0) {
        "Perks count for ${perks.asMoney(currencyCode)} of the value. Visits you'll use: ${summary.realizedVisits}."
    } else {
        "No perks added, so the answer comes from visits alone. Visits you'll use: ${summary.realizedVisits}."
    }
}

@Composable
fun StatTile(label: String, value: String, colors: VerdictColors, modifier: Modifier = Modifier) {
    Surface(
        modifier = modifier,
        shape = MaterialTheme.shapes.medium,
        color = colors.onContainer.copy(alpha = 0.08f)
    ) {
        Column(
            modifier = Modifier.padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(label, style = MaterialTheme.typography.labelMedium, color = colors.onContainer)
            Text(
                text = value,
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                color = colors.onContainer,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

/**
 * Decimal input for money and percentages. Keeps the typed text while the user types, and only
 * re-syncs from [value] when it changes from outside (a quick pick, a region profile).
 */
@Composable
fun NumberField(
    label: String,
    value: Double,
    modifier: Modifier = Modifier,
    prefixText: String? = null,
    suffixText: String? = null,
    helperText: String? = null,
    onValueChange: (Double) -> Unit
) {
    var text by rememberSaveable { mutableStateOf(formatDecimalInput(value)) }
    LaunchedEffect(value) {
        if (parseDecimalInput(text) != value && !(value == 0.0 && text.isBlank())) {
            text = formatDecimalInput(value)
        }
    }
    val parsed = parseDecimalInput(text)
    val invalid = text.isNotBlank() && parsed == null
    OutlinedTextField(
        value = text,
        onValueChange = { raw ->
            val cleaned = raw.filter { it.isDigit() || it == '.' || it == ',' }.take(12)
            text = cleaned
            if (cleaned.isBlank()) {
                onValueChange(0.0)
            } else {
                parseDecimalInput(cleaned)?.let(onValueChange)
            }
        },
        label = { Text(label) },
        prefix = if (prefixText != null) ({ Text(prefixText) }) else null,
        suffix = if (suffixText != null) ({ Text(suffixText) }) else null,
        supportingText = when {
            invalid -> ({ Text("Enter a number, such as 12.50") })
            helperText != null -> ({ Text(helperText) })
            else -> null
        },
        isError = invalid,
        keyboardOptions = KeyboardOptions(keyboardType = androidx.compose.ui.text.input.KeyboardType.Decimal),
        singleLine = true,
        modifier = modifier.fillMaxWidth()
    )
}

/** Whole-number stepper with large touch targets and an optional caption under the row. */
@Composable
fun CountStepper(
    label: String,
    value: Int,
    min: Int,
    max: Int,
    onChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
    caption: String? = null
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = label,
                modifier = Modifier.weight(1f),
                style = MaterialTheme.typography.bodyLarge
            )
            FilledTonalIconButton(
                onClick = { onChange((value - 1).coerceAtLeast(min)) },
                enabled = value > min,
                modifier = Modifier.semantics { contentDescription = "Decrease $label" }
            ) {
                Text("−", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
            }
            Text(
                text = "$value",
                modifier = Modifier.widthIn(min = 56.dp),
                textAlign = TextAlign.Center,
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold
            )
            FilledTonalIconButton(
                onClick = { onChange((value + 1).coerceAtMost(max)) },
                enabled = value < max
            ) {
                MaterialIcon(Icons.Filled.Add, contentDescription = "Increase $label")
            }
        }
        if (caption != null) {
            Text(
                text = caption,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

/** A labelled on/off row. The whole row is the touch target, not just the switch. */
@Composable
fun SwitchRow(
    title: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    subtitle: String? = null
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = 48.dp)
            .toggleable(value = checked, role = Role.Switch, onValueChange = onCheckedChange),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(title, style = MaterialTheme.typography.bodyLarge)
            if (subtitle != null) {
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
        Spacer(Modifier.width(12.dp))
        Switch(checked = checked, onCheckedChange = null)
    }
}

/** A card whose body folds away, with a one-line summary of what is inside. */
@Composable
fun ExpandableSection(
    title: String,
    summary: String,
    expanded: Boolean,
    onToggle: () -> Unit,
    content: @Composable ColumnScope.() -> Unit
) {
    SectionCard {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = 48.dp)
                .clickable(role = Role.Button, onClick = onToggle),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(title, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                Text(
                    text = summary,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            MaterialIcon(
                imageVector = if (expanded) Icons.Filled.KeyboardArrowUp else Icons.Filled.KeyboardArrowDown,
                contentDescription = if (expanded) "Hide $title" else "Show $title"
            )
        }
        AnimatedVisibility(visible = expanded) {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                content()
            }
        }
    }
}

@Composable
fun UnitSegments(selected: String, onSelect: (String) -> Unit, modifier: Modifier = Modifier) {
    val units = listOf("oz", "ml")
    SingleChoiceSegmentedButtonRow(modifier = modifier.fillMaxWidth()) {
        units.forEachIndexed { index, unit ->
            SegmentedButton(
                selected = selected == unit,
                onClick = { onSelect(unit) },
                shape = SegmentedButtonDefaults.itemShape(index = index, count = units.size)
            ) {
                Text(unit)
            }
        }
    }
}

/** Row of one-tap preset amounts, such as common membership prices. */
@Composable
fun QuickPicks(label: String, values: List<Double>, currencyCode: String, onPick: (Double) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(
            text = label,
            style = MaterialTheme.typography.labelLarge,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            values.forEach { value ->
                AssistChip(
                    onClick = { onPick(value) },
                    label = { Text(value.asPresetMoney(currencyCode)) }
                )
            }
        }
    }
}

/** Slider that only commits when the finger lifts, so each drag does not rewrite settings. */
@Composable
fun PercentSlider(
    label: String,
    value: Double,
    range: ClosedFloatingPointRange<Float>,
    onCommit: (Double) -> Unit,
    modifier: Modifier = Modifier
) {
    var local by remember(value) { mutableFloatStateOf(value.toFloat()) }
    Column(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(label, modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodyLarge)
            Text(
                text = local.toDouble().percentLabel(),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )
        }
        Slider(
            value = local,
            onValueChange = { local = (it * 10).roundToInt() / 10f },
            onValueChangeFinished = { onCommit(local.toDouble()) },
            valueRange = range
        )
    }
}

@Composable
fun EmptyState(
    icon: ImageVector,
    title: String,
    body: String,
    modifier: Modifier = Modifier,
    action: (@Composable () -> Unit)? = null
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(vertical = 24.dp, horizontal = 8.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        MaterialIcon(
            imageVector = icon,
            contentDescription = null,
            modifier = Modifier.size(48.dp),
            tint = MaterialTheme.colorScheme.primary
        )
        Text(
            text = title,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.SemiBold,
            textAlign = TextAlign.Center
        )
        Text(
            text = body,
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            textAlign = TextAlign.Center
        )
        action?.invoke()
    }
}

/** "About 1.5 a month" style caption for a yearly visit count. */
fun monthlyCaption(visitsPerYear: Int): String {
    return if (visitsPerYear < 12) {
        "Under one a month"
    } else {
        "About ${String.format(Locale.getDefault(), "%.1f", visitsPerYear / 12.0)} a month"
    }
}
