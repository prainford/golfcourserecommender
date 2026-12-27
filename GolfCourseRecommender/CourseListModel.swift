import CourseCore
import Foundation
import Observation

@MainActor
@Observable
final class CourseListModel {
    enum State {
        case loading
        case loaded([Recommendation])
        case failed(String)
    }

    private(set) var state: State = .loading
    private(set) var originName = SampleData.originName
    private(set) var isLocating = false
    var locationError: String?

    private var origin = SampleData.origin
    private let courses: any CourseProvider
    private let weather: any WeatherProvider
    private let recommender = Recommender()
    private let locator = LocationFetcher()

    init(courses: any CourseProvider, weather: any WeatherProvider) {
        self.courses = courses
        self.weather = weather
    }

    func load() async {
        do {
            let results = try await recommender.recommendations(
                from: origin, courses: courses, weather: weather)
            state = .loaded(results)
        } catch is CancellationError {
            return
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func useCurrentLocation() async {
        guard !isLocating else { return }
        isLocating = true
        defer { isLocating = false }
        do {
            origin = try await locator.currentLocation()
            originName = "your location"
            await load()
        } catch {
            locationError = error.localizedDescription
        }
    }
}
