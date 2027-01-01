import SwiftUI
import simd

final class MeasureViewModel: ObservableObject {
    enum Phase { case idle, calibrated, measuring }
    @Published private(set) var phase = Phase.idle
    @Published private(set) var angle = 0.0
    @Published private(set) var result: Session?
    @Published private(set) var message = "Stand upright, then Calibrate."

    private let motion = MotionService()
    private var recent: [MotionSample] = []   // last second
    private var reference: simd_quatd?
    private var low = 0.0, high = 0.0, count = 0
    private var lastSample = Date.distantPast

    var wholeDegrees: Int { Int(angle.rounded()) }

    func appear() {
        motion.start(onSample: { [weak self] in self?.receive($0) },
                     onError: { [weak self] in self?.reset($0) })
    }
    func disappear() { if phase != .measuring { suspend() } }
    /// Backgrounding invalidates the reference and any unfinished recording.
    func suspend() {
        motion.stop()
        reset("Stand upright, then Calibrate.")
    }
    private func reset(_ text: String) {
        motion.stop()
        phase = .idle; reference = nil; recent = []; angle = 0
        message = text
        UIApplication.shared.isIdleTimerDisabled = false
    }
    private func receive(_ s: MotionSample) {
        guard s.isValid else { return }
        lastSample = Date()
        recent.append(s)
        if recent.count > 50 { recent.removeFirst() }
        guard let reference else { return }
        let a = Angles(reference: reference, current: s.attitude)
        angle += (a.flexion - angle) * 0.12   // low-pass, about 0.15 s at 50 Hz
        guard phase == .measuring else { return }
        if a.offPlane {
            message = "Side bend or twist detected. Not recorded."
        } else {
            message = "Measuring…"
            low = min(low, angle); high = max(high, angle); count += 1
        }
    }
    func calibrate() {
        guard phase != .measuring else { return }
        if !motion.isActive { appear() }
        guard let s = recent.last, recent.count == 50, Date().timeIntervalSince(lastSample) < 0.5 else {
            message = "Waiting for sensor readings. Try again."; return
        }
        guard recent.allSatisfy(\.isStill) else { message = "Hold steady before calibration"; return }
        guard s.gravity.y < -0.8 else { message = "Hold the phone upright, top end up."; return }
        reference = s.attitude
        angle = 0; low = 0; high = 0; count = 0; result = nil
        phase = .calibrated
        message = "Calibrated. Press Start."
    }
    func start() {
        guard phase == .calibrated else { return }
        low = angle; high = angle; count = 0; result = nil
        phase = .measuring
        message = "Measuring…"
        UIApplication.shared.isIdleTimerDisabled = true
    }
    /// Returns nil if there is nothing valid to save. A new calibration is needed afterwards.
    func stop() -> Session? {
        guard phase == .measuring else { return nil }
        let s = count >= 25 ? Session(minAngle: Int(low.rounded()), maxAngle: Int(high.rounded())) : nil
        reset(s == nil ? "Too short to save. Calibrate and try again." : "Saved. Calibrate before the next one.")
        result = s
        appear()
        return s
    }
}
