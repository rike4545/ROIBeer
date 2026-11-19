package com.roibeer.app

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

private val LightScheme = lightColorScheme(
    primary = Color(0xFFB45309),
    onPrimary = Color.White,
    primaryContainer = Color(0xFFFDE9C4),
    onPrimaryContainer = Color(0xFF3D2300),
    secondary = Color(0xFF7C5A2A),
    onSecondary = Color.White,
    secondaryContainer = Color(0xFFF3E3CC),
    onSecondaryContainer = Color(0xFF2B1A00),
    background = Color(0xFFFBF8F3),
    onBackground = Color(0xFF1F1B16),
    surface = Color.White,
    onSurface = Color(0xFF1F1B16),
    surfaceVariant = Color(0xFFF2EEE7),
    onSurfaceVariant = Color(0xFF4F463B),
    outline = Color(0xFF8C8172),
    outlineVariant = Color(0xFFE2DACD),
    error = Color(0xFFB3261E),
    onError = Color.White,
)

private val DarkScheme = darkColorScheme(
    primary = Color(0xFFF5B94A),
    onPrimary = Color(0xFF3D2300),
    primaryContainer = Color(0xFF5C3A00),
    onPrimaryContainer = Color(0xFFFDE9C4),
    secondary = Color(0xFFD8C3A0),
    onSecondary = Color(0xFF3B2C14),
    secondaryContainer = Color(0xFF3F3121),
    onSecondaryContainer = Color(0xFFF3E3CC),
    background = Color(0xFF121110),
    onBackground = Color(0xFFEDE6DA),
    surface = Color(0xFF1C1B19),
    onSurface = Color(0xFFEDE6DA),
    surfaceVariant = Color(0xFF2A2723),
    onSurfaceVariant = Color(0xFFCFC5B6),
    outline = Color(0xFF998F80),
    outlineVariant = Color(0xFF4A4439),
    error = Color(0xFFFFB4AB),
    onError = Color(0xFF601410),
)

private val AppShapes = Shapes(
    extraSmall = RoundedCornerShape(8.dp),
    small = RoundedCornerShape(12.dp),
    medium = RoundedCornerShape(16.dp),
    large = RoundedCornerShape(20.dp),
    extraLarge = RoundedCornerShape(28.dp),
)

@Composable
fun ROIBeerTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = if (isSystemInDarkTheme()) DarkScheme else LightScheme,
        shapes = AppShapes,
        content = content
    )
}

/** Colors for a worth-it or not-worth-it verdict, tuned for both light and dark themes. */
data class VerdictColors(val accent: Color, val container: Color, val onContainer: Color)

@Composable
fun verdictColors(worthIt: Boolean): VerdictColors {
    val dark = isSystemInDarkTheme()
    return when {
        worthIt && dark -> VerdictColors(Color(0xFF7EE0A0), Color(0xFF123D25), Color(0xFFC8F3D6))
        worthIt -> VerdictColors(Color(0xFF13723A), Color(0xFFDCF2E2), Color(0xFF0C3B1D))
        dark -> VerdictColors(Color(0xFFFFB4AB), Color(0xFF5A1A14), Color(0xFFFFDAD6))
        else -> VerdictColors(Color(0xFFB3261E), Color(0xFFFBE1DE), Color(0xFF600F09))
    }
}
