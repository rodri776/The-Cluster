import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            if #available(iOS 16.1, *) {
                ContentView()
                    .fontDesign(.serif)
            } else {
                ContentView()
            }
        }
    }
}
