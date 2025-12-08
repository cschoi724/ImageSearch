//
//  SearchResponseDTO.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

public struct SearchResponseDTO<T: Decodable>: Decodable {
    public let documents: [T]
    public let meta: MetaDTO
}
