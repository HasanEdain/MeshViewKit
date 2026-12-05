import AppKit
import SwiftUI

/// Hears two-finger trackpad drags over the view it backs and reports each
/// step as a pan, in points (x right, y down, as a scrolled document's
/// content moves, so it follows the user's natural-scrolling choice).
/// SwiftUI has no gesture for scroll events on macOS, so this watches them
/// with a local event monitor, taking only those over its own bounds; clicks,
/// drags and pinches pass by untouched. A mouse wheel (no precise deltas)
/// and the coasting after the fingers lift (momentum) are left alone, so the
/// view stops where the fingers stop.
struct TrackpadPan: NSViewRepresentable {

    let onPan: (SIMD2<Double>) -> Void

    func makeNSView(context: Context) -> PanWatcher {
        let view = PanWatcher()
        view.onPan = onPan
        return view
    }

    func updateNSView(_ view: PanWatcher, context: Context) {
        view.onPan = onPan
    }

    /// The view that owns the monitor: installed while it is in a window,
    /// removed when it leaves one.
    final class PanWatcher: NSView {

        var onPan: (SIMD2<Double>) -> Void = { _ in }
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                guard let self, self.takes(event) else { return event }
                self.onPan(SIMD2(Double(event.scrollingDeltaX), Double(event.scrollingDeltaY)))
                return nil
            }
        }

        /// A trackpad's own two-finger drag over this view, in this window.
        private func takes(_ event: NSEvent) -> Bool {
            event.window === window && event.hasPreciseScrollingDeltas && event.momentumPhase.isEmpty
                && bounds.contains(convert(event.locationInWindow, from: nil))
        }

        /// It only watches; clicks go to whatever is beneath.
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}
