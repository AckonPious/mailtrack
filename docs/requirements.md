# Requirements
 
Internal mail tracking for an organisation with several branch offices. A driver
runs a circuit collecting and delivering. Every handover is proved by a scan.
 
Version 2.0 · 2026-12-22
 
---
 
## The problem
 
Items went missing or arrived at the wrong branch, and nobody could prove where an
item had been or who last held it.
 
Everything below follows from that. If a rule does not help prove custody, it is
not pulling its weight.
 
---
 
## Roles
 
| Role | Scope |
|---|---|
| Registrar | One branch |
| Driver | Runs between branches |
| Manager | All branches |
| Admin | Configuration |
 
These are roles, not named people. Any number of people may hold a role, and a
person can be replaced without changing the system.
 
Senders and recipients do not use the system. They may be staff or members of the
public. A registrar records their details.
 
The main office is one of the branches, marked as the hub.
 
---
 
## Item states
 
An item is in exactly one state at a time.
 
| State | Where the item is |
|---|---|
| Registered | At the sending branch, waiting for a driver |
| In transit | In a van |
| At hub | At the main office, waiting for the next run |
| Delivered | Handed over at a branch, not yet accepted |
| **Received** | Accepted at its destination. Finished. |
| **Returned** | Accepted back at its sender. Finished. |
| **Cancelled** | Withdrawn before it ever travelled. Finished. |
 
The three in bold are final. Nothing more happens to the item.
 
## State transitions
 
This is the complete list. No other change of state is possible.
 
| From | Event | To |
|---|---|---|
| — | registered | Registered |
| Registered | cancelled | **Cancelled** |
| Registered | collected | In transit |
| In transit | dropped_at_hub | At hub |
| At hub | collected | In transit |
| In transit | arrived | Delivered |
| Delivered | received | **Received** |
| Delivered | refused | In transit |
| Delivered | returned | **Returned** |
 
**Example of a normal journey.** Parcel ACC-2026-00147, Accra to Tema:
 
```
registered   Accra, Tuesday 07:30
collected    Accra, Tuesday 08:00    →  in transit
arrived      Tema,  Tuesday 11:20    →  delivered
received     Tema,  Tuesday 11:25    →  finished
```
 
**Example of a refusal.** The parcel arrives damaged:
 
```
registered   Accra, Tuesday 07:30
collected    Accra, Tuesday 08:00
arrived      Tema,  Tuesday 11:20
refused      Tema,  Tuesday 11:25    →  back in transit, now heading home
dropped_at_hub  Head Office, Tuesday 15:00
collected    Head Office, Wednesday 08:00
arrived      Accra, Wednesday 09:40
returned     Accra, Wednesday 09:45  →  finished
```
 
Same states, same events. Only the direction changed.
 
## Two flags that are not states
 
**Recall.** The sender changed their mind. The item keeps travelling exactly as
before. What changes is that nobody may accept it at the far end.
 
**Returning.** The item is on its way back to its sender, because it was refused or
recalled. Its destination is now the branch it came from.
 
Neither is a state. Both are facts attached to the item.
 
---
 
## Access
 
| ID | Requirement |
|---|---|
| ACC-1 | Staff sign in with an email address and a password. |
| ACC-2 | Drivers sign in. |
| ACC-3 | A person's role and branch decide what they can see and do. |
 
## Sending
 
| ID | Requirement |
|---|---|
| SND-1 | A registrar registers an item, choosing the destination branch. |
| SND-2 | A registrar records the sender's name and contact. |
| SND-3 | A registrar records the recipient's name and contact. |
| SND-4 | A registrar sets the item's priority. |
| SND-5 | The system assigns a reference in the form `BRANCH-YEAR-NUMBER`, for example `ACC-2026-00147`. It is unique across the whole system and never changes. |
| SND-6 | The reference is printed as a scannable label and fixed to the item. |
| SND-7 | A registrar reprints a lost or damaged label. The reference stays the same. |
| SND-8 | A registrar lists items sent from their branch, with current state. |
| SND-9 | A registrar lists items addressed to their branch. |
| SND-10 | A registrar lists items physically at their branch, including ones only passing through. |
| SND-11 | A registrar sees nothing outside those three lists. |
| SND-12 | A registrar corrects a mistake in the sender's or recipient's details. The correction is recorded with who made it and when. |
| SND-13 | Items registered before the daily cut-off are eligible for the next run that has not yet started. |
| SND-14 | Urgent items appear first in every list and are marked on the driver's screen. |
 
## Run
 
| ID | Requirement |
|---|---|
| RUN-1 | A driver starts a run, choosing the branches he will visit and their order. The order is set when the run starts and does not change during it. |
| RUN-2 | The system shows the way to the next stop only, and moves to the following one when he marks arrival. |
| RUN-3 | A driver marks arrival at a stop. |
| RUN-4 | A driver scans each item as he loads it. An item is only in his van once it is scanned. |
| RUN-5 | The sending registrar sees what the driver scanned and confirms it matches what was handed over. |
| RUN-6 | A driver lists everything currently in his van. |
| RUN-7 | A driver lists the items in his van due at the branch he is standing in. |
| RUN-8 | A driver drops items at the hub that he cannot deliver on this run. |
| RUN-9 | A driver ends the run. Any items still in the van are dropped at the hub first. |
| RUN-10 | Several runs may be active at once, with different drivers. |
| RUN-11 | A driver's device reports its position while his run is active. |
 
