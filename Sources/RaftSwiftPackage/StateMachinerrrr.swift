////
////  StateMachine.swift
////  DistributedRaft
////
////  Created by Mr_Hero 😎 on 19/04/2026.
////
//
//import Foundation
//
//final class StateMachine {
//
//    private let root: URL
//
//    init(nodeId: String) {
//        let base = FileManager.default.temporaryDirectory
//        self.root = base.appendingPathComponent("RaftNode_\(nodeId)")
//
//        do {
//            try FileManager.default.createDirectory(
//                at: root,
//                withIntermediateDirectories: true
//            )
//        } catch {
//            print("❌ Failed  to create folder: \(error)")
//        }
//    }
//    
//    func apply(_ entry: LogEntry, nodeId: String) {
//
//        switch entry.command {
//
//            case .createFile(let path, let data):
//
//                let fileURL = root.appendingPathComponent(path)
//
//                FileManager.default.createFile(
//                    atPath: fileURL.path,
//                    contents: data,
//                    attributes: nil
//                )
//
//                print("📄 [\(nodeId)] CREATED file: \(fileURL.path)")
//
//            case .deleteFile(let path):
//
//                let fileURL = root.appendingPathComponent(path)
//
//                do {
//                    try FileManager.default.removeItem(at: fileURL)
//                    print("🗑️ [\(nodeId)] DELETED file: \(fileURL.path)")
//                } catch {
//                    print("⚠️ [\(nodeId)] DELETE failed: \(fileURL.path) (file may not exist)")
//                }
//        }
//    }
//    
//    func readFile(path:String)-> Data? {
//        let fileURL = root.appendingPathComponent(path)
//        
//        if FileManager.default.fileExists(atPath: fileURL.path) {
//            return FileManager.default.contents(atPath: fileURL.path)
//        }else {
//            return nil
//        }
//    }
//}
