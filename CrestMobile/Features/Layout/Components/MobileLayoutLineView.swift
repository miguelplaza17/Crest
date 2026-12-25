import SwiftUI

/// A line of a side: one item across it, or those that stand side by side, each
/// over the columns it takes.
struct MobileLayoutLineView<ItemView: View>: View {
    // MARK: - Variables

    let line: BrowserLayoutLine
    let isRail: Bool
    /// The columns the side stands on.
    let grid: LayoutGrid
    /// The room the window's own buttons take at the line's start.
    var startInset: CGFloat = 0
    let context: MobileLayoutPieceContext
    @ViewBuilder let itemView: (LayoutItem) -> ItemView

    var body: some View {
        Group {
            if isRail || line.isWhole(of: grid.count) {
                itemView(line.places[0].item)
            } else {
                BrowserLayoutLineFit(line: line, grid: columns) {
                    ForEach(line.places) { itemView($0.item) }
                }
                .environment(\.sharesLayoutLine, true)
            }
        }
        .padding(context.windowButtonsSide, startInset)
    }

    // MARK: - Actions - Reading

    /// The side's columns, each narrower beside the window's own buttons.
    private var columns: BrowserLayoutGrid {
        BrowserLayoutGrid(
            column: CGFloat(grid.column) - startInset / CGFloat(max(1, grid.count)), gap: CGFloat(grid.gap))
    }
}

extension EnvironmentValues {
    /// Whether a piece down a side stands beside others on its line.
    @Entry var sharesLayoutLine = false
}
