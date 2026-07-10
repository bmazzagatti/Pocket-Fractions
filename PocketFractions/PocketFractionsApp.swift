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
      DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
        withAnimation(.easeInOut(duration: 0.4)) {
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
        
        VStack{
          Spacer()
        
        Image("PocketFractionsLogo")
          .resizable()
          .scaledToFit()
          .frame(width: 360)
          
        Spacer()
          
        Image("MazzLabLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 140)
            .padding(.bottom, 40)
        }
      }
    }
  }
}
