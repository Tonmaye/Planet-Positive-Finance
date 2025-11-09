;; Regenerative Finance (ReFi) Token
;; A comprehensive SIP-010 compliant token with carbon offsetting, staking, governance, and impact tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-AMOUNT (err u102))
(define-constant ERR-TRANSFER-FAILED (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-NOT-FOUND (err u105))
(define-constant ERR-INVALID-PARAMETER (err u106))
(define-constant ERR-STAKING-LOCKED (err u107))
(define-constant ERR-PROPOSAL-EXPIRED (err u108))
(define-constant ERR-ALREADY-VOTED (err u109))
(define-constant ERR-PROPOSAL-NOT-ACTIVE (err u110))
(define-constant ERR-INSUFFICIENT-STAKE (err u111))
(define-constant ERR-PROJECT-NOT-VERIFIED (err u112))
(define-constant ERR-COOLDOWN-ACTIVE (err u113))
(define-constant ERR-INVALID-PRINCIPAL (err u114))
(define-constant ERR-INVALID-STRING (err u115))

;; Token Configuration
(define-constant token-name "Regenerative Finance Token")
(define-constant token-symbol "REFI")
(define-constant token-decimals u6)
(define-constant token-uri u"https://refi.token/metadata")
(define-constant total-supply u1000000000000000) ;; 1 billion tokens with 6 decimals
(define-constant zero-address 'SP000000000000000000002Q6VF78)

;; Staking and Rewards Configuration
(define-constant min-stake-amount u1000000) ;; 1 token minimum
(define-constant staking-lock-period u144) ;; ~1 day in blocks
(define-constant reward-rate-per-block u10) ;; Reward calculation factor
(define-constant unstaking-cooldown u1008) ;; ~1 week cooldown

;; Governance Configuration
(define-constant min-proposal-stake u100000000) ;; 100 tokens to create proposal
(define-constant proposal-duration u2016) ;; ~2 weeks voting period
(define-constant quorum-threshold u20) ;; 20% of staked tokens
(define-constant approval-threshold u60) ;; 60% approval needed

;; Data Variables
(define-data-var token-supply uint total-supply)
(define-data-var treasury-balance uint u0)
(define-data-var total-staked uint u0)
(define-data-var total-carbon-offset uint u0)
(define-data-var total-impact-points uint u0)
(define-data-var proposal-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map balances principal uint)
(define-map allowances {owner: principal, spender: principal} uint)

(define-map stakes 
  principal 
  {
    amount: uint,
    locked-until: uint,
    rewards-accumulated: uint,
    stake-start: uint,
    last-claim: uint
  }
)

(define-map carbon-credits
  principal
  {
    total-offset: uint,
    verified-tons: uint,
    last-verification: uint,
    impact-score: uint
  }
)

(define-map governance-proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    amount-requested: uint,
    recipient: principal,
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    executed: bool,
    proposal-type: (string-ascii 20)
  }
)

(define-map proposal-votes
  {proposal-id: uint, voter: principal}
  {vote: bool, weight: uint}
)

(define-map regenerative-projects
  uint
  {
    creator: principal,
    name: (string-ascii 100),
    category: (string-ascii 50),
    funding-goal: uint,
    funding-raised: uint,
    verified: bool,
    impact-metrics: uint,
    active: bool,
    created-at: uint
  }
)

(define-map project-contributions
  {project-id: uint, contributor: principal}
  uint
)

(define-map impact-verifiers principal bool)
(define-map authorized-operators principal bool)

;; Fungible Token Definition
(define-fungible-token refi-token total-supply)

;; Initialize token distribution
(ft-mint? refi-token total-supply contract-owner)

;; Private validation functions
(define-private (is-valid-principal (principal-to-check principal))
  (and 
    (not (is-eq principal-to-check zero-address))
    (not (is-eq principal-to-check 'SP000000000000000000002Q6VF78))
  )
)

(define-private (is-valid-string-ascii (str (string-ascii 100)))
  (> (len str) u0)
)

(define-private (is-valid-string-utf8 (str (string-utf8 500)))
  (> (len str) u0)
)

;; SIP-010 Trait Implementation
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-valid-principal recipient) ERR-INVALID-PRINCIPAL)
    (asserts! (not (is-eq sender recipient)) ERR-INVALID-PARAMETER)
    (try! (ft-transfer? refi-token amount sender recipient))
    (print {type: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
    (ok true)
  )
)

(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance refi-token account))
)

(define-read-only (get-total-supply)
  (ok (var-get token-supply))
)

(define-read-only (get-token-uri)
  (ok (some token-uri))
)

;; Core Token Functions
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-valid-principal recipient) ERR-INVALID-PRINCIPAL)
    (try! (ft-mint? refi-token amount recipient))
    (var-set token-supply (+ (var-get token-supply) amount))
    (ok true)
  )
)

