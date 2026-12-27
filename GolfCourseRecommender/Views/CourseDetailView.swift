import CourseCore
import SwiftUI

struct CourseDetailView: View {
    let recommendation: Recommendation

    private var course: Course { recommendation.course }

    var body: some View {
        List {
            Section("Match") {
                LabeledContent("Overall") {
                    Text(recommendation.score, format: .percent.precision(.fractionLength(0)))
                        .fontWeight(.semibold)
                }
                ForEach(Factor.allCases, id: \.self) { factor in
                    if let score = recommendation.factorScores[factor] {
                        ProgressView(value: score) { Text(factor.rawValue) }
                    }
                }
            }

            Section("Typical performance") {
                LabeledContent("Golfer rating", value: "\(course.performance.ratingText) of 5")
                LabeledContent("Course condition", value: "\(course.performance.conditionText) of 5")
                LabeledContent("Round time", value: course.performance.roundText)
            }

            Section("Current weather") {
                if let weather = recommendation.weather {
                    LabeledContent("Sky") {
                        Label(weather.sky.rawValue, systemImage: weather.symbolName)
                    }
                    LabeledContent("Temperature", value: weather.temperatureText)
                    LabeledContent("Wind", value: weather.windText)
                    LabeledContent("Chance of rain") {
                        Text(weather.rainChance, format: .percent.precision(.fractionLength(0)))
                    }
                } else {
                    Text("Weather is unavailable, so it isn't part of the match.")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                LabeledContent("Distance", value: recommendation.distanceText)
                LabeledContent("Price for 18 holes", value: course.priceText)
                LabeledContent("Area", value: course.area)
                LabeledContent("Par", value: course.par.formatted())
            } header: {
                Text("Getting there and price")
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Distance is a straight line, not a driving route.")
                    SampleDataNotice()
                }
            }
        }
        .navigationTitle(course.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
