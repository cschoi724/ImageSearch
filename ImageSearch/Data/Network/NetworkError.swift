//
//  NetworkError.swift
//  ImageSearch
//
//  Created by 일하는석찬 on 12/8/25.
//

import Foundation

public enum NetworkError: Error {
    case invalidURL
    case transport(URLError)
    case statusCode(Int, Data?)
    case decoding(Error, Data?)
}
