# Assignment 3 Report

## 1. Setup and Replay Map

- **Client:** Visual Studio Code with PostgreSQL extension.
- **Database version:** assignment3
- **Reset route:**
- **Isolation level:**
- **Replay instructions:**

## 2. Defects and Repairs

### Reserve

**Violated requirement:** Reservation must be atomic at the business operation level. If any required product has insufficient stock, neither stock quantities nor the order status should change.

**Observed failure:** 
Order 101 requires 3 units of product 1 and 2 units of product 2. Initially, products 1 and 2 have 5 and 1 available units, respectively. After executing the original `reserve.sql`, the available stock of product 1 decreases from 5 to 2, while product 2 remains unchanged. Despite the insufficient stock, the order status changes from `draft` to `reserved`.

**Root cause:** 
The first UPDATE does not reject the reservation of the whole order when one item has insufficient stock because the WHERE clause skips rows for which the condition is false.

The second UPDATE has the condition `order_id = 101`, but this condition only defines which order to change. It does not check whether the reservation was successful..

**Repair rationale:** 
First, we lock the order and its products using FOR UPDATE.
Then we check if all products have enough stock, the order is not empty and its status is draft.
If all conditions are true we change the order status to reserved. CTE and RETURNING is used to update the stock only if the order status was changed. If any condition is false, nothing changes.

### Confirm

- **Violated requirement:** The order can be confirmed only if its status is reserved. 
- **Observed failure:** The status changed to confirmed even though it was draft before exection.
- **Root cause:** The SELECT reads the order status, but the UPDATE doesn't check it. The status changes to confirmed regardless of the previous status.
- **Repair rationale:** We update orders status `confirmed` only if condition status = `reserved` is true, then returning order_id and its status. 

### Cancel

- **Violated requirement:** The cancellation must be atomic at the business operation level. If the order has `draft` status, neither stock quantities nor the order status should change.
- **Observed failure:** 
Products 1 and 2 have 5 and 1 available units, respectively. After executing the original `cancell.sql`, the available stock of product 1 increases from 5 to 8, and product 2 increases from 1 to 3. The order status changes from `draft` to `cancelld`, despite forbiddness of such transition.
- **Root cause:** 
The two UPDATE statements in `cancel.sql` are independent. The first UPDATE changes the available stock regardless of the order status and does not prevent repeated cancellations from increasing stock again.
- **Repair rationale:**
First, we lock the order and its products using FOR UPDATE.
CTE and RETURNING is used to update the status order only if initial status is `reserved`. Then, we use JOIN on `order_items` and CTE `canceled_order` to update available stock only if the cancellation was successful.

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
- **Setup:** Used the initial database data after reset.
- **Operation and order ID:** `reserve.sql` - order 101
- **Execution order:**

    1. Check the starting state(initial stock, order items and order status).
    2. Execute the original `reserve.sql`.
    3. Check the stock and order status again.

- **Observed output:**

    parameter | before | expected	| original| repaired 
    :--- | :---: | :---: | :---: | ---: 
    product 1 available | 5 | 5 | 2 | 5	
    product 2 available | 1 | 1 | 1 | 1
    order status |draft| draft  |  reserved  | draft

- **Executable-check result:** Repaired version — passed. All three assertions returned true.

### Case 2 — Confirmation of a draft order

- **Starting state:**

    | product_id | available | quantity|
    | :--- | :---: | ---: |
    | 1 | 5 | 3 |
    | 2 | 1 | 2 |

    Order status: draft
- **Prediction:** The confirmation must be rejected. The status and stock quantities must remain unchanged.

- **Setup:** Used the initial database data after reset.
- **Operation and order ID:** `confirm.sql` - order 101
- **Execution order:**
    1. Check the starting state(initial stock, order items and order status).
    2. Execute the original `confirm.sql`.
    3. Check the stock and order status again.
- **Observed output:**

parameter | before | expected	| original| repaired 
    :--- | :---: | :---: | :---: | ---: 
    product 1 available | 5 | 5 | 5 | 5	
    product 2 available | 1 | 1 | 1 | 1
    order status |draft| draft  |  confirmed  | draft

- **Executable-check result:** Repaired version — passed. All three assertions returned true.


### Case 3 — Cencelling of a draft order

- **Starting state:**

    | product_id | available | quantity|
    | :--- | :---: | ---: |
    | 1 | 5 | 3 |
    | 2 | 1 | 2 |

    Order status: draft

- **Prediction:**
The order 101 has status draft, so the cancellation can't be set.
- **Setup:** Used the initial database data after reset.
- **Operation and order ID:** `cancel.sql` - order 101
- **Execution order:**

    1. Check the starting state(initial stock, order items and order status).
    2. Execute the original `cencel.sql`.
    3. Check the stock and order status again.

- **Observed output:**

    parameter | before | expected	| original| repaired 
    :--- | :---: | :---: | :---: | ---: 
    product 1 available | 5 | 5 | 8 | 5	
    product 2 available | 1 | 1 | 3 | 1
    order status |draft| draft  |  draft  | draft

- **Executable-check result:** Repaired version — passed. All three assertions returned true.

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