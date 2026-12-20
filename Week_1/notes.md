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