(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (ft-burn? refi-token amount tx-sender))
    (var-set token-supply (- (var-get token-supply) amount))
    (ok true)
  )
)

(define-public (approve (spender principal) (amount uint))
  (begin
    (asserts! (not (is-eq tx-sender spender)) ERR-INVALID-PARAMETER)
    (asserts! (>= amount u0) ERR-INVALID-AMOUNT)
    (ok (map-set allowances {owner: tx-sender, spender: spender} amount))
  )
)

(define-public (transfer-from (amount uint) (owner principal) (recipient principal))
  (let
    (
      (allowance-key {owner: owner, spender: tx-sender})
      (current-allowance (default-to u0 (map-get? allowances allowance-key)))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (>= current-allowance amount) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-valid-principal owner) ERR-INVALID-PRINCIPAL)
    (asserts! (is-valid-principal recipient) ERR-INVALID-PRINCIPAL)
    (asserts! (not (is-eq owner recipient)) ERR-INVALID-PARAMETER)
    (try! (ft-transfer? refi-token amount owner recipient))
    (map-set allowances allowance-key (- current-allowance amount))
    (ok true)
  )
)

;; Staking Functions
(define-public (stake-tokens (amount uint))
  (let
    (
      (current-stake (default-to {amount: u0, locked-until: u0, rewards-accumulated: u0, stake-start: u0, last-claim: u0} 
                                  (map-get? stakes tx-sender)))
      (current-block stacks-block-height)
    )
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= amount min-stake-amount) ERR-INSUFFICIENT-STAKE)
    (asserts! (>= (ft-get-balance refi-token tx-sender) amount) ERR-INSUFFICIENT-BALANCE)
    
    (try! (ft-transfer? refi-token amount tx-sender (as-contract tx-sender)))
    
    (map-set stakes tx-sender {
      amount: (+ (get amount current-stake) amount),
      locked-until: (+ current-block staking-lock-period),
      rewards-accumulated: (get rewards-accumulated current-stake),
      stake-start: (if (is-eq (get amount current-stake) u0) current-block (get stake-start current-stake)),
      last-claim: current-block
    })
    
    (var-set total-staked (+ (var-get total-staked) amount))
    (ok true)
  )
)

(define-public (unstake-tokens (amount uint))
  (let
    (
      (stake-info (unwrap! (map-get? stakes tx-sender) ERR-NOT-FOUND))
      (current-block stacks-block-height)
    )
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (get amount stake-info) amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (>= current-block (get locked-until stake-info)) ERR-STAKING-LOCKED)
    
    (let
      (
        (pending-rewards (calculate-staking-rewards tx-sender))
      )
      (try! (as-contract (ft-transfer? refi-token amount tx-sender tx-sender)))
      
      (if (is-eq amount (get amount stake-info))
        (map-delete stakes tx-sender)
        (map-set stakes tx-sender {
          amount: (- (get amount stake-info) amount),
          locked-until: (+ current-block unstaking-cooldown),
          rewards-accumulated: (+ (get rewards-accumulated stake-info) pending-rewards),
          stake-start: (get stake-start stake-info),
          last-claim: current-block
        })
      )
      
      (var-set total-staked (- (var-get total-staked) amount))
      (ok true)
    )
  )
)

(define-public (claim-staking-rewards)
  (let
    (
      (stake-info (unwrap! (map-get? stakes tx-sender) ERR-NOT-FOUND))
      (pending-rewards (calculate-staking-rewards tx-sender))
      (total-rewards (+ pending-rewards (get rewards-accumulated stake-info)))
    )
    (asserts! (> total-rewards u0) ERR-INVALID-AMOUNT)
    
    (try! (as-contract (ft-mint? refi-token total-rewards tx-sender)))
    
    (map-set stakes tx-sender (merge stake-info {
      rewards-accumulated: u0,
      last-claim: stacks-block-height
    }))
    
    (ok total-rewards)
  )
)

(define-read-only (calculate-staking-rewards (staker principal))
  (match (map-get? stakes staker)
    stake-info
      (let
        (
          (blocks-staked (- stacks-block-height (get last-claim stake-info)))
          (stake-amount (get amount stake-info))
        )
        (/ (* (* stake-amount blocks-staked) reward-rate-per-block) u1000000000)
      )
    u0
  )
)

;; Carbon Offset Functions
(define-public (register-carbon-offset (tons-offset uint) (verification-proof (string-utf8 200)))
  (let
    (
      (current-credits (default-to {total-offset: u0, verified-tons: u0, last-verification: u0, impact-score: u0}
                                    (map-get? carbon-credits tx-sender)))
    )
    (asserts! (> tons-offset u0) ERR-INVALID-AMOUNT)
    
    (map-set carbon-credits tx-sender {
      total-offset: (+ (get total-offset current-credits) tons-offset),
      verified-tons: (get verified-tons current-credits),
      last-verification: stacks-block-height,
      impact-score: (+ (get impact-score current-credits) tons-offset)
    })
    
    (var-set total-carbon-offset (+ (var-get total-carbon-offset) tons-offset))
    (print {type: "carbon-offset", user: tx-sender, tons: tons-offset, proof: verification-proof})
    (ok true)
  )
)

