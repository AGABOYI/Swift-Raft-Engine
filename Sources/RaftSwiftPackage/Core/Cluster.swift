//
//  Cluster.swift
//  RaftSwiftPackage
//
//  Network coordination layer for the Raft cluster.
//
//  Responsibilities:
//  - Handles inter-node communication
//  - Sends Raft RPCs between nodes
//  - Dispatches RequestVote messages
//  - Dispatches AppendEntries messages
//  - Isolates networking concerns from Raft consensus logic
//
//  This actor acts as the communication bridge between
//  distributed Raft nodes while keeping the core Node
//  implementation transport-independent.
//
//  Design goals:
//  - Concurrency safety using Swift actors
//  - Clear separation of networking and consensus logic
//  - Transport abstraction through RaftNetworkClient
//  - Fault-tolerant distributed communication
//
//  
//

import Foundation

@available(macOS 10.15.0, *)
public final actor Cluster {
    
    private let client: RaftNetworkClient
    private let logger: RaftLogHandler
    private let nodeMap: [String: String]
    
    // nodeMap example:
    // ["A": "http://localhost:8080", "B": "http://localhost:8081"]
    
    public init(
        client: RaftNetworkClient,
        logger: RaftLogHandler,
        nodeMap: [String: String]
    ) {
        self.client = client
        self.logger = logger
        self.nodeMap = nodeMap
    }
    
    // MARK: - Vote request (RequestVote RPC)
    func sendVoteRequest(
        to candidate: String,
        message: RequestVote
    ) async -> VoteResponse? {
        
        guard let baseURL = nodeMap[candidate],
              let url = URL(string: "\(baseURL)/vote") else {
            logger.error("❌ Invalid vote URL for node \(candidate)")
            return nil
        }
        
        do {
            let response = try await client.post(
                url: url.absoluteString,
                body: message,
                responseType: VoteResponse.self
            )
            
            
            logger.info("vote response \(response.term)")
            return response
            
            
        } catch {
            logger.error("❌ Vote request to \(candidate) failed error : \(error)")
            return nil
        }
    }
    
    // MARK: - Log replication (AppendEntries RPC)
    func sendLogRequest(
        _ request: LogRequest,
        to follower: String
    ) async -> LogResponse? {
        
        guard let baseURL = nodeMap[follower],
              let url = URL(string: "\(baseURL)/appendEntries") else  {
            logger.error("❌ Invalid log URL for node \(follower)")
            return nil
        }
        
        do {
            let result = try await client.post(
                url: url.absoluteString,
                body: request,
                responseType: LogResponse.self
            )
            
            logger.info("📦 Log response from [\(follower)]: success=\(result.success) ack=\(result.ack)")
            
            return result
            
        } catch {
            logger.error("❌ Log request to [\(follower)] failed error: \(error)")
            return nil
        }
    }
}



