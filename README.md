# Golf Course Recommender

An iOS app that recommends golf courses using typical course performance, current weather, distance from you, and price.

This is a first version. **All courses, prices, ratings and weather in it are made-up sample data.**

## Run it

You need a Mac with Xcode 16 or later.

1. Open `GolfCourseRecommender.xcodeproj`.
2. Choose an iPhone simulator running iOS 17 or later.
3. Press Run (⌘R).

To run on your own iPhone, select the app target, open **Signing & Capabilities**, pick your team, and change the bundle identifier from `com.example.GolfCourseRecommender` to one of your own.

The app starts from San Francisco, where the sample courses are placed. Tap the location button to measure from where you are. If you are far from there, every distance will be long.

To run the tests for the ranking code:

```sh
swift test --package-path CourseCore
```

## How it fits together

- `CourseCore/` is a Swift package with the course model, the ranking and the sample data. It has no user interface code.
- `GolfCourseRecommender/` is the SwiftUI app: the course list, the detail screen and the location lookup.

The app reads data through two protocols in `CourseCore/Sources/CourseCore/Providers.swift`: `CourseProvider` and `WeatherProvider`. To use a real source, write a type that conforms to one of them and pass it in `GolfCourseRecommenderApp.swift`.

## Ranking

Each course gets a score from 0 to 1 for each factor, and the match is their weighted average: performance 35%, weather 25%, distance 20%, price 20%. If weather can't be loaded for a course, it is ranked on the other three.

The weights and limits are first guesses. They are in `CourseCore/Sources/CourseCore/Recommender.swift`.
