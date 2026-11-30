//
//  ConverterScreen.swift
//  dotEquals
//
//  One screen: the world behind, the conversion in front, and the fact that
//  makes the unit worth knowing about underneath.
//

import SwiftUI

struct ConverterScreen: View {

    @Bindable var model: AppModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @FocusState private var valueFieldFocused: Bool
    @State private var sharedCard: Image?
    /// Where the world rail ends, so the scenes can place their instruments
    /// under it rather than at a guessed fraction of the screen.
    @State private var railBottom: CGFloat = 0
    /// Where the readout begins. The instruments are drawn in the gap between
    /// the two, and step aside when large text closes it.
    @State private var readoutTop: CGFloat = .greatestFiniteMagnitude

    private var style: WorldStyle { model.world(for: colorScheme) }

    var body: some View {
        ZStack {
            WorldBackdrop(
                style: style, clock: model.clock,
                railBottom: railBottom, readoutTop: readoutTop
            )

            // Only while the keypad is up: a tap on empty space finishes the
            // entry. It sits under the content, so the controls still win.
            if model.isTypingValue {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        model.commitTyping()
                        valueFieldFocused = false
                    }
            }

            if isShort { shortLayout } else { tallLayout }
        }
        .onPreferenceChange(WorldRailBottom.self) { bottom in
            railBottom = bottom
        }
        .onPreferenceChange(ReadoutTop.self) { top in
            readoutTop = top
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .tint(style.accent)
        .sheet(isPresented: $model.showSearch) {
            SearchSheet(catalog: model.catalog) { unit in
                model.apply(searchResult: unit)
            }
        }
        .sensoryFeedback(.selection, trigger: model.detent)
        .sensoryFeedback(.impact(weight: .light), trigger: model.inputUnit.id)
        .sensoryFeedback(.impact(weight: .light), trigger: model.outputUnit.id)
        // The card is drawn shortly after the conversion settles, so sharing
        // is one tap rather than two. A drag cancels and restarts the task.
        .task(id: shareSignature) {
            sharedCard = nil
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            sharedCard = ShareCardRenderer.render(model: model, style: style)
        }
        .preferredColorScheme(model.mode == .worlds ? (style.lightInk ? .dark : .light) : nil)
    }

    /// Landscape on a phone: 400 points of height cannot hold a column.
    private var isShort: Bool { verticalSizeClass == .compact }

    /// Wide screens centre the content rather than stretching it.
    private let contentWidth: CGFloat = 540

    private var tallLayout: some View {
        VStack(spacing: 0) {
            topBar
            WorldRail(model: model, style: style)
                .reportsRailBottom()
            Spacer(minLength: 8)
            conversion
                .reportsReadoutTop()
            Spacer(minLength: 8)
            FactPanel(style: style, unit: model.inputUnit, fact: model.fact, compact: false)
                .padding(.horizontal, 18)
                .frame(maxWidth: contentWidth)
            modeBar
        }
        .frame(maxWidth: .infinity)
    }

    private var shortLayout: some View {
        VStack(spacing: 0) {
            topBar
            WorldRail(model: model, style: style)
                .reportsRailBottom()
            HStack(alignment: .center, spacing: 14) {
                valueRow(
                    text: model.inputText, size: 38, unit: model.inputUnit,
                    units: model.inputGroups, isInput: true
                )
                .frame(maxWidth: .infinity)
                .reportsReadoutTop()

                dot(diameter: 68)
                    .reportsReadoutTop()

                valueRow(
                    text: model.outputText, size: 30, unit: model.outputUnit,
                    units: [(dimension: model.inputUnit.dimension, units: model.outputChoices)],
                    isInput: false
                )
                .frame(maxWidth: .infinity)
                .reportsReadoutTop()
            }
            .padding(.horizontal, 20)
            .frame(maxHeight: .infinity)

            FactPanel(style: style, unit: model.inputUnit, fact: model.fact, compact: true)
                .padding(.horizontal, 18)
            modeBar
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button {
                model.showSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(.body, weight: .semibold))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Search all units")

            Spacer()

            Text(model.mode == .worlds ? model.activity.uppercased() : "CONVERT")
                .font(.system(.caption2, weight: .bold))
                .tracking(1.6)
                .foregroundStyle(style.inkSoft)

            Spacer()

            shareButton
        }
        .foregroundStyle(style.ink)
        .padding(.horizontal, 10)
    }

