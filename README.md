# Goniometer
Estimates lumbar forward flexion with an iPhone. A prototype, not a medical device.
MVVM: Models (samples, angle maths, sessions), ViewModels, Views, Services (CoreMotion, Keychain).

## Run / install (Xcode 16+, iOS 16+)
Open Goniometer.xcodeproj, set your Team under Signing & Capabilities, connect the iPhone,
enable Developer Mode, press Run. IPA: Product > Archive > Distribute App
(Ad Hoc / Development export needs a paid Apple Developer account).

## Placement and use
Portrait, top up, back of phone flat on the centre of the lower back, screen facing away.
Stand still, Calibrate, Start, bend, return, Stop. A helper makes this much easier.

## Calculation
CMDeviceMotion attitude at 50 Hz. change = conjugate(reference) * current.
Flexion = -twist about device x; side bend = twist about z; twist = about y.
Low-pass factor 0.12. Samples with side > 15° or twist > 20° are not recorded.
Calibration needs 1 s of stillness (< 0.08 rad/s, < 0.05 g) and an upright phone.

## Limitations
- The phone measures the tilt of the spot it touches, which includes hip flexion. It does not isolate lumbar motion.
- Phone or clothing movement, and a curved back, add error. Accuracy has not been validated.
- Touching Stop can nudge the phone. Leaving the app cancels the recording.
- Sessions saved by the earlier version used an unsigned angle and are not comparable.
- Accounts are local to one phone; no password reset.

## Physical-device tests (NOT YET RUN)
- [ ] Upright after calibration reads about 0°
- [ ] Forward bend is positive, backward negative (if reversed, flip the sign in Models/Orientation.swift)
- [ ] Back upright returns near 0°
- [ ] Side bend and twist are not recorded as flexion
- [ ] Calibration rejected while moving
- [ ] Start disabled before calibration
- [ ] Stop shows min, max, range (compare with a protractor)
- [ ] History and login survive an app restart