(define-public (verify-carbon-offset (user principal) (verified-amount uint))
  (let
    (
      (credits (unwrap! (map-get? carbon-credits user) ERR-NOT-FOUND))
    )
    (asserts! (default-to false (map-get? impact-verifiers tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (<= verified-amount (get total-offset credits)) ERR-INVALID-AMOUNT)
    
    (map-set carbon-credits user (merge credits {
      verified-tons: verified-amount,
      impact-score: (+ (get impact-score credits) (/ verified-amount u2))
    }))
    
    (let
      (
        (reward-amount (/ (* verified-amount u1000000) u10))
      )
      (try! (as-contract (ft-mint? refi-token reward-amount user)))
      (var-set total-impact-points (+ (var-get total-impact-points) verified-amount))
      (ok reward-amount)
    )
  )
)

;; Governance Functions
(define-public (create-proposal (title (string-ascii 100)) (description (string-utf8 500)) 
                                (amount uint) (recipient principal) (proposal-type (string-ascii 20)))
  (let
    (
      (stake-info (unwrap! (map-get? stakes tx-sender) ERR-INSUFFICIENT-STAKE))
      (proposal-id (+ (var-get proposal-nonce) u1))
      (validated-title title)
      (validated-description description)
      (validated-recipient recipient)
      (validated-type proposal-type)
    )
    (asserts! (>= (get amount stake-info) min-proposal-stake) ERR-INSUFFICIENT-STAKE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-valid-string-ascii validated-title) ERR-INVALID-STRING)
    (asserts! (is-valid-string-utf8 validated-description) ERR-INVALID-STRING)
    (asserts! (is-valid-principal validated-recipient) ERR-INVALID-PRINCIPAL)
    (asserts! (is-valid-string-ascii validated-type) ERR-INVALID-STRING)
    
    (map-set governance-proposals proposal-id {
      proposer: tx-sender,
      title: validated-title,
      description: validated-description,
      amount-requested: amount,
      recipient: validated-recipient,
      votes-for: u0,
      votes-against: u0,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height proposal-duration),
      executed: false,
      proposal-type: validated-type
    })
    
    (var-set proposal-nonce proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? governance-proposals proposal-id) ERR-NOT-FOUND))
      (stake-info (unwrap! (map-get? stakes tx-sender) ERR-INSUFFICIENT-STAKE))
      (vote-key {proposal-id: proposal-id, voter: tx-sender})
      (voting-weight (get amount stake-info))
    )
    (asserts! (is-none (map-get? proposal-votes vote-key)) ERR-ALREADY-VOTED)
    (asserts! (< stacks-block-height (get end-block proposal)) ERR-PROPOSAL-EXPIRED)
    (asserts! (not (get executed proposal)) ERR-PROPOSAL-NOT-ACTIVE)
    (asserts! (> voting-weight u0) ERR-INSUFFICIENT-STAKE)
    
    (map-set proposal-votes vote-key {vote: vote-for, weight: voting-weight})
    
    (map-set governance-proposals proposal-id (merge proposal {
      votes-for: (if vote-for (+ (get votes-for proposal) voting-weight) (get votes-for proposal)),
      votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) voting-weight))
    }))
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? governance-proposals proposal-id) ERR-NOT-FOUND))
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
      (current-total-staked (var-get total-staked))
    )
    (asserts! (>= stacks-block-height (get end-block proposal)) ERR-PROPOSAL-NOT-ACTIVE)
    (asserts! (not (get executed proposal)) ERR-ALREADY-EXISTS)
    
    (asserts! (>= (* total-votes u100) (* current-total-staked quorum-threshold)) ERR-INSUFFICIENT-STAKE)
    (asserts! (>= (* (get votes-for proposal) u100) (* total-votes approval-threshold)) ERR-NOT-AUTHORIZED)
    
    (try! (as-contract (ft-transfer? refi-token (get amount-requested proposal) tx-sender (get recipient proposal))))
    
    (map-set governance-proposals proposal-id (merge proposal {executed: true}))
    (ok true)
  )
)

