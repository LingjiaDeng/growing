import SwiftUI

// MARK: - The store's menu: Baby, Kid, Play, Home

/// A menu item that opens a store collection (or, for /pages/…, the web page).
/// Same titles and links as the growingivy.xyz header menu.
struct ShopLink: Hashable, Identifiable {
    let title: String
    /// Store path, e.g. "/collections/one-piece" or "/pages/little-library".
    let path: String

    var id: String { title + path }

    /// The collection handle, or nil when the link is a web page.
    var collection: String? {
        path.hasPrefix("/collections/") ? String(path.dropFirst("/collections/".count)) : nil
    }

    var url: URL { URL(string: "https://growingivy.xyz\(path)")! }
}

/// First level under a department, e.g. "Clothing". A section with no links is
/// itself a link (e.g. "Baby Gear").
struct ShopSection: Hashable, Identifiable {
    let title: String
    var links: [ShopLink] = []
    var path: String? = nil

    var id: String { title }
    /// Set when this section opens a collection directly instead of a list.
    var directLink: ShopLink? { links.isEmpty ? path.map { ShopLink(title: title, path: $0) } : nil }
}

/// A top-level tile in the Shop tab.
struct ShopDepartment: Hashable, Identifiable {
    let title: String
    let symbol: String
    let sections: [ShopSection]

    var id: String { title }
}

private func links(_ items: KeyValuePairs<String, String>) -> [ShopLink] {
    items.map { ShopLink(title: $0.key, path: $0.value) }
}

