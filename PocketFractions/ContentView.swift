import SwiftUI
import UIKit

enum ConvertMode: String, CaseIterable, Identifiable {
    case fracToDec = "Fraction → Decimal"
    case decToFrac = "Decimal → Fraction"
    case inchesToMM = "Inches → mm"
    case mmToInches = "mm → Inches"
    var id: String { rawValue }
}

struct ContentView: View {
    @State private var mode: ConvertMode = .fracToDec
    @State private var input: String = ""
    @State private var result: String = "—"
    @State private var error: String? = nil
    @State private var maxDenominator: Int = 64

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Mode", selection: $mode) {
                        ForEach(ConvertMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }

                    TextField(placeholderText, text: $input)
                        .keyboardType(.numbersAndPunctuation)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    if mode == .decToFrac {
                        Stepper("Max denominator: \(maxDenominator)",
                                value: $maxDenominator,
                                in: 2...256,
                                step: 2)
                    }

                    Button("Convert") { convert() }
                }

                Section("Result") {
                    HStack {
                        Text(result)
                            .font(.system(.body, design: .monospaced))
                            .foregroundColor(error == nil ? .primary : .red)
                            .textSelection(.enabled)

                        Spacer()

                        Button {
                            UIPasteboard.general.string = result
                        } label: {
                            Image(systemName: "doc.on.doc")
                        }
                        .disabled(result == "—" || error != nil)
                    }

                    if let error {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Pocket Fractions")
            .onChange(of: mode) { _, _ in
                result = "—"
                error = nil
            }
        }
    }

    private var placeholderText: String {
        switch mode {
        case .fracToDec: return "e.g. 5/16 or 1 3/8"
        case .decToFrac: return "e.g. 0.3125"
        case .inchesToMM: return "e.g. 1 3/8 or 2.5"
        case .mmToInches: return "e.g. 35 or 12.7"
        }
    }

    private func convert() {
        error = nil
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            error = "Enter a value."
            result = "—"
            return
        }

        switch mode {
        case .fracToDec:
            guard let value = FractionMath.parseToDouble(trimmed) else {
                error = "Couldn’t parse. Use a fraction #/#"
                result = "—"
                return
            }
            result = FractionMath.formatDecimal(value)

        case .decToFrac:
            guard let dec = Double(trimmed.replacingOccurrences(of: ",", with: ".")) else {
                error = "Enter a decimal. ie: 0.3125"
                result = "—"
                return
            }
            result = FractionMath.decimalToFractionString(dec, maxDenominator: maxDenominator)

        case .inchesToMM:
            guard let inches = FractionMath.parseToDouble(trimmed) else {
                error = "Couldn’t parse inches. Use a number"
                result = "—"
                return
            }
            let mm = inches * 25.4
            result = "\(FractionMath.formatDecimal(mm)) mm"

        case .mmToInches:
            guard let mm = Double(trimmed.replacingOccurrences(of: ",", with: ".")) else {
                error = "Couldn't parse millimeters Use a number"
                result = "—"
                return
            }
            let inches = mm / 25.4
            let frac = FractionMath.decimalToFractionString(inches, maxDenominator: 64)
            result = "\(frac) in"
        }
    }
}

enum FractionMath {
    static func parseToDouble(_ s: String) -> Double? {
        let cleaned = s
            .replacingOccurrences(of: "″", with: "")
            .replacingOccurrences(of: "\"", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let d = Double(cleaned.replacingOccurrences(of: ",", with: ".")) {
            return d
        }

        let parts = cleaned.split(whereSeparator: { $0 == " " || $0 == "\t" })
        if parts.count == 2,
           let whole = Double(parts[0]),
           let frac = parseFraction(String(parts[1])) {
            return whole + frac
        }

        if let frac = parseFraction(cleaned) {
            return frac
        }

        return nil
    }

    private static func parseFraction(_ s: String) -> Double? {
        let comps = s.split(separator: "/")
        guard comps.count == 2,
              let num = Double(comps[0]),
              let den = Double(comps[1]),
              den != 0 else { return nil }
        return num / den
    }

    static func formatDecimal(_ d: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 6
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: d)) ?? "\(d)"
    }

    static func decimalToFractionString(_ value: Double, maxDenominator: Int) -> String {
        if value.isNaN || value.isInfinite { return "—" }

        let sign = value < 0 ? "-" : ""
        let x = abs(value)

        let whole = Int(floor(x))
        let frac = x - Double(whole)

        if frac < 0.000001 {
            return "\(sign)\(whole)"
        }

        var bestNum = 0
        var bestDen = 1
        var bestErr = Double.greatestFiniteMagnitude

        let maxDen = max(2, maxDenominator)
        for den in 2...maxDen {
            let num = Int(round(frac * Double(den)))
            let approx = Double(num) / Double(den)
            let err = abs(approx - frac)
            if err < bestErr {
                bestErr = err
                bestNum = num
                bestDen = den
            }
        }

        let g = gcd(bestNum, bestDen)
        let n = bestNum / g
        let d = bestDen / g

        if whole == 0 {
            return "\(sign)\(n)/\(d)"
        } else {
            return "\(sign)\(whole) \(n)/\(d)"
        }
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var a = abs(a), b = abs(b)
        while b != 0 {
            let t = a % b
            a = b
            b = t
        }
        return max(a, 1)
    }
}

#Preview {
    ContentView()
}
