////
////  Node.swift
////  DistributedRaft
////
////  Created by Mr_Hero 😎 on 12/04/2026.
////
//
//import Foundation
//
//@available(macOS 10.15, *)
//public final actor  Node {
//    
//    
//    // MARK: - Identity
//    let id: String
//    let allNodes: [String]
//    let cluster: Cluster
//    
//    let logger: RaftLogHandler
//    
//    private let stateMachine: StateMachine
//    private let stateFileURL: URL
//    
//    // MARK: - Persistent state (MUST survive crashes)
//    //
//    // In Phase 1: stored in memory only (simulation)
//    // In later phases: will be persisted to disk (FileManager / database)
//    //
//    // According to Raft safety requirements:
//    // - currentTerm MUST persist (prevents stale leaders)
//    // - votedFor MUST persist (prevents double voting)
//    // - log MUST persist (ensures consistency)
//    // - commitLength persisted (Kleppmann model simplification)
//    var currentTerm: Int = 0
//    var votedFor: String? = nil
//    var log: [LogEntry] = []
//    var commitLength: Int = 0
//    
//    // MARK: - Volatile state
//    // MARK: - Role
//    enum Role {
//        case follower
//        case candidate
//        case leader
//    }
//    
//    var role: Role = .follower
//    var currentLeader: String? = nil
//    
//    // MARK: - Election state
//    var votesReceived: Set<String> = []
//    
//    // MARK: - Replication state (future phases, but we define now safely)
//    var sentLength: [String: Int] = [:]
//    var ackedLength: [String: Int] = [:]
//    
//    // MARK: - Timers
//    var electionTimer: Task<Void,Never>?
//    var heartbeatTimer: Task<Void,Never>?
//    
//    // MARK: - Simulation variables
//    
//    var isAlive: Bool = true
//    
//    // MARK: - Init
//    
//    public init(id: String, nodes: [String], logger: RaftLogHandler , cluster: Cluster) {
//        self.id = id
//        self.allNodes = nodes
//        self.logger = logger
//        self.cluster = cluster
//        self.stateMachine = StateMachine(nodeId: id)
//        
//        let base = FileManager.default.temporaryDirectory
//        let root = base.appendingPathComponent("RaftNode_\(id)")
//        
//        self.stateFileURL = root.appendingPathComponent("raft_state.json")
//        
//        //        initializeState()
//        //        loadState()
//    }
//    
//    public func start() {
//        restoreOrInitializeState()
//        
//        logger.info("🚀 Node[\(id)] starting Raft runtime")
//        
//        startElectionTimer()
//    }
//    
//    // MARK: - Load Raft State from Disk or  fresh initializing
//    func restoreOrInitializeState() {
//        if FileManager.default.fileExists(atPath: stateFileURL.path) {
//            loadState()
//        } else {
//            initializeState()
//        }
//    }
//    
//    func loadState() {
//        
//        //        guard FileManager.default.fileExists(atPath: stateFileURL.path) else {
//        //            print("📂 [\(id)] No previous state found")
//        //            return
//        //        }
//        
//        do {
//            let data = try Data(contentsOf: stateFileURL)
//            let state = try JSONDecoder().decode(RaftState.self, from: data)
//            
//            self.currentTerm = state.currentTerm
//            self.votedFor = state.votedFor
//            self.log = state.log
//            self.commitLength = state.commitLength
//            
//            logger.info("♻️ [\(id)] State restored from disk")
//            
//        } catch {
//            logger.error("❌ [\(id)] Failed to load state: \(error)")
//        }
//    }
//    
//    func persistState() {
//        
//        let state = RaftState(
//            currentTerm: currentTerm,
//            votedFor: votedFor,
//            log: log,
//            commitLength: commitLength
//        )
//        
//        do {
//            let data = try JSONEncoder().encode(state)
//            try data.write(to: stateFileURL)
//            
//            logger.info("💾 [\(id)] State persisted")
//        } catch {
//            logger.error("❌ [\(id)] Failed to persist state: \(error)")
//        }
//    }
//    
//    // MARK: - (1/9) INITIALISATION
//    
//    func initializeState() {
//        currentTerm = 0
//        votedFor = nil
//        log = []
//        commitLength = 0
//        
//        role = .follower
//        currentLeader = nil
//        
//        votesReceived = []
//        sentLength = [:]
//        ackedLength = [:]
//    }
//    
//    // MARK: - Recovery from crash
//    
//    //    func recoverFromCrash() {
//    //        role = .follower
//    //        currentLeader = nil
//    //
//    //        votesReceived = []
//    //        sentLength = [:]
//    //        ackedLength = [:]
//    //
//    //        startElectionTimer()
//    //    }
//    
//    // MARK: - Election: Node compete to be elected leader
//    
//    func startElection() {
//        guard isAlive else { return }
//        guard role != .leader else { return }
//        
//        // 1. Increment term
//        currentTerm += 1
//        
//        // 2. Become candidate
//        role = .candidate
//        
//        // 3. Vote for self
//        votedFor = id
//        votesReceived = [id]
//        
//        // 4. persit  currentTerm & votedFor
//        persistState()
//        
//        // 5. Reset leader
//        currentLeader = nil
//        
//        // 6. Get last log info
//        let lastLogIndex = log.count
//        let lastLogTerm = log.last?.term ?? 0
//        
//        // 7. Create RequestVote message
//        let message = RequestVote(
//            candidateId: id,
//            term: currentTerm,
//            lastLogIndex: lastLogIndex,
//            lastLogTerm: lastLogTerm
//        )
//        
//        // 8. Send to others
//        sendRequestVote(message)
//        
//        // keep trying to be candidate and get elected
//        // retry election if failed
//        startElectionTimer()
//    }
//    
//    // C'est comme si on disait :<< Hey node, essaie (ou re-essaie) de te faire élir (ou élir à nouveau leader) leader
//    func startElectionTimer() {
//        
//        guard isAlive else { return }
//        
//        guard role != .leader else {
//            logger.warning("🚨 Hold up! You're already the LEADER 👑 — no more elections for you 😎")
//            return
//        }
//        
//        // electionTimer?.invalidate()
//        electionTimer?.cancel()
//        
//        let timeout = Double.random(in: 1.5...3.0)
//        //
//        //        electionTimer = Timer.scheduledTimer(withTimeInterval: timeout, repeats: false, block: { [weak self] _ in
//        //            Task { [weak self] in
//        //                await self?.onElectionTimeout()
//        //            }
//        //
//        //        })
//        
//        electionTimer = Task { [weak self] in
//            guard let self = self else { return }
//            
//            try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
//            
//            // IMPORTANT: check cancellation
//            if Task.isCancelled { return }
//            
//            await self.onElectionTimeout()
//        }
//        
//        
//        
//    }
//    
//    func onElectionTimeout() {
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → ignoring election timeout (no election allowed)")
//            return
//        }
//        
//        logger.info("⏰ Node:[\(id)] election timeout... starting election ⚙️")
//        startElection()
//    }
//    
//    // MARK:  Candidate send request to other nodes to request their vote for him to be leader
//    
//    func sendRequestVote(_ message: RequestVote) {
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't send votes  request")
//            return
//        }
//        for node in allNodes {
//            if node == id { continue }
//            
//            logger.info("📨 Node:[\(id)] sending RequestVote → [\(node)] | term =\(message.term)")
//            
//            Task{[weak self] in
//                
//                guard let self = self else {return}
//                
//                if let response =  await self.cluster.sendVoteRequest(
//                    to: node,
//                    message: message
//                ) {
//                    await self.onReceiveVoteResponse(
//                        voterId: node,
//                        term: response.term,
//                        granted: response.granted
//                    )
//                }
//                
//            }
//            
//        }
//    }
//    
//    
//    // MARK: - Other node receive vote request from a candidate
//    
//    public  func onReceiveVoteRequest(
//        candidateId: String,
//        term: Int,
//        lastLogIndex: Int,
//        lastLogTerm: Int
//    ) -> (term: Int, granted: Bool) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't receive vote request")
//            return (currentTerm, false)
//        }
//        
//        // MARK: 1. If candidate term is greater than mine → update my state
//        if term > currentTerm {
//            becomeFollower(term: term)
//        }
//        
//        // MARK: 2. Compute my last log term
//        let myLastLogTerm = log.last?.term ?? 0
//        
//        // MARK: 3. Log OK condition (Raft safety rule)
//        // logOk checks whether the current candiate log is ok to vote
//        let logOk =
//        (lastLogTerm > myLastLogTerm) ||
//        (lastLogTerm == myLastLogTerm && lastLogIndex >= log.count)
//        
//        // MARK: 4. Check vote eligibility
//        let canVote =
//        term == currentTerm &&
//        logOk &&
//        (votedFor == nil || votedFor == candidateId)
//        
//        // MARK: 5. Send response
//        if canVote {
//            votedFor = candidateId
//            // persist votedFor
//            persistState()
//            // RESET TIMER (you after accepting a candidate)
//            startElectionTimer()
//            
//            logger.info("🗳️ Node:[\(id)] voted for [\(candidateId)] | term=\(currentTerm)")
//            
//            return (currentTerm, true)
//        } else {
//            logger.info("🚫 Node:[\(id)] refused vote for [\(candidateId)] | term=\(currentTerm)")
//            
//            return (currentTerm , false)
//        }
//    }
//    
//    //    // MARK: node sends back its vote to the candidate
//    //
//    //    func sendVoteResponse(to candidateId: String, success: Bool) {
//    //        guard isAlive else {
//    //            print("💀 Node[\(id)] is DEAD → can't send vote response")
//    //            return
//    //        }
//    //        if success {
//    //            print("🗳️ Node:[\(id)] voted for [\(candidateId)] | term=\(currentTerm)")
//    //        } else {
//    //            print("🚫 Node:[\(id)] refused vote for [\(candidateId)] | term=\(currentTerm)")
//    //        }
//    //
//    //        cluster.sendVoteResponse(
//    //            to: candidateId,
//    //            voterId: id,
//    //            term: currentTerm,
//    //            granted: success
//    //        )
//    //
//    //    }
//    
//    // MARK: - Candidate after requesting vote for him to be leader , collect responses back
//    
//    func onReceiveVoteResponse(
//        voterId: String,
//        term: Int,
//        granted: Bool
//    ) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't receive vote response")
//            return
//        }
//        
//        // MARK: 1. Ignore if not candidate
//        guard role == .candidate else { return }
//        
//        // MARK: 2. If term mismatch and still valid vote
//        if term > currentTerm {
//            becomeFollower(term: term)
//            return
//        }
//        
//        // MARK: 3. Only accept votes for current term
//        guard term == currentTerm else { return }
//        
//        // MARK: 4. If vote granted → add to set
//        if granted {
//            votesReceived.insert(voterId)
//        }
//        
//        // MARK: 5. Check majority which should be more thatn half of the cluster
//        let majority = ( allNodes.count / 2 ) + 1
//        
//        if votesReceived.count >= majority {
//            
//            logger.info("🎉 Cluster update: new leader elected → Node[\(id)] 👑")
//            
//            role = .leader
//            currentLeader = id
//            
//            // We became leader:
//            // - stop election timer (we no longer need to start elections)
//            // - start heartbeat timer to continuously inform followers we are alive
//            electionTimer?.cancel()
//            
//            startHeartbeatTimer()
//            
//            // Initialize replication state (as per PPT)
//            // newLeader should now inform others that who is their new leader
//            for follower in allNodes where follower != id {
//                sentLength[follower] = log.count
//                ackedLength[follower] = 0
//                
//                replicateLog(to: follower)
//            }
//        }
//    }
//    
//    
//    // MARK: - (4/9) Client Request Entry Point
//    //
//    // This function represents a CLIENT sending a command into the Raft cluster.
//    //
//    // Flow:
//    // 1. A request (e.g., "store X") arrives at THIS node.
//    // 2. If this node is NOT the leader:
//    //      → it forwards the request to the current leader.
//    // 3. If this node IS the leader:
//    //      → it appends the command to its own log (source of truth)
//    //      → marks itself as having acknowledged the entry
//    //      → starts replication to all followers (via replicateLog)
//    //
//    // Important:
//    // - Only the LEADER is allowed to modify the log.
//    // - Followers NEVER append directly — they must forward requests.
//    // - This is how Raft ensures a single, consistent history across the cluster.
//    
//    public func onClientRequest(_ message: FileCommand) throws {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't client request")
//            throw RaftError.nodeDead
//        }
//        
//        // If NOT leader → forward to leader
//        guard role == .leader else {
//            if let leader = currentLeader {
//                // forwardToLeader(message, leader: leader)
//                throw RaftError.notLeader(leaderId: leader)
//            } else {
//                print("[\(id)] No leader available yet, cannot forward request")
//                throw RaftError.noLeaderAvailable
//            }
//            return
//        }
//        
//        // Leader handles request
//        
//        // 1. Append to log
//        let newEntry = LogEntry(
//            index: log.count,
//            term: currentTerm,
//            command: message
//        )
//        
//        log.append(newEntry)
//        
//        //persist new log entries
//        persistState()
//        
//        logger.info("📝 Node:[\(id)] received client request → appended to log (command: \(message))")
//        
//        // 2. Acknowledge self
//        ackedLength[id] = log.count
//        
//        // 3. Replicate to followers
//        for follower in allNodes where follower != id {
//            replicateLog(to: follower)
//        }
//    }
//    
//    //    func forwardToLeader(_ message: FileCommand, leader: String) {
//    //        print("[\(id)] Forwarding request '\(message)' to leader \(leader)")
//    //    }
//    
//    // MARK: - Heartbeat Mechanism (Leader Stability + Log Replication)
//    //
//    // In Raft, the LEADER must continuously assert its authority by sending periodic
//    // messages to all followers.
//    //
//    // These messages serve TWO purposes:
//    // 1. Heartbeats → confirm that the leader is still alive
//    // 2. Log replication trigger → ensure followers stay synchronized
//    //
//    // If followers do NOT receive these periodic messages, they assume the leader
//    // has failed and will start a new election.
//    //
//    // This is the core mechanism that prevents split-brain and keeps the cluster stable.
//    
//    func startHeartbeatTimer() {
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't set a new heart beat timer")
//            return
//        }
//        heartbeatTimer?.cancel()
//        
//        //        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
//        //            Task{[weak self] in
//        //                await self?.sendHeartbeats()
//        //            }
//        //
//        //        }
//        
//        heartbeatTimer = Task { [weak self] in
//            guard let self = self else { return }
//            while !Task.isCancelled {
//                
//                let shouldContinue = await self.sendHeartbeats()
//                
//                if !shouldContinue {
//                    break
//                }
//                
//                try? await Task.sleep(nanoseconds: 300_000_000) // 0.3s
//            }
//        }
//    }
//    
//    func sendHeartbeats()-> Bool {
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't send heartbeat")
//            return false
//        }
//        guard role == .leader else { return false }
//        
//        logger.info("Leader :[\(id)] sending heartbeats 💗...")
//        
//        for follower in allNodes where follower != id {
//            replicateLog(to: follower)
//        }
//        
//        return true
//    }
//    
//    // MARK: - Replicating logs from leader to followers
//    //
//    // This implements Raft's REPLICATELOG (AppendEntries RPC).
//    // It is used for both:
//    // 1. Log replication (when new entries exist)
//    // 2. Heartbeats (when suffix is empty)
//    
//    func replicateLog(to follower: String) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't replicate logs")
//            return
//        }
//        
//        // 1. All log entries leader thinks it has already sent to the follower
//        let prefixLen = sentLength[follower] ?? 0
//        
//        // 2. All of new log entries leader thinks it has not yet sent to follower
//        let suffix = Array(log.dropFirst(prefixLen))
//        
//        // 3. Compute prefix term (term of last entry before suffix)
//        let prefixTerm: Int = {
//            if prefixLen > 0 {
//                return log[prefixLen - 1].term
//            } else {
//                return 0
//            }
//        }()
//        
//        // 4. Build LogRequest (AppendEntries RPC)
//        let request = LogRequest(
//            leaderId: id,
//            term: currentTerm,
//            prefixLen: prefixLen,
//            prefixTerm: prefixTerm,
//            commitLength: commitLength,
//            suffix: suffix
//        )
//        
//        // 5. Send to follower (network simulation)
//        Task{
//            await cluster.sendLogRequest(request, to: follower)
//        }
//        
//    }
//    
//    // MARK: - (6/9) Follower receiving LogRequest (AppendEntries RPC)
//    //
//    // This is the core consistency rule of Raft.
//    // Followers either accept or reject the leader's log.
//    
//    public func onReceiveLogRequest(_ request: LogRequest)-> (term: Int, ack: Int, success: Bool) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't receive log request")
//            return (currentTerm, 0, false)
//        }
//        
//        let leaderId = request.leaderId
//        let term = request.term
//        let prefixLen = request.prefixLen
//        let prefixTerm = request.prefixTerm
//        let leaderCommit = request.commitLength
//        let suffix = request.suffix
//        
//        
//        // 1. Term handling (leader election safety)
//        if term > currentTerm {
//            becomeFollower(term: term)
//            // electionTimer?.invalidate()
//        }
//        
//        // If valid leader for this term → accept leadership
//        if term == currentTerm {
//            
//            role = .follower
//            currentLeader = leaderId
//            
//            // IMPORTANT: reset election timer
//            startElectionTimer()
//        }
//        
//        
//        
//        
//        // 2. Log consistency check
//        let logOk: Bool = {
//            // follower must have enough log entries
//            guard log.count >= prefixLen else { return false }
//            
//            // empty prefix is always valid
//            if prefixLen == 0 { return true }
//            
//            // check term match at prefix boundary
//            return log[prefixLen - 1].term == prefixTerm
//        }()
//        
//        // 3. If log is consistent → append
//        if term == currentTerm && logOk {
//            
//            appendEntries(prefixLen: prefixLen, leaderCommit: leaderCommit, suffix: suffix)
//            
//            let ack = prefixLen + suffix.count
//            
//            return (currentTerm, ack, true)
//            
//        } else {
//            
//            // reject → leader will backtrack (handled in 7/9)
//            return (currentTerm, 0, false)
//        }
//    }
//    
//    // MARK:  AppendEntries (Follower Log Update & Conflict Resolution)
//    //
//    // This function is the core of Raft log consistency on the FOLLOWER side.
//    // It is called when a follower receives a LogRequest (AppendEntries RPC)
//    // from the leader.
//    //
//    // Responsibilities:
//    //
//    // 1. Conflict Detection & Resolution
//    //    - If the follower already has entries beyond prefixLen,
//    //      and any of those entries conflict with the leader's suffix (term mismatch),
//    //      the follower DELETES all conflicting entries starting from the conflict point.
//    //    - This ensures that any incorrect or outdated history is removed.
//    //
//    // 2. Append Missing Entries
//    //    - After conflicts are resolved, the follower appends any new entries
//    //      from the leader (suffix) that it does not already have.
//    //    - This brings the follower’s log in sync with the leader.
//    //
//    // 3. Commit Entries (State Machine Application)
//    //    - If the leader’s commit index (leaderCommit) is ahead of the follower’s,
//    //      the follower applies all newly committed entries to its state machine.
//    //    - This is where the log actually produces real effects (e.g., storing a file).
//    //
//    // Key Concepts:
//    // - prefixLen: how many entries the leader believes the follower already has
//    // - suffix: new entries to append after prefixLen
//    // - commitLength: highest index safely committed (agreed by majority)
//    //
//    // Important:
//    // - The leader is always the source of truth.
//    // - Followers never try to "fix" logs themselves — they strictly follow the leader.
//    // - This function guarantees that all nodes eventually converge to the same log.
//    
//    func appendEntries(prefixLen: Int, leaderCommit: Int, suffix: [LogEntry]) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't append entries")
//            return
//        }
//        // 1. Conflict detection
//        if !suffix.isEmpty && log.count > prefixLen {
//            
//            // We already know that both leader and follower agree on the log
//            // up to prefixLen - 1. That part is safe and will never change here.
//            
//            // From prefixLen onward, logs may differ, so we need to check
//            // whether the follower still matches the leader in this new part.
//            
//            // We pick the LAST possible position where both logs  overlap .
//            // This is just a quick way to detect if they diverged anywhere in the suffix.
//            let index = min(log.count, prefixLen + suffix.count) - 1
//            
//            // We compare the same logical position in both logs:
//            // leader suffix vs follower log.
//            // If they are different, it means the histories diverged after prefixLen.
//            if log[index].term != suffix[index - prefixLen].term {
//                
//                // If there is a mismatch, we do not try to fix piece by piece.
//                // Instead, we trust only the known safe prefix and discard the rest.
//                log = Array(log.prefix(prefixLen))
//                
//                // persist logs
//                persistState()
//            }
//        }
//        
//        // Leader     [A,B,C,D,E]
//        // Follower   [A,B,C]
//        
//        // L :   [A]
//        // F : []
//        
//        // 2. Append missing entries from leader
//        if prefixLen + suffix.count > log.count {
//            
//            // prefixLen = where leader and follower are guaranteed to match
//            // suffix    = leader’s entries AFTER that point (the truth we want to enforce)
//            
//            // From prefixLen onward, follower may already contain part of the suffix.
//            // We need to figure out how much of the suffix is ALREADY present in follower.
//            
//            // log.count - prefixLen = number of entries follower has AFTER the prefix
//            // → this tells us how many elements of the suffix already exist in follower
//            let start = log.count - prefixLen
//            
//            // We skip the part the follower already has, and only append what is missing.
//            for i in start..<suffix.count {
//                log.append(suffix[i])
//            }
//            
//            // persist logs
//            persistState()
//        }
//        
//        
//        // 3. Followers commit new entries
//        if leaderCommit > commitLength {
//            
//            for i in commitLength..<leaderCommit {
//                applyToStateMachine(log[i])
//            }
//            
//            commitLength = leaderCommit
//            
//            // persist new commitLength
//            persistState()
//        }
//    }
//    
//    
//    // MARK: - (8/9) Leader handling LogResponse (Replication Feedback & Backtracking)
//    
//    func onReceiveLogResponse(
//        follower: String,
//        term: Int,
//        ack: Int,
//        success: Bool
//    ) {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't receive log response")
//            return
//        }
//        
//        // 1. If newer term → step down
//        if term > currentTerm {
//            becomeFollower(term: term)
//            return
//        }
//        
//        // 2. Ignore if not leader or term mismatch
//        guard role == .leader, term == currentTerm else { return }
//        
//        if success {
//            
//            // 3. Only update if this is new progress
//            if ack >= (ackedLength[follower] ?? 0) {
//                
//                sentLength[follower] = ack
//                ackedLength[follower] = ack
//                
//                // 4. Try to commit new entries
//                commitLogEntries()
//            }
//            
//        } else {
//            
//            // 5. Backtrack and retry
//            if let sent = sentLength[follower], sent > 0 {
//                sentLength[follower] = sent - 1
//                replicateLog(to: follower)
//            }
//        }
//    }
//    
//    
//    func commitLogEntries() {
//        
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't commit entries")
//            return
//        }
//        
//        let majority = (allNodes.count / 2) + 1
//        
//        while commitLength < log.count {
//            
//            var acks = 0
//            
//            for node in allNodes {
//                if (ackedLength[node] ?? 0) > commitLength {
//                    acks += 1
//                }
//            }
//            
//            if acks >= majority {
//                
//                applyToStateMachine(log[commitLength])
//                commitLength += 1
//                
//                // persist commitLength
//                persistState()
//                
//            } else {
//                break
//            }
//        }
//    }
//    
//    
//    func applyToStateMachine(_ entry: LogEntry) {
//        stateMachine.apply(entry, nodeId: id)
//    }
//    
//    
//    func readFile(_ path: String) {
//        guard isAlive else {
//            logger.warning("💀 Node[\(id)] is DEAD → can't read file")
//            return
//        }
//        
//        if let data = stateMachine.readFile(path: path) {
//            
//            if let content = String(data: data, encoding: .utf8) {
//                logger.info("📖 [\(id)] READ file : '\(path)' → \(content)")
//            } else {
//                logger.info("📖 [\(id)] READ file : '\(path)' (binary data)")
//            }
//            
//        } else {
//            logger.warning("❌ [\(id)] file '\(path)' not found")
//        }
//    }
//    
//    
//    
//    // MARK: - Helpers
//    
//    func becomeFollower(term: Int? = nil) {
//        if let t = term {
//            currentTerm = t
//            //persist currentTerm
//            persistState()
//        }
//        
//        role = .follower
//        currentLeader = nil
//        votedFor = nil
//        votesReceived = []
//        
//        electionTimer?.cancel()
//        heartbeatTimer?.cancel()
//        
//        startElectionTimer()
//    }
//    
//    // MARK: - Node simulation Helpers
//    func crash() {
//        logger.warning("💥 Node [\(id)] CRASHED")
//        
//        isAlive = false
//        
//        electionTimer?.cancel()
//        heartbeatTimer?.cancel()
//    }
//    func recover() {
//        logger.info("♻️ Node [\(id)] RECOVERING")
//        
//        isAlive = true
//        
//        loadState()
//        
//        becomeFollower(term: currentTerm)
//    }
//    
//    
//    
//    
//}
