import SwiftUI

// MARK: - ABV

struct ABVToolView: View {
    @State private var og: Double = 1.050
    @State private var fg: Double = 1.010

    private var result: BrewingMath.ABVResult { BrewingMath.abv(og: og, fg: fg) }

    var body: some View {
        ToolScaffold(title: L("tool_abv", "ABV Calculator")) {
            AppCard(title: L("tools_input", "Readings")) {
                DecimalField(title: L("abv_og", "Original Gravity"), value: $og,
                             format: .number.precision(.fractionLength(3)))
                DecimalField(title: L("abv_fg", "Final Gravity"), value: $fg,
                             format: .number.precision(.fractionLength(3)))
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("abv_result", "ABV"), value: "\(fmt(result.abv, 2))%", accent: true)
                Divider()
                ResultRow(label: L("abv_simple", "ABV (simple ×131.25)"), value: "\(fmt(result.abvSimple, 2))%")
                ResultRow(label: L("abv_attenuation", "Apparent attenuation"), value: "\(fmt(result.attenuation, 1))%")
                ResultRow(label: L("abv_calories", "Calories / 12 oz"), value: "\(fmt(result.calories, 0)) kcal")
            }
            ToolNote(L("abv_note", "Advanced ABV uses a real-extract formula; the simple estimate multiplies the gravity drop by 131.25."))
        }
    }
}

// MARK: - Hydrometer temperature correction

struct HydrometerToolView: View {
    @State private var measured: Double = 1.050
    @State private var sampleTemp: Double = 100
    @State private var calibrationTemp: Double = 68
    @State private var useCelsius: Bool = false

    private func toF(_ t: Double) -> Double { useCelsius ? t * 9/5 + 32 : t }

    private var corrected: Double {
        BrewingMath.hydrometerCorrected(measuredSG: measured,
                                        sampleTempF: toF(sampleTemp),
                                        calibrationTempF: toF(calibrationTemp))
    }

    var body: some View {
        ToolScaffold(title: L("tool_hydrometer", "Hydrometer Temp Correction")) {
            AppCard(title: L("tools_input", "Readings")) {
                TempUnitPicker(useCelsius: $useCelsius)
                DecimalField(title: L("hydro_measured", "Measured gravity"), value: $measured,
                             format: .number.precision(.fractionLength(3)))
                DecimalField(title: L("hydro_sample", "Sample temperature"), value: $sampleTemp,
                             unit: useCelsius ? "°C" : "°F")
                DecimalField(title: L("hydro_calibration", "Calibration temperature"), value: $calibrationTemp,
                             unit: useCelsius ? "°C" : "°F")
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("hydro_corrected", "Corrected gravity"), value: fmt(corrected, 3), accent: true)
                ResultRow(label: L("hydro_delta", "Adjustment"),
                          value: String(format: "%+.3f", corrected - measured))
            }
            ToolNote(L("hydro_note", "Hydrometers are usually calibrated at 60–68 °F (15–20 °C). Warm samples read low; correction adds the difference back."))
        }
    }
}

// MARK: - Refractometer

struct RefractometerToolView: View {
    @State private var initialBrix: Double = 12
    @State private var currentBrix: Double = 6
    @State private var wcf: Double = 1.04

    private var result: BrewingMath.RefractometerResult {
        BrewingMath.refractometer(initialBrix: initialBrix, currentBrix: currentBrix, wcf: wcf)
    }

