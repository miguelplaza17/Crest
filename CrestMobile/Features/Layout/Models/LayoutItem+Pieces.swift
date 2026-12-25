import Foundation

extension LayoutItem {
    // MARK: - Actions - Reading

    /// Its pieces in the order they stand, none for one another device made
    /// that this version of Crest doesn't know.
    var pieces: [LayoutPiece] {
        switch self {
        case .layoutPiece(let piece): [piece]
        case .layoutRow(let row): row.items.flatMap(\.pieces)
        case .layoutKeptItem: []
        }
    }

    /// Whether it is a line of the address field alone.
    var isAddress: Bool {
        guard case .layoutPiece(let piece) = self else { return false }
        return piece.kind == .addressField
    }

    /// Itself, for a list that keeps each line's view with its line.
    var lineID: UUID {
        switch self {
        case .layoutPiece(let piece): piece.id
        case .layoutRow(let row): row.id
        case .layoutKeptItem(let item): item.id
        }
    }
}

extension LayoutPiece {
    /// The command a button of the layout runs, or nil for any other piece.
    var command: BrowserCommand? { actions?.cells.first?.command }

    /// Whether it is a group of buttons rather than a plain one: it holds more
    /// than one, or was placed as a group, whatever it holds.
    var isGroup: Bool { actions.map { $0.stays || $0.cells.count > 1 } ?? false }

    /// Whether it stands among the buttons of its row: one of them, or a group.
    var standsAsButton: Bool { command != nil || isGroup }

    /// The buttons it is, each a piece of its own: itself, or in a group one
    /// for each it holds. None for any other piece.
    var buttons: [LayoutPiece] {
        guard let actions else { return [] }
        guard isGroup else { return [self] }
        return actions.cells.map { cell in
            LayoutPiece(
                id: cell.id, kind: kind, units: 0, grows: false, breadth: 0, weight: 1, holds: nil, lead: 0,
                startsLine: false, hidesTitle: false, keepsRoom: false, limitsPins: false, iconSize: nil,
                actions: LayoutActions(split: .columns, cells: [cell], stays: false), isSized: false)
        }
    }
}
