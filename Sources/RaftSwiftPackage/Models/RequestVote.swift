//
//  RequestVote.swift
//  RaftSwiftPackage
//
//  Represents the RequestVote RPC in the Raft consensus algorithm.
//
//  This message is sent by a candidate node during an election
//  to request votes from other nodes in the cluster.
//
//  It contains enough metadata for followers to decide whether
//  the candidate’s log is sufficiently up-to-date and whether
//  it is safe to grant their vote.
//
//  Fields:
//  - candidateId: unique identifier of the node requesting votes
//  - term: current election term of the candidate
//  - lastLogIndex: index of the last log entry held by the candidate
//  - lastLogTerm: term of the candidate’s last log entry
//
//  This information ensures Raft’s safety property:
//  only the most up-to-date node can become leader.
//
//
// 
//
import Foundation

struct RequestVote: Codable {
     let candidateId: String
     let term: Int
     let lastLogIndex: Int
     let lastLogTerm: Int
}
