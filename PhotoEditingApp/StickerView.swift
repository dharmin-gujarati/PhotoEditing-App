import SwiftUI

struct StickerView: View {

    let image: UIImage

    @Environment(\.dismiss) private var dismiss

    @State private var stickers: [StickerItem] = []

    @State private var goToPreview = false
    @State private var finalImage: UIImage?

    @State private var canvasSize: CGSize = .zero
    @State private var animateCanvas = false

    let emojis = ["😀","😂","😍","🔥","❤️","🎉","😎","👍"]

    var body: some View {

        ZStack {

            // MARK: Background

            LinearGradient(
                colors: [
                    Color.black,
                    Color.black.opacity(0.95),
                    Color.blue.opacity(0.15)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                // MARK: Top Bar

                HStack {

                    Button {
                        dismiss()
                    } label: {

                        ZStack {

                            Circle()
                                .fill(.white.opacity(0.1))
                                .frame(width: 42, height: 42)

                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                    }

                    Spacer()

                    VStack(spacing: 2) {

                        Text("Sticker Editor")
                            .font(.headline)
                            .foregroundColor(.white)

                        Text("Drag • Zoom • Rotate")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Color.clear
                        .frame(width: 42)
                }
                .padding(.horizontal)

                // MARK: Canvas

                GeometryReader { geo in

                    ZStack {

                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.white.opacity(0.04))

                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)

                        ForEach($stickers) { $sticker in

                            StickerSingleView(
                                sticker: $sticker,
                                canvasSize: geo.size
                            ) {
                                withAnimation(.spring()) {
                                    deleteSticker(sticker.id)
                                }
                            }
                        }
                    }
                    .clipShape(
                        RoundedRectangle(cornerRadius: 28)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                Color.white.opacity(0.12),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: .blue.opacity(0.2),
                        radius: 20
                    )
                    .scaleEffect(animateCanvas ? 1 : 0.95)
                    .opacity(animateCanvas ? 1 : 0)
                    .onAppear {

                        canvasSize = geo.size

                        withAnimation(
                            .spring(
                                response: 0.6,
                                dampingFraction: 0.8
                            )
                        ) {
                            animateCanvas = true
                        }
                    }
                }
                .padding(.horizontal)
                .frame(height: 470)

                // MARK: Emoji Picker

                VStack(alignment: .leading, spacing: 12) {

                    Text("Choose Sticker")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal)

                    ScrollView(
                        .horizontal,
                        showsIndicators: false
                    ) {

                        HStack(spacing: 16) {

                            ForEach(emojis, id: \.self) { emoji in

                                Button {

                                    withAnimation(
                                        .spring(
                                            response: 0.4,
                                            dampingFraction: 0.7
                                        )
                                    ) {

                                        stickers.append(
                                            StickerItem(
                                                emoji: emoji,
                                                x: 0.5,
                                                y: 0.5
                                            )
                                        )
                                    }

                                } label: {

                                    Text(emoji)
                                        .font(.system(size: 32))
                                        .frame(
                                            width: 65,
                                            height: 65
                                        )
                                        .background(
                                            Circle()
                                                .fill(
                                                    Color.white.opacity(0.08)
                                                )
                                        )
                                        .overlay(
                                            Circle()
                                                .stroke(
                                                    Color.white.opacity(0.1)
                                                )
                                        )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                Spacer()

                // MARK: Preview Button

                Button {

                    finalImage = renderFinalImage()
                    goToPreview = true

                } label: {

                    HStack(spacing: 10) {

                        Text("Next")

                        Image(systemName: "arrow.right")
                    }
                    .font(.headline)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(
                        LinearGradient(
                            colors: [
                                .blue,
                                .purple
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 18
                        )
                    )
                    .shadow(
                        color: .blue.opacity(0.35),
                        radius: 15,
                        y: 8
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)

        .navigationDestination(
            isPresented: $goToPreview
        ) {

            if let finalImage {

                PreviewView(
                    image: finalImage
                ) {
                    goToPreview = false
                }
            }
        }
    }

    // MARK: Delete Sticker

    func deleteSticker(_ id: UUID) {

        stickers.removeAll { $0.id == id }
    }

    // MARK: Render Final Image

    func renderFinalImage() -> UIImage {

        let renderer = UIGraphicsImageRenderer(
            size: image.size
        )

        return renderer.image { context in

            image.draw(
                in: CGRect(
                    origin: .zero,
                    size: image.size
                )
            )

            for sticker in stickers {

                let realX =
                sticker.x * image.size.width

                let realY =
                sticker.y * image.size.height

                let fontSize =
                80 * sticker.scale

                let attrs:
                [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(
                        ofSize: fontSize
                    )
                ]

                let text =
                NSString(string: sticker.emoji)

                let textSize =
                text.size(withAttributes: attrs)

                context.cgContext.saveGState()

                context.cgContext.translateBy(
                    x: realX,
                    y: realY
                )

                context.cgContext.rotate(
                    by: CGFloat(
                        sticker.rotation.radians
                    )
                )

                text.draw(
                    at: CGPoint(
                        x: -textSize.width / 2,
                        y: -textSize.height / 2
                    ),
                    withAttributes: attrs
                )

                context.cgContext.restoreGState()
            }
        }
    }
}

// MARK: Sticker View

struct StickerSingleView: View {

    @Binding var sticker: StickerItem

    let canvasSize: CGSize

    var onDelete: () -> Void

    @State private var lastScale: CGFloat = 1
    @State private var lastRotation: Angle = .zero

    @State private var isEditing = false

    var body: some View {

        Text(sticker.emoji)
            .font(.system(size: 60))
            .scaleEffect(sticker.scale)
            .rotationEffect(sticker.rotation)

            .overlay {

                if isEditing {

                    Circle()
                        .stroke(
                            Color.white,
                            lineWidth: 2
                        )
                        .padding(-12)
                }
            }

            .position(
                x: sticker.x * canvasSize.width,
                y: sticker.y * canvasSize.height
            )

            .gesture(
                DragGesture()
                    .onChanged { value in

                        isEditing = true

                        sticker.x = max(
                            0,
                            min(
                                value.location.x /
                                canvasSize.width,
                                1
                            )
                        )

                        sticker.y = max(
                            0,
                            min(
                                value.location.y /
                                canvasSize.height,
                                1
                            )
                        )
                    }
                    .onEnded { _ in

                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 1
                        ) {
                            isEditing = false
                        }
                    }
            )

            .simultaneousGesture(
                MagnificationGesture()
                    .onChanged { value in

                        isEditing = true

                        sticker.scale =
                        lastScale * value
                    }
                    .onEnded { _ in

                        lastScale =
                        sticker.scale
                    }
            )

            .simultaneousGesture(
                RotationGesture()
                    .onChanged { value in

                        isEditing = true

                        sticker.rotation =
                        lastRotation + value
                    }
                    .onEnded { _ in

                        lastRotation =
                        sticker.rotation
                    }
            )

            .overlay(
                alignment: .topTrailing
            ) {

                if isEditing {

                    Button {

                        onDelete()

                    } label: {

                        Image(
                            systemName:
                            "minus.circle.fill"
                        )
                        .font(.title2)
                        .foregroundColor(.red)
                        .background(
                            Circle()
                                .fill(.white)
                        )
                    }
                    .offset(x: -10, y: 10)
                }
            }
            .animation(
                .spring(
                    response: 0.35,
                    dampingFraction: 0.8
                ),
                value: isEditing
            )
    }
}
