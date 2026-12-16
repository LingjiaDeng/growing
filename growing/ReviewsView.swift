import SwiftUI
import UIKit
import VisionKit

// MARK: - What the parent is looking up

enum ProductQuery: Hashable, Identifiable {
    case barcode(String)
    case link(URL)
    case product(ShopProduct)

    var id: String {
        switch self {
        case .barcode(let code): "barcode:\(code)"
        case .link(let url): "link:\(url.absoluteString)"
        case .product(let product): "product:\(product.handle)"
        }
    }

    var symbol: String {
        switch self {
        case .barcode: "barcode"
        case .link: "link"
        case .product: "bag.fill"
        }
    }

    var title: String {
        switch self {
        case .barcode: "Scanned product"
        case .link(let url):
            (url.host() ?? url.absoluteString).replacingOccurrences(of: "www.", with: "")
        case .product(let product): product.name
        }
    }

    var detail: String {
        switch self {
        case .barcode(let code): "Barcode \(code)"
        case .link(let url): url.absoluteString
        case .product(let product): product.vendor
        }
    }

    /// The product page to open, when there is one.
    var pageURL: URL? {
        switch self {
        case .barcode: nil
        case .link(let url): url
        case .product(let product): product.pageURL
        }
    }

    /// Turns pasted text into a web link, adding https:// if it's missing.
    /// Returns nil when it doesn't look like a link.
    static func url(from text: String) -> URL? {
        var string = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !string.isEmpty, !string.contains(" ") else { return nil }
        if !string.lowercased().hasPrefix("http://") && !string.lowercased().hasPrefix("https://") {
            string = "https://" + string
        }
        guard let url = URL(string: string), let host = url.host(), host.contains(".") else {
            return nil
        }
        return url
    }
}

// MARK: - Reviews tab

struct ReviewsView: View {
    @State private var linkText = ""
    @State private var linkError: String?
    @State private var showScanner = false
    @State private var scanned: ProductQuery?
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Every review, one place")
                            .font(.brand(.title2, .heavy))
                        Text("Scan a barcode or paste a product link. We'll gather what parents across the internet are saying about it.")
                            .font(.brand(.subheadline))
                            .foregroundStyle(Color.muted)
                    }

                    Button {
                        showScanner = true
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "barcode.viewfinder")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 54, height: 54)
                                .background(Circle().fill(Color.accent))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Scan a barcode")
                                    .font(.brand(.headline, .bold))
                                Text("Point your camera at the product")
                                    .font(.brand(.subheadline))
                                    .foregroundStyle(Color.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color.muted)
                        }
                    }
                    .buttonStyle(RaisedCardButtonStyle())

                    HStack(spacing: 12) {
                        Rectangle().fill(Color.edgeGray).frame(height: 1)
                        Text("OR")
                            .font(.brand(.caption, .heavy))
                            .foregroundStyle(Color.muted)
                        Rectangle().fill(Color.edgeGray).frame(height: 1)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Paste a product link")
                            .font(.brand(.headline, .bold))
                        HStack(spacing: 10) {
                            TextField("https://", text: $linkText)
                                .font(.brand(.body))
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.search)
                                .onSubmit(findFromLink)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.appBackground)
                                        .stroke(Color.edgeGray, lineWidth: 2)
                                )
                            PasteButton(payloadType: String.self) { strings in
                                Task { @MainActor in
                                    linkText = strings.first ?? ""
                                    findFromLink()
                                }
                            }
                            .labelStyle(.iconOnly)
                            .buttonBorderShape(.roundedRectangle(radius: 14))
                            .tint(Color.accent)
                        }
                        if let linkError {
                            Text(linkError)
                                .font(.brand(.footnote))
                                .foregroundStyle(Color(hex: 0xB0584A))
                        }
                        Button("Find reviews", action: findFromLink)
                            .buttonStyle(ChunkyButtonStyle(face: Color.accent, edge: Color.accent.darker(0.72)))
                            .disabled(linkText.trimmingCharacters(in: .whitespaces).isEmpty)
                            .opacity(linkText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBackground))
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.appBackground)
            .navigationTitle("Reviews")
            .navigationDestination(item: $router.reviewsQuery) { ReviewResultsView(query: $0) }
            .fullScreenCover(isPresented: $showScanner, onDismiss: {
                // Open the results only after the scanner has closed.
                if let scanned {
                    router.reviewsQuery = scanned
                    self.scanned = nil
                }
            }) {
                BarcodeScanSheet { result in
                    scanned = result
                    showScanner = false
                }
            }
        }
    }

    private func findFromLink() {
        guard let url = ProductQuery.url(from: linkText) else {
            linkError = "That doesn't look like a link. Try copying it again from the store page."
            return
        }
        linkError = nil
        router.reviewsQuery = .link(url)
    }
}

