import UIKit

/// The layout counts its sides from the window's leading edge, while a person
/// knows them as left and right, which are what the core names them.
extension LayoutEdge {
    /// The edge as a person sees it, whose name and symbol it goes by.
    @MainActor var seen: LayoutEdge {
        UIApplication.shared.userInterfaceLayoutDirection == .rightToLeft ? BrowserLayoutEdit.mirrored(self) : self
    }
}

extension LayoutCorner {
    /// The corner as a person sees it, whose name and symbol it goes by.
    @MainActor var seen: LayoutCorner {
        UIApplication.shared.userInterfaceLayoutDirection == .rightToLeft ? BrowserLayoutEdit.mirrored(self) : self
    }
}
