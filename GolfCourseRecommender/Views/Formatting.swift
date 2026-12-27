import CourseCore
import Foundation

extension Course {
    var priceText: String {
        priceUSD.formatted(.currency(code: "USD").precision(.fractionLength(0)))
    }
}

extension CoursePerformance {
    var ratingText: String {
        rating.formatted(.number.precision(.fractionLength(1)))
    }

    var conditionText: String {
        condition.formatted(.number.precision(.fractionLength(1)))
    }

    var roundText: String {
        Duration.seconds(roundMinutes * 60)
            .formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}

extension Recommendation {
    /// Miles or kilometers, following the device's region.
    var distanceText: String {
        Measurement(value: distanceKm, unit: UnitLength.kilometers)
            .formatted(.measurement(width: .abbreviated, usage: .road))
    }
}

extension Weather {
    var temperatureText: String {
        Measurement(value: temperatureC, unit: UnitTemperature.celsius)
            .formatted(.measurement(
                width: .abbreviated, usage: .weather,
                numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    var windText: String {
        Measurement(value: windKph, unit: UnitSpeed.kilometersPerHour)
            .formatted(.measurement(
                width: .abbreviated, usage: .general,
                numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    var symbolName: String {
        switch sky {
        case .clear: "sun.max"
        case .cloudy: "cloud"
        case .rain: "cloud.rain"
        case .fog: "cloud.fog"
        }
    }
}
