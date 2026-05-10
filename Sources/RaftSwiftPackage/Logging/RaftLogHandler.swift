//
//  RaftLogHandler.swift
//  RaftSwiftPackage
//
// 
//
import Foundation

@available(macOS 10.15.0, *)
public protocol RaftLogHandler {
    func info(_ message: String)
    func error(_ message: String)
    func warning(_ message: String)
}
