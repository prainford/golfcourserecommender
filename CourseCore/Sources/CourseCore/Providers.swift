import Foundation

/// Supplies courses. Implement this to replace the sample data with a real source.
public protocol CourseProvider: Sendable {
    func courses() async throws -> [Course]
}

/// Supplies current weather. Implement this to replace the sample data with a real source.
public protocol WeatherProvider: Sendable {
    func currentWeather(for course: Course) async throws -> Weather
}
