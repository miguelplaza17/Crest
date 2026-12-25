import SwiftUI

/// The settings of a picked piece read and change the layout through the
/// session as they do on the Mac.
extension MobileLayoutEditorSession: BrowserLayoutEditing {
    // MARK: - Static Variables

    /// How far a finger moves before it carries a button of a group's picture.
    private static let fingerLift: CGFloat = 8

    // MARK: - Variables

    var shown: DeviceLayout? { core.state.deviceLayout }
    var liftDistance: CGFloat { Self.fingerLift }

    // MARK: - Actions - Picking

    func pick(_ id: UUID) {
        guard let shown else { return }
        pick(BrowserLayoutEdit.readingOrder(of: shown).first { $0.includes(id) }?.id, button: id)
    }

    func letGoOfPick() {
        CrestMotion.perform(.selection) { pick(nil) }
    }

    // MARK: - Actions - Changing

    func apply(_ edit: LayoutEdit) {
        CrestMotion.perform(.dragReorder) { _ = change(edit, from: nil) }
    }

    func send(_ intent: some Intent) {
        do throws(Rejection) {
            _ = try core.send(intent)
        } catch {
            refuse(error.layoutRefused?.problem)
        }
    }

    // MARK: - Actions - Reading

    func words(for piece: LayoutPiece) -> BrowserLayoutPieceWords {
        let summary = MobileLayoutPieceSummary(piece)
        return BrowserLayoutPieceWords(title: summary.title, symbol: summary.symbol, summary: summary.about)
    }

    func mayRemove(_ piece: LayoutPiece) -> Bool { !piece.kind.isRequiredByTouch }

    func editing(_ edit: LayoutEdit, in layout: DeviceLayout) -> LayoutEdited {
        (try? core.query(EditDeviceLayout(layout: layout, edit: edit, facts: .current)))
            ?? LayoutEdited(layout: layout, problem: nil)
    }

    func actions(matching search: String) -> [LayoutActionSection] {
        guard let shown else { return [] }
        return (try? core.query(OfferLayoutActions(layout: shown, search: search)))?.sections ?? []
    }

    func description(of id: UUID) -> LayoutPieceDescription? {
        // How Crest looks is among them, and so is where the piece stands, so
        // a change of either asks again.
        _ = (core.state.deviceAppearance, pickedFrames)
        guard let shown, let window, let facts = editorFacts else { return nil }
        return try? core.query(
            DescribeTouchLayoutPiece(
                drawn: StandTouchLayout(layout: shown, facts: window, editor: facts), facts: .current, id: id,
                button: button))
    }
}
