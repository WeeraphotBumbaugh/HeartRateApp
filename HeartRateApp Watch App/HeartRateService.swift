//
//  HeartRateService.swift
//  HeartRateApp
//
//
import Foundation
import Combine
import HealthKit

protocol HeartRateService {
    var bpmPublisher: AnyPublisher<Int, Never> { get }
    func requestAuthorization() async throws
    func start() async throws
    func stop()
}

func makeHeartRateService() -> HeartRateService {
#if targetEnvironment(simulator)
    return DemoHeartRateService()
#else
    return HKHealthStore.isHealthDataAvailable() ? LiveHeartRateService() : DemoHeartRateService()
#endif
}
