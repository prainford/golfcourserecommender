import CourseCore
import SwiftUI

@main
struct GolfCourseRecommenderApp: App {
    // Replace the two sample providers here when real data sources exist.
    @State private var model = CourseListModel(
        courses: SampleCourseProvider(),
        weather: SampleWeatherProvider()
    )

    var body: some Scene {
        WindowGroup {
            CourseListView(model: model)
        }
    }
}