enum ShopMenu {
    static let departments: [ShopDepartment] = [
        ShopDepartment(title: "Baby", symbol: "stroller.fill", sections: [
            ShopSection(title: "Shop by Age", links: links([
                "Newborn (0-3M)": "/collections/newborn-0-3m",
                "Infant (0-1Y)": "/collections/infant-3-12m",
                "Toddler (1-3Y)": "/collections/toddler-1-3y",
            ])),
            ShopSection(title: "Clothing", links: links([
                "One-Piece": "/collections/one-piece",
                "Sleepwear": "/collections/baby-sleepwear",
                "Outfits": "/collections/baby-two-piece-sets",
                "Tops": "/collections/baby-tops",
                "Bottoms": "/collections/baby-bottoms",
                "Dresses": "/collections/baby-dresses",
                "Sweaters": "/collections/baby-sweaters",
                "Outerwear": "/collections/baby-outerwear",
                "Swimwear": "/collections/baby-swimwear",
            ])),
            ShopSection(title: "Shoes & Accessories", links: links([
                "Booties & First Shoes": "/collections/baby-shoes",
                "Hats & Mittens": "/collections/baby-hat-scarves-gloves",
                "Socks & Tights": "/collections/baby-socks-tights",
                "Hair Accessories": "/collections/baby-hair-accessories",
                "Sunglasses": "/collections/baby-sunglasses",
            ])),
            ShopSection(title: "Baby Essentials", links: links([
                "Feeding": "/collections/baby-feeding",
                "Bath & Skincare": "/collections/baby-body-bath",
                "Soothing & Sensory": "/collections/baby-soothing-oral",
                "Bedding": "/collections/baby-bedding-sleep",
            ])),
            ShopSection(title: "Baby Gear", path: "/collections/baby-gear"),
        ]),
        ShopDepartment(title: "Kid", symbol: "figure.child", sections: [
            ShopSection(title: "Shop by Age", links: links([
                "Ages 3–5": "/collections/kids-ages-3-5",
                "Ages 6–8": "/collections/kids-ages-6-8",
                "Ages 8–12": "/collections/kids-ages-8-12",
            ])),
            ShopSection(title: "Shop by Gender", links: links([
                "Girls": "/collections/girl",
                "Boys": "/collections/boy",
                "Unisex": "/collections/unisex",
            ])),
            ShopSection(title: "Clothing", links: links([
                "Tops": "/collections/kids-tops",
                "Bottoms": "/collections/kids-bottoms",
                "Outfits": "/collections/kids-outfits",
                "Dress": "/collections/kids-dresses",
                "Outerwear": "/collections/kids-outerwear",
                "Sleepwear": "/collections/kids-sleepwear",
                "Swimwear": "/collections/kids-swimwear",
            ])),
            ShopSection(title: "Shoes", links: links([
                "Dress Shoes": "/collections/kids-dress-shoes",
                "Sandals": "/collections/kids-sandals",
                "Sneakers": "/collections/kids-shoes-1",
                "Boots": "/collections/kids-boots",
            ])),
            ShopSection(title: "Accessories", links: links([
                "Hair Accessories": "/collections/kids-haire-accessories",
                "Jewelry & Watches": "/collections/kids-jewelry-watches",
                "Socks & Tights": "/collections/kids-socks-tights",
                "Bags & Wallets": "/collections/kids-bags-wallets",
                "Hat, Scarves & Gloves": "/collections/kids-hats-gloves-scarves",
                "Sunglasses": "/collections/kids-sunglasses",
                "Occasion & Costume": "/collections/kids-occasion-costume-accessories",
            ])),
            ShopSection(title: "Back to School", path: "/collections/back-to-school"),
        ]),
        ShopDepartment(title: "Play", symbol: "puzzlepiece.fill", sections: [
            ShopSection(title: "Toys & Pretend Play", links: links([
                "Plush Toys & Dolls": "/collections/soft-soothing-toys",
                "Pretend Play": "/collections/pretend-play-toys",
                "Sensory & Early Learning Toys": "/collections/activity-sensory-toys",
                "Musical Toys": "/collections/tech-toys",
                "Vehicles & Remote Control": "/collections/vehicles-remote-control",
                "Shop All Toys": "/collections/toys",
            ])),
            ShopSection(title: "Books, Crafts & Learning", links: links([
                "Books": "/collections/books",
                "Book Bundles & Favorites": "/pages/little-library",
                "Arts & Crafts": "/collections/arts-crafts",
                "Building & Construction": "/collections/building-toys",
                "Puzzles & Games": "/collections/puzzles-games",
                "STEM & Electronic Toys": "/collections/electronic-stem-toys",
            ])),
            ShopSection(title: "Outdoor Play & Sports", links: links([
                "Bikes, Scooters & Ride-Ons": "/collections/wheels-for-kinds",
                "Protective Gear": "/collections/protective-gear",
                "Shop All Outdoor Play": "/collections/outdoor-sports",
            ])),
        ]),
        ShopDepartment(title: "Home", symbol: "house.fill", sections: [
            ShopSection(title: "Nursery & Bath", links: links([
                "Bedding": "/collections/baby-bedding-sleep",
                "Furniture": "/collections/furniture",
                "Décor": "/collections/decor",
                "Bath & Skincare": "/collections/baby-body-bath",
                "Soothing & Teething": "/collections/baby-soothing-oral",
            ])),
            ShopSection(title: "Feeding & Dining", links: links([
                "Baby Feeding": "/collections/baby-feeding",
                "Dishware & Drinkware": "/collections/dishware-drinkware",
                "Kitchen & Dining Accessories": "/collections/lunch-accessories",
            ])),
            ShopSection(title: "Playroom & Study", links: links([
                "Pretend Play": "/collections/pretend-play-toys",
                "Books & Reading": "/collections/books",
                "Stationery & School Supplies": "/collections/stationery",
                "Arts & Crafts": "/collections/arts-crafts",
            ])),
        ]),
    ]
}

// MARK: - Loading a store collection

/// Products of a store collection, from the public endpoint
/// https://growingivy.xyz/collections/<handle>/products.json (no token), in the
/// store's own order. Also fills ProductCatalog so cards show price and photo at once.
enum StoreCollection {
    private nonisolated struct Page: Decodable, Sendable {
        let products: [Item]
    }
    private nonisolated struct Item: Decodable, Sendable {
        let title: String
        let handle: String
        let vendor: String
        let variants: [Variant]
        let images: [Image]
    }
    private nonisolated struct Variant: Decodable, Sendable {
        let price: String
        let compareAtPrice: String?
        let available: Bool
    }
    private nonisolated struct Image: Decodable, Sendable {
        let src: String
    }

    private static var cache: [String: [ShopProduct]] = [:]

