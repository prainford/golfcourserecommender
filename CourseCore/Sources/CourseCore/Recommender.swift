import Foundation

public enum Factor: String, CaseIterable, Sendable {
    case performance = "Performance"
    case weather = "Weather"
    case distance = "Distance"
    case price = "Price"
}

public struct Recommendation: Identifiable, Sendable {
    public let course: Course
    /// Nil when the weather source failed for this course.
    public let weather: Weather?
    public let distanceKm: Double
    /// Each factor's score, 0 to 1. Weather is absent when it is unknown.
    public let factorScores: [Factor: Double]
    /// Overall score, 0 to 1.
    public let score: Double

    public var id: String { course.id }
}

/// Ranks courses by a weighted average of four 0-to-1 scores.
///
/// The weights and the limits in the scoring functions are first guesses, not tuned values.
public struct Recommender: Sendable {
    public static let defaultWeights: [Factor: Double] = [
        .performance: 0.35, .weather: 0.25, .distance: 0.20, .price: 0.20,
    ]

    public let weights: [Factor: Double]

    public init(weights: [Factor: Double] = Recommender.defaultWeights) {
        self.weights = weights
    }

    /// Loads courses and their weather, then returns them best first.
    /// A weather failure leaves that course ranked on its other factors.
    public func recommendations(
        from origin: Coordinate, courses: any CourseProvider, weather: any WeatherProvider
    ) async throws -> [Recommendation] {
        let all = try await courses.courses()
        let results = await withTaskGroup(of: Recommendation.self) { group in
            for course in all {
                group.addTask {
                    let current = try? await weather.currentWeather(for: course)
                    return recommend(course, weather: current, from: origin)
                }
            }
            var collected: [Recommendation] = []
            for await result in group { collected.append(result) }
            return collected
        }
        try Task.checkCancellation()
        return results.sorted { ($1.score, $0.course.name) < ($0.score, $1.course.name) }
    }

    public func recommend(
        _ course: Course, weather: Weather?, from origin: Coordinate
    ) -> Recommendation {
        let distance = origin.kilometers(to: course.coordinate)
        var scores: [Factor: Double] = [
            .performance: Self.performanceScore(course.performance),
            .distance: Self.distanceScore(kilometers: distance),
            .price: Self.priceScore(usd: course.priceUSD),
        ]
        if let weather { scores[.weather] = Self.weatherScore(weather) }

        // Dividing by the weights in use keeps a course with unknown weather comparable.
        var weighted = 0.0
        var totalWeight = 0.0
        for (factor, score) in scores {
            let weight = weights[factor] ?? 0
            weighted += score * weight
            totalWeight += weight
        }
        return Recommendation(
            course: course, weather: weather, distanceKm: distance, factorScores: scores,
            score: totalWeight > 0 ? weighted / totalWeight : 0
        )
    }

    /// Rating counts 50%, condition 30%, pace 20%. Pace is best at 3h30 and worst at 5h30.
    static func performanceScore(_ p: CoursePerformance) -> Double {
        let pace = clamp(1 - Double(p.roundMinutes - 210) / 120)
        return clamp(0.5 * p.rating / 5 + 0.3 * p.condition / 5 + 0.2 * pace)
    }

    /// Starts at 1 and loses points for rain, for wind above 15 km/h, and outside 15 to 27 °C.
    static func weatherScore(_ w: Weather) -> Double {
        let rain = 0.6 * clamp(w.rainChance)
        let wind = 0.4 * clamp((w.windKph - 15) / 35)
        let degreesOff = max(0, 15 - w.temperatureC, w.temperatureC - 27)
        let temperature = 0.4 * clamp(degreesOff / 15)
        return clamp(1 - rain - wind - temperature)
    }

    /// 1 when you are there, 0 at 80 km or more.
    static func distanceScore(kilometers: Double) -> Double {
        clamp(1 - kilometers / 80)
    }

    /// 1 when free, 0 at $200 or more.
    static func priceScore(usd: Double) -> Double {
        clamp(1 - usd / 200)
    }

    private static func clamp(_ value: Double) -> Double {
        min(1, max(0, value))
    }
}
