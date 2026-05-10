//
//  RaftNetworkClient.swift
//  RaftSwiftPackage
//
//  
//

import Foundation

@available(macOS 10.15.0, *)
public protocol RaftNetworkClient: Sendable{
    func post<T: Codable, R: Codable>(
        url: String,
        body: T,
        responseType: R.Type
    ) async throws -> R
}