    @MainActor
    static func products(_ handle: String) async -> [ShopProduct]? {
        if let hit = cache[handle] { return hit }
        var items: [Item] = []
        for page in 1...20 {
            guard let url = URL(string: "https://growingivy.xyz/collections/\(handle)/products.json?limit=250&page=\(page)"),
                  let (data, response) = try? await URLSession.shared.data(from: url),
                  (response as? HTTPURLResponse)?.statusCode == 200
            else { return nil }
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            guard let batch = try? decoder.decode(Page.self, from: data).products else { return nil }
            items += batch
            if batch.count < 250 { break }
        }

        var products: [ShopProduct] = []
        var live: [String: LiveProduct] = [:]
        for item in items {
            // Lowest price among variants still in stock (or among all, if sold out).
            let inStock = item.variants.filter(\.available)
            guard let variant = (inStock.isEmpty ? item.variants : inStock)
                .min(by: { (Double($0.price) ?? 0) < (Double($1.price) ?? 0) })
            else { continue }
            let dollars = Double(variant.price) ?? 0
            products.append(ShopProduct(handle: item.handle, name: item.title, vendor: item.vendor, price: dollars))
            live[item.handle] = LiveProduct(
                title: item.title,
                vendor: item.vendor,
                price: Int((dollars * 100).rounded()),
                compareAtPrice: variant.compareAtPrice.flatMap(Double.init).map { Int(($0 * 100).rounded()) },
                available: !inStock.isEmpty,
                featuredImage: item.images.first?.src
            )
        }
        await ProductCatalog.shared.seed(live)
        cache[handle] = products
        return products
    }
}

// MARK: - Pages

/// Level 1: a department's sections, e.g. Baby → Shop by Age, Clothing, …
struct ShopDepartmentView: View {
    let department: ShopDepartment

    var body: some View {
        List {
            ForEach(department.sections) { section in
                if let link = section.directLink {
                    ShopLinkRow(link: link)
                } else {
                    NavigationLink(value: section) {
                        Text(section.title).font(.brand(.body, .semibold))
                    }
                }
            }
        }
        .meadowBackground()
        .navigationTitle(department.title)
    }
}

/// Level 2: a section's links, e.g. Clothing → One-Piece, Sleepwear, …
struct ShopSectionView: View {
    let section: ShopSection

    var body: some View {
        List(section.links) { ShopLinkRow(link: $0) }
            .meadowBackground()
            .navigationTitle(section.title)
    }
}

/// Opens a collection's products, or the web page for /pages/ links.
struct ShopLinkRow: View {
    let link: ShopLink
    @Environment(\.openURL) private var openURL

    var body: some View {
        if link.collection != nil {
            NavigationLink(value: link) {
                Text(link.title).font(.brand(.body, .semibold))
            }
        } else {
            Button { openURL(link.url) } label: {
                HStack {
                    Text(link.title).font(.brand(.body, .semibold)).foregroundStyle(Color.ink)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.muted)
                }
            }
            .accessibilityHint("Opens growingivy.xyz")
        }
    }
}

/// Level 3: every product in a store collection, with sort and filters.
struct StoreCollectionView: View {
    let link: ShopLink
    @State private var products: [ShopProduct]?
    @State private var failed = false

    var body: some View {
        Group {
            if let products {
                CategoryProductsView(title: link.title, products: products)
            } else if failed {
                VStack(spacing: 12) {
                    Text("Couldn't load these products.")
                        .font(.brand(.body))
                        .foregroundStyle(Color.muted)
                    Button("Try again") { Task { await load() } }
                        .font(.brand(.body, .semibold))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .meadowBackground()
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .meadowBackground()
            }
        }
        .navigationTitle(products == nil ? link.title : "")
        .navigationBarTitleDisplayMode(.inline)
        .task { if products == nil { await load() } }
    }

    private func load() async {
        failed = false
        if let handle = link.collection, let result = await StoreCollection.products(handle) {
            products = result
        } else {
            failed = true
        }
    }
}

/// The four department tiles at the top of the Shop tab.
struct ShopDepartmentTiles: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        HStack(spacing: 10) {
            ForEach(ShopMenu.departments) { department in
                Button {
                    router.shopPath.append(department)
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: department.symbol)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Color.accent)
                            .frame(height: 26)
                        Text(department.title)
                            .font(.brand(.subheadline, .bold))
                            .foregroundStyle(Color.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.appBackground))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.edgeGray, lineWidth: 1.5))
                    .contentShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
