//
//  FileCommand.swift
//  RaftSwiftPackage
//
//  Represents client-issued commands that are replicated
//  across the Raft cluster through the distributed log.
//
//  In Raft, all state changes must go through the log.
//  This enum defines the possible operations a client can request,
//  which are then replicated and applied consistently on all nodes.
//
//  Each command is eventually executed by the state machine
//  after the cluster reaches consensus.
//
//  Fields:
//  - createFile(path, data): creates a file at the given path with binary data
//  - deleteFile(path): deletes a file at the given path
//
//  Conforms to:
//  - Codable   → enables network transmission and persistence
//  - Sendable  → supports Swift concurrency safety
//  - CustomStringConvertible → provides human-readable logs for debugging
//
//
//  
//

import Foundation


public enum FileCommand: CustomStringConvertible , Codable , Sendable{
    
    case createFile(path: String, data: Data)
    case deleteFile(path: String)
    
    public var description: String {
        switch self {
        case .createFile(path: let path, _):
            return "createFile(\(path))"
        case .deleteFile(path: let path):
            return "deleteFile(\(path))"
        }
    }
}