// MARK: - Results (reviews are not connected yet)

struct ReviewResultsView: View {
    let query: ProductQuery

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack(spacing: 14) {
                    QueryThumbnail(query: query)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(query.title)
                            .font(.brand(.headline, .bold))
                            .lineLimit(1)
                        Text(query.detail)
                            .font(.brand(.footnote))
                            .foregroundStyle(Color.muted)
                            .lineLimit(2)
                            .truncationMode(.middle)
                    }
                    Spacer(minLength: 0)
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBackground))

                VStack(spacing: 14) {
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 96)
                        .background(Circle().fill(Color.accent))
                        .background(Circle().fill(Color.accent.darker(0.72)).offset(y: 6))
                        .padding(.bottom, 6)
                    Text("Reviews coming soon")
                        .font(.brand(.title2, .heavy))
                    Text("We'll pull together what parents say about this product on forums, review sites and stores, all in one place.")
                        .font(.brand(.body))
                        .foregroundStyle(Color.muted)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 24)
                .padding(.horizontal, 16)

                if let url = query.pageURL {
                    Link(destination: url) {
                        Label("Open product page", systemImage: "safari")
                    }
                    .font(.brand(.subheadline, .semibold))
                    .foregroundStyle(Color.accent)
                }
            }
            .padding(16)
        }
        .background(Color.appBackground)
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Product photo for a shop product, otherwise an icon for the barcode or link.
struct QueryThumbnail: View {
    let query: ProductQuery
    @State private var imageURL: URL?

    var body: some View {
        ZStack {
            if let imageURL {
                RoundedRectangle(cornerRadius: 12).fill(.white)
                AsyncImage(url: imageURL) { $0.resizable().scaledToFit() } placeholder: { Color.clear }
                    .padding(4)
            } else {
                RoundedRectangle(cornerRadius: 12).fill(Color.accent.opacity(0.12))
                Image(systemName: query.symbol)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.accent)
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task {
            if case .product(let product) = query {
                imageURL = await ProductCatalog.shared.live(product.handle)?.imageURL
            }
        }
    }
}

// MARK: - Barcode scanning

/// Full-screen camera scanner, with a type-it-in fallback when the camera
/// isn't available (e.g. the Simulator, or camera access was denied).
struct BarcodeScanSheet: View {
    let onResult: (ProductQuery) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var manualCode = ""

    private var canScan: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    var body: some View {
        if canScan {
            ZStack(alignment: .top) {
                BarcodeScanner(onFound: handle)
                    .ignoresSafeArea()
                HStack {
                    Text("Point at a barcode")
                        .font(.brand(.subheadline, .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(.ultraThinMaterial))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    .tint(.primary)
                    .accessibilityLabel("Close scanner")
                }
                .padding(16)
            }
        } else {
            NavigationStack {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Camera scanning isn't available here. It needs an iPhone camera and camera access. You can type the number under the barcode instead.")
                        .font(.brand(.subheadline))
                        .foregroundStyle(Color.muted)
                    TextField("Barcode number", text: $manualCode)
                        .font(.brand(.title3, .semibold))
                        .keyboardType(.numberPad)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.appBackground)
                                .stroke(Color.edgeGray, lineWidth: 2)
                        )
                    Button("Find reviews") {
                        handle(manualCode.filter(\.isNumber))
                    }
                    .buttonStyle(ChunkyButtonStyle(face: Color.accent, edge: Color.accent.darker(0.72)))
                    .disabled(manualCode.filter(\.isNumber).count < 6)
                    .opacity(manualCode.filter(\.isNumber).count < 6 ? 0.5 : 1)
                    Spacer()
                }
                .padding(20)
                .background(Color.appBackground)
                .navigationTitle("Enter barcode")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
        }
    }

    private func handle(_ payload: String) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        // QR codes often contain a product link rather than a barcode number.
        if payload.contains("://"), let url = ProductQuery.url(from: payload) {
            onResult(.link(url))
        } else {
            onResult(.barcode(payload))
        }
    }
}

/// Apple's live camera scanner (VisionKit), limited to barcodes and QR codes.
struct BarcodeScanner: UIViewControllerRepresentable {
    let onFound: (String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFound: onFound) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode()],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        if !scanner.isScanning {
            try? scanner.startScanning()
        }
    }

    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onFound: (String) -> Void
        private var found = false

        init(onFound: @escaping (String) -> Void) {
            self.onFound = onFound
        }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard !found else { return }
            for item in addedItems {
                if case .barcode(let barcode) = item, let value = barcode.payloadStringValue {
                    found = true
                    dataScanner.stopScanning()
                    onFound(value)
                    return
                }
            }
        }
    }
}

#Preview {
    ReviewsView()
        .environment(AppRouter())
}
