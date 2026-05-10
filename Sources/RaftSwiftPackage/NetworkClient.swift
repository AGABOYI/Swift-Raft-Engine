////
////  File.swift
////  RaftSwiftPackage
////
////  Created by Mr_Hero 😎 on 27/04/2026.
////
//
//import Foundation
//
//@available(macOS 10.15.0, *)
//public protocol RaftNetworkClient: Sendable{
//    func post<T: Codable, R: Codable>(
//        url: String,
//        body: T,
//        responseType: R.Type
//    ) async throws -> R
//}
//
//public protocol RaftLogHandler {
//    func info(_ message: String)
//    func error(_ message: String)
//    func warning(_ message: String)
//}
