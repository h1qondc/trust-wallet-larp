import SwiftUI
import Foundation

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

enum ChartData {
    static func stableHash(_ s: String) -> UInt64 {
        var h: UInt64 = 5381
        for b in s.utf8 {
            h = (h &* 33) &+ UInt64(b)
        }
        return h
    }

    static func series(seed: String, trendPercent: Double, count: Int = 56) -> [Double] {
        var rng = SeededGenerator(seed: stableHash(seed))
        var v = 100.0
        var out: [Double] = []
        let phase = Double(stableHash(seed) % 11) * 0.7
        for i in 0..<count {
            let progress = Double(i) / Double(max(count - 1, 1))
            let drift = (trendPercent / 100.0) / Double(count)
            let noise = (Double(rng.next() % 1000) / 1000.0 - 0.5) * 0.024
            let wave = sin(progress * 9.0 + phase) * 0.007
            v = max(0.5, v * (1 + drift + noise + wave))
            out.append(v)
        }
        return out
    }
}

struct SparklineShape: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard values.count > 1 else { return p }
        let mn = values.min() ?? 0
        let mx = values.max() ?? 1
        let span = max(mx - mn, 0.0000001)
        for (i, v) in values.enumerated() {
            let x = rect.minX + rect.width * CGFloat(i) / CGFloat(values.count - 1)
            let y = rect.minY + rect.height * (1 - CGFloat((v - mn) / span))
            if i == 0 {
                p.move(to: CGPoint(x: x, y: y))
            } else {
                p.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return p
    }
}

struct SparklineAreaShape: Shape {
    let values: [Double]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard values.count > 1 else { return p }
        let mn = values.min() ?? 0
        let mx = values.max() ?? 1
        let span = max(mx - mn, 0.0000001)
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        for (i, v) in values.enumerated() {
            let x = rect.minX + rect.width * CGFloat(i) / CGFloat(values.count - 1)
            let y = rect.minY + rect.height * (1 - CGFloat((v - mn) / span))
            p.addLine(to: CGPoint(x: x, y: y))
        }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct PriceChartView: View {
    let values: [Double]
    let color: Color

    var body: some View {
        ZStack {
            SparklineAreaShape(values: values)
                .fill(LinearGradient(colors: [color.opacity(0.22), color.opacity(0.0)], startPoint: .top, endPoint: .bottom))
            SparklineShape(values: values)
                .stroke(color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        }
    }
}
