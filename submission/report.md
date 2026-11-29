# Assignment 3 Report

## 1. Setup and Replay Map

- **Client:**
- **Database version:**
- **Reset route:**
- **Isolation level:**
- **Replay instructions:**

## 2. Defects and Repairs

### 2.1. Reserve

### Reserve

**Violated requirement:** Reservation must be atomic at the business-operation level. If any required product has insufficient stock, neither stock quantities nor the order status should change.

**Observed failure:** 
Order 101 requires 3 units of product 1 and 2 units of product 2. Initially, products 1 and 2 have 5 and 1 available units, respectively. After executing the original `reserve.sql`, the available stock of product 1 decreases from 5 to 2, while product 2 remains unchanged. Despite the insufficient stock, the order status changes from `draft` to `reserved`.

**Root cause:** 
The first UPDATE does not reject the reservation of the whole order when one item has insufficient stock because the WHERE clause skips rows for which the condition is false.

The second UPDATE has the condition `order_id = 101`, but this condition only defines which order to change. It does not check whether the reservation was successful..

**Repair rationale:** TBD.

### 2.2. Confirm

- **Violated requirement:**
- **Observed failure:**
- **Root cause:**
- **Repair rationale:**

### 2.3. Cancel

- **Violated requirement:**
- **Observed failure:**
- **Root cause:**
- **Repair rationale:**

## 3. Regression Cases

### Case 1 — Reservation with insufficient stock

- **Starting state:**

    | product_id | available | quantity|
    | :--- | :---: | ---: |
    | 1 | 5 | 3 |
    | 2 | 1 | 2 |

    Order status: draft

- **Prediction:**
The second item has insufficient stock for order to do the reservation, so the reservation must be rejected and changes can't be set.
- **Setup:** Used the initial database data.
- **Operation and order ID:** `reserve.sql` - order 101
- **Execution order:**

    1. Check the starting state(initial stock, order items and order status).
    2. Execute the original `reserve.sql`.
    3. Check the stock and order status again.

- **Observed output:**

    parameter | before | expected	| original| repaired 
    :--- | :---: | :---: | :---: | ---: 
    product 1 available | 5 | 5 | 2 	
    product 2 available | 1 | 1 | 1
    order status |draft| draft  |  reserved  

- **Executable-check result:**

### Case 2 — [Case name]

- **Starting state:**
- **Prediction:**
- **Setup:**
- **Operation and order ID:**
- **Execution order:**
- **Observed output (original):**
- **Observed output (repaired):**
- **Executable-check result:**


*Repeat the case structure for all additional cases, including concurrency and rollback.*

## 4. Protection and Failure Handling

- **Concurrency protection:**
- **Protected resources:**
- **Lock acquisition order:**
- **Repeated requests:**
- **Rejected transitions:**
- **Rollback and retry:**

## 5. Evidence Limits

- **What the tests establish:**
- **Assumptions:**
- **Limitations:**