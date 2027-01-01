import CoreGraphics

/// Trackpad scrolls always carry a gesture or momentum phase; mouse wheels never do.
/// This also holds for wheels smoothed by drivers such as Logi Options+.
/// (Apple's Magic Mouse reports phases too, so it is treated as a trackpad.)
func isMouseWheel(_ event: CGEvent) -> Bool {
    event.getIntegerValueField(.scrollWheelEventScrollPhase) == 0
        && event.getIntegerValueField(.scrollWheelEventMomentumPhase) == 0
}

/// Multiplies each axis of a scroll event. -1 reverses it, 2 doubles it, 1 leaves it alone.
func scale(_ event: CGEvent, vertical: Double, horizontal: Double) {
    let axes: [(factor: Double, line: CGEventField, point: CGEventField, fixed: CGEventField)] = [
        (vertical, .scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1),
        (horizontal, .scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2),
    ]
    for axis in axes where axis.factor != 1 {
        // Setting the line delta makes macOS recompute the other two, so read all first
        // and write the line delta first.
        let line = event.getDoubleValueField(axis.line)
        let point = event.getDoubleValueField(axis.point)
        let fixed = event.getDoubleValueField(axis.fixed)
        event.setIntegerValueField(axis.line, value: Int64((line * axis.factor).rounded()))
        event.setIntegerValueField(axis.point, value: Int64((point * axis.factor).rounded()))
        event.setDoubleValueField(axis.fixed, value: fixed * axis.factor)
    }
}
