//
//  ImageSearchApp.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/6/25.
//

import SwiftUI

@main
struct ImageSearchApp: App {
    
    private let container = AppDIContainer()
    
    var body: some Scene {
        WindowGroup {
            SearchView(
                viewModel: container.makeSearchViewModel()
            )
        }
    }
}
