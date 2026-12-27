import SwiftUI
import ShotShelfCore

/// A grid tile is one source of a larger drag group on macOS 26+. The enclosing
/// `ShotDragContainerModifier` supplies the payload for the dragged selection;
/// every item in it exports its own file, so dragging three selected tiles to
/// the Finder produces three files. Older systems keep the single-payload
/// drag with a file representation.
struct ShotDragSourceModifier: ViewModifier {
    let shot: Shot
    let actionIDs: Set<String>

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content
                .draggable(containerItemID: shot.id)
        } else {
            content
                .draggable(
                    ShotDragItem(
                        primaryID: shot.id,
                        ids: Array(actionIDs).sorted(),
                        fileURL: shot.url
                    )
                ) {
                    DragPreviewView(count: actionIDs.count)
                }
        }
    }
}

/// Declares the modern multi-item drag container around the screenshot grid.
/// Its payload closure receives the identifiers chosen by SwiftUI from the
/// current selection; on older systems the modifier is a passthrough.
struct ShotDragContainerModifier: ViewModifier {
    let model: LibraryModel

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content
                .dragContainer(for: ShotDragItem.self) { ids in
                    model.dragItems(for: ids)
                }
                .dragContainerSelection(Array(model.selectedIDs))
        } else {
            content
        }
    }
}
