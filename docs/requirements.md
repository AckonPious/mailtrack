# Requirements

Internal mail tracking for an organisation with several branch offices. A driver
runs a circuit collecting and delivering. Every handover is confirmed by the
receiving branch.

Version 1.0 · 2026-12-20

## Roles

| Role | Scope |
|---|---|
| Registrar | One branch |
| Driver | Runs between branches |
| Manager | All branches |
| Admin | Configuration |

Roles, not named people. Any number of people may hold a role.

Senders and recipients are not system users. They may be staff or members of the
public. A registrar records their details.

## Item states

| State | Permitted actions |
|---|---|
| Registered | Cancel |
| Collected | Recall |
| Delivered | Recall, refuse |
| Received | None |
| Cancelled | None |
| Returning | Confirm on arrival at origin |

---

## Sending

| ID | Requirement |
|---|---|
| SND-1 | A registrar registers an item, choosing the destination branch. |
| SND-2 | A registrar records the sender's name and contact. |
| SND-3 | A registrar records the recipient's name and contact. |
| SND-4 | A registrar sets the item's priority. |
| SND-5 | The system assigns an ID derived from the sending branch. |
| SND-6 | A registrar lists items sent from their branch, with current state. |
| SND-7 | A registrar lists items inbound to their branch. |
| SND-8 | A registrar sees only their own branch's items. |

## Run

| ID | Requirement |
|---|---|
| RUN-1 | A driver starts a run, choosing stops in order. The circuit is set once. |
| RUN-2 | The system routes to the next stop only, advancing on arrival. |
| RUN-3 | A driver marks arrival at a stop. |
| RUN-4 | A driver lists items in the van due at the current stop. |
| RUN-5 | A driver marks items collected at a stop. |
| RUN-6 | A driver lists all items currently in the van. |
| RUN-7 | A driver ends the run. |
| RUN-8 | Several runs may be active at once, with different drivers. |

## Receiving

| ID | Requirement |
|---|---|
| RCV-1 | On arrival, the receiving registrar sees the manifest for their branch. |
| RCV-2 | A registrar scans incoming items as a batch. |
| RCV-3 | The system reports matched, missing and unexpected items. |
| RCV-4 | A registrar may rescan before accepting the result. |
| RCV-5 | On acceptance, matched items are confirmed received. |
| RCV-6 | A registrar refuses an item with a reason: wrong branch, damaged, opened. |
| RCV-7 | Discrepancies produce a draft report, sent only on registrar approval. |

## Cancel, recall and return

| ID | Requirement |
|---|---|
| RTN-1 | A registrar cancels an item before collection. It does not travel. |
| RTN-2 | A registrar recalls an item after collection. It completes its journey, then returns. |
| RTN-3 | A received item cannot be cancelled or recalled. |
| RTN-4 | A recalled item is tagged visibly as a recall. |
| RTN-5 | Recalled and refused items travel to the main office on the current run. |
| RTN-6 | The main office dispatches them on the next run. |
| RTN-7 | An item returned to its origin is confirmed received there. |

## Notifications

| ID | Requirement |
|---|---|
| NTF-1 | Notify the sending registrar when the driver arrives at the destination. |
| NTF-2 | Notify the sending registrar when the item is confirmed received. |
| NTF-3 | Notify the sending registrar when the item is refused, with the reason. |

## Management

| ID | Requirement |
|---|---|
| MGT-1 | The manager lists all items in transit, across all branches. |
| MGT-2 | The manager views an item's full history. |
| MGT-3 | The manager lists overdue items. |
| MGT-4 | The manager views live driver positions on a map. |
| MGT-5 | The manager views a run's route and dwell time per stop. |
| MGT-6 | The manager views average transit time per route. |

## Administration

| ID | Requirement |
|---|---|
| ADM-1 | An admin adds and removes branches. |
| ADM-2 | An admin adds staff, assigns a branch and a role. |
| ADM-3 | An admin adds drivers. |

---

## Out of scope, version 1

- Traffic-aware routing
- Direct system access for senders and recipients
- Driver-initiated route changes mid-run
