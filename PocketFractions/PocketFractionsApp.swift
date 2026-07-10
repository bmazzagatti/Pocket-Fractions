import SwiftUI

@main
struct PocketFractionsApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
  @State private var showSplash = true
  
  var body: some View {
    ZStack {
      ContentView()
        .opacity(showSplash ? 0 : 1)
      
      if showSplash {
        SplashView()
      }
    }
    .onAppear {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
        withAnimation(.easeInOut(duration: 0.3)) {
          showSplash = false
        }
      }
    }
  }
  
  struct SplashView: View {
    var body: some View {
      ZStack {
        Color("SplashBackground")
          .ignoresSafeArea()
        Image("MazzLabLogo")
          .resizable()
          .scaledToFit()
          .frame(width: 260)
      }
    }
  }
}
