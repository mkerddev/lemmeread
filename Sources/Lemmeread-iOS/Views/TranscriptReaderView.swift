import SwiftUI
#if os(iOS)
import UIKit
#endif

/// View for reading transcript and summary with tab switching
struct TranscriptReaderView: View {
    let transcript: Transcript
    let summary: Summary
    
    @State private var selectedTab: ContentTab = .transcript
    @State private var showingShareSheet = false
    
    enum ContentTab: String, CaseIterable {
        case transcript = "Transcript"
        case summary = "Summary"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Segmented control for tab switching
            Picker("Content", selection: $selectedTab) {
                ForEach(ContentTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            // Content area
            ScrollView {
                Text(selectedTab == .transcript ? transcript.text : summary.text)
                    .font(.body)
                    .dynamicTypeSize(.large ... .accessibility3) // Support Dynamic Type
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(red: 0.98, green: 0.98, blue: 0.98))
        }
        .navigationTitle("Read")
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                shareButton
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [shareContent()])
        }
#endif
    }
    
    // MARK: - Helper Views
    
    private var shareButton: some View {
        Button {
            showingShareSheet = true
        } label: {
            Image(systemName: "square.and.arrow.up")
        }
    }
    
    private func shareContent() -> String {
        selectedTab == .transcript ? transcript.text : summary.text
    }
}

#if os(iOS)
/// Share sheet for iOS
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No update needed
    }
}
#endif

// MARK: - Preview

#Preview {
    NavigationStack {
        TranscriptReaderView(
            transcript: Transcript(
                jobId: "1",
                text: "This is a sample transcript text. It contains multiple sentences and demonstrates how the reader view will display content to users. The text is readable with proper font sizing and spacing.",
                wordCount: 28
            ),
            summary: Summary(
                jobId: "1",
                text: "This is a sample summary. It provides a concise overview of the video content.",
                generatedAt: Date()
            )
        )
    }
}
