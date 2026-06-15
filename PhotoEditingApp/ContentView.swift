import SwiftUI
import Photos

struct HomeView: View {

    // MARK: - DATA
    @State private var assets: [PHAsset] = []

    // Navigation states
    @State private var selectedImage: UIImage?
    @State private var showCropView = false
    @State private var showCamera = false
    @State private var showCollection = false

    // Animation
    @State private var animateGrid = false

    // MARK: - GRID
    let columns = Array(
        repeating: GridItem(.flexible(), spacing: 10),
        count: 3
    )

    var body: some View {

        NavigationStack {

            ZStack {

                // MARK: - BACKGROUND
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.15),
                        Color.purple.opacity(0.10),
                        Color.white
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {

                    // MARK: - HEADER

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Photo Studio")
                            .font(.system(size: 34, weight: .bold))

                        Text("Choose a photo to start editing")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )
                    .padding(.horizontal)

                    // MARK: - PHOTO GRID

                    ScrollView(showsIndicators: false) {

                        LazyVGrid(
                            columns: columns,
                            spacing: 10
                        ) {

                            ForEach(Array(assets.enumerated()), id: \.element.localIdentifier) { index, asset in

                                AssetCellView(asset: asset)
                                    .frame(height: 130)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 18)
                                    )
                                    .shadow(
                                        color: .black.opacity(0.12),
                                        radius: 8,
                                        y: 4
                                    )
                                    .scaleEffect(animateGrid ? 1 : 0.85)
                                    .opacity(animateGrid ? 1 : 0)
                                    .animation(
                                        .spring(
                                            response: 0.45,
                                            dampingFraction: 0.8
                                        )
                                        .delay(Double(index) * 0.02),
                                        value: animateGrid
                                    )
                                    .onTapGesture {

                                        loadImage(from: asset) { image in

                                            selectedImage = image

                                            DispatchQueue.main.asyncAfter(
                                                deadline: .now() + 0.1
                                            ) {
                                                showCropView = true
                                            }
                                        }
                                    }
                            }
                        }
                        .padding()
                        .padding(.bottom, 120)
                    }
                }

                // MARK: - FLOATING BUTTONS

                VStack {

                    Spacer()

                    VStack(spacing: 14) {

                        // Collection Button

                        Button {

                            withAnimation(.spring()) {
                                showCollection = true
                            }

                        } label: {

                            HStack {

                                Image(systemName: "photo.stack.fill")

                                Text("My Collection")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(.ultraThinMaterial)
                            .foregroundColor(.primary)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 18)
                            )
                        }

                        // Camera Button

                        Button {

                            withAnimation(.spring()) {
                                showCamera = true
                            }

                        } label: {

                            HStack(spacing: 10) {

                                Image(systemName: "camera.fill")

                                Text("Open Camera")
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.blue,
                                        Color.purple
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
                                color: .blue.opacity(0.35),
                                radius: 12,
                                y: 8
                            )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }

            // MARK: - NAVIGATION

            .navigationBarHidden(true)

            .navigationDestination(isPresented: $showCropView) {

                if let image = selectedImage {
                    CropView(image: image)
                }
            }

            .navigationDestination(isPresented: $showCollection) {
                CollectionView()
            }

            // MARK: - CAMERA

            .sheet(isPresented: $showCamera) {

                ImagePicker(sourceType: .camera) { image in

                    selectedImage = image

                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.15
                    ) {
                        showCropView = true
                    }
                }
            }

            // MARK: - LOAD

            .onAppear {

                requestPermission()

                withAnimation(.spring()) {
                    animateGrid = true
                }
            }
        }
    }

    // MARK: - PERMISSION

    func requestPermission() {

        PHPhotoLibrary.requestAuthorization { status in

            if status == .authorized || status == .limited {
                fetchPhotos()
            }
        }
    }

    // MARK: - FETCH PHOTOS

    func fetchPhotos() {

        let result = PHAsset.fetchAssets(
            with: .image,
            options: nil
        )

        var temp: [PHAsset] = []

        result.enumerateObjects { asset, _, _ in
            temp.append(asset)
        }

        DispatchQueue.main.async {

            withAnimation(.easeInOut(duration: 0.4)) {
                self.assets = temp.reversed()
            }
        }
    }

    // MARK: - LOAD IMAGE

    func loadImage(
        from asset: PHAsset,
        completion: @escaping (UIImage) -> Void
    ) {

        let manager = PHImageManager.default()

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat

        manager.requestImage(
            for: asset,
            targetSize: CGSize(
                width: 1000,
                height: 1000
            ),
            contentMode: .aspectFit,
            options: options
        ) { image, _ in

            if let image = image {
                completion(image)
            }
        }
    }
}
