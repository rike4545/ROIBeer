package com.roibeer.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.AssistChip
import androidx.compose.material3.BottomAppBar
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import kotlinx.coroutines.launch
import java.util.Currency

private val Gold = Color(0xFFE8BA40)
private val Amber = Color(0xFFF6CC5E)
private val Ink = Color(0xFF151518)
private val Mist = Color(0xFFF3F5F7)

private enum class SavedFilter { All, WorthIt, NeedsVisits }
private enum class SavedSort { BestNet, BreakEven, Name }

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            ROIBeerTheme {
                ROIBeerApp()
            }
        }
    }
}

@Composable
private fun ROIBeerTheme(content: @Composable () -> Unit) {
    val dark = androidx.compose.foundation.isSystemInDarkTheme()
    val colors = if (dark) {
        androidx.compose.material3.darkColorScheme(
            primary = Gold,
            onPrimary = Ink,
            secondary = Amber,
            background = Color(0xFF101012),
            surface = Color(0xFF202024),
            surfaceVariant = Color(0xFF2E3036),
            outline = Color(0xFF5D6169)
        )
    } else {
        androidx.compose.material3.lightColorScheme(
            primary = Gold,
            onPrimary = Ink,
            secondary = Amber,
            background = Color.White,
            surface = Mist,
            surfaceVariant = Color(0xFFE7EAEE),
            outline = Color(0xFFD3D7DE)
        )
    }

    MaterialTheme(
        colorScheme = colors,
        typography = MaterialTheme.typography,
        content = content
    )
}

