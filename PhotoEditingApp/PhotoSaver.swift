import UIKit
import Photos

class PhotoSaver {

    static func saveImage(_ image: UIImage, completion: @escaping (Bool) -> Void) {

        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)

        // Simple success callback
        completion(true)
    }
}
