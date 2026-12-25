import SwiftUI

/// The grabbers on the edges and corners of the picked piece that move, and
/// the line between it and the piece it grows beside. A finger drags them as
/// a pointer does on the Mac, and what it makes reads out while it does.
struct MobileLayoutPieceGrips: View {
    // MARK: - Static Variables

    /// How far either side of its line a grabber takes a finger. It stands
    /// further out than in, so the piece itself can still be carried.
    private static let reach: CGFloat = 16
    private static let cornerReach: CGFloat = 20
    private static let outward: CGFloat = 5
    /// How far a grabber's drawing reaches past its line, for its shadow.
    private static let outset: CGFloat = 6
    /// How far below the piece's top the button at its corner reaches.
    private static let badgeDepth: CGFloat = 20
    /// How faint the other grabbers draw while one is held.
    private static let restingOpacity = 0.35
    private static let readoutGap: CGFloat = 14

    // MARK: - Variables

    let session: MobileLayoutEditorSession
    let ground: MobileLayoutGround

    // MARK: - Actions - Drawing

    var body: some View {
        if session.carried == nil, session.isPieceWhole {
            let placements = session.placements
            if let placement = placements.first(where: { $0.piece.id == session.selection }) {
                let line = shareLine(in: placements, for: placement)
                grips(of: placement, line: line)
                if let line { share(along: line) }
                readout(of: placement, line: line)
                    .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder private func grips(of placement: BrowserLayoutPlacement, line: BrowserLayoutEditorShareLine?)
        -> some View
    {
        // Where the share line stands at the end of the piece's run, it is
        // what moves that edge: a finger couldn't tell the two apart.
        let endsAtLine = line?.first.piece.id == placement.piece.id
        let offered = placement.grips.filter { !(endsAtLine && $0 == .run) }
        let beside = BrowserLayoutEditorGrip.Corners(
            leading: offered.contains(.leadingCorner), trailing: offered.contains(.corner))
        // The corners last, over the edges they meet.
        ForEach(offered.reversed(), id: \.self) { grip in
            let isUnderBadge =
                !grip.isCorner && grip.isLeading && !placement.piece.kind.isRequiredByTouch
            let badge = isUnderBadge ? placement.frame.minY + Self.badgeDepth : nil
            if let path = grip.path(
                of: placement, around: placement.frame, radius: MobileLayoutPieceEditing.cornerRadius, beside: beside,
                below: badge)
            {
                let isHeld = session.held == grip
                let bounds = path.boundingRect.insetBy(dx: -Self.outset, dy: -Self.outset)
                BrowserLayoutEditorGripMark(
                    path: path.offsetBy(dx: -bounds.minX, dy: -bounds.minY), isHovered: false, isHeld: isHeld,
                    isAtLimit: isHeld && session.hold?.isAtLimit == true
                )
                .frame(width: bounds.width, height: bounds.height)
                .flipsForRightToLeftLayoutDirection(true)
                .opacity(session.hold == nil || isHeld ? 1 : Self.restingOpacity)
                .position(x: bounds.midX, y: bounds.midY)
                let area = area(of: grip, on: placement, below: badge)
                handle(area) { session.hold(grip, of: placement, at: $0) }
            }
        }
    }

    @ViewBuilder private func share(along line: BrowserLayoutEditorShareLine) -> some View {
        let rect = line.rect
        Capsule()
            .fill(BrowserLayoutEditorGrabber.held)
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
            .allowsHitTesting(false)
        handle(line.hitRect(reach: Self.reach)) { _ in session.hold(line) }
    }

    /// Where a finger takes hold of something, and drags it. VoiceOver sizes
    /// the piece in its settings.
    private func handle(_ area: CGRect, lift: @escaping (CGPoint) -> Void) -> some View {
        Color.clear
            .contentShape(.rect)
            .frame(width: area.width, height: area.height)
            .gesture(
                MobileLayoutCarry(
                    lift: { lift(ground.reading($0)) }, move: { session.pull(to: ground.reading($0)) },
                    drop: { session.release(keeps: true) }, cancel: { session.release(keeps: false) })
            )
            .position(x: area.midX, y: area.midY)
            .accessibilityHidden(true)
    }

    // MARK: - Actions - Reading Out

    /// The size a finger is giving the piece, or how it splits the room.
    @ViewBuilder private func readout(of placement: BrowserLayoutPlacement, line: BrowserLayoutEditorShareLine?)
        -> some View
    {
        switch session.hold?.handle {
        case .grip:
            let span = placement.span
            BrowserLayoutEditorSizeChip(
                units: span.flatMap { $0.maximum > $0.minimum ? Int(placement.piece.units) : nil },
                columns: placement.columns == nil ? nil : placement.columnCount, canGrow: span?.grows ?? false,
                grows: placement.piece.grows, isAcross: placement.form.isAcross, isGrowHovered: false,
                isAtLimit: session.hold?.isAtLimit == true, placesGrow: { _ in }
            )
            .position(readoutPlace(of: placement))
        case .share:
            if let line {
                BrowserLayoutEditorShareChip(share: line.share)
                    .position(x: line.rect.midX, y: line.rect.midY)
            }
        case nil: EmptyView()
        }
    }

    /// Above the piece, clear of the finger on its edge, or under it where the
    /// window ends first.
    private func readoutPlace(of placement: BrowserLayoutPlacement) -> CGPoint {
        let away = Self.readoutGap + BrowserLayoutEditorReadout.height / 2
        let above = placement.frame.minY - away
        return CGPoint(x: placement.frame.midX, y: above > away ? above : placement.frame.maxY + away)
    }

    // MARK: - Actions - Measuring

    /// The line between the piece and the one it grows beside across a bar or
    /// a row. Down a side the window stands each piece as tall as what it
    /// holds and gives the open tabs the rest, so there is no share to drag.
    private func shareLine(in placements: [BrowserLayoutPlacement], for placement: BrowserLayoutPlacement)
        -> BrowserLayoutEditorShareLine?
    {
        guard placement.form.isAcross else { return nil }
        return .line(in: placements, for: placement.piece.id)
    }

    private func area(of grip: BrowserLayoutEditorGrip, on placement: BrowserLayoutPlacement, below badge: CGFloat?)
        -> CGRect
    {
        var area = grip.hitRect(
            of: placement, around: placement.frame, radius: MobileLayoutPieceEditing.cornerRadius, reach: Self.reach,
            cornerReach: Self.cornerReach)
        if grip.movesAcross(placement) { area.origin.x += grip.isLeading ? -Self.outward : Self.outward }
        if grip.movesBottom(placement) { area.origin.y += Self.outward }
        guard let badge, badge > area.minY else { return area }
        area.size.height -= badge - area.minY
        area.origin.y = badge
        return area
    }
}
