//
//  DemoHeartRateService.swift
//  HeartRateApp
//
//
import Foundation
import Combine

final class DemoHeartRateService: HeartRateService {
    private let subject = PassthroughSubject<Int, Never>()
    private var timer: Timer?

    var bpmPublisher: AnyPublisher<Int, Never> { subject.eraseToAnyPublisher() }

    func requestAuthorization() async throws { /* no-op for demo */ }

    func start() async throws {
        // Ensure the timer is scheduled on the main run loop
        await MainActor.run {
            timer?.invalidate()
            var t: Double = 0
            let newTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                t += 1
                let bpm = 90 + Int(35 * sin(t/7)) + Int(18 * sin(t/2))
                self.subject.send(max(45, min(180, bpm)))
            }
            RunLoop.main.add(newTimer, forMode: .common)
            timer = newTimer
        }
    }

    func stop() {
        DispatchQueue.main.async { [weak self] in
            self?.timer?.invalidate()
            self?.timer = nil
        }
    }
}
