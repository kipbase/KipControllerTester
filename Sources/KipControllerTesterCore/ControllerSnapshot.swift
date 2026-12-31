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

    /// First finger on the touchpad in normalized `-1...1` coordinates, `nil` when not touching.
    public var touchPrimary: SIMD2<Float>?
    /// Second finger on the touchpad in normalized `-1...1` coordinates, `nil` when not touching.
    public var touchSecondary: SIMD2<Float>?
    /// Gyroscope rotation rate in radians/second (x, y, z).
    public var gyro: SIMD3<Float>
    /// Accelerometer reading in G (x, y, z).
    public var accel: SIMD3<Float>
    /// IDs of pressed ``ExtraButton`` elements reported by the input profile.
    public var extraButtons: Set<String>

    public init(
        buttons: Set<ControllerButton> = [],
        leftStick: SIMD2<Float> = .zero,
        rightStick: SIMD2<Float> = .zero,
        leftTrigger: Float = 0,
        rightTrigger: Float = 0,
        timestamp: TimeInterval = 0,
        touchPrimary: SIMD2<Float>? = nil,
        touchSecondary: SIMD2<Float>? = nil,
        gyro: SIMD3<Float> = .zero,
        accel: SIMD3<Float> = .zero,
        extraButtons: Set<String> = []
    ) {
        self.buttons = buttons
        self.leftStick = leftStick
        self.rightStick = rightStick
        self.leftTrigger = leftTrigger
        self.rightTrigger = rightTrigger
        self.timestamp = timestamp
        self.touchPrimary = touchPrimary
        self.touchSecondary = touchSecondary
        self.gyro = gyro
        self.accel = accel
        self.extraButtons = extraButtons
    }
}
