import SwiftUI

struct CropView: View {

    let image: UIImage

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    @State private var croppedImage: UIImage?
    @State private var goToSticker = false

    @State private var animateFrame = false

    let frameSize: CGFloat = 300

    var body: some View {

        ZStack {

            // MARK: - Background

            LinearGradient(
                colors: [
                    Color.black,
                    Color.black.opacity(0.95),
                    Color.gray.opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header

                VStack(spacing: 8) {

                    Text("Crop Photo")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    Text("Pinch to zoom • Drag to reposition")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top)

                Spacer()

                // MARK: - Crop Area

                ZStack {

                    RoundedRectangle(cornerRadius: 26)
                        .fill(Color.white.opacity(0.04))
                        .frame(width: frameSize + 30,
                               height: frameSize + 30)

                    // Crop Frame
                    ZStack {

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(
                                width: frameSize,
                                height: frameSize
                            )
                            .scaleEffect(scale)
                            .offset(offset)
                            .clipped()
                            .gesture(dragGesture)
                            .gesture(zoomGesture)

                        // Grid Overlay

                        CropGridOverlay()
                            .allowsHitTesting(false)

                    }
                    .frame(
                        width: frameSize,
                        height: frameSize
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 24)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                Color.white.opacity(0.9),
                                lineWidth: 2
                            )
                    )
                    .shadow(
                        color: .blue.opacity(0.35),
                        radius: animateFrame ? 10 : 10
                    )
                    .scaleEffect(animateFrame ? 1 : 0.96)
                    .animation(
                        .easeInOut(duration: 10)
                        .repeatForever(autoreverses: true),
                        value: animateFrame
                    )
                }

                Spacer()

                // MARK: - Bottom Controls

                VStack(spacing: 20) {

                    HStack(spacing: 30) {

                        Label(
                            "\(Int(scale * 100))%",
                            systemImage: "magnifyingglass"
                        )

                        Label(
                            "Move",
                            systemImage: "hand.draw.fill"
                        )
                    }
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.75))

                    // Crop Button

                    Button {

                        withAnimation(.spring()) {

                            croppedImage = generateCroppedImage()
                            goToSticker = true
                        }

                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)

                            Text("Crop & Continue")
                                .fontWeight(.bold)
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(
                                colors: [
                                    .green,
                                    .mint
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )
                        .shadow(
                            color: .green.opacity(0.4),
                            radius: 15,
                            y: 8
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 25)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear {
            animateFrame = true
        }

        // MARK: - Navigation

        .navigationDestination(isPresented: $goToSticker) {

            if let croppedImage = croppedImage {

                StickerView(image: croppedImage)
            }
        }
    }

    // MARK: - Drag Gesture

    var dragGesture: some Gesture {

        DragGesture()
            .onChanged { value in

                offset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in

                lastOffset = offset
            }
    }

    // MARK: - Zoom Gesture

    var zoomGesture: some Gesture {

        MagnificationGesture()
            .onChanged { value in

                scale = lastScale * value
            }
            .onEnded { _ in

                lastScale = scale
            }
    }

    // MARK: - Crop Logic (UNCHANGED)

    func generateCroppedImage() -> UIImage {

        guard let cgImage = image.cgImage else {
            return image
        }

        let imageWidth = image.size.width
        let imageHeight = image.size.height

        let cropFrame = CGSize(
            width: frameSize,
            height: frameSize
        )

        let fittedScale = max(
            cropFrame.width / imageWidth,
            cropFrame.height / imageHeight
        )

        let currentScale = fittedScale * scale

        let displayedWidth = imageWidth * currentScale
        let displayedHeight = imageHeight * currentScale

        let imageOriginX =
        (cropFrame.width - displayedWidth) / 2 + offset.width

        let imageOriginY =
        (cropFrame.height - displayedHeight) / 2 + offset.height

        let cropX = max(
            0,
            -imageOriginX / currentScale
        )

        let cropY = max(
            0,
            -imageOriginY / currentScale
        )

        let cropWidth = min(
            cropFrame.width / currentScale,
            imageWidth - cropX
        )

        let cropHeight = min(
            cropFrame.height / currentScale,
            imageHeight - cropY
        )

        let cropRect = CGRect(
            x: cropX,
            y: cropY,
            width: cropWidth,
            height: cropHeight
        )

        guard let croppedCG = cgImage.cropping(to: cropRect) else {
            return image
        }

        return UIImage(
            cgImage: croppedCG,
            scale: image.scale,
            orientation: image.imageOrientation
        )
    }
}

// MARK: - GRID OVERLAY

struct CropGridOverlay: View {

    var body: some View {

        GeometryReader { geo in

            let w = geo.size.width
            let h = geo.size.height

            Path { path in

                // Vertical

                path.move(
                    to: CGPoint(x: w/3, y: 0)
                )
                path.addLine(
                    to: CGPoint(x: w/3, y: h)
                )

                path.move(
                    to: CGPoint(x: (w/3)*2, y: 0)
                )
                path.addLine(
                    to: CGPoint(x: (w/3)*2, y: h)
                )

                // Horizontal

                path.move(
                    to: CGPoint(x: 0, y: h/3)
                )
                path.addLine(
                    to: CGPoint(x: w, y: h/3)
                )

                path.move(
                    to: CGPoint(x: 0, y: (h/3)*2)
                )
                path.addLine(
                    to: CGPoint(x: w, y: (h/3)*2)
                )
            }
            .stroke(
                Color.white.opacity(0.35),
                lineWidth: 1
            )
        }
    }
}
