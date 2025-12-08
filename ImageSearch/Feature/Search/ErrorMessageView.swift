//
//  ErrorMessageView.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import SwiftUI

struct ErrorMessageView: View {
    let message: String
    
    var body: some View {
        VStack {
            Spacer()
            Text(message)
                .font(.footnote)
                .foregroundColor(.red)
                .padding(.bottom, 8)
        }
        .padding(.horizontal)
    }
}

struct ErrorMessageView_Previews: PreviewProvider {
    static var previews: some View {
        ErrorMessageView(message: "네트워크 오류가 발생했습니다.")
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
