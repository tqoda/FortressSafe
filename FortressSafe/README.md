# FortressSafe - Military-Grade Asset Protection

##  Overview

FortressSafe is a battle-tested smart contract for securing digital assets using military-inspired metaphors. Build an impenetrable fortress around your STX tokens, with sentinel guards standing watch for emergency interventions.

##  Key Features

### Fortress Architecture
- Construct digital fortresses with customizable siege durations
- Military-grade security through time-based protection
- Impenetrable walls until siege completion

### Sentinel System
- Deploy trusted sentinels to watch your fortress
- Emergency breach protocols for inactive commanders
- Automated patrol detection

### Strategic Defense
- Reinforce defenses by extending siege periods
- Deploy and redeploy sentinels as needed
- Monitor fortress through patrol logs

## Technical Specifications

### Defense Parameters
```clarity
MIN-SIEGE-DURATION: 144 blocks (~1 day)
MAX-SIEGE-DURATION: 52,560 blocks (~1 year)
MIN-BREACH-WINDOW: 144 blocks (~1 day)
DEFAULT-BREACH-WINDOW: 4,320 blocks (~30 days)
```

### Sentinel Status Codes
- `SENTINEL-DEPLOYED (1)`: Active and watching
- `SENTINEL-STANDBY (0)`: No sentinel on duty

### Fortress Data Structure
```clarity
{
    treasury: uint,           // STX reserves
    siege-end: uint,          // Siege completion block
    siege-length: uint,       // Total siege duration
    sentinel: (optional principal),  // Sentinel address
    sentinel-status: uint,    // Deployment status
    breach-window: uint,      // Emergency access window
    last-patrol: uint         // Last commander activity
}
```

## Quick Start Guide

### Step 1: Build Your Fortress
```clarity
(contract-call? .fortresssafe build-fortress
    u14400          ;; 100-day siege
    (some 'SP2...SENTINEL)  ;; Deploy sentinel
    u4320           ;; 30-day breach window
)
```

### Step 2: Deposit Treasury
```clarity
(contract-call? .fortresssafe deposit-treasury u5000000)
;; Secures 5 STX in fortress treasury
```

### Step 3: Monitor Siege Status
```clarity
(contract-call? .fortresssafe siege-countdown tx-sender)
;; Returns blocks until siege ends
```

### Step 4: Withdraw After Siege
```clarity
(contract-call? .fortresssafe withdraw-treasury u5000000)
```

##  Command Reference

### Intelligence Functions (Read-Only)

#### `get-fortress-status`
```clarity
(get-fortress-status (commander principal))
```
Retrieves complete fortress intelligence.

**Returns:** Complete fortress data or none

#### `is-siege-over`
```clarity
(is-siege-over (commander principal))
```
Checks if siege period has completed.

**Returns:** `bool`

#### `siege-countdown`
```clarity
(siege-countdown (commander principal))
```
Blocks remaining in siege.

**Returns:** `uint`

#### `can-sentinel-breach`
```clarity
(can-sentinel-breach (commander principal) (sentinel principal))
```
Validates sentinel breach authorization.

**Returns:** `bool`

### Command Functions (Public)

#### `build-fortress`
```clarity
(build-fortress (siege-length uint) (sentinel (optional principal)) (breach-window uint))
```
Constructs a new fortress installation.

**Parameters:**
- `siege-length`: Duration in blocks (144-52560)
- `sentinel`: Optional sentinel deployment
- `breach-window`: Emergency access period

**Errors:**
- `ERR-FORTRESS-EXISTS (u102)`
- `ERR-INVALID-SIEGE (u106)`

#### `deposit-treasury`
```clarity
(deposit-treasury (amount uint))
```
Transfers STX into fortress reserves.

**Parameters:**
- `amount`: Micro-STX to secure

#### `withdraw-treasury`
```clarity
(withdraw-treasury (amount uint))
```
Extracts funds after siege completion.

**Errors:**
- `ERR-UNDER-SIEGE (u103)`: Siege still active
- `ERR-TREASURY-DEPLETED (u105)`: Insufficient funds

#### `reinforce-siege`
```clarity
(reinforce-siege (extra-blocks uint))
```
Extends fortress protection period.

