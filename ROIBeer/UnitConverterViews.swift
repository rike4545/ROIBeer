import SwiftUI

// MARK: - Linear converters (volume, weight, pressure)

struct LinearConverterView: View {
    enum Kind {
        case volume, weight, pressure

        var title: String {
            switch self {
            case .volume: return L("tool_conv_volume", "Volume")
            case .weight: return L("tool_conv_weight", "Weight")
            case .pressure: return L("tool_conv_pressure", "Pressure")
            }
        }

        /// Units as (label, factor-to-base). Base: liters, grams, kPa.
        var units: [(String, Double)] {
            switch self {
            case .volume:
                return [("L", 1.0), ("mL", 0.001), ("US gal", 3.785411784),
                        ("US fl oz", 0.0295735296), ("US pint", 0.473176473)]
            case .weight:
                return [("kg", 1000.0), ("g", 1.0), ("lb", 453.59237), ("oz", 28.349523125)]
            case .pressure:
                return [("psi", 6.8947572932), ("bar", 100.0), ("kPa", 1.0), ("atm", 101.325)]
            }
        }
    }

    let kind: Kind
    @State private var value: Double = 1
    @State private var unitIndex: Int = 0

    private var baseValue: Double { value * kind.units[unitIndex].1 }

    var body: some View {
        ToolScaffold(title: kind.title) {
            AppCard(title: L("tools_input", "Value")) {
                Picker(L("conv_from", "From unit"), selection: $unitIndex) {
                    ForEach(kind.units.indices, id: \.self) { i in
                        Text(kind.units[i].0).tag(i)
                    }
                }
                .pickerStyle(.menu)
                DecimalField(title: L("conv_amount", "Amount"), value: $value, unit: kind.units[unitIndex].0,
                             format: .number.precision(.fractionLength(0...4)))
            }
            AppCard(title: L("tools_result", "Converted")) {
                ForEach(kind.units.indices, id: \.self) { i in
                    if i != unitIndex {
                        ResultRow(label: kind.units[i].0,
                                  value: trimmed(baseValue / kind.units[i].1))
                    }
                }
            }
        }
    }
}

// MARK: - Gravity converter

struct GravityConverterView: View {
    enum Field: String, CaseIterable, Identifiable { case sg, plato, brix, points; var id: String { rawValue } }
    @State private var value: Double = 1.050
    @State private var field: Field = .sg

    private var sg: Double {
        switch field {
        case .sg: return value
        case .points: return BrewingMath.sg(fromPoints: value)
        case .plato, .brix: return BrewingMath.sg(fromPlato: value) // Brix ≈ Plato for wort
        }
    }

    var body: some View {
        ToolScaffold(title: L("tool_conv_gravity", "Gravity")) {
            AppCard(title: L("tools_input", "Value")) {
                Picker(L("conv_from", "From unit"), selection: $field) {
                    Text("SG").tag(Field.sg)
                    Text("°Plato").tag(Field.plato)
                    Text("°Brix").tag(Field.brix)
                    Text(L("gravity_points", "Points")).tag(Field.points)
                }
                .pickerStyle(.segmented)
                DecimalField(title: L("conv_amount", "Amount"), value: $value,
                             format: .number.precision(.fractionLength(0...3)))
            }
            AppCard(title: L("tools_result", "Converted")) {
                ResultRow(label: "SG", value: fmt(sg, 3), accent: true)
                ResultRow(label: "°Plato", value: fmt(BrewingMath.plato(fromSG: sg), 2))
                ResultRow(label: "°Brix", value: fmt(BrewingMath.plato(fromSG: sg), 2))
                ResultRow(label: L("gravity_points", "Points"), value: fmt(BrewingMath.points(fromSG: sg), 1))
            }
            ToolNote(L("gravity_note", "Brix and Plato are treated as equivalent for wort. Points are the last three digits of SG (1.048 → 48)."))
        }
    }
}

// MARK: - Temperature converter

struct TemperatureConverterView: View {
    enum Field: String, CaseIterable, Identifiable { case c, f, k; var id: String { rawValue } }
    @State private var value: Double = 20
    @State private var field: Field = .c

    private var celsius: Double {
        switch field {
        case .c: return value
        case .f: return (value - 32) * 5/9
        case .k: return value - 273.15
        }
    }

    var body: some View {
        ToolScaffold(title: L("tool_conv_temp", "Temperature")) {
            AppCard(title: L("tools_input", "Value")) {
                Picker(L("conv_from", "From unit"), selection: $field) {
                    Text("°C").tag(Field.c)
                    Text("°F").tag(Field.f)
                    Text("K").tag(Field.k)
                }
                .pickerStyle(.segmented)
                DecimalField(title: L("conv_amount", "Amount"), value: $value,
                             format: .number.precision(.fractionLength(0...2)))
            }
            AppCard(title: L("tools_result", "Converted")) {
                ResultRow(label: "°C", value: fmt(celsius, 2), accent: true)
                ResultRow(label: "°F", value: fmt(celsius * 9/5 + 32, 2))
                ResultRow(label: "K", value: fmt(celsius + 273.15, 2))
            }
        }
    }
}

// MARK: - Formatting helper

/// Trim trailing zeros for converted values so results read cleanly.
func trimmed(_ value: Double) -> String {
    if value == value.rounded() && abs(value) < 1e12 {
        return String(format: "%.0f", value)
    }
    var s = String(format: "%.4f", value)
    while s.hasSuffix("0") { s.removeLast() }
    if s.hasSuffix(".") { s.removeLast() }
    return s
}
