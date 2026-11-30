//
//  ShareCardView.swift
//  dotEquals
//
//  The thing people actually send each other: a conversion as a square card in
//  its own world, carrying the fact with it. It is the same scene the screen
//  draws, frozen, so there is no second design to keep in step.
//

import SwiftUI

struct ShareCardView: View {

    let style: WorldStyle
    let inputText: String
    let inputUnit: Unit
    let outputText: String
    let outputUnit: Unit
    let fact: String

    /// A fixed moment in the world's motion, so every card is composed alike.
    private let frozenPhase: Double = 420

    var body: some View {
        ZStack {
            style.groundGradient
            Canvas { context, size in
                WorldScene.draw(
                    style: style,
                    phase: frozenPhase,
                    depth: 0.42,
                    speed: 0.5,
                    flow: 0.5,
                    // The card has no rail or readout to measure, so the scenes
                    // use their fallback fraction and full size, which is what
                    // this card has always shown.
                    railBottom: 0,
                    readoutTop: .greatestFiniteMagnitude,
                    context: &context,
                    size: size
                )
            }
            style.scrim

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: style.symbol)
                        .font(.system(size: 15, weight: .semibold))
                    Text(style.name.uppercased())
                        .font(.system(size: 13, weight: .bold))
                        .tracking(2)
                }
                .foregroundStyle(style.accent)

                Spacer()

                VStack(alignment: .leading, spacing: 10) {
                    line(value: inputText, unit: inputUnit, size: 54)
                    HStack(spacing: 8) {
                        equalsMark
                        Rectangle()
                            .fill(style.accent.opacity(0.3))
                            .frame(height: 1)
                    }
                    .padding(.vertical, 2)
                    line(value: outputText, unit: outputUnit, size: 54)
                }

                Spacer()

                VStack(alignment: .leading, spacing: 12) {
                    Rectangle()
                        .fill(style.accent.opacity(0.3))
                        .frame(height: 1)
                    HStack(alignment: .top, spacing: 14) {
                        Text(fact)
                            .font(.system(size: 13))
                            .lineSpacing(2.5)
                            .foregroundStyle(style.ink.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Text("dotequals")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(style.accent)
                    }
                }
            }
            .padding(34)
        }
        .frame(width: 540, height: 540)
        .environment(\.colorScheme, style.lightInk ? .dark : .light)
    }

    private func line(value: String, unit: Unit, size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            Text(value)
                .font(.system(size: size, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .foregroundStyle(style.ink)
            Text(unit.name.lowercased())
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(style.ink.opacity(0.7))
        }
    }

    private var equalsMark: some View {
        ZStack {
            Circle()
                .fill(style.dotFill)
                .overlay(Circle().strokeBorder(style.accent.opacity(0.8), lineWidth: 1))
            VStack(spacing: 3.5) {
                bar
                bar
            }
        }
        .frame(width: 34, height: 34)
    }

    private var bar: some View {
        RoundedRectangle(cornerRadius: 1, style: .continuous)
            .fill(style.dotInk)
            .frame(width: 18, height: 4)
    }
}

enum ShareCardRenderer {

    /// Renders the current conversion to a 1080-point square, which is the
    /// size Messages, Instagram and Slack all handle without recompressing.
    @MainActor
    static func render(model: AppModel, style: WorldStyle) -> Image? {
        let card = ShareCardView(
            style: style,
            inputText: model.inputText,
            inputUnit: model.inputUnit,
            outputText: model.outputText,
            outputUnit: model.outputUnit,
            fact: model.fact
        )
        let renderer = ImageRenderer(content: card)
        renderer.scale = 2
        guard let image = renderer.uiImage else { return nil }
        return Image(uiImage: image)
    }
}

#Preview {
    ShareCardView(
        style: WorldStyle.all[0],
        inputText: "12",
        inputUnit: UnitCatalog.shared.unit(id: 127) ?? Units.units[0],
        outputText: "22.2",
        outputUnit: UnitCatalog.shared.unit(id: 125) ?? Units.units[0],
        fact: UnitCatalog.shared.factLine(for: UnitCatalog.shared.unit(id: 127) ?? Units.units[0])
    )
}