**Why RUN-4 and RUN-5 exist.** The branch-to-driver handover is where items
disappear. Without a scan and a confirmation, the first and most dangerous handover
in the whole journey has no proof at all.
 
## Receiving
 
| ID | Requirement |
|---|---|
| RCV-1 | When the driver marks arrival, the receiving registrar sees the manifest: the list of items in the van due at this branch. |
| RCV-2 | A registrar scans the delivery as one batch, not item by item. |
| RCV-3 | The system reports three groups: matched, missing, and unexpected. |
| RCV-4 | Scanning the same item twice counts once. |
| RCV-5 | A registrar may rescan before accepting the result. |
| RCV-6 | On acceptance, matched items are confirmed received. |
| RCV-7 | Items on the manifest that were not scanned stay in the driver's van. They are not lost and not delivered. |
| RCV-8 | An item scanned here but belonging elsewhere is reported as unexpected and stays in the van. |
| RCV-9 | A registrar refuses an item and gives a reason: wrong branch, damaged, or opened. |
| RCV-10 | A registrar cannot accept an item marked as recalled. The system offers only refusal. |
| RCV-11 | Every receipt records how it was proved: by scan, or by selection from the expected list when scanning was impossible. |
| RCV-12 | Any missing or unexpected item produces a draft report to the sending branch. It is sent only when the registrar approves it. |
 
## Hub
 
| ID | Requirement |
|---|---|
| HUB-1 | A driver drops items at the hub. The hub registrar scans them in, the same as any delivery. |
| HUB-2 | The hub registrar lists everything waiting at the hub and where each item is going. |
| HUB-3 | Items waiting at the hub are eligible for the next run that visits their destination. |
 
**Why the hub exists.** Three different things need to travel against the route: a
refused item, a recalled item, and mail for a branch the driver has already passed.
Sending all three through one place means one rule instead of three, and the driver
never changes his route.
 
## Cancel, recall and return
 
| ID | Requirement |
|---|---|
| RTN-1 | A registrar cancels an item before a driver has scanned it. It never travels. |
| RTN-2 | A registrar recalls an item after it has been scanned into a van. The item continues to its destination as normal. |
| RTN-3 | A recalled item cannot be accepted at its destination. It is refused there and starts travelling home. |
| RTN-4 | A recalled item is marked clearly on the driver's screen and on the receiving registrar's manifest. |
| RTN-5 | An item that has been received cannot be cancelled or recalled. |
| RTN-6 | A refused or recalled item travels home by the same route as any other item, through the hub. |
| RTN-7 | An item that reaches its sender is accepted there by the same batch scan, and its journey ends as returned. |
 
## Notifications
 
| ID | Requirement |
|---|---|
| NTF-1 | Notifications go to the sending branch, not to the individual who registered the item. Whoever holds the registrar role there sees them. |
| NTF-2 | Notify when the driver arrives at the destination branch. |
| NTF-3 | Notify when the item is confirmed received. |
| NTF-4 | Notify when the item is refused, with the reason. |
| NTF-5 | Notify when the item is returned. |
| NTF-6 | A notification records the message that was sent, not only its type. |
 
## Management
 
| ID | Requirement |
|---|---|
| MGT-1 | The manager lists all items not yet finished, across all branches. |
| MGT-2 | The manager views an item's full history: every event, with who, where and when. |
| MGT-3 | An item is overdue when it has missed a run it could have travelled on. |
| MGT-4 | An urgent item is overdue after missing one run. A normal item is overdue after missing a set number of runs. The number is a setting. |
| MGT-5 | The manager lists overdue items. |
| MGT-6 | The manager views live driver positions on a map. |
| MGT-7 | The manager views a run's stops, its route, and the time spent at each stop. |
| MGT-8 | The manager views the average transit time between any two branches. |
 
**Why MGT-3 is written this way.** An item sitting at the hub overnight is behaving
correctly, and so is one registered after the cut-off. Measuring stillness in days
would flag both. Measuring missed runs flags only items that genuinely had a chance
to move and did not.
 
## Administration
 
| ID | Requirement |
|---|---|
| ADM-1 | An admin adds a branch. |
| ADM-2 | An admin deactivates a branch. No new items may be sent to or from it, and its history stays intact. A branch is never deleted. |
| ADM-3 | An admin adds staff, assigns a branch and a role. |
| ADM-4 | An admin deactivates staff. Their past actions stay in the record. |
| ADM-5 | An admin adds and deactivates drivers. |
| ADM-6 | An admin sets the daily cut-off time and the overdue limits. |
 
---
 
## Rules that hold everywhere
 
**Nothing is ever deleted.** Events are added, never changed or removed. Branches,
staff and drivers are deactivated, not deleted. The record of what happened is the
product.
 
**Every change of custody is proved by a scan.** Branch to driver, driver to branch,
driver to hub. All of them.
 
**Two events at the same instant must still have an order.** The system must be able
to say which came first.
 
---
 
## Out of scope, version 1
 
- Traffic-aware routing
- Direct system access for senders and recipients
- A driver changing his route mid-run
- Checking the driver's arrival claim against his GPS position