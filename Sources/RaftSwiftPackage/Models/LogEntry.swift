//
//  LogEntry.swift
//  RaftSwiftPackage
//
//  Represents a single entry in the Raft replicated log.
//
//  The log is the core data structure of the Raft consensus algorithm.
//  It stores an ordered sequence of commands that all nodes in the
//  cluster must eventually agree on.
//
//  Each log entry represents one client operation that has been
//  accepted into the distributed system and is being replicated.
//
//  Fields:
//  - index: position of the entry in the log (monotonically increasing)
//  - term: Raft term in which this entry was created (used for conflict resolution)
//  - command: client operation to execute on the state machine
//
//  Log entries are:
//  - appended by the leader
//  - replicated to followers
//  - committed once a majority agrees
//  - applied to the state machine in order
//
//  Conforms to:
//  - Codable  → enables persistence and network transmission
//  - Sendable → supports Swift concurrency safety
//
//
//  
//
import Foundation

public struct LogEntry: Codable, Sendable {
    public let index: Int
    public let term: Int
    public let command: FileCommand

    public init(index: Int, term: Int, command: FileCommand) {
        self.index = index
        self.term = term
        self.command = command
    }
}
