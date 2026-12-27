import CourseCore
import SwiftUI

struct CourseListView: View {
    @Bindable var model: CourseListModel

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Courses for you")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            Task { await model.useCurrentLocation() }
                        } label: {
                            Label("Use my location", systemImage: "location")
                        }
                        .disabled(model.isLocating)
                    }
                }
        }
        .task { await model.load() }
        .alert(
            "Couldn't get your location",
            isPresented: Binding(
                get: { model.locationError != nil },
                set: { if !$0 { model.locationError = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.locationError ?? "")
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("Loading courses")
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load courses", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { Task { await model.load() } }
            }
        case .loaded(let recommendations):
            List {
                Section {
                    ForEach(recommendations) { recommendation in
                        NavigationLink {
                            CourseDetailView(recommendation: recommendation)
                        } label: {
                            CourseRow(recommendation: recommendation)
                        }
                    }
                } header: {
                    Text("Distances from \(model.originName)")
                        .textCase(nil)
                } footer: {
                    SampleDataNotice()
                }
            }
            .refreshable { await model.load() }
        }
    }
}

struct SampleDataNotice: View {
    var body: some View {
        Label(
            "Sample data. These courses, prices and weather are made up.",
            systemImage: "info.circle"
        )
    }
}

private struct CourseRow: View {
    let recommendation: Recommendation

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.course.name)
                    .font(.headline)
                HStack(spacing: 12) {
                    Text(recommendation.distanceText)
                    Text(recommendation.course.priceText)
                    if let weather = recommendation.weather {
                        Label(weather.temperatureText, systemImage: weather.symbolName)
                            .accessibilityLabel("\(weather.sky.rawValue), \(weather.temperatureText)")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            Spacer()
            Text(recommendation.score, format: .percent.precision(.fractionLength(0)))
                .font(.title3.monospacedDigit().weight(.semibold))
                .accessibilityLabel(
                    "Match \(recommendation.score.formatted(.percent.precision(.fractionLength(0))))")
        }
    }
}

#Preview {
    CourseListView(
        model: CourseListModel(courses: SampleCourseProvider(), weather: SampleWeatherProvider()))
}
