import simd

/// Phone: portrait, top up, back of phone on the lower back, screen facing away.
/// Device axes: x = wearer's right, y = up the spine, z = out behind the wearer.
struct Angles {
    let flexion, side, twist: Double   // degrees; flexion is + forwards, - backwards
    var offPlane: Bool { abs(side) > 15 || abs(twist) > 20 }

    init(reference: simd_quatd, current: simd_quatd) {
        var d = reference.conjugate * current   // change, in the calibrated body frame
        if d.real < 0 { d = simd_quatd(vector: -d.vector) }
        func about(_ v: Double) -> Double { 2 * atan2(v, d.real) * 180 / .pi }
        flexion = -about(d.imag.x)   // forward tipping is a negative turn about +x
        twist = about(d.imag.y)
        side = about(d.imag.z)
    }
}

struct MotionSample {
    let attitude: simd_quatd   // device -> reference
    let gravity, acceleration, rotation: SIMD3<Double>
    var isValid: Bool {
        let v = [attitude.vector.x, attitude.vector.y, attitude.vector.z, attitude.vector.w,
                 gravity.x, gravity.y, gravity.z]
        return v.allSatisfy(\.isFinite) && abs(simd_length(gravity) - 1) < 0.1
    }
    var isStill: Bool { simd_length(rotation) < 0.08 && simd_length(acceleration) < 0.05 }
}
