import Photos

/// Wraps PhotoKit read-write authorization status checks and permission requests.
enum PhotoAuthorizationManager {
    /// Returns the current read-write authorization state for the System Photo Library.
    static func currentStatus() -> PhotoAuthorizationState {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        return PhotoAuthorizationState(phStatus: status)
    }

    /// Prompts the user for read-write access to the System Photo Library.
    static func requestReadWriteAuthorization() async -> PhotoAuthorizationState {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        return PhotoAuthorizationState(phStatus: status)
    }
}
