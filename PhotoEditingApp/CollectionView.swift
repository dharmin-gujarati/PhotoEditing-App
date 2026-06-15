import SwiftUI
import Photos

struct CollectionView: View {

    @State private var savedImages: [UIImage] = []

    @State private var selectedImage: UIImage?
    @State private var showPopup = false
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {

        ZStack {

            LinearGradient(
                colors: [
                    .black,
                    .black.opacity(0.95),
                    .blue.opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                HStack {

                    Button {

                        dismiss()

                    } label: {

                        ZStack {

                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 42, height: 42)

                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .font(.headline)
                        }
                    }

                    Spacer()

                    VStack(spacing: 4) {

                        Text("My Collection")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)

                        Text("\(savedImages.count) Photos")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }

                    Spacer()

                    Circle()
                        .fill(Color.clear)
                        .frame(width: 42, height: 42)
                }
                .padding(.horizontal)
                .padding(.top, 10)

                if savedImages.isEmpty {

                    Spacer()

                    VStack(spacing: 20) {

                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 70))
                            .foregroundColor(.gray)

                        Text("No Edited Photos Yet")
                            .font(.headline)
                            .foregroundColor(.white)

                        Text("Your saved photos will appear here")
                            .foregroundColor(.gray)
                    }

                    Spacer()

                } else {

                    ScrollView(showsIndicators: false) {

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ],
                            spacing: 12
                        ) {

                            ForEach(
                                Array(savedImages.enumerated()),
                                id: \.offset
                            ) { index, img in

                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 140)
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                        .stroke(
                                            Color.white.opacity(0.08)
                                        )
                                    )
                                    .shadow(
                                        color: .black.opacity(0.3),
                                        radius: 10
                                    )
                                    .scaleEffect(0.98)
                                    .onTapGesture {

                                        selectedImage = img
                                        showPopup = true
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .sheet(isPresented: $showPopup) {

            if let selectedImage {

                ImagePopupView(
                    image: selectedImage
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            loadSavedImages()
        }
    }

    // MARK: - LOAD IMAGES
    func loadSavedImages() {

        let result =  self.savedImages = ImageStorage.loadAll()

       
    }
}

struct ImagePopupView: View {

    let image: UIImage

    @Environment(\.dismiss) var dismiss

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            VStack {

                HStack {

                    Spacer()

                    Button {

                        dismiss()

                    } label: {

                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(
                                Circle()
                                    .fill(
                                        Color.white.opacity(0.12)
                                    )
                            )
                    }
                }
                .padding()

                Spacer()

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding()
                    .shadow(radius: 20)

                Spacer()

                Text("Edited Photo")
                    .foregroundColor(.gray)
                    .padding(.bottom, 25)
            }
        }
    }
}
import UIKit

class ImageStorage {

    static let folderName = "EditedImages"

    // MARK: SAVE IMAGE
    static func save(_ image: UIImage) {

        let fileManager = FileManager.default

        guard let url = getFolderURL() else { return }

        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }

        let fileName = UUID().uuidString + ".jpg"
        let fileURL = url.appendingPathComponent(fileName)

        if let data = image.jpegData(compressionQuality: 1.0) {
            try? data.write(to: fileURL)
        }
    }

    // MARK: GET ALL IMAGES
    static func loadAll() -> [UIImage] {

        guard let url = getFolderURL() else { return [] }

        do {
            let files = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)

            var images: [UIImage] = []

            for file in files {

                if let img = UIImage(contentsOfFile: file.path) {
                    images.append(img)
                }
            }

            return images

        } catch {
            return []
        }
    }

    // MARK: FOLDER URL
    static func getFolderURL() -> URL? {

        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent(folderName)
    }
}
