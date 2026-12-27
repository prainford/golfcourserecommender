import XCTest
@testable import CourseCore

final class RecommenderTests: XCTestCase {
    private let recommender = Recommender()
    private let niceDay = Weather(sky: .clear, temperatureC: 21, windKph: 8, rainChance: 0)

    private func course(
        id: String = "c", latitude: Double = 0, rating: Double = 4, price: Double = 100
    ) -> Course {
        Course(
            id: id, name: id, area: "", coordinate: .init(latitude: latitude, longitude: 0), par: 72,
            performance: .init(rating: rating, condition: 4, roundMinutes: 250), priceUSD: price)
    }

    private func score(_ course: Course, _ weather: Weather?) -> Double {
        recommender.recommend(course, weather: weather, from: .init(latitude: 0, longitude: 0)).score
    }

    func testDistanceMatchesKnownValue() {
        let sanFrancisco = Coordinate(latitude: 37.7749, longitude: -122.4194)
        let losAngeles = Coordinate(latitude: 34.0522, longitude: -118.2437)
        XCTAssertEqual(sanFrancisco.kilometers(to: losAngeles), 559, accuracy: 2)
    }

    func testEachFactorMovesTheScoreTheRightWay() {
        let base = score(course(), niceDay)
        XCTAssertGreaterThan(score(course(rating: 5), niceDay), base)
        XCTAssertLessThan(score(course(latitude: 0.3), niceDay), base)
        XCTAssertLessThan(score(course(price: 150), niceDay), base)
        let storm = Weather(sky: .rain, temperatureC: 5, windKph: 50, rainChance: 1)
        XCTAssertLessThan(score(course(), storm), base)
    }

    func testScoresStayInRangeAtExtremes() {
        let extreme = Weather(sky: .rain, temperatureC: -30, windKph: 200, rainChance: 1)
        let result = recommender.recommend(
            course(latitude: 80, rating: 0, price: 5000), weather: extreme,
            from: .init(latitude: -80, longitude: 180))
        for value in result.factorScores.values { XCTAssertTrue((0...1).contains(value)) }
        XCTAssertTrue((0...1).contains(result.score))
    }

    func testUnknownWeatherIsLeftOutRatherThanScoredZero() {
        let result = recommender.recommend(
            course(), weather: nil, from: .init(latitude: 0, longitude: 0))
        XCTAssertNil(result.factorScores[.weather])
        let worst = Weather(sky: .rain, temperatureC: -30, windKph: 200, rainChance: 1)
        XCTAssertGreaterThan(result.score, score(course(), worst))
    }

    func testWeatherFailureKeepsTheCourse() async throws {
        struct FailingWeather: WeatherProvider {
            func currentWeather(for course: Course) async throws -> Weather {
                throw URLError(.notConnectedToInternet)
            }
        }
        let results = try await recommender.recommendations(
            from: SampleData.origin, courses: SampleCourseProvider(), weather: FailingWeather())
        XCTAssertEqual(results.count, SampleData.entries.count)
        XCTAssertTrue(results.allSatisfy { $0.weather == nil })
    }

    func testSampleDataIsRankedBestFirstAndLabelled() async throws {
        let results = try await recommender.recommendations(
            from: SampleData.origin, courses: SampleCourseProvider(),
            weather: SampleWeatherProvider())
        XCTAssertEqual(results.map(\.score), results.map(\.score).sorted(by: >))
        XCTAssertTrue(results.allSatisfy { $0.weather != nil })
        XCTAssertTrue(results.allSatisfy { $0.course.name.hasPrefix("Sample ") })
    }
}
