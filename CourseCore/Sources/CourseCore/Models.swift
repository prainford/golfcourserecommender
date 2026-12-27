import Foundation

public struct Coordinate: Hashable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Straight-line (great-circle) distance, not driving distance.
    public func kilometers(to other: Coordinate) -> Double {
        let earthRadius = 6371.0
        let lat1 = latitude * .pi / 180
        let lat2 = other.latitude * .pi / 180
        let dLat = lat2 - lat1
        let dLon = (other.longitude - longitude) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * earthRadius * asin(min(1, sqrt(a)))
    }
}

/// How a course typically plays, independent of today's weather.
public struct CoursePerformance: Hashable, Sendable {
    /// Average golfer rating, 0 to 5.
    public let rating: Double
    /// Typical course condition (greens, fairways), 0 to 5.
    public let condition: Double
    /// Typical time for a full 18-hole round.
    public let roundMinutes: Int

    public init(rating: Double, condition: Double, roundMinutes: Int) {
        self.rating = rating
        self.condition = condition
        self.roundMinutes = roundMinutes
    }
}

public struct Course: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let area: String
    public let coordinate: Coordinate
    public let par: Int
    public let performance: CoursePerformance
    /// Typical price for 18 holes, in US dollars.
    public let priceUSD: Double

    public init(
        id: String, name: String, area: String, coordinate: Coordinate,
        par: Int, performance: CoursePerformance, priceUSD: Double
    ) {
        self.id = id
        self.name = name
        self.area = area
        self.coordinate = coordinate
        self.par = par
        self.performance = performance
        self.priceUSD = priceUSD
    }
}

public struct Weather: Hashable, Sendable {
    public enum Sky: String, Sendable {
        case clear = "Clear"
        case cloudy = "Cloudy"
        case rain = "Rain"
        case fog = "Fog"
    }

    public let sky: Sky
    public let temperatureC: Double
    public let windKph: Double
    /// Chance of rain, 0 to 1.
    public let rainChance: Double

    public init(sky: Sky, temperatureC: Double, windKph: Double, rainChance: Double) {
        self.sky = sky
        self.temperatureC = temperatureC
        self.windKph = windKph
        self.rainChance = rainChance
    }
}
