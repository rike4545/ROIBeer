@file:OptIn(ExperimentalMaterial3Api::class)

package com.roibeer.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import kotlin.math.max

/** Club name, prices, visits and the tip and tax settings. Shared by the calculator and the editor. */
@Composable
fun BaseFields(
    entry: MugClubEntry,
    currencyCode: String,
    full: Boolean,
    onChange: (MugClubEntry) -> Unit
) {
    val symbol = currencySymbol(currencyCode)
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        OutlinedTextField(
            value = entry.name,
            onValueChange = { onChange(entry.copy(name = it)) },
            label = { Text("Club name") },
            singleLine = true,
            modifier = Modifier.fillMaxWidth()
        )
        NumberField(
            label = "Membership price",
            value = entry.membershipPrice,
            prefixText = symbol,
            onValueChange = { onChange(entry.copy(membershipPrice = it)) }
        )
        QuickPicks(
            label = "Quick pick a membership price",
            values = listOf(60.0, 120.0, 200.0),
            currencyCode = currencyCode,
            onPick = { onChange(entry.copy(membershipPrice = it)) }
        )
        NumberField(
            label = "Price per beer",
            value = entry.beerPrice,
            prefixText = symbol,
            helperText = perVisitHelper(entry, currencyCode),
            onValueChange = { onChange(entry.copy(beerPrice = it)) }
        )
        CountStepper(
            label = "Visits planned",
            value = entry.numberOfVisits,
            min = 0,
            max = 365,
            caption = monthlyCaption(entry.numberOfVisits),
            onChange = { visits ->
                onChange(
                    entry.copy(
                        numberOfVisits = visits,
                        annualBeerConsumption = max(entry.annualBeerConsumption, visits)
                    )
                )
            }
        )
        if (full) {
            NumberField(
                label = "Beers per year",
                value = entry.annualBeerConsumption.toDouble(),
                helperText = "Visits above this number are capped.",
                onValueChange = { onChange(entry.copy(annualBeerConsumption = it.toInt().coerceAtLeast(0))) }
            )
        }
        SwitchRow(
            title = "Price includes tip",
            checked = entry.includesTip,
            onCheckedChange = { onChange(entry.copy(includesTip = it)) }
        )
        if (entry.includesTip) {
            NumberField(
                label = "Tip",
                value = entry.tipPercentage,
                suffixText = "%",
                onValueChange = { onChange(entry.copy(tipPercentage = it)) }
            )
        }
        SwitchRow(
            title = "Price includes tax",
            checked = entry.includesTax,
            onCheckedChange = { onChange(entry.copy(includesTax = it)) }
        )
        if (entry.includesTax) {
            NumberField(
                label = "Tax",
                value = entry.taxPercentage,
                suffixText = "%",
                onValueChange = { onChange(entry.copy(taxPercentage = it)) }
            )
        }
    }
}

/** What one beer really costs out of pocket, including any tip and tax the club adds. */
private fun perVisitHelper(entry: MugClubEntry, currencyCode: String): String {
    val perVisit = ROIEngine.computeSummary(entry).perVisitOutOfPocket.asMoney(currencyCode)
    val suffix = if (entry.includesTip || entry.includesTax) " with tip and tax" else ""
    return "Costs $perVisit a visit$suffix."
}

/** Perks the club offers. The full editor also shows merch fields; the calculator keeps it short. */
@Composable
fun PerkFields(
    entry: MugClubEntry,
    currencyCode: String,
    full: Boolean,
    onChange: (MugClubEntry) -> Unit
) {
    val symbol = currencySymbol(currencyCode)
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        SwitchRow(
            title = "\$1 off each visit",
            subtitle = "Taken off every pour.",
            checked = entry.oneDollarOffVisit,
            onCheckedChange = { onChange(entry.copy(oneDollarOffVisit = it)) }
        )
        SwitchRow(
            title = "Birthday beer",
            subtitle = "Valued at one full visit.",
            checked = entry.birthdayBeer,
            onCheckedChange = { onChange(entry.copy(birthdayBeer = it)) }
        )
        CountStepper(
            label = "Free drink every",
            value = entry.loyaltyFreeDrinkInterval,
            min = 0,
            max = 365,
            caption = if (entry.loyaltyFreeDrinkInterval == 0) {
                "No loyalty program"
            } else {
                "One free drink per ${entry.loyaltyFreeDrinkInterval} visits"
            },
            onChange = { onChange(entry.copy(loyaltyFreeDrinkInterval = it)) }
        )
        if (full) {
            SwitchRow(
                title = "Included merch",
                subtitle = "Counts the full annual merch spend as a perk.",
                checked = entry.includedMerch,
                onCheckedChange = { onChange(entry.copy(includedMerch = it)) }
            )
            NumberField(
                label = "Annual merch spend",
                value = entry.annualMerchSpend ?: 0.0,
                prefixText = symbol,
                onValueChange = { onChange(entry.copy(annualMerchSpend = it)) }
            )
            NumberField(
                label = "Merch discount",
                value = entry.merchDiscountPercentage,
                suffixText = "%",
                onValueChange = { onChange(entry.copy(merchDiscountPercentage = it)) }
            )
        }
        NumberField(
            label = "Extra pour per visit",
            value = entry.extraOunces,
            suffixText = entry.unit,
            helperText = "A bigger pour included in the club.",
            onValueChange = { onChange(entry.copy(extraOunces = it)) }
        )
        UnitSegments(
            selected = entry.unit,
            onSelect = { onChange(entry.copy(unit = it)) }
        )
    }
}

/** One-line summary of the perks a club has, for collapsed sections. */
fun perksSummary(entry: MugClubEntry): String {
    val active = buildList {
        if (entry.oneDollarOffVisit) add("\$1 off")
        if (entry.birthdayBeer) add("birthday beer")
        if (entry.loyaltyFreeDrinkInterval > 0) add("free drink every ${entry.loyaltyFreeDrinkInterval}")
        if (entry.extraOunces > 0) add("extra ${formatDecimalInput(entry.extraOunces)} ${entry.unit}")
        if (entry.includedMerch || entry.merchDiscountPercentage > 0) add("merch")
    }
    return if (active.isEmpty()) "None added" else active.joinToString(" · ")
}
