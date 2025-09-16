import Foundation
import SwiftUI
import PhotosUI
import UIKit

// MARK: - Profile Photo Service
class ProfilePhotoService: ObservableObject {
    @Published var currentPhoto: ProfilePhoto?
    @Published var isLoading = false
    @Published var error: ProfilePhotoError?
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    private let keychainService: KeychainService
    
    init(logger: BuffrLogger = BuffrLogger(category: "ProfilePhotoService"), 
         apiClient: APIClient = APIClient.shared,
         keychainService: KeychainService = KeychainService.shared) {
        self.logger = logger
        self.apiClient = apiClient
        self.keychainService = keychainService
    }
    
    // MARK: - Photo Management
    
    func loadCurrentPhoto(userId: UUID) async {
        isLoading = true
        error = nil
        
        do {
            let photo = try await fetchProfilePhoto(userId: userId)
            await MainActor.run {
                self.currentPhoto = photo
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = ProfilePhotoError.loadFailed(error.localizedDescription)
                self.isLoading = false
            }
        }
    }
    
    func uploadPhoto(_ imageData: Data, userId: UUID) async throws -> ProfilePhoto {
        isLoading = true
        error = nil
        
        do {
            // Compress and optimize image
            let optimizedData = try await optimizeImageData(imageData)
            let thumbnailData = try await generateThumbnail(from: optimizedData)
            
            // Create profile photo object
            let profilePhoto = ProfilePhoto(
                userId: userId,
                imageData: optimizedData,
                thumbnailData: thumbnailData,
                fileSize: optimizedData.count,
                mimeType: "image/jpeg"
            )
            
            // Upload to server
            let uploadedPhoto = try await uploadToServer(profilePhoto)
            
            await MainActor.run {
                self.currentPhoto = uploadedPhoto
                self.isLoading = false
            }
            
            logger.info("Profile photo uploaded successfully", metadata: [
                "userId": userId.uuidString,
                "fileSize": "\(uploadedPhoto.fileSize)",
                "photoId": uploadedPhoto.id.uuidString
            ])
            
            return uploadedPhoto
            
        } catch {
            await MainActor.run {
                self.error = ProfilePhotoError.uploadFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    func deletePhoto(userId: UUID) async throws {
        isLoading = true
        error = nil
        
        do {
            try await deleteFromServer(userId: userId)
            
            await MainActor.run {
                self.currentPhoto = nil
                self.isLoading = false
            }
            
            logger.info("Profile photo deleted successfully", metadata: [
                "userId": userId.uuidString
            ])
            
        } catch {
            await MainActor.run {
                self.error = ProfilePhotoError.deleteFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    // MARK: - Image Processing
    
    private func optimizeImageData(_ imageData: Data) async throws -> Data {
        guard let image = UIImage(data: imageData) else {
            throw ProfilePhotoError.invalidImageData
        }
        
        // Resize image to maximum 1024x1024 while maintaining aspect ratio
        let maxSize: CGFloat = 1024
        let resizedImage = image.resized(to: CGSize(width: maxSize, height: maxSize))
        
        // Compress to JPEG with 85% quality
        guard let compressedData = resizedImage.jpegData(compressionQuality: 0.85) else {
            throw ProfilePhotoError.compressionFailed
        }
        
        return compressedData
    }
    
    private func generateThumbnail(from imageData: Data) async throws -> Data {
        guard let image = UIImage(data: imageData) else {
            throw ProfilePhotoError.invalidImageData
        }
        
        // Create thumbnail (150x150)
        let thumbnailSize: CGFloat = 150
        let thumbnailImage = image.resized(to: CGSize(width: thumbnailSize, height: thumbnailSize))
        
        guard let thumbnailData = thumbnailImage.jpegData(compressionQuality: 0.8) else {
            throw ProfilePhotoError.thumbnailGenerationFailed
        }
        
        return thumbnailData
    }
    
    // MARK: - API Calls
    
    private func fetchProfilePhoto(userId: UUID) async throws -> ProfilePhoto {
        let endpoint = "/api/users/\(userId.uuidString)/profile-photo"
        
        let response: ProfilePhoto = try await apiClient.get(endpoint: endpoint)
        return response
    }
    
    private func uploadToServer(_ photo: ProfilePhoto) async throws -> ProfilePhoto {
        let endpoint = "/api/users/\(photo.userId.uuidString)/profile-photo"
        
        // Create multipart form data
        let boundary = UUID().uuidString
        var body = Data()
        
        // Add image data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"photo\"; filename=\"profile.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(photo.imageData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add thumbnail data
        if let thumbnailData = photo.thumbnailData {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"thumbnail\"; filename=\"thumbnail.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(thumbnailData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        let response: ProfilePhoto = try await apiClient.post(
            endpoint: endpoint,
            body: body,
            headers: ["Content-Type": "multipart/form-data; boundary=\(boundary)"]
        )
        
        return response
    }
    
    private func deleteFromServer(userId: UUID) async throws {
        let endpoint = "/api/users/\(userId.uuidString)/profile-photo"
        try await apiClient.delete(endpoint: endpoint)
    }
    
    // MARK: - Helper Methods
    
    func getDefaultAvatar(for user: UserProfile) -> some View {
        Circle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [Color.buffrPrimary, Color.buffrSecondary]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 60, height: 60)
            .overlay(
                Text(user.initials)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            )
    }
    
    func getProfileImageView(for user: UserProfile, size: CGFloat = 60) -> some View {
        Group {
            if let photo = currentPhoto,
               let uiImage = UIImage(data: photo.imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                getDefaultAvatar(for: user)
                    .frame(width: size, height: size)
            }
        }
    }
}

// MARK: - Profile Photo Error
enum ProfilePhotoError: LocalizedError {
    case invalidImageData
    case compressionFailed
    case thumbnailGenerationFailed
    case uploadFailed(String)
    case loadFailed(String)
    case deleteFailed(String)
    case networkError(String)
    case unauthorized
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidImageData:
            return "Invalid image data provided"
        case .compressionFailed:
            return "Failed to compress image"
        case .thumbnailGenerationFailed:
            return "Failed to generate thumbnail"
        case .uploadFailed(let message):
            return "Upload failed: \(message)"
        case .loadFailed(let message):
            return "Load failed: \(message)"
        case .deleteFailed(let message):
            return "Delete failed: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .unauthorized:
            return "Unauthorized access"
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

// MARK: - UIImage Extension
extension UIImage {
    func resized(to size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: size))
        }
    }
    
    func resized(to maxSize: CGSize, maintainingAspectRatio: Bool = true) -> UIImage {
        if maintainingAspectRatio {
            let aspectRatio = self.size.width / self.size.height
            var newSize = maxSize
            
            if aspectRatio > 1 {
                // Landscape
                newSize.height = maxSize.width / aspectRatio
            } else {
                // Portrait
                newSize.width = maxSize.height * aspectRatio
            }
            
            return resized(to: newSize)
        } else {
            return resized(to: maxSize)
        }
    }
}

// MARK: - Data Extension
extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
