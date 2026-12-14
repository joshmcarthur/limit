/// Decides when to tell the driver the limit has dropped. It says yes once per drop, and only when the driver
/// is over the new limit by the "over" tolerance, so it never sounds for a driver who is already slow enough.
///
/// Fed the confirmed limit (already debounced by `ZoneConfirmer`), so one stray fix near a boundary can't
/// set it off.
public struct LimitDropDetector: Equatable, Sendable {
    private var previous: Int?

    public init() {}

    /// `limit` is the confirmed limit in km/h, or nil when the sign has no number to compare (no fix, no
    /// data, a variable sign). `speed` is whole km/h as displayed.
    public mutating func observe(limit: Int?, speed: Int?, tolerance: Int) -> Bool {
        guard let limit else {
            // After a gap the first limit seen is not a drop from anything.
            previous = nil
            return false
        }
        defer { previous = limit }
        guard let previous, limit < previous, let speed else { return false }
        return speed - limit >= tolerance
    }

    public mutating func reset() { previous = nil }
}
