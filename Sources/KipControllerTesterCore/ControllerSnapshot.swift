import Foundation

/// A single sample of controller input at one point in time.
public struct ControllerSnapshot: Equatable, Sendable {
    public var buttons: Set<ControllerButton>
    public var leftStick: SIMD2<Float>
    public var rightStick: SIMD2<Float>
    public var leftTrigger: Float
    public var rightTrigger: Float
    /// Provider clock in seconds (`CACurrentMediaTime()`-compatible), used for polling-rate stats.
    public var timestamp: TimeInterval

    public init(
        buttons: Set<ControllerButton> = [],
        leftStick: SIMD2<Float> = .zero,
        rightStick: SIMD2<Float> = .zero,
        leftTrigger: Float = 0,
        rightTrigger: Float = 0,
        timestamp: TimeInterval = 0
    ) {
        self.buttons = buttons
        self.leftStick = leftStick
        self.rightStick = rightStick
        self.leftTrigger = leftTrigger
        self.rightTrigger = rightTrigger
        self.timestamp = timestamp
    }
}
