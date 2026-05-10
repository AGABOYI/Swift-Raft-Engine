//
//  LogRequest.swift
//  RaftSwiftPackage
//
//  Represents the AppendEntries RPC sent by a Raft leader
//  to follower nodes.
//
//  This message is the core mechanism used for:
//  - Replicating log entries across the cluster
//  - Sending periodic heartbeat signals (empty suffix)
//  - Synchronizing follower logs with the leader
//  - Advancing the committed index in the cluster
//
//  It carries both the leader’s log context and the new entries
//  that followers must append to stay consistent.
//
//  Fields:
//  - leaderId: unique identifier of the leader sending the request
//  - term: current term of the leader (used for safety checks)
//  - prefixLen: number of log entries the leader assumes are already replicated
//  - prefixTerm: term of the log entry immediately before the suffix
//  - commitLength: highest log index safely committed by the leader
//  - suffix: new log entries that should be appended by followers
//
//  Conforms to:
//  - Codable  → enables network serialization
//  - Sendable → supports Swift concurrency safety
//

// 
//
import Foundation

public struct LogRequest: Codable , Sendable{
    public let leaderId: String
    public let term: Int
    public let prefixLen: Int
    public let prefixTerm: Int
    public let commitLength: Int
    public let suffix: [LogEntry]

    public init(
        leaderId: String,
        term: Int,
        prefixLen: Int,
        prefixTerm: Int,
        commitLength: Int,
        suffix: [LogEntry]
    ) {
        self.leaderId = leaderId
        self.term = term
        self.prefixLen = prefixLen
        self.prefixTerm = prefixTerm
        self.commitLength = commitLength
        self.suffix = suffix
    }
}