@Composable
private fun ROIBeerApp(vm: ROIBeerViewModel = viewModel()) {
    val navController = rememberNavController()
    val state by vm.state.collectAsState()
    var tab by rememberSaveable { mutableStateOf("calculator") }

    NavHost(navController = navController, startDestination = "home") {
        composable("home") {
            Scaffold(
                bottomBar = {
                    NavigationBar {
                        NavigationBarItem(
                            selected = tab == "calculator",
                            onClick = { tab = "calculator" },
                            icon = { Text("ƒ", fontWeight = FontWeight.Bold) },
                            label = { Text("Calculator") }
                        )
                        NavigationBarItem(
                            selected = tab == "saved",
                            onClick = { tab = "saved" },
                            icon = { Text("▤") },
                            label = { Text("Saved") }
                        )
                    }
                }
            ) { padding ->
                AppBackground(Modifier.padding(padding)) {
                    if (tab == "calculator") {
                        CalculatorScreen(vm, state, onSettings = { navController.navigate("settings") }, onBreakdown = {
                            navController.navigate("breakdown/current")
                        })
                    } else {
                        SavedClubsScreen(vm, state, onOpen = { navController.navigate("breakdown/${it.id}") })
                    }
                }
            }
        }
        composable(
            route = "breakdown/{entryId}",
            arguments = listOf(navArgument("entryId") { type = NavType.StringType })
        ) { backStack ->
            val entryId = backStack.arguments?.getString("entryId")
            val isCurrent = entryId == "current"
            val entry = if (isCurrent) state.currentEntry else state.savedEntries.firstOrNull { it.id == entryId }
            if (entry == null) {
                MissingScreen(onBack = { navController.popBackStack() })
            } else {
                BreakdownScreen(
                    vm = vm,
                    initialEntry = entry,
                    isCurrent = isCurrent,
                    onBack = { navController.popBackStack() }
                )
            }
        }
        composable("settings") {
            SettingsScreen(vm, state, onBack = { navController.popBackStack() })
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun CalculatorScreen(
    vm: ROIBeerViewModel,
    state: ROIBeerState,
    onSettings: () -> Unit,
    onBreakdown: () -> Unit
) {
    val summary = vm.summary()
    val scope = rememberCoroutineScope()
    val snackbarHostState = remember { SnackbarHostState() }

    Scaffold(
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text("Calculator") },
                actions = { TextButton(onClick = onSettings) { Text("Settings") } },
                colors = TopAppBarDefaults.centerAlignedTopAppBarColors(containerColor = Color.Transparent)
            )
        },
        containerColor = Color.Transparent
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .safeDrawingPadding(),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            item {
                AppCard {
                    Text("Quick check", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
                    Text("Three numbers, one answer.", color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Spacer(Modifier.height(8.dp))
                    TextEntryField("Club name", state.currentEntry.name) {
                        vm.updateCurrent { e -> e.copy(name = it) }
                    }
                    MoneyEntryField("Membership price", state.currentEntry.membershipPrice) {
                        vm.updateCurrent { e -> e.copy(membershipPrice = it) }
                    }
                    MoneyEntryField("Beer price", state.currentEntry.beerPrice) {
                        vm.updateCurrent { e -> e.copy(beerPrice = it) }
                    }
                    PresetRow(listOf(60.0, 120.0, 200.0), state.settings.effectiveCurrencyCode) {
                        vm.updateCurrent { e -> e.copy(membershipPrice = it) }
                    }
                    VisitStepper(state.currentEntry.numberOfVisits) { visits ->
                        vm.updateCurrent { e -> e.copy(numberOfVisits = visits, annualBeerConsumption = maxOf(e.annualBeerConsumption, visits)) }
                    }
                    SwitchRow(
                        title = "Price includes tip and tax",
                        checked = state.currentEntry.includesTip || state.currentEntry.includesTax,
                        onCheckedChange = {
                            vm.updateCurrent { e -> e.copy(includesTip = it, includesTax = it) }
                        }
                    )
                    PerkFields(state.currentEntry, vm::updateCurrent, compact = true)
                }
            }

            item {
                AppCard {
                    Text(if (summary.netValue >= 0) "Worth it" else "Skip it", color = if (summary.netValue >= 0) Color(0xFF167C35) else Color(0xFFB3261E), style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
                    Text(summaryLine(summary, state.settings.effectiveCurrencyCode), color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        MetricPill("Net", summary.netValue.asMoney(state.settings.effectiveCurrencyCode), if (summary.netValue >= 0) Color(0xFF167C35) else Color(0xFFB3261E), Modifier.weight(1f))
                        MetricPill("Break-even", "${summary.neededVisits} visits", Gold, Modifier.weight(1f))
                    }
                    Button(onClick = onBreakdown, modifier = Modifier.fillMaxWidth()) {
                        Text("Show the math")
                    }
                }
            }

            item {
                OutlinedButton(
                    onClick = {
                        vm.saveCurrentAsNew()
                        scope.launch { snackbarHostState.showSnackbar("Saved to your list.") }
                    },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Save entry")
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun SavedClubsScreen(vm: ROIBeerViewModel, state: ROIBeerState, onOpen: (MugClubEntry) -> Unit) {
    var search by rememberSaveable { mutableStateOf("") }
    var confirmClear by rememberSaveable { mutableStateOf(false) }
    var filter by rememberSaveable { mutableStateOf(SavedFilter.All) }
    var sort by rememberSaveable { mutableStateOf(SavedSort.BestNet) }
    val filtered = remember(search, filter, sort, state.savedEntries, state.settings.effectiveCurrencyCode) {
        state.savedEntries
            .asSequence()
            .filter { search.isBlank() || it.name.contains(search, ignoreCase = true) }
            .filter {
                val summary = vm.summary(it)
                when (filter) {
                    SavedFilter.All -> true
                    SavedFilter.WorthIt -> summary.netValue >= 0.0
                    SavedFilter.NeedsVisits -> summary.netValue < 0.0
                }
            }
            .sortedWith(
                when (sort) {
                    SavedSort.BestNet -> compareByDescending<MugClubEntry> { vm.summary(it).netValue }
                    SavedSort.BreakEven -> compareBy<MugClubEntry> { vm.summary(it).neededVisits }
                    SavedSort.Name -> compareBy(String.CASE_INSENSITIVE_ORDER) { it.name.ifBlank { "Untitled club" } }
                }
            )
            .toList()
    }
    val summaries = state.savedEntries.map { vm.summary(it) }
    val good = summaries.count { it.netValue >= 0.0 }
    val average = if (summaries.isEmpty()) 0.0 else summaries.sumOf { it.netValue } / summaries.size
    val strongest = state.savedEntries.maxByOrNull { vm.summary(it).netValue }

    Scaffold(
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text("Saved") },
                actions = {
                    if (state.savedEntries.isNotEmpty()) {
                        TextButton(onClick = { confirmClear = true }) { Text("Clear") }
                    }
                },
                colors = TopAppBarDefaults.centerAlignedTopAppBarColors(containerColor = Color.Transparent)
            )
        },
        containerColor = Color.Transparent
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .safeDrawingPadding(),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            item {
                AppCard {
                    Text("Saved clubs", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
                    Text(
                        if (state.savedEntries.isEmpty()) "Save a few clubs so you can compare them later."
                        else "${state.savedEntries.size} saved, $good worth keeping, average net ${average.asMoney(state.settings.effectiveCurrencyCode)}.",
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    strongest?.let {
                        Text("Best bet: ${it.name.ifBlank { "Untitled club" }}", fontWeight = FontWeight.SemiBold, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    TextEntryField("Search", search) { search = it }
                    SavedControls(filter = filter, sort = sort, onFilter = { filter = it }, onSort = { sort = it })
                }
            }

            if (filtered.isEmpty()) {
                item {
                    AppCard(horizontal = Alignment.CenterHorizontally) {
                        Text("No saved clubs", style = MaterialTheme.typography.titleLarge, textAlign = TextAlign.Center)
                        Button(onClick = vm::addSampleEntry) { Text("Add sample") }
                    }
                }
            } else {
                items(filtered, key = { it.id }) { entry ->
                    val computed = vm.computedEntry(entry)
                    val summary = vm.summary(computed)
                    SavedEntryCard(
                        entry = computed,
                        summary = summary,
                        currencyCode = state.settings.effectiveCurrencyCode,
                        onOpen = { onOpen(entry) },
                        onDuplicate = { vm.duplicateEntry(entry) },
                        onDelete = { vm.deleteEntry(entry) }
                    )
                }
            }
        }
    }

    if (confirmClear) {
        AlertDialog(
            onDismissRequest = { confirmClear = false },
            title = { Text("Clear saved clubs?") },
            text = { Text("This removes every saved comparison from this device.") },
            confirmButton = {
                TextButton(onClick = {
                    vm.clearAllEntries()
                    confirmClear = false
                }) { Text("Clear") }
            },
            dismissButton = { TextButton(onClick = { confirmClear = false }) { Text("Cancel") } }
        )
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun SavedControls(
    filter: SavedFilter,
    sort: SavedSort,
    onFilter: (SavedFilter) -> Unit,
    onSort: (SavedSort) -> Unit
) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text("Show", color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.SemiBold)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(selected = filter == SavedFilter.All, onClick = { onFilter(SavedFilter.All) }, label = { Text("All") })
            FilterChip(selected = filter == SavedFilter.WorthIt, onClick = { onFilter(SavedFilter.WorthIt) }, label = { Text("Worth it") })
            FilterChip(selected = filter == SavedFilter.NeedsVisits, onClick = { onFilter(SavedFilter.NeedsVisits) }, label = { Text("Needs visits") })
        }

        Text("Sort", color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.SemiBold)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(selected = sort == SavedSort.BestNet, onClick = { onSort(SavedSort.BestNet) }, label = { Text("Best net") })
            FilterChip(selected = sort == SavedSort.BreakEven, onClick = { onSort(SavedSort.BreakEven) }, label = { Text("Break-even") })
            FilterChip(selected = sort == SavedSort.Name, onClick = { onSort(SavedSort.Name) }, label = { Text("Name") })
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun BreakdownScreen(
    vm: ROIBeerViewModel,
    initialEntry: MugClubEntry,
    isCurrent: Boolean,
    onBack: () -> Unit
) {
    // Plain remember: MugClubEntry is not Parcelable, so rememberSaveable would crash on process restore.
    var entry by remember(initialEntry.id) { mutableStateOf(initialEntry) }
    val state by vm.state.collectAsState()
    val summary = vm.summary(entry)
    var editMode by rememberSaveable { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val snackbarHostState = remember { SnackbarHostState() }

    Scaffold(
        snackbarHost = { SnackbarHost(snackbarHostState) },
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text(if (editMode) "Edit" else entry.name.ifBlank { "Untitled club" }) },
                navigationIcon = { TextButton(onClick = onBack) { Text("Back") } },
                actions = {
                    TextButton(onClick = {
                        if (editMode) {
                            val finished = vm.computedEntry(entry)
                            entry = finished
                            if (isCurrent) vm.updateCurrent { finished } else vm.replace(finished)
                        }
                        editMode = !editMode
                    }) { Text(if (editMode) "Done" else "Edit") }
                },
                colors = TopAppBarDefaults.centerAlignedTopAppBarColors(containerColor = Color.Transparent)
            )
        },
        bottomBar = {
            BottomAppBar(containerColor = MaterialTheme.colorScheme.surface) {
                Button(
                    onClick = {
                        vm.saveEntryCopy(entry)
                        scope.launch { snackbarHostState.showSnackbar("Saved to your list.") }
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp)
                ) { Text("Save entry") }
            }
        },
        containerColor = Color.Transparent
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .safeDrawingPadding(),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            if (editMode) {
                item {
                    AppCard {
                        EntryEditor(entry = entry, currencyCode = state.settings.effectiveCurrencyCode) { entry = it }
                    }
                }
            } else {
                item {
                    AppCard {
                        Text(if (summary.netValue >= 0) "Worth it" else "Skip it", color = if (summary.netValue >= 0) Color(0xFF167C35) else Color(0xFFB3261E), style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
                        Text(
                            if (summary.netValue >= 0) "This membership comes out ahead by ${summary.netValue.asMoney(state.settings.effectiveCurrencyCode)}."
                            else "You would need about ${summary.neededVisits} visits to break even.",
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                item {
                    AppCard {
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            MetricPill("Net value", summary.netValue.asMoney(state.settings.effectiveCurrencyCode), if (summary.netValue >= 0) Color(0xFF167C35) else Color(0xFFB3261E), Modifier.weight(1f))
                            MetricPill("Break-even", "${summary.neededVisits}", Gold, Modifier.weight(1f))
                        }
                        Text("Planned visits: ${summary.realizedVisits}", color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
                item {
                    AppCard {
                        Text("What matters", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                        DetailRow("Per visit", summary.perVisitOutOfPocket.asMoney(state.settings.effectiveCurrencyCode))
                        DetailRow("Perks", summary.perksValue.asMoney(state.settings.effectiveCurrencyCode))
                        DetailRow("Spend without membership", summary.spendWithoutMembership.asMoney(state.settings.effectiveCurrencyCode))
                        DetailRow("Membership fee", entry.membershipPrice.asMoney(state.settings.effectiveCurrencyCode))
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun SettingsScreen(vm: ROIBeerViewModel, state: ROIBeerState, onBack: () -> Unit) {
    var confirmClear by rememberSaveable { mutableStateOf(false) }
    var showProfiles by rememberSaveable { mutableStateOf(false) }
    val settings = state.settings
    val selectedProfile = SettingsStore.profile(settings.regionProfileID)

    Scaffold(
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text("Settings") },
                navigationIcon = { TextButton(onClick = onBack) { Text("Back") } },
                colors = TopAppBarDefaults.centerAlignedTopAppBarColors(containerColor = Color.Transparent)
            )
        },
        containerColor = Color.Transparent
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .safeDrawingPadding()
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            AppCard {
                Text("Current defaults", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Text("Profile: ${selectedProfile.name}", color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text("Currency: ${settings.effectiveCurrencyCode} · Unit: ${settings.defaultUnit}", color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text("Tip ${settings.defaultTip.percentLabel()} · Tax ${settings.defaultTax.percentLabel()}", color = MaterialTheme.colorScheme.onSurfaceVariant)
            }

            AppCard {
                Text("Preferences", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                OutlinedButton(onClick = { showProfiles = true }, modifier = Modifier.fillMaxWidth()) {
                    Text(selectedProfile.name)
                }
                SwitchRow("Use device currency", settings.useDeviceCurrency) {
                    vm.updateSettings { s -> s.copy(useDeviceCurrency = it) }
                }
                CurrencyCodeField(settings.currencyCode, enabled = !settings.useDeviceCurrency) {
                    vm.updateSettings { s -> s.copy(currencyCode = it) }
                }
                UnitPicker(settings.defaultUnit) {
                    vm.updateSettings { s -> s.copy(defaultUnit = it) }
                }
            }

            AppCard {
                Text("Defaults", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                SwitchRow("Includes tip", settings.defaultIncludesTip) {
                    vm.updateSettings { s -> s.copy(defaultIncludesTip = it) }
                }
                PercentSlider("Default tip", settings.defaultTip, 0f..30f) {
                    vm.updateSettings { s -> s.copy(defaultTip = it) }
                }
                SwitchRow("Includes tax", settings.defaultIncludesTax) {
                    vm.updateSettings { s -> s.copy(defaultIncludesTax = it) }
                }
                PercentSlider("Default tax", settings.defaultTax, 0f..15f) {
                    vm.updateSettings { s -> s.copy(defaultTax = it) }
                }
                Button(onClick = vm::applyDefaultsToCurrentEntry, modifier = Modifier.fillMaxWidth()) {
                    Text("Apply defaults")
                }
            }

            AppCard {
                Text("Data", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                OutlinedButton(onClick = vm::addSampleEntry, modifier = Modifier.fillMaxWidth()) { Text("Add sample") }
                TextButton(onClick = { confirmClear = true }, modifier = Modifier.fillMaxWidth()) { Text("Clear saved") }
            }
        }
    }

    if (showProfiles) {
        RegionProfileDialog(
            selectedId = settings.regionProfileID,
            onDismiss = { showProfiles = false },
            onPick = {
                vm.applyRegionProfile(it)
                showProfiles = false
            }
        )
    }

    if (confirmClear) {
        AlertDialog(
            onDismissRequest = { confirmClear = false },
            title = { Text("Clear saved clubs?") },
            text = { Text("This removes every saved comparison from this device.") },
            confirmButton = {
                TextButton(onClick = {
                    vm.clearAllEntries()
                    confirmClear = false
                }) { Text("Clear") }
            },
            dismissButton = { TextButton(onClick = { confirmClear = false }) { Text("Cancel") } }
        )
    }
}

@Composable
private fun MissingScreen(onBack: () -> Unit) {
    AppBackground {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .safeDrawingPadding()
                .padding(24.dp),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text("That club is no longer saved.", textAlign = TextAlign.Center)
            Button(onClick = onBack) { Text("Back") }
        }
    }
}

@Composable
private fun EntryEditor(entry: MugClubEntry, currencyCode: String, onChange: (MugClubEntry) -> Unit) {
    TextEntryField("Club name", entry.name) { onChange(entry.copy(name = it)) }
    MoneyEntryField("Membership price", entry.membershipPrice) { onChange(entry.copy(membershipPrice = it)) }
    MoneyEntryField("Beer price", entry.beerPrice) { onChange(entry.copy(beerPrice = it)) }
    IntStepper("Visits planned", entry.numberOfVisits, 0, 365) {
        onChange(entry.copy(numberOfVisits = it, annualBeerConsumption = maxOf(entry.annualBeerConsumption, it)))
    }
    IntStepper("Beers per year", entry.annualBeerConsumption, 0, 10000) {
        onChange(entry.copy(annualBeerConsumption = it))
    }
    SwitchRow("Includes tip", entry.includesTip) { onChange(entry.copy(includesTip = it)) }
    NumberEntryField("Tip percent", entry.tipPercentage) { onChange(entry.copy(tipPercentage = it)) }
    SwitchRow("Includes tax", entry.includesTax) { onChange(entry.copy(includesTax = it)) }
    NumberEntryField("Tax percent", entry.taxPercentage) { onChange(entry.copy(taxPercentage = it)) }
    PresetRow(listOf(60.0, 120.0, 200.0, 300.0), currencyCode) { onChange(entry.copy(membershipPrice = it)) }
    PerkFields(entry, { transform -> onChange(transform(entry)) }, compact = false)
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun PerkFields(entry: MugClubEntry, update: ((MugClubEntry) -> MugClubEntry) -> Unit, compact: Boolean) {
    var expanded by rememberSaveable { mutableStateOf(!compact) }
    OutlinedButton(onClick = { expanded = !expanded }, modifier = Modifier.fillMaxWidth()) {
        Text(if (expanded) "Hide extras" else "Add club perks")
    }
    if (!expanded) return

    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        SwitchRow("Save $1 each visit", entry.oneDollarOffVisit) { update { e -> e.copy(oneDollarOffVisit = it) } }
        SwitchRow("Birthday beer", entry.birthdayBeer) { update { e -> e.copy(birthdayBeer = it) } }
        if (!compact) {
            SwitchRow("Included merch", entry.includedMerch) { update { e -> e.copy(includedMerch = it) } }
        }
        IntStepper("Free drink every", entry.loyaltyFreeDrinkInterval, 0, 365) { update { e -> e.copy(loyaltyFreeDrinkInterval = it) } }
        if (!compact) {
            MoneyEntryField("Annual merch spend", entry.annualMerchSpend ?: 0.0) { update { e -> e.copy(annualMerchSpend = it) } }
            NumberEntryField("Merch discount percent", entry.merchDiscountPercentage) { update { e -> e.copy(merchDiscountPercentage = it) } }
        }
        NumberEntryField("Extra ounces", entry.extraOunces) { update { e -> e.copy(extraOunces = it) } }
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(selected = entry.unit == "oz", onClick = { update { e -> e.copy(unit = "oz") } }, label = { Text("oz") })
            FilterChip(selected = entry.unit == "ml", onClick = { update { e -> e.copy(unit = "ml") } }, label = { Text("ml") })
        }
    }
}

@Composable
private fun SavedEntryCard(
    entry: MugClubEntry,
    summary: ROISummary,
    currencyCode: String,
    onOpen: () -> Unit,
    onDuplicate: () -> Unit,
    onDelete: () -> Unit
) {
    AppCard(modifier = Modifier.clickable(onClick = onOpen)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text(entry.name.ifBlank { "Untitled club" }, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Text(if (summary.netValue >= 0) "Worth it" else "Skip it", color = if (summary.netValue >= 0) Color(0xFF167C35) else Color(0xFFB3261E), fontWeight = FontWeight.SemiBold)
                Text("${summary.realizedVisits} visits · ${summary.netValue.asMoney(currencyCode)}", color = MaterialTheme.colorScheme.onSurfaceVariant)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AssistChip(onClick = onDuplicate, label = { Text("Duplicate") })
                    AssistChip(onClick = onDelete, label = { Text("Delete") })
                }
            }
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(14.dp))
                    .background(MaterialTheme.colorScheme.surfaceVariant)
                    .padding(horizontal = 14.dp, vertical = 10.dp)
            ) {
                Text("${summary.neededVisits}", fontWeight = FontWeight.Bold, fontSize = 20.sp)
            }
        }
    }
}

@Composable
private fun AppBackground(modifier: Modifier = Modifier, content: @Composable () -> Unit) {
    val dark = androidx.compose.foundation.isSystemInDarkTheme()
    val gradient = if (dark) {
        listOf(Color(0xFF15120A), MaterialTheme.colorScheme.background, Color(0xFF221B08))
    } else {
        listOf(Color(0xFFFFF7DB), Color.White, Color(0xFFFFF0B9))
    }
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(
                Brush.verticalGradient(gradient)
            )
    ) {
        content()
    }
}

@Composable
private fun AppCard(
    modifier: Modifier = Modifier,
    horizontal: Alignment.Horizontal = Alignment.Start,
    content: @Composable ColumnScope.() -> Unit
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface.copy(alpha = 0.92f)),
        elevation = CardDefaults.cardElevation(defaultElevation = 3.dp)
    ) {
        Column(
            modifier = Modifier.padding(18.dp),
            horizontalAlignment = horizontal,
            verticalArrangement = Arrangement.spacedBy(12.dp),
            content = content
        )
    }
}

@Composable
private fun MetricPill(title: String, value: String, accent: Color, modifier: Modifier = Modifier) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surface,
        tonalElevation = 1.dp,
        border = androidx.compose.foundation.BorderStroke(1.dp, accent.copy(alpha = 0.35f))
    ) {
        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Text(title, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(value, fontWeight = FontWeight.Bold, maxLines = 1)
        }
    }
}

@Composable
private fun DetailRow(title: String, value: String) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(title, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.weight(1f))
        Text(value, fontWeight = FontWeight.SemiBold)
    }
    HorizontalDivider()
}

@Composable
private fun TextEntryField(label: String, value: String, enabled: Boolean = true, onValueChange: (String) -> Unit) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        label = { Text(label) },
        enabled = enabled,
        singleLine = true,
        modifier = Modifier.fillMaxWidth()
    )
}

@Composable
private fun MoneyEntryField(label: String, value: Double, onValueChange: (Double) -> Unit) {
    NumberEntryField(label, value, KeyboardType.Decimal, onValueChange)
}

@Composable
private fun NumberEntryField(
    label: String,
    value: Double,
    keyboardType: KeyboardType = KeyboardType.Decimal,
    onValueChange: (Double) -> Unit
) {
    var text by rememberSaveable { mutableStateOf(formatDecimalInput(value)) }
    // Re-sync only when the stored value really changed from outside (a preset chip, a reset).
    // Keying the state on the value cleared the field whenever the user typed a leading "0".
    LaunchedEffect(value) {
        if (parseDecimalInput(text) != value && !(value == 0.0 && text.isBlank())) {
            text = formatDecimalInput(value)
        }
    }
    val parsed = parseDecimalInput(text)
    OutlinedTextField(
        value = text,
        onValueChange = {
            val cleaned = it.filter { char -> char.isDigit() || char == '.' || char == ',' }.take(12)
            text = cleaned
            if (cleaned.isBlank()) {
                onValueChange(0.0)
            } else {
                parseDecimalInput(cleaned)?.let(onValueChange)
            }
        },
        label = { Text(label) },
        isError = text.isNotBlank() && parsed == null,
        keyboardOptions = KeyboardOptions(keyboardType = keyboardType),
        singleLine = true,
        modifier = Modifier.fillMaxWidth()
    )
}

@Composable
private fun CurrencyCodeField(value: String, enabled: Boolean, onValueChange: (String) -> Unit) {
    var text by rememberSaveable(value) { mutableStateOf(value) }
    val valid = isKnownCurrencyCode(text)
    OutlinedTextField(
        value = text,
        onValueChange = {
            val cleaned = it.filter { char -> char.isLetter() }.uppercase().take(3)
            text = cleaned
            if (isKnownCurrencyCode(cleaned)) {
                onValueChange(cleaned)
            }
        },
        label = { Text("Currency code") },
        supportingText = {
            if (enabled && text.length == 3 && !valid) {
                Text("Use a valid ISO currency code.")
            }
        },
        isError = enabled && text.length == 3 && !valid,
        enabled = enabled,
        singleLine = true,
        modifier = Modifier.fillMaxWidth()
    )
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun PresetRow(values: List<Double>, currencyCode: String, onPick: (Double) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Text("Presets", color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.SemiBold)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            values.forEach { value ->
                AssistChip(onClick = { onPick(value) }, label = { Text(value.asPresetMoney(currencyCode)) })
            }
        }
    }
}

@Composable
private fun VisitStepper(value: Int, onChange: (Int) -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("How many beers here in a year?", color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.weight(1f))
            Text("$value", fontWeight = FontWeight.Bold, fontSize = 20.sp)
        }
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            RoundButton("−", "Fewer beers a year") { onChange((value - 1).coerceAtLeast(0)) }
            Text(
                "$value",
                modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(18.dp))
                    .background(MaterialTheme.colorScheme.surfaceVariant)
                    .padding(vertical = 14.dp),
                textAlign = TextAlign.Center,
                fontWeight = FontWeight.Bold,
                fontSize = 34.sp
            )
            RoundButton("+", "More beers a year") { onChange((value + 1).coerceAtMost(365)) }
        }
        Text("${if (value < 12) "Less than 1" else "%.1f".format(value / 12.0)} a month", color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.SemiBold)
    }
}

