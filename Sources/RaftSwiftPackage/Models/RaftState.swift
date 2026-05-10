//
//  RaftState.swift
//  RaftSwiftPackage
//
//  Represents the persistent state of a Raft node.
//
//  This state is the ONLY part of the node that must survive crashes
//  and restarts to guarantee Raft correctness.
//
//  It is stored on disk and restored when the node boots,
//  ensuring the node can safely rejoin the cluster without
//  violating consensus rules.
//
//  Fields:
//  - currentTerm: latest term seen by the node (prevents stale leadership)
//  - votedFor: candidateId that received the node’s vote in the current term
//  - log: sequence of replicated commands forming the distributed log
//  - commitLength: highest log index safely committed by the cluster
//
//  Design goal:
//  Ensures safety and consistency across failures and restarts.
//


import Foundation

struct RaftState: Codable {
    let currentTerm: Int
    let votedFor: String?
    let log: [LogEntry]
    let commitLength: Int
}
