import SwiftUI
import UniformTypeIdentifiers

// MARK: - Document Picker for PDF Selection
struct DocumentPicker: UIViewControllerRepresentable {
    @Binding var selectedPDF: Data?
    @Binding var selectedPDFName: String?
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            
            do {
                let pdfData = try Data(contentsOf: url)
                parent.selectedPDF = pdfData
                parent.selectedPDFName = url.lastPathComponent
            } catch {
                print("Error reading PDF: \(error)")
            }
        }
    }
}
