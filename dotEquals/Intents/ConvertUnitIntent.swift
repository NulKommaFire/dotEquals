//
//  ConvertUnitIntent.swift
//  dotEquals
//
//  Hands the whole catalogue to Siri, Spotlight and Shortcuts, so a conversion
//  does not need the app to be open. One intent, no extension target.
//

import AppIntents
import Foundation

struct ConvertUnitIntent: AppIntent {

    static var title: LocalizedStringResource = "Convert a value"
    static var description = IntentDescription(
        "Convert a value between any two units dotEquals knows, and hear where the unit came from."
    )
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Value", default: 1)
    var value: Double

    @Parameter(title: "From", requestValueDialog: "Which unit are you converting from?")
    var fromUnit: String

    @Parameter(title: "To", requestValueDialog: "And into which unit?")
    var toUnit: String

    static var parameterSummary: some ParameterSummary {
        Summary("Convert \(\.$value) \(\.$fromUnit) to \(\.$toUnit)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<Double> {
        let catalog = UnitCatalog.shared

        let fromMatches = catalog.search(fromUnit)
        let toMatches = catalog.search(toUnit)

        guard !fromMatches.isEmpty else {
            throw $fromUnit.needsValueError("I do not know a unit called \(fromUnit).")
        }
        guard !toMatches.isEmpty else {
            throw $toUnit.needsValueError("I do not know a unit called \(toUnit).")
        }

        // Take the best-ranked pair that share a dimension, so "miles to
        // kilometres" is not derailed by miles per hour.
        var pair: (Unit, Unit)?
        outer: for input in fromMatches.prefix(12) {
            for output in toMatches.prefix(12) where output.dimension == input.dimension {
                pair = (input, output)
                break outer
            }
        }

        guard let (input, output) = pair else {
            return .result(
                value: 0,
                dialog: IntentDialog(
                    "\(fromMatches[0].name) and \(toMatches[0].name) measure different things, so there is nothing to convert."
                )
            )
        }

        let result = convert(value, from: input, to: output)
        let spoken = "\(NumberFormat.display(value)) \(input.name) is \(NumberFormat.display(result)) \(output.name)."
        return .result(value: result, dialog: IntentDialog(stringLiteral: spoken))
    }
}

struct DotEqualsShortcuts: AppShortcutsProvider {

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ConvertUnitIntent(),
            phrases: [
                "Convert a unit with \(.applicationName)",
                "Convert with \(.applicationName)",
                "\(.applicationName) conversion",
            ],
            shortTitle: "Convert",
            systemImageName: "arrow.left.arrow.right"
        )
    }
}
