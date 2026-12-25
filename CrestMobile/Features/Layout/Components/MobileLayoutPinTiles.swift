import SwiftUI

/// The shown Space's pinned tabs as the sidebar's tiles, for a side without
/// the open tabs. The editor keeps a place for them while a Space has none.
struct MobileLayoutPinTiles: View {
    // MARK: - Variables

    let piece: LayoutPiece
    let context: MobileLayoutPieceContext

    var body: some View {
        if let space = context.shownSpace, !context.spaceAccess.isLocked(space), let list = context.list(of: space) {
            Group {
                if space.shownPins.isEmpty, context.isArranging {
                    MobileLayoutStandIn(piece: piece)
                } else {
                    BrowserPinnedTabsDropSection(context: list)
                        .equatable()
                        .environment(
                            \.browserPinnedTabArrangement,
                            BrowserPinnedTabArrangement(
                                holds: context.sizing(of: piece)?.tileRows, showsPlaces: context.isArranging))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
