//
//  LogResponse.swift
//  RaftSwiftPackage
//
//  Represents the response returned by a Raft follower
//  after processing an AppendEntries (log replication) request.
//
//  This response informs the leader about:
//  - Whether the log append was successful
//  - The follower’s updated acknowledgment index
//  - The follower’s current term (used for consistency checks)
//
//  It is used by the leader to:
//  - Track replication progress across the cluster
//  - Detect log inconsistencies between nodes
//  - Determine when entries are safe to commit
//
//  Fields:
//  - term: current term of the follower (used for leader correction)
//  - ack: highest log index successfully acknowledged by the follower
//  - success: whether the append operation was accepted or rejected
//
//  Conforms to:
//  - Codable  → enables network transmission
//  - Sendable → supports Swift concurrency safety
//
//
//
//  
//
import Foundation

struct LogResponse: Codable, Sendable {
     let term: Int
     let ack: Int
     let success: Bool
}
