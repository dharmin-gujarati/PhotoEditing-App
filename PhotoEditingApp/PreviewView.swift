import SwiftUI

struct PreviewView: View {

    let image: UIImage
    var onFinish: () -> Void

    @Environment(\.dismiss) private var dismiss
    
    @State private var showAlert = false
    @State private var gotoHome = false

    @State private var animateImage = false

    var body: some View {

        NavigationStack {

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

                VStack(spacing: 25) {

                    // MARK: Header

                    VStack(spacing: 8) {

                        Text("Final Preview")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        Text("Your edited photo is ready")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top)

                    Spacer()

                    // MARK: Preview Image

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding(15)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .fill(Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(
                                    Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                        )
                        .shadow(
                            color: .blue.opacity(0.2),
                            radius: 25
                        )
                        .padding(.horizontal)
                        .scaleEffect(animateImage ? 1 : 0.92)
                        .opacity(animateImage ? 1 : 0)
                        .animation(
                            .spring(
                                response: 0.7,
                                dampingFraction: 0.8
                            ),
                            value: animateImage
                        )

                    Spacer()

                    // MARK: Save Button

                    Button {

                        PhotoSaver.saveImage(image) { _ in

                            ImageStorage.save(image)

                            showAlert = true
                        }

                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "square.and.arrow.down.fill")

                            Text("Save to Gallery")
                                .fontWeight(.bold)
                        }
                        .font(.headline)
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
                            RoundedRectangle(
                                cornerRadius: 18
                            )
                        )
                        .shadow(
                            color: .green.opacity(0.35),
                            radius: 15,
                            y: 8
                        )
                    }
                    .padding(.horizontal)

                    Text("Photo will be saved to Gallery and My Collection")
                        .font(.footnote)
                        .foregroundColor(.gray)

                    Spacer()
                        .frame(height: 15)
                }
            }

            .onAppear {

                animateImage = true
            }

            // MARK: Alert

            .alert(
                "Saved Successfully 🎉",
                isPresented: $showAlert
            ) {

                Button("OK") {

                    onFinish()

                    gotoHome = true
                }
            }

            // MARK: Navigation

            .navigationDestination(
                isPresented: $gotoHome
            ) {

                HomeView()
            }
        }
    }
}
