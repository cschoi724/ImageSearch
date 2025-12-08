//
//  SearchImageRowView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/7/25.
//

import SwiftUI
import Kingfisher

struct SearchImageRowView: View {
    let item: SearchViewModel.SearchImageItem
    let onBookmarkTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                imageView
                    .clipped()
                
                bookmarkButton
                    .padding(8)
            }
            
            infoView
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemBackground))
                .shadow(
                    color: Color.black.opacity(0.05),
                    radius: 4, x: 0, y: 2
                )
        )
    }
    
    private var imageView: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let aspect = imageAspectRatio
            let height = width * aspect
            
            KFImage(URL(string: item.image.imageUrl))
                .alternativeSources(
                    [.network(URL(string: item.image.thumbnailUrl)!)]
                )
                .placeholder {
                    ZStack {
                        Color(.secondarySystemBackground)
                        ProgressView()
                    }
                }
                .cancelOnDisappear(true)
                .resizable()
                .scaledToFill()
                .frame(width: width, height: height)
                .clipped()
                
        }
        .frame(
            height: thumbnailHeight(
                forWidth: UIScreen.main.bounds.width - 32
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var infoView: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let site = item.image.displaySiteName {
                Text(site)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Text(item.image.collection)
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
    }
    
    private var bookmarkButton: some View {
        Button(action: onBookmarkTap) {
            Image(systemName: item.isBookmarked ? "bookmark.fill" : "bookmark")
                .foregroundColor(item.isBookmarked ? .yellow : .white)
                .padding(8)
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.4))
                )
        }
        .buttonStyle(.plain)
    }
    
    private var imageAspectRatio: CGFloat {
        let width = CGFloat(item.image.width)
        let height = CGFloat(item.image.height)
        guard width > 0, height > 0 else {
            return 3.0 / 4.0
        }
        return height / width
    }
    
    private func thumbnailHeight(forWidth width: CGFloat) -> CGFloat {
        width * imageAspectRatio
    }
}


struct SearchImageRowView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SearchImageRowView(
                item: SearchViewModel.SearchImageItem(
                    image: SearchMock.image1,
                    isBookmarked: false
                ),
                onBookmarkTap: { }
            )
            .padding()
            .previewLayout(.sizeThatFits)
            .previewDisplayName("Row 기본")
            
            SearchImageRowView(
                item: SearchViewModel.SearchImageItem(
                    image: SearchMock.image2,
                    isBookmarked: true
                ),
                onBookmarkTap: { }
            )
            .padding()
            .previewLayout(.sizeThatFits)
            .previewDisplayName("Row 북마크")
        }
    }
}
