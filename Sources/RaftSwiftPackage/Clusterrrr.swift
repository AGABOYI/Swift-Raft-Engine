////
////  Cluster.swift
////  DistributedRaft
////
////  Created by Mr_Hero 😎 on 17/04/2026.
////
//
//import Foundation
//
//@available(macOS 10.15.0, *)
//public final actor Cluster {
//    
//    private let client: RaftNetworkClient
//    private let logger: RaftLogHandler
//    private let nodeMap: [String: String]
//    
//    // nodeMap example:
//    // ["A": "http://localhost:8080", "B": "http://localhost:8081"]
//    
//    public init(
//        client: RaftNetworkClient,
//        logger: RaftLogHandler,
//        nodeMap: [String: String]
//    ) {
//        self.client = client
//        self.logger = logger
//        self.nodeMap = nodeMap
//    }
//    
//    // MARK: - Vote request (RequestVote RPC)
//    func sendVoteRequest(
//        to candidate: String,
//        message: RequestVote
//    ) async -> VoteResponse? {
//        
//        guard let baseURL = nodeMap[candidate],
//              let url = URL(string: "\(baseURL)/vote") else {
//            logger.error("❌ Invalid vote URL for node \(candidate)")
//            return nil
//        }
//        
//        do {
//            let response = try await client.post(
//                url: url.absoluteString,
//                body: message,
//                responseType: VoteResponse.self
//            )
//            
//            
//            logger.info("vote response \(response.term)")
//            return response
//            
//            
//        } catch {
//            logger.error("❌ Vote request to \(candidate) failed error : \(error)")
//            return nil
//        }
//    }
//    
//    // MARK: - Log replication (AppendEntries RPC)
//    func sendLogRequest(
//        _ request: LogRequest,
//        to follower: String
//    ) async -> LogResponse? {
//        
//        guard let baseURL = nodeMap[follower],
//              let url = URL(string: "\(baseURL)/appendEntries") else  {
//            logger.error("❌ Invalid log URL for node \(follower)")
//            return nil
//        }
//        
//        do {
//            let result = try await client.post(
//                url: url.absoluteString,
//                body: request,
//                responseType: LogResponse.self
//            )
//            
//            logger.info("📦 Log response from [\(follower)]: success=\(result.success) ack=\(result.ack)")
//            
//            return result
//            
//        } catch {
//            logger.error("❌ Log request to [\(follower)] failed error: \(error)")
//            return nil
//        }
//    }
//}
//
//
////DistributedRaft/
////    cluster.swift
////    Node.swift
////    RaftModel.swift
////    StateMachine.swift
//
//
