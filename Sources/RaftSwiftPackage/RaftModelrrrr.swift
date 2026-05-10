////
////  Message.swift
////  DistributedRaft
////
////  Created by Mr_Hero 😎 on 12/04/2026.
////
//
//import Foundation
//
//
//public enum FileCommand: CustomStringConvertible , Codable , Sendable{
//    
//    case createFile(path: String, data: Data)
//    case deleteFile(path: String)
//    
//    public var description: String {
//        switch self {
//        case .createFile(path: let path, _):
//            return "createFile(\(path))"
//        case .deleteFile(path: let path):
//            return "deleteFile(\(path))"
//        }
//    }
//}
//
//// MARK: - Log Entry
//public struct LogEntry: Codable, Sendable {
//    public let index: Int
//    public let term: Int
//    public let command: FileCommand
//
//    public init(index: Int, term: Int, command: FileCommand) {
//        self.index = index
//        self.term = term
//        self.command = command
//    }
//}
//
//struct VoteResponse: Codable {
//     let term: Int
//     let granted: Bool
//
//}
//
//// MARK: - RequestVote RPC
//struct RequestVote: Codable {
//     let candidateId: String
//     let term: Int
//     let lastLogIndex: Int
//     let lastLogTerm: Int
//}
//
//// MARK: - AppendEntries RPC
//public struct LogRequest: Codable , Sendable{
//    public let leaderId: String
//    public let term: Int
//    public let prefixLen: Int
//    public let prefixTerm: Int
//    public let commitLength: Int
//    public let suffix: [LogEntry]
//
//    public init(
//        leaderId: String,
//        term: Int,
//        prefixLen: Int,
//        prefixTerm: Int,
//        commitLength: Int,
//        suffix: [LogEntry]
//    ) {
//        self.leaderId = leaderId
//        self.term = term
//        self.prefixLen = prefixLen
//        self.prefixTerm = prefixTerm
//        self.commitLength = commitLength
//        self.suffix = suffix
//    }
//}
//
//struct LogResponse: Codable, Sendable {
//     let term: Int
//     let ack: Int
//     let success: Bool
//}
//
//// MARK: - Persistent Raft State
////
//// This structure represents the core Raft data that MUST survive crashes
//// and node restarts, as required by the Raft consensus algorithm.
////
//// Why persistence matters:
//// - Prevents stale leaders (currentTerm)
//// - Prevents double voting (votedFor)
//// - Ensures log consistency across the cluster (log)
//// - Guarantees correct state machine progress (commitLength)
////
//// This state is serialized to disk (JSON) and restored on startup,
//// allowing the node to safely rejoin the cluster after a failure.
////
//struct RaftState: Codable {
//    let currentTerm: Int
//    let votedFor: String?
//    let log: [LogEntry]
//    let commitLength: Int
//}
