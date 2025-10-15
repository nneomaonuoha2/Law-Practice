# Legal Practice Management System

## Overview

A comprehensive blockchain-based legal practice management platform built on the Stacks blockchain. This smart contract enables law firms to manage their entire practice operations including time tracking, client relationships, billing, invoicing, and payment processing with complete transparency and immutability.

## Features

### Core Functionality

- **Client Management**: Register and manage client profiles with contact information and wallet addresses
- **Attorney Management**: Track attorney profiles including hourly rates and specializations
- **Case Management**: Create and manage legal cases with status tracking
- **Time Tracking**: Record billable and non-billable hours with automatic fee calculation
- **Invoice Generation**: Create and manage invoices with line items and due dates
- **Payment Processing**: Process payments with automatic platform fee deduction
- **Relationship Management**: Track attorney-client relationships and retainer agreements
- **Audit Trail**: Immutable record of all transactions and activities

## Data Structures

### Clients
- Name and email
- Wallet address
- Active status
- Registration timestamp

### Attorneys
- Name and email
- Wallet address
- Hourly billing rate
- Specialization area
- Active status
- Registration timestamp

### Cases
- Client and attorney assignments
- Title and description
- Status (active, closed, pending)
- Creation and update timestamps

### Time Entries
- Case and attorney references
- Description of work performed
- Time duration in minutes
- Billing rate and calculated amount
- Billable flag
- Invoice status

### Invoices
- Client, attorney, and case references
- Total and paid amounts
- Status (pending, paid, overdue, cancelled)
- Due date and payment date
- Creation timestamp

## Business Rules

### Billing Constraints
- Minimum hourly rate: 50 STX
- Maximum hourly rate: 10,000 STX
- Minimum billable time: 1 minute
- Maximum daily time: 1,440 minutes (24 hours)

### Platform Fee
- Default platform fee: 5%
- Maximum allowed fee: 20%
- Deducted automatically from invoice payments

## Functions

### Read-Only Functions

**get-client(client-id)** - Retrieve client profile information

**get-attorney(attorney-id)** - Retrieve attorney profile information

**get-case(case-id)** - Retrieve case details

**get-time-entry(entry-id)** - Retrieve time entry record

**get-invoice(invoice-id)** - Retrieve invoice details

**get-invoice-item(invoice-id, time-entry-id)** - Retrieve invoice line item

**get-platform-fee()** - Get current platform fee percentage

**calculate-fee(minutes, rate)** - Calculate billing amount for given time and rate

**get-relationship(client-id, attorney-id)** - Retrieve relationship details

### Public Functions

**register-client(name, email, wallet)** - Register a new client (Admin only)

**register-attorney(name, email, wallet, rate, specialization)** - Register a new attorney (Admin only)

**create-case(client-id, attorney-id, title, description)** - Create a new legal case (Admin only)

**record-time(case-id, attorney-id, description, minutes, billable)** - Record time entry (Attorney or Admin)

**create-invoice(client-id, attorney-id, case-id, due-blocks)** - Create a new invoice (Admin only)

**update-invoice-amount(invoice-id, amount)** - Update invoice total (Admin only)

**pay-invoice(invoice-id)** - Process payment for an invoice (Client only)

**update-case-status(case-id, new-status)** - Update case status (Admin only)

**update-attorney-rate(attorney-id, new-rate)** - Update hourly rate (Attorney or Admin)

**deactivate-client(client-id)** - Deactivate client account (Admin only)

**deactivate-attorney(attorney-id)** - Deactivate attorney account (Admin only)

**create-relationship(client-id, attorney-id, retainer)** - Establish attorney-client relationship (Admin only)

**update-platform-fee(new-fee)** - Update platform service fee (Admin only)

**mark-overdue(invoice-id)** - Mark invoice as overdue (Admin only)

## Error Codes

- **ERR-UNAUTHORIZED-ACCESS (100)**: Caller lacks required permissions
- **ERR-CLIENT-NOT-FOUND (101)**: Client ID does not exist
- **ERR-ATTORNEY-NOT-FOUND (102)**: Attorney ID does not exist
- **ERR-INVALID-AMOUNT (103)**: Amount value is invalid
- **ERR-INVALID-BILLING-RATE (104)**: Hourly rate outside allowed range
- **ERR-INVOICE-NOT-FOUND (105)**: Invoice ID does not exist
- **ERR-INVOICE-ALREADY-SETTLED (106)**: Cannot modify paid invoice
- **ERR-INSUFFICIENT-PAYMENT (107)**: Payment amount too low
- **ERR-TIME-RECORD-NOT-FOUND (108)**: Time entry ID does not exist
- **ERR-INVALID-TIME-ENTRY (109)**: Time duration outside allowed range
- **ERR-CLIENT-ALREADY-REGISTERED (110)**: Client ID already in use
- **ERR-ATTORNEY-ALREADY-REGISTERED (111)**: Attorney ID already in use
- **ERR-INVALID-STATUS-VALUE (112)**: Invalid status value provided
- **ERR-CASE-NOT-FOUND (113)**: Case ID does not exist
- **ERR-CASE-ALREADY-EXISTS (114)**: Case ID already in use
- **ERR-INVALID-INPUT-DATA (115)**: Input validation failed
- **ERR-INVALID-EMAIL-FORMAT (116)**: Email format validation failed
- **ERR-INVALID-NAME-FORMAT (117)**: Name format validation failed
- **ERR-INVALID-PRACTICE-AREA (118)**: Specialization format invalid
- **ERR-INVALID-CASE-TITLE (119)**: Case title format invalid
- **ERR-INVALID-DESCRIPTION (120)**: Description format invalid
- **ERR-INVALID-DUE-PERIOD (121)**: Due date period invalid
- **ERR-INVALID-SERVICE-FEE (122)**: Platform fee exceeds maximum
- **ERR-INVALID-DUE-DATE (123)**: Due date validation failed

## Access Control

### Administrator
The contract deployer has full administrative access and can:
- Register clients and attorneys
- Create cases and invoices
- Manage all records and relationships
- Update platform settings

### Attorneys
Attorneys can:
- Record time entries for their assigned cases
- Update their own hourly rates

### Clients
Clients can:
- Pay their invoices

## Security Features

- Input validation on all data fields
- Access control checks on all state-changing functions
- Immutable audit trail of all transactions
- Protected against burn address usage
- Rate limiting through business rule constraints

## Deployment

The contract administrator is automatically set to the deployer's address (tx-sender) upon deployment. All administrative functions can only be called by this address.

## Usage Example

1. Admin registers a client and attorney
2. Admin creates a case linking the client and attorney
3. Attorney records time entries for work performed
4. Admin creates an invoice for the case
5. Admin updates the invoice amount based on time entries
6. Client pays the invoice
7. Platform fee is automatically deducted
8. Invoice is marked as paid with timestamp.