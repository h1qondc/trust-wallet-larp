import SwiftUI
import Lottie

struct LottieAnim: View {
    let name: String
    var loop: Bool = false
    var speed: Double = 1.0

    var body: some View {
        LottieView(animation: LottieAnimation.named(name))
            .playing(loopMode: loop ? .loop : .playOnce)
            .animationSpeed(speed)
            .resizable()
            .aspectRatio(contentMode: .fit)
    }
}
