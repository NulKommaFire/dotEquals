//
//  SearchSheet.swift
//  dotEquals
//
//  Search reaches every unit in the app, whichever world it belongs to. With
//  an empty field it offers a few worth knowing instead of a blank screen.
//

import SwiftUI

struct SearchSheet: View {

    let catalog: UnitCatalog
    let onPick: (Unit) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @FocusState private var fieldFocused: Bool

    private var results: [Unit] {
        query.trimmingCharacters(in: .whitespaces).isEmpty
            ? Self.suggestions(from: catalog)
            : catalog.search(query)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                field
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    List {
                        Section(
                            query.isEmpty
                                ? "A few worth knowing"
                                : "\(results.count) \(results.count == 1 ? "unit" : "units")"
                        ) {
                            ForEach(results) { unit in
                                Button { onPick(unit) } label: { row(unit) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Find a unit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear { fieldFocused = true }
    }

    private var field: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Unit, symbol, or what you are doing", text: $query)
                .focused($fieldFocused)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.go)
                .onSubmit {
                    if let first = results.first { onPick(first) }
                }
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(.quaternary))
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }

    private func row(_ unit: Unit) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 8) {
                Text(unit.name).font(.system(size: 16, weight: .semibold))
                Text(unit.symbol).font(.system(size: 14)).foregroundStyle(.secondary)
                Spacer()
                Text(unit.dimension).font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            if !unit.activities.isEmpty {
                Text(unit.activities.joined(separator: " · "))
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }

    /// Stable for the day, so the list does not reshuffle while you read it.
    private static func suggestions(from catalog: UnitCatalog) -> [Unit] {
        let withFacts = catalog.units.filter {
            !$0.description.trimmingCharacters(in: .whitespaces).isEmpty
        }
        guard !withFacts.isEmpty else { return Array(catalog.units.prefix(12)) }
        let day = Int(Date().timeIntervalSince1970 / 86400)
        return (0..<12).map { index in
            withFacts[(day * 7 + index * 17) % withFacts.count]
        }
    }
}