    var body: some View {
        ToolScaffold(title: L("tool_refractometer", "Refractometer Correction")) {
            AppCard(title: L("tools_input", "Readings")) {
                DecimalField(title: L("refr_initial", "Original Brix"), value: $initialBrix, unit: "°Bx",
                             format: .number.precision(.fractionLength(0...2)))
                DecimalField(title: L("refr_current", "Current Brix"), value: $currentBrix, unit: "°Bx",
                             format: .number.precision(.fractionLength(0...2)))
                DecimalField(title: L("refr_wcf", "Wort correction factor"), value: $wcf,
                             format: .number.precision(.fractionLength(2)))
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("refr_og", "Original gravity"), value: fmt(result.og, 3))
                ResultRow(label: L("refr_fg", "Estimated gravity"), value: fmt(result.fg, 3), accent: true)
                ResultRow(label: L("refr_abv", "Estimated ABV"), value: "\(fmt(result.abv, 2))%")
            }
            ToolNote(L("refr_note", "Alcohol distorts refractometer readings after fermentation starts. The wort correction factor (~1.04) tunes for your device."))
        }
    }
}

// MARK: - IBU (Tinseth)

struct IBUToolView: View {
    @State private var additions: [BrewingMath.HopAddition] = [
        BrewingMath.HopAddition(grams: 28, alphaAcidPercent: 6.5, boilMinutes: 60),
        BrewingMath.HopAddition(grams: 28, alphaAcidPercent: 6.5, boilMinutes: 15),
    ]
    @State private var boilGravity: Double = 1.050
    @State private var volumeL: Double = 20

    private var totalIBU: Double {
        BrewingMath.ibuTinseth(additions: additions, boilGravity: boilGravity, volumeL: volumeL)
    }

    var body: some View {
        ToolScaffold(title: L("tool_ibu", "IBU Calculator")) {
            AppCard(title: L("tools_input", "Batch")) {
                DecimalField(title: L("ibu_gravity", "Boil gravity"), value: $boilGravity,
                             format: .number.precision(.fractionLength(3)))
                DecimalField(title: L("ibu_volume", "Batch volume"), value: $volumeL, unit: "L")
            }

            AppCard(title: L("ibu_hops", "Hop additions")) {
                ForEach($additions) { $hop in
                    VStack(spacing: 8) {
                        DecimalField(title: L("ibu_weight", "Weight"), value: $hop.grams, unit: "g")
                        DecimalField(title: L("ibu_alpha", "Alpha acid"), value: $hop.alphaAcidPercent, unit: "%",
                                     format: .number.precision(.fractionLength(0...2)))
                        DecimalField(title: L("ibu_time", "Boil time"), value: $hop.boilMinutes, unit: "min",
                                     format: .number.precision(.fractionLength(0)))
                        if additions.count > 1 {
                            Button(role: .destructive) {
                                additions.removeAll { $0.id == hop.id }
                            } label: {
                                Label(L("ibu_remove", "Remove addition"), systemImage: "minus.circle")
                                    .font(.caption)
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        Divider()
                    }
                }
                Button {
                    additions.append(BrewingMath.HopAddition(grams: 14, alphaAcidPercent: 6.5, boilMinutes: 10))
                    appHaptic(.light)
                } label: {
                    Label(L("ibu_add", "Add hop addition"), systemImage: "plus.circle.fill")
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.gold)
            }

            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("ibu_total", "Total IBU"), value: fmt(totalIBU, 1), accent: true)
            }
            ToolNote(L("ibu_note", "Tinseth utilization model. Higher boil gravity and shorter boil times lower isomerization and bitterness."))
        }
    }
}

// MARK: - Carbonation

struct CarbonationToolView: View {
    @State private var mode: Int = 0   // 0 = priming, 1 = force
    @State private var volumeL: Double = 19
    @State private var highestTemp: Double = 68
    @State private var targetVolumes: Double = 2.4
    @State private var useCelsius: Bool = false

    private func toF(_ t: Double) -> Double { useCelsius ? t * 9/5 + 32 : t }

    private var priming: BrewingMath.PrimingResult {
        BrewingMath.priming(beerVolumeL: volumeL, highestTempF: toF(highestTemp), targetVolumes: targetVolumes)
    }
    private var psi: Double {
        BrewingMath.forceCarbonationPSI(tempF: toF(highestTemp), targetVolumes: targetVolumes)
    }