**Parameters:**
- `extra-blocks`: Additional siege blocks (min 144)

#### `assign-sentinel`
```clarity
(assign-sentinel (new-sentinel (optional principal)))
```
Deploys or redeploys sentinel guard.

#### `sentinel-breach`
```clarity
(sentinel-breach (commander principal))
```
Emergency treasury extraction by sentinel.

**Conditions Required:**
- Caller must be deployed sentinel
- Breach window expired OR commander inactive
- Sentinel status DEPLOYED

**Errors:**
- `ERR-NO-SENTINEL (u109)`
- `ERR-ACCESS-BREACH (u100)`
- `ERR-SENTINEL-INACTIVE (u110)`

#### `patrol`
```clarity
(patrol)
```
Logs commander activity to prevent sentinel breach.

## 💡 Strategic Use Cases

### 1. War Chest Protection
Secure operational funds during campaign periods:
```clarity
;; Build 6-month fortress
(contract-call? .fortresssafe build-fortress 
    u25920 
    (some 'SP2...CFO)  ;; CFO as sentinel
    u4320
)
(contract-call? .fortresssafe deposit-treasury u50000000000)
```

### 2. Succession Planning
Military-style inheritance with chain of command:
```clarity
;; 1-year fortress with heir as sentinel
(contract-call? .fortresssafe build-fortress
    u52560
    (some 'SP2...HEIR-ADDRESS)
    u8640  ;; 60-day breach window
)
```

### 3. Mission Funds Lockup
Secure funds for specific operations:
```clarity
;; 90-day deployment lock
(contract-call? .fortresssafe build-fortress u12960 none u1440)
(contract-call? .fortresssafe deposit-treasury u10000000000)

;; Regular patrol checks
(contract-call? .fortresssafe patrol)
```

### 4. Defense Against Compromise
Protect funds if keys might be compromised:
```clarity
;; Quick fortress with trusted ally
(contract-call? .fortresssafe build-fortress
    u1440  ;; 10 days
    (some 'SP2...TRUSTED-ALLY)
    u720   ;; 5-day window
)
```

## 🛡️ Security Protocols

### Sentinel Selection Protocol
1. **Trust Verification**: Choose proven allies
2. **Communication**: Establish off-chain contact
3. **Documentation**: Record breach procedures
4. **Testing**: Verify sentinel address accuracy

### Patrol Discipline
Regular patrol calls prevent unauthorized breaches:
```clarity
;; Weekly patrol recommended
(contract-call? .fortresssafe patrol)

;; Check patrol status
(get last-patrol (unwrap! (get-fortress-status tx-sender)))
```

### Siege Planning
- **Short Sieges (1-30 days)**: Operational funds
- **Medium Sieges (1-6 months)**: Savings protection
- **Long Sieges (6-12 months)**: Strategic reserves

### Operational Security
- Hardware wallet deployment recommended
- Multi-signature sentinels for large treasuries
- Regular breach window reviews
- Emergency contact procedures

## 🧪 Field Testing

### Deployment Checklist
```bash
# 1. Deploy to testnet
clarinet contract deploy fortresssafe

# 2. Verify contract
clarinet contract check fortresssafe

# 3. Run test suite
clarinet test
```

### Training Exercises

#### Basic Fortress Operations
```clarity
;; Phase 1: Build
(contract-call? .fortresssafe build-fortress u144 none u144)

;; Phase 2: Fund
(contract-call? .fortresssafe deposit-treasury u100000)

;; Phase 3: Verify
(contract-call? .fortresssafe is-siege-over tx-sender)
;; Should return false

;; Phase 4: Wait & Withdraw
;; After 144 blocks
(contract-call? .fortresssafe withdraw-treasury u100000)
```

#### Sentinel Breach Exercise
```clarity
;; Setup
(contract-call? .fortresssafe build-fortress
    u144
    (some 'ST1...SENTINEL)
    u144
)
(contract-call? .fortresssafe deposit-treasury u100000)

;; Simulate inactivity (288 blocks)
;; Then sentinel executes breach
(contract-call? .fortresssafe sentinel-breach 'ST1...COMMANDER)
```
