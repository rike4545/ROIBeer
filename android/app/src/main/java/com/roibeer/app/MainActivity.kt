package com.roibeer.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.List
import androidx.compose.material3.Button
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import kotlinx.coroutines.launch

private enum class MainTab(val label: String) {
    Calculator("Calculator"),
    Saved("Saved")
}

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
private fun ROIBeerApp(vm: ROIBeerViewModel = viewModel()) {
    val navController = rememberNavController()
    val state by vm.state.collectAsState()
    var tab by rememberSaveable { mutableStateOf(MainTab.Calculator) }
    val scope = rememberCoroutineScope()
    val snackbar = remember { SnackbarHostState() }
    val currency = state.settings.effectiveCurrencyCode

    NavHost(navController = navController, startDestination = "home") {
        composable("home") {
            Scaffold(
                bottomBar = {
                    NavigationBar {
                        NavigationBarItem(
                            selected = tab == MainTab.Calculator,
                            onClick = { tab = MainTab.Calculator },
                            icon = {
                                Icon(
                                    painter = painterResource(R.drawable.ic_calculator),
                                    contentDescription = null
                                )
                            },
                            label = { Text(MainTab.Calculator.label) }
                        )
                        NavigationBarItem(
                            selected = tab == MainTab.Saved,
                            onClick = { tab = MainTab.Saved },
                            icon = { Icon(Icons.AutoMirrored.Filled.List, contentDescription = null) },
                            label = { Text(MainTab.Saved.label) }
                        )
                    }
                }
            ) { padding ->
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .safeDrawingPadding()
                ) {
                    when (tab) {
                        MainTab.Calculator -> CalculatorScreen(
                            entry = state.currentEntry,
                            currencyCode = currency,
                            snackbarHostState = snackbar,
                            onChange = { next -> vm.updateCurrent { next } },
                            onShowMath = { navController.navigate("breakdown/current") },
                            onSave = {
                                vm.saveCurrentAsNew()
                                scope.launch { snackbar.showSnackbar("Saved to your list.") }
                            },
                            onOpenSettings = { navController.navigate("settings") }
                        )
                        MainTab.Saved -> SavedScreen(
                            entries = state.savedEntries,
                            currencyCode = currency,
                            onOpen = { navController.navigate("breakdown/${it.id}") },
                            onDuplicate = vm::duplicateEntry,
                            onDelete = vm::deleteEntry,
                            onClearAll = vm::clearAllEntries,
                            onAddSample = vm::addSampleEntry
                        )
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
            val source = if (isCurrent) state.currentEntry else state.savedEntries.firstOrNull { it.id == entryId }
            if (source == null) {
                MissingClubScreen(onBack = { navController.popBackStack() })
            } else {
                BreakdownRoute(
                    vm = vm,
                    initial = source,
                    isCurrent = isCurrent,
                    currencyCode = currency,
                    snackbar = snackbar,
                    onBack = { navController.popBackStack() }
                )
            }
        }

        composable("settings") {
            SettingsScreen(
                settings = state.settings,
                onBack = { navController.popBackStack() },
                onUpdate = vm::updateSettings,
                onPickRegion = vm::applyRegionProfile,
                onApplyDefaults = vm::applyDefaultsToCurrentEntry,
                onAddSample = vm::addSampleEntry,
                onClearAll = vm::clearAllEntries
            )
        }
    }
}

/**
 * Holds the breakdown screen's edit state. Edits stay local until "Done", then go back to the
 * calculator (for the current entry) or to the saved list.
 */
@Composable
private fun BreakdownRoute(
    vm: ROIBeerViewModel,
    initial: MugClubEntry,
    isCurrent: Boolean,
    currencyCode: String,
    snackbar: SnackbarHostState,
    onBack: () -> Unit
) {
    // Plain remember: MugClubEntry is not Parcelable, so rememberSaveable would crash on process restore.
    var entry by remember(initial.id) { mutableStateOf(initial) }
    var editMode by rememberSaveable { mutableStateOf(false) }
    val scope = rememberCoroutineScope()

    BreakdownScreen(
        entry = entry,
        currencyCode = currencyCode,
        editMode = editMode,
        snackbarHostState = snackbar,
        onChange = { entry = it },
        onToggleEdit = {
            if (editMode) {
                val finished = vm.computedEntry(entry)
                entry = finished
                if (isCurrent) vm.updateCurrent { finished } else vm.replace(finished)
            }
            editMode = !editMode
        },
        onSaveCopy = {
            vm.saveEntryCopy(entry)
            scope.launch { snackbar.showSnackbar("Saved to your list.") }
        },
        onBack = onBack
    )
}

@Composable
private fun MissingClubScreen(onBack: () -> Unit) {
    Scaffold { padding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .safeDrawingPadding(),
        ) {
            Column(
                modifier = Modifier.fillMaxSize().padding(24.dp),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text("That club is no longer saved.", textAlign = TextAlign.Center)
                Button(onClick = onBack) { Text("Back") }
            }
        }
    }
}
