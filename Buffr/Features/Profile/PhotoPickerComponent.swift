import SwiftUI
import PhotosUI

// MARK: - Photo Picker Component
struct PhotoPickerComponent: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var showingImagePicker = false
    @State private var showingActionSheet = false
    @State private var showingCamera = false
    @State private var showingPhotoLibrary = false
    
    let onImageSelected: (Data) -> Void
    let onError: (Error) -> Void
    
    init(onImageSelected: @escaping (Data) -> Void, onError: @escaping (Error) -> Void) {
        self.onImageSelected = onImageSelected
        self.onError = onError
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Current Photo Display
            if let imageData = selectedImageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.buffrPrimary, lineWidth: 3)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            } else {
                // Placeholder
                Circle()
                    .fill(Color.buffrBackground)
                    .frame(width: 120, height: 120)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.buffrTextSecondary)
                            
                            Text("Add Photo")
                                .font(.buffrCaption)
                                .foregroundColor(.buffrTextSecondary)
                        }
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.buffrTextSecondary.opacity(0.3), lineWidth: 2, lineCap: .round, dash: [5])
                    )
            }
            
            // Action Buttons
            HStack(spacing: 12) {
                // Camera Button
                Button(action: {
                    showingCamera = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "camera")
                        Text("Camera")
                    }
                    .font(.buffrBody)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.buffrPrimary)
                    .cornerRadius(8)
                }
                .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                
                // Photo Library Button
                Button(action: {
                    showingPhotoLibrary = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle")
                        Text("Library")
                    }
                    .font(.buffrBody)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.buffrSecondary)
                    .cornerRadius(8)
                }
                
                // Remove Photo Button (if photo exists)
                if selectedImageData != nil {
                    Button(action: {
                        selectedImageData = nil
                        selectedItem = nil
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                            Text("Remove")
                        }
                        .font(.buffrBody)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.buffrError)
                        .cornerRadius(8)
                    }
                }
            }
            
            // Photo Guidelines
            VStack(alignment: .leading, spacing: 4) {
                Text("Photo Guidelines")
                    .font(.buffrCaption)
                    .fontWeight(.semibold)
                    .foregroundColor(.buffrText)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("• Use a clear, well-lit photo")
                    Text("• Face should be clearly visible")
                    Text("• Avoid sunglasses or hats")
                    Text("• File size should be under 5MB")
                }
                .font(.buffrCaption)
                .foregroundColor(.buffrTextSecondary)
            }
            .padding(.top, 8)
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    selectedImageData = data
                    onImageSelected(data)
                }
            }
        }
        .sheet(isPresented: $showingCamera) {
            ImagePicker(sourceType: .camera) { image in
                if let imageData = image.jpegData(compressionQuality: 0.8) {
                    selectedImageData = imageData
                    onImageSelected(imageData)
                }
            }
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            ImagePicker(sourceType: .photoLibrary) { image in
                if let imageData = image.jpegData(compressionQuality: 0.8) {
                    selectedImageData = imageData
                    onImageSelected(imageData)
                }
            }
        }
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    let onImagePicked: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.onImagePicked(editedImage)
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.onImagePicked(originalImage)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Profile Photo Editor
struct ProfilePhotoEditor: View {
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingPhotoLibrary = false
    @State private var isEditing = false
    
    let currentImage: UIImage?
    let onImageChanged: (UIImage?) -> Void
    
    init(currentImage: UIImage? = nil, onImageChanged: @escaping (UIImage?) -> Void) {
        self.currentImage = currentImage
        self.onImageChanged = onImageChanged
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Photo Display
            ZStack {
                if let image = selectedImage ?? currentImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 200, height: 200)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.buffrPrimary, lineWidth: 4)
                        )
                        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                } else {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.buffrPrimary, Color.buffrSecondary]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                                
                                Text("Add Profile Photo")
                                    .font(.buffrHeadline)
                                    .foregroundColor(.white)
                            }
                        )
                        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
                }
                
                // Edit Button
                Button(action: {
                    isEditing.toggle()
                }) {
                    Image(systemName: isEditing ? "checkmark" : "pencil")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Color.buffrAccent)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                }
                .offset(x: 70, y: 70)
            }
            
            if isEditing {
                // Edit Options
                VStack(spacing: 12) {
                    Text("Choose Photo Source")
                        .font(.buffrHeadline)
                        .foregroundColor(.buffrText)
                    
                    HStack(spacing: 16) {
                        // Camera Button
                        Button(action: {
                            showingCamera = true
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                
                                Text("Camera")
                                    .font(.buffrCaption)
                                    .foregroundColor(.white)
                            }
                            .frame(width: 80, height: 80)
                            .background(Color.buffrPrimary)
                            .cornerRadius(12)
                        }
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                        
                        // Photo Library Button
                        Button(action: {
                            showingPhotoLibrary = true
                        }) {
                            VStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                
                                Text("Library")
                                    .font(.buffrCaption)
                                    .foregroundColor(.white)
                            }
                            .frame(width: 80, height: 80)
                            .background(Color.buffrSecondary)
                            .cornerRadius(12)
                        }
                        
                        // Remove Button (if photo exists)
                        if selectedImage != nil || currentImage != nil {
                            Button(action: {
                                selectedImage = nil
                                onImageChanged(nil)
                                isEditing = false
                            }) {
                                VStack(spacing: 8) {
                                    Image(systemName: "trash.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                                    
                                    Text("Remove")
                                        .font(.buffrCaption)
                                        .foregroundColor(.white)
                                }
                                .frame(width: 80, height: 80)
                                .background(Color.buffrError)
                                .cornerRadius(12)
                            }
                        }
                    }
                }
                .padding(.top, 20)
            }
        }
        .sheet(isPresented: $showingCamera) {
            ImagePicker(sourceType: .camera) { image in
                selectedImage = image
                onImageChanged(image)
                isEditing = false
            }
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            ImagePicker(sourceType: .photoLibrary) { image in
                selectedImage = image
                onImageChanged(image)
                isEditing = false
            }
        }
    }
}

// MARK: - Photo Preview
struct PhotoPreview: View {
    let image: UIImage
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Preview Photo")
                .font(.buffrTitle)
                .foregroundColor(.buffrText)
            
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 400)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    onCancel()
                }
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.buffrBackground)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.buffrTextSecondary.opacity(0.3), lineWidth: 1)
                )
                
                Button("Use Photo") {
                    onConfirm()
                }
                .font(.buffrBody)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.buffrPrimary)
                .cornerRadius(8)
            }
        }
        .padding(24)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
    }
}

#Preview {
    VStack(spacing: 40) {
        PhotoPickerComponent(
            onImageSelected: { _ in },
            onError: { _ in }
        )
        
        ProfilePhotoEditor(
            currentImage: nil,
            onImageChanged: { _ in }
        )
    }
    .padding()
    .background(Color.buffrBackground)
}
