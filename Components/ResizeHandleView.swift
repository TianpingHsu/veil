import SwiftUI

struct ResizeHandleView: View {
    let onResize: (CGSize) -> Void
    @State private var initialSize: CGSize = .zero

    var body: some View {
        GeometryReader { geometry in
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Image(systemName: "arrow.down.right.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.6))
                        .offset(x: 10, y: 10)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newSize = CGSize(
                                        width: max(100, geometry.size.width + value.translation.width),
                                        height: max(30, geometry.size.height + value.translation.height)
                                    )
                                    onResize(newSize)
                                }
                        )
                }
            }
        }
        .allowsHitTesting(true)
    }
}
