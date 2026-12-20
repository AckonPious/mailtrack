# Architecture decision records

Format: context, decision, consequences. One record per decision.

---

## ADR-001 · Event log instead of a status column

**Status** Accepted · 2026-12-20

**Context**
The system exists because items went missing and their location could not be
proven. A `status` column records the present state only; each change destroys the
previous value.

**Decision**
Item state is derived from an append-only events table. Events are never updated or
deleted. Current state is the latest event for that item.

**Consequences**
- Full custody history is available: who held an item, where, and when.
- Transit times and dwell times are derivable from the same data.
- Reading current state requires finding the latest event rather than a column read.

---

## ADR-002 · Returns routed through the main office

**Status** Accepted · 2026-12-20

**Context**
Three cases require an item to travel against the route: recalls, refusals, and mail
for a branch already passed. Handling each separately would require route changes
mid-run.

**Decision**
All three travel to the main office on the current run and are dispatched on the
next. Hub and spoke.

**Consequences**
- One rule covers three cases.
- The driver never deviates from the planned circuit.
- Backward journeys take two runs.

---

## ADR-003 · Receipt confirmed by scan from an authenticated registrar

**Status** Accepted · 2026-12-20

**Context**
Proof of receipt must establish that a specific person physically held a specific
item at a specific place and time.

**Decision**
Items carry a printed code. The receiving registrar, authenticated, scans each item.
The system records item, person, branch and timestamp.

**Consequences**
- The item must be physically present to be confirmed.
- Requires label printing at the sending branch.
- Rejected: list confirmation (can be done without the item), signature (slow, weak
  evidence), PIN (shareable), photo (useful as damage evidence, not as proof).
- Fallback where printing is unavailable: per-item confirmation from the expected
  list.

---

## ADR-004 · Runs are ordered stop lists, not a fixed circuit

**Status** Accepted · 2026-12-20

**Context**
The organisation currently operates one driver in one direction. It may later
operate two in opposite directions, which would remove most backward-journey delay.

**Decision**
A run is an ordered list of stops selected at run start. The circuit is not encoded
in the system. Concurrent runs are supported.

**Consequences**
- Adding a reverse run is an operational change, not a code change.
- No component may assume a single active run or a single driver.

---

## ADR-005 · Authorisation by role

**Status** Accepted · 2026-12-20

**Context**
There is presently one manager. Post-holders change, take leave, and gain deputies.

**Decision**
Permissions attach to roles, not to named individuals. Any number of people may hold
a role.

**Consequences**
- Replacing a post-holder is an administrative task.
- No code may reference a specific person.

---

## ADR-006 · Sender and recipient stored as data, not as references

**Status** Accepted · 2026-12-20

**Context**
Senders and recipients may be members of the public. A foreign key to a staff table
would make those cases unrepresentable.

**Decision**
Items store sender and recipient names and contact details directly. The registrar
who recorded the item is a separate, authenticated reference.

**Consequences**
- External senders and recipients are supported from version 1.
- The recording registrar and the sender are distinct and must not be conflated.

---

## ADR-007 · Branch-scoped visibility

**Status** Accepted · 2026-12-20

**Context**
A registrar has no business reading another branch's mail records.

**Decision**
Registrars see only items sent from or inbound to their own branch. Managers see all
branches.

**Consequences**
- Every query must filter by the caller's branch and role.
- This must be enforced centrally. Per-endpoint filtering will eventually leak.

---

## ADR-008 · Open-source mapping, no live traffic

**Status** Accepted · 2026-12-20

**Context**
Map data and routing are available at no cost. Live traffic data is commercial.

**Decision**
OpenStreetMap data, Leaflet for display, an open routing engine for routes. Routes
are shortest by road, not fastest by current conditions.

**Consequences**
- No licence cost.
- Estimated times will not reflect congestion.
- The routing layer must be replaceable so a commercial provider can be substituted.

---

## ADR-009 · Forward-only delivery within a run

**Status** Accepted · 2026-12-20

**Context**
A single vehicle travelling a circuit in one direction can reach only branches later
in the stop order. This is a constraint of the route, not of the software.

**Decision**
Items whose destination precedes their origin in the stop order are routed to the
main office and dispatched on the next run, per ADR-002.

**Consequences**
- Some journeys take two runs.
- Traffic to and from the main office, which is the majority, is unaffected.
- Resolved operationally by a second run with reversed stops. No code change
  required, per ADR-004.

---

## ADR-010 · Priority labels must alter behaviour

**Status** Accepted · 2026-12-20

**Context**
Priority schemes with many levels converge on everything being marked highest.

**Decision**
A priority label exists only where a defined behaviour differs: loading order,
eligibility for the next run, or escalation when late. The number of labels equals
the number of distinct behaviours.

**Consequences**
- Labels carry meaning.
- The count is determined by operational practice, not by the schema.

---

## ADR-011 · Batch scan with three-way reconciliation

**Status** Accepted · 2026-12-20

**Context**
Per-item confirmation is slow and gets skipped. Two-way reconciliation misses items
present but not manifested.

**Decision**
The registrar scans the delivery as a batch. The system reports matched, missing and
unexpected.

**Consequences**
- Items loaded in error are detected rather than lost.
- The registrar reviews a result screen rather than confirming individually.

---

## ADR-012 · Discrepancy reports require approval

**Status** Accepted · 2026-12-20

**Context**
Scan errors, duplicate scans and misreads are routine. Automatic reporting would
generate frequent false reports.

**Decision**
Discrepancies produce a draft report. It is transmitted only on registrar approval.

**Consequences**
- Reports are trusted because they are reviewed.
- Reporting depends on a human action and can be delayed.

---

## ADR-013 · No driver-supplied code at handover

**Status** Accepted · 2026-12-20

**Context**
The driver is authenticated and has marked arrival. The system already knows the run
and its manifest.

**Decision**
The receiving registrar does not enter a code. The manifest is displayed on driver
arrival.

**Consequences**
- One fewer step at handover.
- A printed manifest with a reference remains as an offline fallback.

---

## ADR-014 · Run planned once, navigation advanced per leg

**Status** Accepted · 2026-12-20

**Context**
Branches require predictable arrival times. Drivers cannot use a display showing
multiple simultaneous destinations.

**Decision**
All stops are chosen at run start. Navigation presents the current leg and advances
on arrival.

**Consequences**
- The full plan is visible to management from run start.
- The driver performs no re-planning.

---

## ADR-015 · Cut-off time set by the organisation

**Status** Accepted · 2026-12-20

**Context**
An 08:00 cut-off is existing organisational practice.

**Decision**
Items registered before the cut-off are eligible for the current run. Later
registrations are deferred to the next.

**Consequences**
- The dispatch commitment given to a sender is accurate.
- The cut-off is configuration, not a constant.

---

## Open

| Question | Owner |
|---|---|
| Driver-initiated mid-run stop addition | Deferred |
| Whether every branch is visited regardless of load | Organisation |
| Number of distinct priority behaviours | Organisation |
| Label printing availability at all branches | Organisation |