@Composable
private fun IntStepper(label: String, value: Int, min: Int, max: Int, onChange: (Int) -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text("$label: $value", modifier = Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurfaceVariant)
        RoundButton("−", "Decrease $label") { onChange((value - 1).coerceAtLeast(min)) }
        Spacer(Modifier.width(8.dp))
        RoundButton("+", "Increase $label") { onChange((value + 1).coerceAtMost(max)) }
    }
}

@Composable
private fun RoundButton(text: String, description: String, onClick: () -> Unit) {
    Button(
        onClick = onClick,
        modifier = Modifier
            .size(38.dp)
            .semantics { contentDescription = description },
        shape = CircleShape,
        contentPadding = androidx.compose.foundation.layout.PaddingValues(0.dp)
    ) {
        Text(text, fontWeight = FontWeight.Bold)
    }
}

@Composable
private fun SwitchRow(title: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(title, modifier = Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurfaceVariant)
        Switch(checked = checked, onCheckedChange = onCheckedChange)
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun UnitPicker(value: String, onPick: (String) -> Unit) {
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        FilterChip(selected = value == "oz", onClick = { onPick("oz") }, label = { Text("oz") })
        FilterChip(selected = value == "ml", onClick = { onPick("ml") }, label = { Text("ml") })
    }
}

@Composable
private fun PercentSlider(label: String, value: Double, range: ClosedFloatingPointRange<Float>, onChange: (Double) -> Unit) {
    Column {
        Row {
            Text(label, modifier = Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(value.percentLabel(), color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Slider(
            value = value.toFloat(),
            onValueChange = { onChange(it.toDouble()) },
            valueRange = range,
            steps = 0
        )
    }
}

@Composable
private fun RegionProfileDialog(selectedId: String, onDismiss: () -> Unit, onPick: (RegionProfile) -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Region profile") },
        text = {
            Column(
                modifier = Modifier
                    .height(420.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                SettingsStore.regionProfileCountryOrder.forEach { country ->
                    Text(country, fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    SettingsStore.regionProfiles.filter { it.countryCode == country }.forEach { profile ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(12.dp))
                                .clickable { onPick(profile) }
                                .padding(10.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(profile.name, modifier = Modifier.weight(1f))
                            if (profile.id == selectedId) Text("✓", color = Gold, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Done") } }
    )
}

private fun summaryLine(summary: ROISummary, currencyCode: String): String {
    return if (summary.netValue >= 0) {
        "You clear ${summary.netValue.asMoney(currencyCode)} after about ${summary.realizedVisits} visits."
    } else {
        "You'd need about ${summary.neededVisits} visits to break even. Right now you're short."
    }
}

private fun isKnownCurrencyCode(code: String): Boolean {
    return code.length == 3 && runCatching { Currency.getInstance(code) }.isSuccess
}
