import Foundation
import Combine

class TimerViewModel: ObservableObject {
    // 4-digit buffer [mm1, mm2, ss1, ss2] — e.g. 02:35 = [0,2,3,5]
    @Published private var digitBuffer: [Int] = [0, 0, 0, 0]
    @Published var remainingSeconds: Int = 0
    @Published var isRunning: Bool = false
    @Published var showPanda: Bool = false

    private var cancellable: AnyCancellable?

    /// Display for the editable input state, e.g. "02:35"
    var inputDisplay: String {
        String(format: "%d%d:%d%d",
               digitBuffer[0], digitBuffer[1],
               digitBuffer[2], digitBuffer[3])
    }

    var timeDisplay: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    var canStart: Bool {
        bufferToSeconds() > 0 || remainingSeconds > 0
    }

    var isLowTime: Bool {
        remainingSeconds <= 10 && remainingSeconds > 0 && isRunning
    }

    /// Push a digit onto the right of the buffer, shifting others left.
    /// e.g. push(5) on [0,0,0,0] → [0,0,0,5]; then push(3) → [0,0,5,3]
    func pushDigit(_ d: Int) {
        digitBuffer = [digitBuffer[1], digitBuffer[2], digitBuffer[3], d]
    }

    /// Remove the last digit, shifting remaining right.
    func popDigit() {
        digitBuffer = [0, digitBuffer[0], digitBuffer[1], digitBuffer[2]]
    }

    func toggleStartStop() {
        isRunning ? stop() : start()
    }

    func start() {
        if remainingSeconds == 0 {
            let total = bufferToSeconds()
            guard total > 0 else { return }
            remainingSeconds = total
        }
        isRunning = true
        cancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    func stop() {
        cancellable?.cancel()
        cancellable = nil
        isRunning = false
    }

    func reset() {
        stop()
        remainingSeconds = 0
        digitBuffer = [0, 0, 0, 0]
        showPanda = false
    }

    private func bufferToSeconds() -> Int {
        (digitBuffer[0] * 10 + digitBuffer[1]) * 60
            + (digitBuffer[2] * 10 + digitBuffer[3])
    }

    private func tick() {
        guard remainingSeconds > 0 else { return }
        remainingSeconds -= 1
        if remainingSeconds == 0 {
            stop()
            showPanda = true
        }
    }
}
