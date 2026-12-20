# Movementra — Product Requirements Document

**Version:** 1.0  
**Status:** Draft  
**Project type:** Warehouse Management System (WMS)

---

## 1. Project Overview

Movementra is a warehouse management system designed to help companies manage warehouse operations, inventory, employees and stock movements through a centralized platform.

The system provides real-time inventory visibility, controlled access to warehouse operations and a complete history of stock changes.

The primary goal is to ensure accurate inventory management and synchronization between employees working with shared warehouse data.

## 2. Problem Statement

Companies operating multiple warehouses need a reliable way to manage inventory and coordinate employees.

Common problems include:
- Inconsistent inventory information.
- Conflicts when multiple employees modify the same stock.
- Lack of visibility into warehouse operations.
- Difficulties tracking stock transfers.
- Insufficient control over employee permissions.
- Lack of a reliable operation history.

Movementra aims to solve these problems through centralized inventory management and controlled business workflows.

## 3. Target Users

- Small and medium-sized businesses.
- Companies operating multiple warehouses.
- Warehouse managers.
- Warehouse employees.
- Company administrators.

## 4. Core Features

### 4.1 Company Management

- Companies can register and manage their own workspace.
- Each company operates independently.
- Company data must be isolated from other organizations.
- A user account can be associated with multiple organizations.
- Each organization maintains its own employee membership and role assignments.
- Employee access is managed independently within each organization.

### 4.2 Warehouse Management

- A company can create multiple warehouses.
- Each warehouse has its own inventory.
- Warehouse information can be edited by authorized employees.
- Access to warehouses is controlled by permissions.

### 4.3 Product Catalog

- Each company maintains a centralized product catalog.
- Products are shared across all company warehouses.
- Products contain basic information such as name, SKU, description and unit of measurement.
- Product availability and quantities are tracked separately for each warehouse.

### 4.4 Inventory Management

- The system tracks stock quantities for every product at each warehouse.
- Inventory changes must be recorded.
- Negative inventory quantities are not permitted.
- Employees can view inventory according to their permissions.
- Inventory must distinguish between available stock and stock reserved for pending operations.
- Products in transit must not be counted as available stock at either warehouse.

### 4.5 Warehouse Operations

The system supports four primary operations.

**Stock Receipt**
- Adds products to warehouse inventory.
- Records quantities, responsible employee and operation date.

**Stock Write-off**
- Removes products from warehouse inventory.
- Requires a write-off reason.
- Records the responsible employee.

**Stock Transfer**
- Transfers products between company warehouses.
- Supports multiple products in one transfer.
- Uses the following statuses:
    - Created
    - Dispatched
    - Received
    - Cancelled
- The receiving warehouse must confirm receipt.
- Products in transit must be tracked separately.
- Transfers can only be cancelled before dispatch.
- Dispatched transfers cannot be cancelled.
- Dispatched products are removed from available inventory at the source warehouse.
- The receiving employee must record the actual received quantities.
- Discrepancies between dispatched and received quantities must be recorded.

**Stocktaking**
- Allows employees to compare recorded inventory with actual quantities.
- Records discrepancies.
- Requires confirmation before applying inventory adjustments.
- Maintains an audit history.

### 4.6 Employee Management

- Company administrators can invite employees.
- Employees can be assigned roles.
- Employees can receive access to specific warehouses.
- Permissions determine which operations employees can perform.
- A single user account can have employee memberships in multiple organizations.
- Roles and permissions are assigned independently within each organization.

### 4.7 Role-Based Access Control (RBAC)

The system uses role-based access control with configurable permissions.

Examples of permissions:
- View inventory.
- Create stock receipts.
- Create write-offs.
- Dispatch transfers.
- Confirm transfers.
- Perform stocktaking.
- Manage products.
- Manage warehouses.
- Manage employees.

Company administrators can configure employee roles and permissions.

### 4.8 Operation History

The system maintains a history of inventory operations.

Each operation records:
- Operation type.
- Responsible employee.
- Warehouse.
- Affected products and quantities.
- Creation date.
- Current status.
- Relevant changes.

Completed operations must not be silently modified or deleted.

Every inventory-changing operation must generate an auditable inventory transaction.

Historical records must preserve:
- Responsible employee.
- Timestamp.
- Quantity changes.
- Related warehouse operation.

Historical inventory records must not be silently modified or deleted.

## 5. Business Rules

1. Every warehouse belongs to exactly one company.
2. Every product belongs to exactly one company.
3. Products are shared across warehouses belonging to the same company.
4. Inventory is maintained separately for each warehouse and product.
5. Employees cannot access data belonging to another company.
6. Employees can only perform operations permitted by their roles and warehouse access.
7. Inventory quantities cannot become negative.
8. Every inventory change must have a corresponding recorded operation.
9. Transfers must preserve inventory consistency.
10. Concurrent operations must not cause incorrect inventory quantities.
11. Completed operations must preserve their audit history.
12. Stocktaking adjustments require confirmation.
13. A user account can belong to multiple organizations.
14. Employee roles and permissions are managed independently within each organization.
15. A transfer can only be cancelled before dispatch.
16. Dispatched products must be tracked as goods in transit until receipt is confirmed.
17. Actual received quantities must be recorded separately from dispatched quantities.
18. Discrepancies during transfer receipt must be preserved in the operation history.

## 6. Non-Functional Requirements

### Data Consistency
The system must preserve correct inventory quantities during concurrent operations.

### Security
- Authentication and authorization.
- Company-level data isolation.
- Password protection.
- Permission validation on the backend.
- Organization membership must be verified before granting access to organization data.

### Reliability
Critical inventory operations must be atomic and recoverable in case of failure.

### Scalability
The architecture should allow the system to support additional companies, warehouses, employees and inventory records.

### Maintainability
The backend should follow modular architecture and clear separation of responsibilities.

## 7. MVP Scope

The first version includes:

- User authentication.
- Company management.
- Warehouse management.
- Product catalog.
- Inventory tracking.
- Employee management.
- Configurable roles and permissions.
- Stock receipt.
- Stock write-off.
- Stock transfer with confirmation.
- Partial transfer receipt and discrepancy tracking.
- Stocktaking.
- Operation history.
- Protection against concurrent inventory modifications.
- Support for users belonging to multiple organizations.

## 8. Out of Scope for MVP

The following features may be considered in future versions:

- Barcode and QR code scanning.
- Mobile application.
- Supplier management.
- Purchase order management.
- Financial and accounting integrations.
- Advanced analytics and reporting.
- Automated replenishment.
- External ERP integrations.

## 9. Success Criteria

The MVP is considered successful when:

- A company can manage multiple warehouses.
- Employees can work with shared inventory.
- All four warehouse operations function correctly.
- Transfers correctly account for products in transit.
- Partial transfer receipts and quantity discrepancies are correctly recorded.
- Access restrictions are enforced.
- Concurrent operations do not corrupt inventory.
- All inventory changes can be traced through operation history.
- Users can belong to multiple organizations without cross-organization data access.

---

**Document status:** Initial requirements specification.  
**Next step:** Database design and Entity Relationship Diagram (ERD).
