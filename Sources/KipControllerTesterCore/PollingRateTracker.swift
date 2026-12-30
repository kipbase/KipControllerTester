import Foundation

/// Sliding-window polling-rate estimator driven by snapshot timestamps.
public struct PollingRateTracker: Equatable, Sendable {
    /// Window length in seconds.
    public let window: TimeInterval
    private var samples: [TimeInterval] = []

    public init(window: TimeInterval = 1.0) {
        precondition(window > 0, "window must be positive")
        self.window = window
    }

    /// Records a sample timestamp (seconds) and prunes samples outside the window.
    public mutating func record(at timestamp: TimeInterval) {
        if let last = samples.last, timestamp < last {
            // Clock went backwards (e.g. provider reset); start over.
            samples.removeAll(keepingCapacity: true)
        }
        samples.append(timestamp)
        let cutoff = timestamp - window
        if let firstIndex = samples.firstIndex(where: { $0 >= cutoff }) {
            if firstIndex > 0 {
                samples.removeFirst(firstIndex)
            }
        } else {
            samples.removeAll(keepingCapacity: true)
            samples.append(timestamp)
        }
    }

    /// Estimated samples per second inside the window, or 0 when there are fewer than two samples.
    public var rate: Double {
        guard samples.count >= 2, let first = samples.first, let last = samples.last else {
            return 0
        }
        let span = last - first
        guard span > 0 else { return 0 }
        return Double(samples.count - 1) / span
    }

    public var sampleCount: Int {
        samples.count
    }

    public mutating func reset() {
        samples.removeAll(keepingCapacity: true)
    }
}
