import CoreMotion
import simd

final class MotionService {
    private let manager = CMMotionManager()
    var isAvailable: Bool { manager.isDeviceMotionAvailable }
    var isActive: Bool { manager.isDeviceMotionActive }

    func start(onSample: @escaping (MotionSample) -> Void, onError: @escaping (String) -> Void) {
        guard isAvailable else { return onError("Motion sensors are unavailable on this device.") }
        guard !isActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 50
        manager.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { m, error in
            if let error { return onError("Sensor error: \(error.localizedDescription)") }
            guard let m else { return }
            let q = m.attitude.quaternion
            let g = SIMD3(m.gravity.x, m.gravity.y, m.gravity.z)
            var att = simd_quatd(ix: q.x, iy: q.y, iz: q.z, r: q.w)
            // Make sure the quaternion maps device -> reference: it must predict measured gravity.
            let down = SIMD3<Double>(0, 0, -1)
            if simd_distance(att.conjugate.act(down), g) > simd_distance(att.act(down), g) {
                att = att.conjugate
            }
            onSample(MotionSample(
                attitude: att, gravity: g,
                acceleration: SIMD3(m.userAcceleration.x, m.userAcceleration.y, m.userAcceleration.z),
                rotation: SIMD3(m.rotationRate.x, m.rotationRate.y, m.rotationRate.z)))
        }
    }
    func stop() { manager.stopDeviceMotionUpdates() }
}
