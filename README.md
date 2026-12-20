# Sales Bonus Replacement

![Business Central](https://img.shields.io/badge/Dynamics_365-Business_Central-0078D4)
![AL](https://img.shields.io/badge/Language-AL-00897B)
![Version](https://img.shields.io/badge/BC-26.0+-blue)
![Runtime](https://img.shields.io/badge/Runtime-15.0-green)

An AL extension for Microsoft Dynamics 365 Business Central that
manages complimentary products, bonus quantities and replacement
items throughout the sales process, including historical transaction
correction and analytical reporting.

## Business Requirement

Businesses frequently supply additional products to customers
without charging them for reasons such as:

- Promotional offers
- Complimentary products
- Customer loyalty programmes
- Damaged product replacements
- Customer service adjustments
- Buy-one-get-one-free offers

Standard zero-price sales transactions do not always provide a
clear distinction between bonus and replacement items.

This extension introduces dedicated classifications to improve
transaction visibility, reporting accuracy and business analysis.

## Key Features

### 1. Sales Bonus Management

- Mark sales order item lines as Bonus.
- Automatically set the Unit Price to zero.
- Preserve the original Unit Price.
- Restore the original Unit Price when the classification is removed.

### 2. Sales Replacement Management

- Mark sales order item lines as Replacement.
- Automatically set the Unit Price to zero.
- Prevent simultaneous Bonus and Replacement selections.
- Maintain separate classifications for reporting.

### 3. Posted Sales Invoice Integration

- Carry Bonus and Replacement classifications into posted
  sales invoice lines.
- Maintain transaction-level visibility after posting.
- Support historical reporting and analysis.

### 4. Sales Bonus and Replacement Report

Analyse posted bonus and replacement transactions using
the following filters:

- Bonus
- Replacement
- Customer No.
- Product No.
- Invoice Date
- Sales Manager
- State

The report includes an RDLC layout and Excel export functionality
for further business analysis.

### 5. Historical Bonus Correction

Identify and correct eligible historical sales invoice lines
that were posted before implementing the Bonus functionality.

Features include:

- Historical transaction identification
- Zero-price item line validation
- Preceding item line comparison
- Excel preview before updating
- User confirmation before modification
- Exclusion of previously classified transactions
- Transaction processing summary

The historical correction functionality is intended for eligible
Bonus transactions only.

## Business Process

```mermaid
flowchart TD
    A[Create Sales Order] --> B[Enter Item and Quantity]
    B --> C{Transaction Type}
    C -->|Normal| D[Standard Unit Price]
    C -->|Bonus| E[Set Unit Price to Zero]
    C -->|Replacement| F[Set Unit Price to Zero]
    D --> G[Post Sales Invoice]
    E --> G
    F --> G
    G --> H[Posted Sales Invoice Lines]
    H --> I[Bonus and Replacement Analysis]