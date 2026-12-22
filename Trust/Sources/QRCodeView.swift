import SwiftUI
import UIKit
import CoreImage.CIFilterBuiltins

struct QRCodeView: View {
    let text: String
    var size: CGFloat = 200
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#F1F1F4"))
                    .frame(width: size, height: size)
            }
        }
        .onAppear { render() }
        .onChange(of: text) { _, _ in render() }
    }

    private func render() {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        let context = CIContext()
        guard let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 12, y: 12)) else { return }
        if let cg = context.createCGImage(output, from: output.extent) {
            image = UIImage(cgImage: cg)
        }
    }
}
