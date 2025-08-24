# Decode Pyth

A decentralized oracle price feed integration for Stacks blockchain smart contracts using Clarity.

## Overview

Decode Pyth is a Clarity smart contract suite designed to facilitate secure and reliable price feed integration from the Pyth Network on the Stacks blockchain. This project enables developers to access real-time, accurate price data for various financial instruments directly within their smart contracts.

## Core Features

- Retrieve and validate price feeds from Pyth Network
- Store and manage price data on-chain
- Support multiple asset price lookups
- Implement robust error handling and data validation
- Provide a flexible interface for price data consumption

## Smart Contract Architecture

The platform consists of three main smart contracts:

### decode-pyth-core
Manages core price feed functionality:
- Initializing price feed connections
- Validating price data integrity
- Storing latest price information

### decode-pyth-feeds
Handles specific price feed configurations:
- Managing multiple asset price feeds
- Tracking price update timestamps
- Supporting different price update mechanisms

### decode-pyth-utils
Provides utility functions and helpers:
- Price data transformation
- Error handling
- Security checks for price updates

## Key Functions

### Price Feed Retrieval
```clarity
;; Fetch latest price for a specific asset
(get-price (asset-id principal))

;; Update price feed from Pyth Network
(update-price-feed 
    (asset-id principal)
    (price uint)
    (confidence uint)
    (timestamp uint))
```

### Price Validation
```clarity
;; Check if price is within acceptable range
(validate-price-range 
    (current-price uint)
    (min-price uint)
    (max-price uint))
```

## Getting Started

1. Deploy smart contracts to Stacks blockchain
2. Configure initial price feed parameters
3. Integrate price retrieval functions in your dApps
4. Implement price validation and error handling

## Security Considerations

- Strict input validation for price updates
- Configurable price range checks
- Timestamp-based price data freshness verification
- Protection against unauthorized price modifications
- Implement circuit breakers for extreme market conditions

## Future Enhancements

- Support for more asset types
- Advanced price prediction models
- Aggregated price feeds
- Cross-chain price data integration
- Enhanced price volatility tracking

## Contributing

Decode Pyth is an open-source project welcoming community contributions. Please review our contribution guidelines before submitting pull requests.