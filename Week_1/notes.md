#### PART-1
1.ACID refers to the four properties that ensure reliable database transactions: Atomicity (a transaction completes entirely or not at all), Consistency (it preserves database rules and constraints), Isolation (concurrent transactions do not interfere with one another), and Durability (committed changes remain saved even after a system failure).
2. When multiple transactions request the same lock, databases use lock scheduling to decide which transaction gets access next.
3.Traditional FIFO scheduling grants locks in the order requests arrive, which is simple but may not consider transaction size or urgency. CATS (Concurrency-Aware Transaction Scheduling) improves upon FIFO by considering factors such as how many other transactions are blocked by a waiting transaction. It prioritises transactions whose execution can unblock more work, helping reduce waiting time and improve overall database throughput.

#### PART-2
1. When we explicitly started a transaction using BEGIN, the deduction from the sender's account was performed within that transaction.

When the artificial exception occurred before the receiver could be credited, conn.rollback() was executed.

This reversed the sender's deduction and restored the database to its original state.

2.When we enabled SQLite's autocommit mode, each individual SQL statement was committed independently. The deduction remained permanent because it had already been committed, and there was no active transaction to roll back.

This resulted in a partially completed money transfer.

3.Atomicity is one of the four ACID properties of a database. It ensures that a transaction is treated as a single, indivisible unit of work.

This means either:
- All the operations within a transaction succeed and are committed.
- Or, if any operation fails, all the changes made within that transaction are rolled back.
In our money transfer example, deducting money from the sender and crediting the receiver are two operations that must be treated as one unit.

Without transactions, one operation could succeed while the other fails, leaving the database in an inconsistent state.

With transactions, we ensure that either the entire money transfer takes place or none of it does.

#### PART-3
<img width="2048" height="1187" alt="postgresql" src="https://github.com/user-attachments/assets/5424a04a-516f-4d8c-9eb1-e483b8ee7f1f" />

### Observations – Investigating PostgreSQL Locks

Three PostgreSQL sessions were used to investigate the blocking behaviour.

- Session 1 (PID 41) executed an UPDATE statement on the `inventory` table for `item_id = 1`. The transaction was left uncommitted.
- Session 2 (PID 48) attempted to update the same row and was blocked.
- Session 3 (PID 55) was used to monitor the sessions using `pg_stat_activity`, `pg_blocking_pids()` and `pg_locks`.

**Blocking and waiting processes:**

The `pg_stat_activity` output showed that PID 41 was in the `idle in transaction` state, while PID 48 was active and waiting for a lock. Its `wait_event_type` was `Lock`, and its `wait_event` was `transactionid`.

**Locks involved:**

The `pg_locks` output showed that PID 41 held an `ExclusiveLock` on transaction ID 680. PID 48 requested a `ShareLock` on the same transaction ID, but the lock was not granted (`granted = false`).

Both sessions also held `RowExclusiveLock` locks on the `inventory` table and its primary-key index. These table-level locks are compatible with each other.

**Conclusion:**

The blocking occurred because Session 1 had modified a row but had not yet completed its transaction. When Session 2 attempted to update the same row, PostgreSQL made it wait for Session 1's transaction to finish. This demonstrates how PostgreSQL uses locking mechanisms to maintain transaction consistency and prevent conflicting concurrent updates.

### Observing deadlocks

<img width="603" height="95" alt="Screen Shot 2026-12-21 at 12 06 55 AM" src="https://github.com/user-attachments/assets/0aaacbdf-d716-46c1-b6a6-0ee4c93e9420" />

PostgreSQL had to abort one transaction because both transactions were waiting for locks held by each other, creating a circular dependency.

Neither transaction could proceed, so PostgreSQL terminated one to release its locks and break the deadlock.

<img width="458" height="531" alt="Screen Shot 2026-12-20 at 11 53 49 PM" src="https://github.com/user-attachments/assets/666da822-06bf-438d-a1df-8160d83be7ce" />

### Observing Isolation Levels

<img width="603" height="172" alt="Screen Shot 2026-12-21 at 12 09 21 AM" src="https://github.com/user-attachments/assets/4a7356fb-2b72-4bf0-890d-95b532240063" />
<img width="603" height="172" alt="Screen Shot 2026-12-21 at 12 09 34 AM" src="https://github.com/user-attachments/assets/beafa203-1eb4-4c00-9081-11387d660a02" />









