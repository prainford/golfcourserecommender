import Foundation

/// SAMPLE DATA: every course, price, rating and weather reading here is made up.
/// The coordinates are points around San Francisco, not real golf courses.
public enum SampleData {
    public static let origin = Coordinate(latitude: 37.7749, longitude: -122.4194)
    public static let originName = "San Francisco"

    static let entries: [(course: Course, weather: Weather)] = [
        entry("sample-1", "Sample Harbor Links", "North shore", 37.86, -122.49, par: 72,
              rating: 4.6, condition: 4.4, minutes: 265, price: 145,
              .init(sky: .cloudy, temperatureC: 16, windKph: 28, rainChance: 0.10)),
        entry("sample-2", "Sample Oak Valley", "East hills", 37.83, -122.18, par: 71,
              rating: 4.2, condition: 4.0, minutes: 250, price: 68,
              .init(sky: .clear, temperatureC: 21, windKph: 10, rainChance: 0.0)),
        entry("sample-3", "Sample City Nine Plus", "City west", 37.76, -122.48, par: 68,
              rating: 3.6, condition: 3.2, minutes: 235, price: 42,
              .init(sky: .fog, temperatureC: 13, windKph: 18, rainChance: 0.15)),
        entry("sample-4", "Sample Ridge Club", "South peninsula", 37.45, -122.27, par: 72,
              rating: 4.8, condition: 4.8, minutes: 255, price: 190,
              .init(sky: .clear, temperatureC: 22, windKph: 12, rainChance: 0.0)),
        entry("sample-5", "Sample Marsh Creek", "Far east", 37.92, -121.75, par: 72,
              rating: 3.9, condition: 3.7, minutes: 290, price: 55,
              .init(sky: .clear, temperatureC: 31, windKph: 14, rainChance: 0.0)),
        entry("sample-6", "Sample Redwood Hollow", "North inland", 38.10, -122.60, par: 70,
              rating: 4.3, condition: 3.9, minutes: 245, price: 75,
              .init(sky: .rain, temperatureC: 12, windKph: 22, rainChance: 0.80)),
    ]

    private static func entry(
        _ id: String, _ name: String, _ area: String, _ latitude: Double, _ longitude: Double,
        par: Int, rating: Double, condition: Double, minutes: Int, price: Double,
        _ weather: Weather
    ) -> (course: Course, weather: Weather) {
        let performance = CoursePerformance(
            rating: rating, condition: condition, roundMinutes: minutes)
        let course = Course(
            id: id, name: name, area: area,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            par: par, performance: performance, priceUSD: price)
        return (course, weather)
    }
}

public struct SampleCourseProvider: CourseProvider {
    public init() {}

    public func courses() async throws -> [Course] {
        SampleData.entries.map(\.course)
    }
}

public struct SampleWeatherProvider: WeatherProvider {
    public struct UnknownCourse: Error {}

    public init() {}

    public func currentWeather(for course: Course) async throws -> Weather {
        guard let entry = SampleData.entries.first(where: { $0.course.id == course.id }) else {
            throw UnknownCourse()
        }
        return entry.weather
    }
}
