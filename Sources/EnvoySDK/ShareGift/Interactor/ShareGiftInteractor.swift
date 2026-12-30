#if canImport(UIKit)
import UIKit

final class ShareGiftInteractor {
    
    private let createLinkService: CreateLinkServiceType
    private let request: CreateLinkRequest

    init(
        createLinkService: CreateLinkServiceType,
        request: CreateLinkRequest
    ) {
        self.createLinkService = createLinkService
        self.request = request
    }
}

extension ShareGiftInteractor: ShareGiftInteractorProtocol {
    func getCreateLink(
        request: CreateLinkRequest,
        completion: @escaping (CreateLinkResponse?, WebError?) -> ()
    ) {
        // Network completions arrive on a background queue, and the presenter updates the UI.
        nonisolated(unsafe) let completion = completion
        createLinkService.createLink(request: request) { response, error in
            nonisolated(unsafe) let response = response
            nonisolated(unsafe) let error = error
            DispatchQueue.main.async {
                completion(response, error)
            }
        }
    }
}
#endif
