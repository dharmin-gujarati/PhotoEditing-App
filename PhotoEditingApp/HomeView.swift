//import SwiftUI
//import Photos
//
//struct HomeView: View {
//
//    // MARK: - DATA
//    @State private var assets: [PHAsset] = []
//
//    // Navigation states
//    @State private var selectedImage: UIImage?
//    @State private var showCropView = false
//    @State private var showCamera = false
//    @State private var showCollection = false
//
//    // MARK: - GRID
//    let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)
//
//    var body: some View {
//
//        NavigationStack {
//
//            VStack(spacing: 0) {
//
//                // MARK: - PHOTO GRID
//                ScrollView {
//
//                    LazyVGrid(columns: columns, spacing: 2) {
//
//                        ForEach(assets, id: \.localIdentifier) { asset in
//
//                            AssetCellView(asset: asset)
//                                .frame(height: 130)
//                                .clipped()
//                                .onTapGesture {
//
//                                    loadImage(from: asset) { image in
//                                        selectedImage = image
//                                        showCropView = true
//                                    }
//                                }
//                        }
//                    }
//                }
//
//                // MARK: - CAMERA BUTTON (REAL FIX)
//                Button {
//
//                    showCamera = true
//
//                } label: {
//
//                    HStack {
//
//                        Image(systemName: "camera.fill")
//                        Text("Camera")
//                            .fontWeight(.semibold)
//                    }
//                    .frame(maxWidth: .infinity)
//                    .frame(height: 55)
//                    .background(Color.blue)
//                    .foregroundColor(.white)
//                    .cornerRadius(14)
//                    .padding(.horizontal)
//                }
//
//                // MARK: - COLLECTION BUTTON
//                Button {
//
//                    showCollection = true
//
//                } label: {
//
//                    HStack {
//
//                        Image(systemName: "photo.stack.fill")
//                        Text("My Collection")
//                            .fontWeight(.semibold)
//                    }
//                    .frame(maxWidth: .infinity)
//                    .frame(height: 55)
//                    .background(Color.black)
//                    .foregroundColor(.white)
//                    .cornerRadius(14)
//                    .padding(.horizontal)
//                    .padding(.bottom, 10)
//                }
//            }
//
//            // MARK: - TITLE
//            .navigationTitle("Photos")
//
//            // MARK: - NAVIGATION
//
//            .navigationDestination(isPresented: $showCropView) {
//
//                if let image = selectedImage {
//                    CropView(image: image)
//                }
//            }
//
//            .navigationDestination(isPresented: $showCollection) {
//                CollectionView()
//            }
//
//            // MARK: - CAMERA SHEET (IMPORTANT FIX)
//            .sheet(isPresented: $showCamera) {
//
//                ImagePicker(sourceType: .camera) { image in
//
//                    selectedImage = image
//                    showCropView = true
//                }
//            }
//
//            // MARK: - LOAD PHOTOS
//            .onAppear {
//                requestPermission()
//            }
//        }
//    }
//
//    // MARK: - PERMISSION
//    func requestPermission() {
//
//        PHPhotoLibrary.requestAuthorization { status in
//
//            if status == .authorized || status == .limited {
//                fetchPhotos()
//            }
//        }
//    }
//
//    // MARK: - FETCH PHOTOS
//    func fetchPhotos() {
//
//        let result = PHAsset.fetchAssets(with: .image, options: nil)
//
//        var temp: [PHAsset] = []
//
//        result.enumerateObjects { asset, _, _ in
//            temp.append(asset)
//        }
//
//        DispatchQueue.main.async {
//            self.assets = temp.reversed()
//        }
//    }
//
//    // MARK: - CONVERT ASSET → IMAGE
//    func loadImage(from asset: PHAsset, completion: @escaping (UIImage) -> Void) {
//
//        let manager = PHImageManager.default()
//
//        let options = PHImageRequestOptions()
//        options.deliveryMode = .highQualityFormat
//
//        manager.requestImage(
//            for: asset,
//            targetSize: CGSize(width: 1000, height: 1000),
//            contentMode: .aspectFit,
//            options: options
//        ) { image, _ in
//
//            if let image = image {
//                completion(image)
//            }
//        }
//    }
//}