    @ViewBuilder
    private var shareButton: some View {
        if let card = sharedCard {
            ShareLink(
                item: card,
                preview: SharePreview(shareTitle, image: card)
            ) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(.body, weight: .semibold))
                    .frame(width: 44, height: 44)
            }
        } else {
            Button {
                sharedCard = ShareCardRenderer.render(model: model, style: style)
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(.body, weight: .semibold))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Make a card to share")
        }
    }

    private var shareSignature: String {
        "\(style.name)|\(model.inputUnit.id)|\(model.outputUnit.id)|\(model.value)"
    }

    private var shareTitle: String {
        "\(model.inputText) \(model.inputUnit.symbol) = \(model.outputText) \(model.outputUnit.symbol)"
    }

    // MARK: - The conversion

    private var conversion: some View {
        VStack(spacing: 14) {
            valueRow(
                text: model.inputText,
                size: 52,
                unit: model.inputUnit,
                units: model.inputGroups,
                isInput: true
            )

            dot(diameter: 96)
                .frame(height: 100)

            valueRow(
                text: model.outputText,
                size: 38,
                unit: model.outputUnit,
                units: [(dimension: model.inputUnit.dimension, units: model.outputChoices)],
                isInput: false
            )
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: contentWidth)
    }

    private func dot(diameter: CGFloat) -> some View {
        DotView(
            style: style,
            clock: model.clock,
            diameter: diameter,
            onDrag: { translation, velocity in
                model.drag(translation: translation, velocity: velocity)
            },
            onDragEnd: { model.endDrag() },
            onTap: {
                model.beginTyping()
                valueFieldFocused = true
            },
            onDoubleTap: { model.swapUnits() }
        )
    }

    @ViewBuilder
    private func valueRow(
        text: String,
        size: CGFloat,
        unit: Unit,
        units: [(dimension: String, units: [Unit])],
        isInput: Bool
    ) -> some View {
        VStack(spacing: 6) {
            ZStack {
                if isInput, model.isTypingValue {
                    TextField("", text: $model.typedValue)
                        .focused($valueFieldFocused)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .font(.system(size: size, weight: .bold, design: .rounded))
                        .foregroundStyle(style.ink)
                        .onSubmit { model.commitTyping() }
                        .toolbar {
                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()
                                Button("Done") {
                                    model.commitTyping()
                                    valueFieldFocused = false
                                }
                            }
                        }
                } else {
                    Text(text)
                        .font(.system(size: size, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .minimumScaleFactor(0.45)
                        .lineLimit(1)
                        .foregroundStyle(style.ink)
                        .contentTransition(.numericText())
                        .onTapGesture {
                            if isInput {
                                model.beginTyping()
                                valueFieldFocused = true
                            } else {
                                model.swapUnits()
                            }
                        }
                        .accessibilityLabel(
                            isInput
                                ? "\(text) \(unit.name)"
                                : "equals \(text) \(unit.name)"
                        )
                }
            }
            .frame(minHeight: size * 1.1)

            UnitMenu(style: style, selected: unit, groups: units) { picked in
                if isInput { model.select(input: picked) } else { model.select(output: picked) }
            }
        }
    }

    // MARK: - Mode bar

    private var modeBar: some View {
        HStack(spacing: 0) {
            modeButton(.convert, title: "Convert", symbol: "arrow.left.arrow.right")
            modeButton(.worlds, title: "Worlds", symbol: "globe.europe.africa.fill")
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    private func modeButton(_ mode: AppModel.Mode, title: String, symbol: String) -> some View {
        Button {
            model.set(mode: mode)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(.title3, weight: .medium))
                Text(title).font(.system(.caption2, weight: model.mode == mode ? .semibold : .regular))
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(model.mode == mode ? style.accent : style.inkFaint)
        }
        .accessibilityAddTraits(model.mode == mode ? [.isSelected, .isButton] : .isButton)
    }
}

// MARK: - The rail of worlds or dimensions

private struct WorldRail: View {

    let model: AppModel
    let style: WorldStyle

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.name) { item in
                        pill(for: item)
                            .id(item.name)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 6)
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
            .onChange(of: selected) { _, new in
                withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo(new, anchor: .center) }
            }
            .onChange(of: model.mode) { _, _ in proxy.scrollTo(selected, anchor: .center) }
        }
        .frame(height: 54)
    }

    private struct Item {
        let name: String
        let symbol: String?
    }

    private var items: [Item] {
        model.mode == .worlds
            ? model.catalog.activities.map {
                Item(name: $0.name, symbol: WorldStyle.world(named: $0.name)?.symbol)
            }
            : model.catalog.dimensions.map { Item(name: $0.name, symbol: nil) }
    }

    private var selected: String {
        model.mode == .worlds ? model.activity : model.dimension
    }

    private func pill(for item: Item) -> some View {
        let isSelected = item.name == selected
        return Button {
            if model.mode == .worlds {
                model.select(activity: item.name)
            } else {
                model.select(dimension: item.name)
            }
        } label: {
            HStack(spacing: 6) {
                if let symbol = item.symbol {
                    Image(systemName: symbol).font(.system(.footnote, weight: .semibold))
                }
                Text(item.name)
                    .font(.system(isSelected ? .body : .subheadline, weight: isSelected ? .bold : .medium))
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 40)
            .foregroundStyle(isSelected ? style.accent : style.inkFaint)
            .background(
                Capsule().fill(style.accent.opacity(isSelected ? 0.16 : 0))
            )
            .overlay(
                Capsule().strokeBorder(style.accent.opacity(isSelected ? 0.5 : 0), lineWidth: 1)
            )
        }
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

// MARK: - Unit picker

private struct UnitMenu: View {

    let style: WorldStyle
    let selected: Unit
    let groups: [(dimension: String, units: [Unit])]
    let onPick: (Unit) -> Void

    var body: some View {
        Menu {
            ForEach(groups, id: \.dimension) { group in
                Section(group.dimension) {
                    ForEach(group.units) { unit in
                        Button {
                            onPick(unit)
                        } label: {
                            if unit.id == selected.id {
                                Label("\(unit.name)  ·  \(unit.symbol)", systemImage: "checkmark")
                            } else {
                                Text("\(unit.name)  ·  \(unit.symbol)")
                            }
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 5) {
                Text(selected.name)
                    .font(.system(.subheadline, weight: .semibold))
                Text(selected.symbol)
                    .font(.system(.subheadline))
                    .foregroundStyle(style.accent)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(style.inkFaint)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .foregroundStyle(style.ink)
            .contentShape(Capsule())
        }
        .accessibilityLabel("\(selected.name). Change unit")
    }
}

// MARK: - The fact

private struct FactPanel: View {

    let style: WorldStyle
    let unit: Unit
    let fact: String
    /// Landscape has room for the fact but not for its header.
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if !compact {
                HStack(spacing: 7) {
                    Image(systemName: "book.closed.fill")
                        .font(.system(.caption2, weight: .semibold))
                    Text(style.factLabel.uppercased())
                        .font(.system(.caption2, weight: .bold))
                        .tracking(1.3)
                    Spacer()
                    Text(unit.name)
                        .font(.system(.caption2, weight: .semibold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .layoutPriority(-1)
                        .foregroundStyle(style.inkFaint)
                }
                .foregroundStyle(style.accent)
            }

            Text(fact)
                .font(.system(compact ? .caption : .footnote))
                .lineSpacing(compact ? 1 : 2)
                .lineLimit(compact ? 2 : nil)
                .foregroundStyle(style.ink.opacity(0.9))
                .fixedSize(horizontal: false, vertical: !compact)
        }
        .padding(compact ? 10 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(style.lightInk ? Color.black.opacity(0.28) : Color.white.opacity(0.5))
        )
    }
}
