import SwiftUI
import Combine

struct EditedPhoto: Identifiable {
    let id = UUID()
    let image: UIImage
}
class PhotoEditorViewModel: ObservableObject {

    @Published var selectedImage: UIImage?
    @Published var finalImage: UIImage?
    @Published var savedPhotos: [EditedPhoto] = []

    func savePhoto() {
        guard let image = finalImage else { return }
        savedPhotos.append(EditedPhoto(image: image))
    }
}


import SwiftUI

struct StickerItem: Identifiable {

    let id = UUID()

    var emoji: String

    // 0...1 normalized position
    var x: CGFloat = 0.5
    var y: CGFloat = 0.5

    var scale: CGFloat = 1.0

    var rotation: Angle = .zero
}