;; Regenerative Project Functions
(define-public (create-regenerative-project (name (string-ascii 100)) (category (string-ascii 50)) (funding-goal uint))
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
      (validated-name name)
      (validated-category category)
    )
    (asserts! (> funding-goal u0) ERR-INVALID-AMOUNT)
    (asserts! (is-valid-string-ascii validated-name) ERR-INVALID-STRING)
    (asserts! (is-valid-string-ascii validated-category) ERR-INVALID-STRING)
    
    (map-set regenerative-projects project-id {
      creator: tx-sender,
      name: validated-name,
      category: validated-category,
      funding-goal: funding-goal,
      funding-raised: u0,
      verified: false,
      impact-metrics: u0,
      active: true,
      created-at: stacks-block-height
    })
    
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

(define-public (contribute-to-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? regenerative-projects project-id) ERR-NOT-FOUND))
      (contribution-key {project-id: project-id, contributor: tx-sender})
      (current-contribution (default-to u0 (map-get? project-contributions contribution-key)))
    )
    (asserts! (get active project) ERR-INVALID-PARAMETER)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (ft-get-balance refi-token tx-sender) amount) ERR-INSUFFICIENT-BALANCE)
    
    (try! (ft-transfer? refi-token amount tx-sender (as-contract tx-sender)))
    
    (map-set project-contributions contribution-key (+ current-contribution amount))
    
    (map-set regenerative-projects project-id (merge project {
      funding-raised: (+ (get funding-raised project) amount)
    }))
    
    (var-set treasury-balance (+ (var-get treasury-balance) amount))
    (ok true)
  )
)

(define-public (verify-project (project-id uint) (impact-score uint))
  (let
    (
      (project (unwrap! (map-get? regenerative-projects project-id) ERR-NOT-FOUND))
      (validated-project-id project-id)
      (validated-score impact-score)
    )
    (asserts! (default-to false (map-get? impact-verifiers tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> validated-project-id u0) ERR-INVALID-PARAMETER)
    (asserts! (>= validated-score u0) ERR-INVALID-AMOUNT)
    
    (map-set regenerative-projects validated-project-id (merge project {
      verified: true,
      impact-metrics: validated-score
    }))
    
    (ok true)
  )
)

(define-public (release-project-funds (project-id uint))
  (let
    (
      (project (unwrap! (map-get? regenerative-projects project-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get creator project)) ERR-NOT-AUTHORIZED)
    (asserts! (get verified project) ERR-PROJECT-NOT-VERIFIED)
    (asserts! (>= (get funding-raised project) (get funding-goal project)) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (ft-transfer? refi-token (get funding-raised project) tx-sender (get creator project))))
    
    (map-set regenerative-projects project-id (merge project {active: false}))
    (var-set treasury-balance (- (var-get treasury-balance) (get funding-raised project)))
    (ok true)
  )
)

;; Admin Functions
(define-public (add-impact-verifier (verifier principal))
  (let
    (
      (validated-verifier verifier)
    )
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-principal validated-verifier) ERR-INVALID-PRINCIPAL)
    (ok (map-set impact-verifiers validated-verifier true))
  )
)

(define-public (remove-impact-verifier (verifier principal))
  (let
    (
      (validated-verifier verifier)
    )
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-principal validated-verifier) ERR-INVALID-PRINCIPAL)
    (ok (map-delete impact-verifiers validated-verifier))
  )
)

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (ok (var-set contract-paused (not (var-get contract-paused))))
  )
)

(define-public (set-operator (operator principal) (authorized bool))
  (let
    (
      (validated-operator operator)
    )
    (asserts! (is-eq tx-sender contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-principal validated-operator) ERR-INVALID-PRINCIPAL)
    (ok (map-set authorized-operators validated-operator authorized))
  )
)

;; Read-Only Functions
(define-read-only (get-stake-info (staker principal))
  (map-get? stakes staker)
)

(define-read-only (get-carbon-credits (user principal))
  (map-get? carbon-credits user)
)

(define-read-only (get-proposal-info (proposal-id uint))
  (map-get? governance-proposals proposal-id)
)

(define-read-only (get-project-info (project-id uint))
  (map-get? regenerative-projects project-id)
)

(define-read-only (get-contribution (project-id uint) (contributor principal))
  (map-get? project-contributions {project-id: project-id, contributor: contributor})
)

(define-read-only (get-allowance (owner principal) (spender principal))
  (default-to u0 (map-get? allowances {owner: owner, spender: spender}))
)

(define-read-only (get-total-staked)
  (var-get total-staked)
)

(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

(define-read-only (get-total-carbon-offset)
  (var-get total-carbon-offset)
)

(define-read-only (get-total-impact-points)
  (var-get total-impact-points)
)

(define-read-only (is-verifier (address principal))
  (default-to false (map-get? impact-verifiers address))
)

(define-read-only (is-operator (address principal))
  (default-to false (map-get? authorized-operators address))
)

(define-read-only (get-contract-paused)
  (var-get contract-paused)
)

(define-read-only (get-vote-info (proposal-id uint) (voter principal))
  (map-get? proposal-votes {proposal-id: proposal-id, voter: voter})
)