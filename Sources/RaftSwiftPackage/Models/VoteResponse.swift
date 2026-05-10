//
//  VoteResponse.swift
//  RaftSwiftPackage
//
//  Represents the response to a RequestVote RPC in the Raft algorithm.
//
//  This message is sent by followers back to a candidate
//  to indicate whether their vote has been granted or denied.
//
//  It plays a key role in leader election, allowing candidates to:
//  - Count votes from the cluster
//  - Detect higher terms from other nodes
//  - Determine when a majority has been reached
//
//  Fields:
//  - term: current term of the responding follower (used for conflict resolution)
//  - granted: whether the follower granted its vote to the candidate
//
//  Conforms to:
//  - Codable → allows network serialization
//
//
//  
//
import Foundation

struct VoteResponse: Codable {
     let term: Int
     let granted: Bool

}
