import Factory
import Foundation
import shared

@Observable
class IdentityVerificationModel: EventPublisher<IdentityVerificationModel.Event> {
    enum Event {
        case success, fileNotSupported, fileUploaded
    }

    enum UploadState {
        case uploading(Data)
        case uploaded(Data, UploadedImage)
        case pending
    }

    enum UploadType {
        case frontIdentity
        case backIdentity
        case selfie
    }

    @ObservationIgnored @Injected(\.profileAdapter) private var profileAdapter
    @ObservationIgnored @Injected(\.imageAdapter) private var imageAdapter
    @ObservationIgnored @Injected(\.asyncScheduler) private var asyncScheduler

    private(set) var uploadStates: [UploadType: UploadState] = [
        .frontIdentity: .pending,
        .backIdentity: .pending,
        .selfie: .pending,
    ]

    func uploadImage(type: UploadType, image: Data) {
        asyncScheduler.create { [unowned self] in
            do {
                uploadStates[type] = .uploading(image)
                uploadStates[type] = try await .uploaded(image, imageAdapter.upload(data: image))
                publisher = .event(.fileUploaded)
            } catch let nsError as NSError {
                uploadStates[type] = .pending
                
                switch nsError.kotlinException {
                case _ as FileTypeUnsupportedException:
                    publisher = .event(.fileNotSupported)

                default:
                    publisher = .error(nsError)
                }
            } catch {
                uploadStates[type] = .pending
                publisher = .error(error)
            }
        }
    }

    func remove(type: UploadType) {
        uploadStates[type] = .pending
    }

    func submit(frontIdentity: UploadedImage, backIdentity: UploadedImage?, selfie: UploadedImage) {
        asyncScheduler.create { [unowned self] in
            do {
                try await profileAdapter.submitKyc(
                    cardFrontSource: frontIdentity,
                    cardBackSource: backIdentity,
                    selfieSource: selfie
                )
                publisher = .event(.success)
            } catch {
                publisher = .error(error)
            }
        }
    }
}
