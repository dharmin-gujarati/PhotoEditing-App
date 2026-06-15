import SwiftUI
import Photos

struct AssetCellView: View {

    let asset: PHAsset
    @State private var image: UIImage?

    var body: some View {

        ZStack {

            if let image = image {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()

            } else {

                Color.gray.opacity(0.2)

                ProgressView()
            }
        }
        .onAppear {
            loadThumbnail()
        }
    }

    func loadThumbnail() {

        let manager = PHImageManager.default()

        manager.requestImage(
            for: asset,
            targetSize: CGSize(width: 300, height: 300),
            contentMode: .aspectFill,
            options: nil
        ) { image, _ in

            self.image = image
        }
    }
}
