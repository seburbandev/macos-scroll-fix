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
    scaleAxis(event, by: vertical, line: .scrollWheelEventDeltaAxis1,
              point: .scrollWheelEventPointDeltaAxis1, fixed: .scrollWheelEventFixedPtDeltaAxis1)
    scaleAxis(event, by: horizontal, line: .scrollWheelEventDeltaAxis2,
              point: .scrollWheelEventPointDeltaAxis2, fixed: .scrollWheelEventFixedPtDeltaAxis2)
}

private func scaleAxis(
    _ event: CGEvent, by factor: Double, line: CGEventField, point: CGEventField, fixed: CGEventField
) {
    if factor == 1 { return }
    // Setting the line delta makes macOS recompute the other two, so read all first
    // and write the line delta first.
    let lineDelta = event.getDoubleValueField(line)
    let pointDelta = event.getDoubleValueField(point)
    let fixedDelta = event.getDoubleValueField(fixed)
    if lineDelta == 0, pointDelta == 0, fixedDelta == 0 { return }
    event.setIntegerValueField(line, value: Int64((lineDelta * factor).rounded()))
    event.setIntegerValueField(point, value: Int64((pointDelta * factor).rounded()))
    event.setDoubleValueField(fixed, value: fixedDelta * factor)
}
