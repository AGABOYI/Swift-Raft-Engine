//
//  RaftError.swift
//  RaftSwiftPackage
//
//  
//

import Foundation

public enum RaftError: Error {
    case notLeader(leaderId: String?)
    case noLeaderAvailable
    case nodeDead
}