    var body: some View {
        ToolScaffold(title: L("tool_carbonation", "Carbonation")) {
            AppCard(title: L("tools_input", "Batch")) {
                Picker(L("carb_mode", "Method"), selection: $mode) {
                    Text(L("carb_priming", "Bottle priming")).tag(0)
                    Text(L("carb_force", "Keg / force")).tag(1)
                }
                .pickerStyle(.segmented)

                TempUnitPicker(useCelsius: $useCelsius)
                DecimalField(title: L("carb_target", "Target CO₂ volumes"), value: $targetVolumes,
                             format: .number.precision(.fractionLength(0...2)))
                DecimalField(title: mode == 0 ? L("carb_highest", "Highest beer temp") : L("carb_serving", "Serving temp"),
                             value: $highestTemp, unit: useCelsius ? "°C" : "°F")
                if mode == 0 {
                    DecimalField(title: L("carb_volume", "Beer volume"), value: $volumeL, unit: "L")
                }
            }

            AppCard(title: L("tools_result", "Result")) {
                if mode == 0 {
                    ResultRow(label: L("carb_corn", "Corn sugar (dextrose)"),
                              value: "\(fmt(priming.cornSugarGrams, 0)) g", accent: true)
                    ResultRow(label: L("carb_table", "Table sugar (sucrose)"),
                              value: "\(fmt(priming.tableSugarGrams, 0)) g")
                    ResultRow(label: L("carb_add", "CO₂ to add"),
                              value: "\(fmt(priming.co2ToAddVolumes, 2)) vol")
                } else {
                    ResultRow(label: L("carb_psi", "Regulator pressure"),
                              value: "\(fmt(psi, 1)) psi", accent: true)
                }
            }
            ToolNote(mode == 0
                     ? L("carb_note_priming", "Uses the warmest temperature the beer reached to estimate residual CO₂ already in solution.")
                     : L("carb_note_force", "Set your regulator to this pressure at the given serving temperature and let it equilibrate."))
        }
    }
}

// MARK: - Strike water temperature

struct StrikeWaterToolView: View {
    @State private var targetMash: Double = 152
    @State private var grainTemp: Double = 68
    @State private var ratio: Double = 1.25   // qt/lb (imperial default)
    @State private var metric: Bool = false

    private var strike: Double {
        BrewingMath.strikeWaterTemp(targetMashTemp: metricTargetToUnit(targetMash),
                                    grainTemp: metricTargetToUnit(grainTemp),
                                    ratio: ratio, metric: metric)
    }
    // Temps are entered directly in the selected unit; the formula constants
    // already account for °C vs °F, so no conversion of the temps themselves.
    private func metricTargetToUnit(_ t: Double) -> Double { t }

    var body: some View {
        ToolScaffold(title: L("tool_strike", "Strike Water Temp")) {
            AppCard(title: L("tools_input", "Mash")) {
                Picker(L("strike_units", "Units"), selection: $metric) {
                    Text(L("strike_imperial", "°F · qt/lb")).tag(false)
                    Text(L("strike_metric", "°C · L/kg")).tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: metric) { _, isMetric in
                    // Offer sensible defaults when switching systems.
                    if isMetric {
                        targetMash = 67; grainTemp = 20; ratio = 2.6
                    } else {
                        targetMash = 152; grainTemp = 68; ratio = 1.25
                    }
                }

                DecimalField(title: L("strike_target", "Target mash temp"), value: $targetMash,
                             unit: metric ? "°C" : "°F")
                DecimalField(title: L("strike_grain", "Grain temp"), value: $grainTemp,
                             unit: metric ? "°C" : "°F")
                DecimalField(title: L("strike_ratio", "Water:grain ratio"), value: $ratio,
                             unit: metric ? "L/kg" : "qt/lb",
                             format: .number.precision(.fractionLength(0...2)))
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("strike_result", "Strike water temp"),
                          value: "\(fmt(strike, 1)) \(metric ? "°C" : "°F")", accent: true)
            }
            ToolNote(L("strike_note", "Add the strike water to grain at this temperature to hit your mash target. Preheat the tun for best accuracy."))
        }
    }
}

