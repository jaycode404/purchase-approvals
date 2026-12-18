# Purchase Approvals

A small Ruby on Rails app for approving company purchases. I built it to learn Rails by making something complete; it is a learning project, not production software. My day-to-day stack is TypeScript, React and Node.js. I used Claude Code to help build it.

![Requests waiting for a manager's decision](docs/approvals.png)

## What it does

- An employee submits a purchase: vendor, item, amount and reason.
- Up to $1,000.00, a manager decides. Above that, a manager and then finance.
- Nobody can decide on their own request, whatever their role.
- Every step is saved in an audit history: who, what, when and why.
- `GET /api/purchase_requests` returns the requests as JSON. A small TypeScript module uses it to show spend by status.

The yellow bar at the top switches between invented users. It is a demo feature: there is no login.

## Run it

You need Ruby 3.4. Node is only needed to change the TypeScript.

```
bundle install
ruby bin/rails db:prepare
ruby bin/rails server
```

Open http://localhost:3000. Run the tests with `ruby bin/rails test`. After editing `frontend/summary.ts`, run `npm install` and `npm run build`.

## Where to look

| File | What it holds |
| --- | --- |
| `app/models/approval_policy.rb` | The amount rule and who may decide |
| `app/services/decide_purchase_request.rb` | Approving and rejecting, with the transaction and the lock |
| `app/models/audit_event.rb` | The append-only history |
| `frontend/summary.ts` | The TypeScript module |
| `test/services/concurrent_decision_test.rb` | Two approvals at the same moment |

## Decisions

- **Service object.** A decision changes two tables and checks several rules. One class does it all, so the controller only handles HTTP.
- **Lock, then check.** `with_lock` opens a transaction, locks the row and reloads it before the rules run. The second of two simultaneous approvals sees the new status and is refused. A unique index on request and step backs this up in the database.
- **SQLite.** No setup for a small demo. SQLite has no row locks; Rails opens its transactions in immediate mode, so writers take turns. On PostgreSQL the same code uses `SELECT ... FOR UPDATE`.
- **Integer cents.** Floats lose precision with money.
- **Server-rendered pages.** The app works without JavaScript; TypeScript only adds the summary.

## Missing for production

- Real authentication (SSO) and permissions by team. Today any manager can decide on any request.
- PostgreSQL, backups, pagination, monitoring and rate limits.
- Stronger audit protection. The models refuse edits and deletes, but someone with database access could still change rows; production should remove those permissions from the app's database user.
- Configurable limits and currencies, notifications, and delegation when an approver is away.
