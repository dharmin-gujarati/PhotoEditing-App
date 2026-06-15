import SwiftUI
import Photos

struct PhotoThumbnailView: View {

    let asset: PHAsset

    @State private var image: UIImage?

    var body: some View {

        ZStack {

            if let image = image {

                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {

                Rectangle()
                    .fill(Color.gray.opacity(0.2))

                ProgressView()
            }
        }
        .clipped()
        .onAppear {

            loadImage()
        }
    }

    private func loadImage() {

        let manager = PHImageManager.default()

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isSynchronous = false

        manager.requestImage(
            for: asset,
            targetSize: CGSize(width: 300, height: 300),
            contentMode: .aspectFill,
            options: options
        ) { image, _ in

            self.image = image
        }
    }
}