// MARK: - Beer color

struct BeerColorToolView: View {
    enum Scale: String, CaseIterable, Identifiable { case srm, ebc, lovibond; var id: String { rawValue } }
    @State private var value: Double = 8
    @State private var scale: Scale = .srm

    private var srm: Double {
        switch scale {
        case .srm: return value
        case .ebc: return BrewingMath.srm(fromEBC: value)
        case .lovibond: return BrewingMath.srm(fromLovibond: value)
        }
    }

    var body: some View {
        ToolScaffold(title: L("tool_color", "Beer Color Converter")) {
            AppCard(title: L("tools_input", "Color")) {
                Picker(L("color_scale", "Input scale"), selection: $scale) {
                    Text("SRM").tag(Scale.srm)
                    Text("EBC").tag(Scale.ebc)
                    Text(L("color_lovibond", "Lovibond")).tag(Scale.lovibond)
                }
                .pickerStyle(.segmented)
                DecimalField(title: L("color_value", "Value"), value: $value,
                             format: .number.precision(.fractionLength(0...2)))
            }

            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(srmColor(srm))
                .frame(height: 90)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(.white.opacity(0.15))
                )
                .overlay(
                    Text("SRM \(fmt(srm, 1))")
                        .font(.headline)
                        .foregroundStyle(srm > 20 ? .white : .black)
                        .padding(10),
                    alignment: .bottomLeading
                )

            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: "SRM", value: fmt(srm, 1), accent: true)
                ResultRow(label: "EBC", value: fmt(BrewingMath.ebc(fromSRM: srm), 1))
                ResultRow(label: L("color_lovibond", "Lovibond"), value: "\(fmt(BrewingMath.lovibond(fromSRM: srm), 1)) °L")
            }
            ToolNote(L("color_note", "EBC ≈ SRM × 1.97. The swatch is an approximation of beer color in a standard glass."))
        }
    }
}

// MARK: - Shared bits

struct TempUnitPicker: View {
    @Binding var useCelsius: Bool
    var body: some View {
        Picker(L("temp_unit", "Temperature unit"), selection: $useCelsius) {
            Text("°F").tag(false)
            Text("°C").tag(true)
        }
        .pickerStyle(.segmented)
    }
}

struct ToolNote: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle")
                .foregroundStyle(.secondary)
            Text(text)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }
}

/// Approximate on-screen beer color for a given SRM by interpolating a
/// reference table of SRM → sRGB values.
func srmColor(_ srm: Double) -> Color {
    let stops: [(Double, Double, Double, Double)] = [
        (1,  1.00, 0.90, 0.55),
        (2,  0.99, 0.85, 0.42),
        (4,  0.98, 0.75, 0.22),
        (6,  0.95, 0.62, 0.09),
        (8,  0.90, 0.51, 0.04),
        (10, 0.82, 0.42, 0.03),
        (13, 0.72, 0.33, 0.02),
        (17, 0.60, 0.25, 0.02),
        (20, 0.50, 0.19, 0.02),
        (24, 0.40, 0.14, 0.02),
        (29, 0.30, 0.10, 0.02),
        (35, 0.20, 0.06, 0.02),
        (40, 0.12, 0.04, 0.02),
    ]
    let s = max(1, min(srm, 40))
    var lower = stops.first!
    var upper = stops.last!
    for i in 0..<stops.count - 1 where s >= stops[i].0 && s <= stops[i + 1].0 {
        lower = stops[i]; upper = stops[i + 1]; break
    }
    let span = upper.0 - lower.0
    let t = span > 0 ? (s - lower.0) / span : 0
    return Color(
        red:   lower.1 + (upper.1 - lower.1) * t,
        green: lower.2 + (upper.2 - lower.2) * t,
        blue:  lower.3 + (upper.3 - lower.3) * t
    )
}
