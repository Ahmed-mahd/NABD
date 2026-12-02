# Emergency request status (DRAFT, needs approval)

**Status:** Proposed by Ali on 2026-11-30. Needs approval from **Ahmed** (coordination agent) and **Fadi** (doctor app).
**Source:** Task distribution, coordination agent: "searching, request sent, accepted, and timeout/fallback handling".

## States
| Value (JSON) | Meaning | Final? | Patient app shows |
|---|---|---|---|
| `searching` | Looking for an available doctor | No | Screen 12, searching animation, cancel button |
| `request_sent` | A specific doctor was asked, waiting for an answer | No | Screen 12, "waiting for the doctor's answer" |
| `accepted` | A doctor accepted | Yes* | Screen 13, doctor name, start consultation |
| `timed_out` | No doctor accepted in time | Yes | Fallback: nearby hospitals + call 123 |
| `cancelled` | Patient cancelled | Yes | Back to Home |

\* Final for the *search*. The consultation that follows has its own lifecycle (to be defined with Fadi).

## Allowed transitions
searching → request_sent → accepted
searching / request_sent → timed_out
searching / request_sent → cancelled
request_sent → searching (doctor declined, try the next one)

## Request object (minimum fields)
```json
{
  "id": "string",
  "case_id": "string",
  "status": "searching | request_sent | accepted | timed_out | cancelled",
  "doctor_name": "string or null (only when accepted)",
  "updated_at": "ISO-8601 timestamp, UTC"
}
```

## Open questions
1. How long before `timed_out`? (Needs clinical input; not a developer decision.)
2. Does `request_sent → searching` (doctor declined) happen automatically, and how many doctors are tried?
3. Delivery: Firestore real-time document, or another mechanism? Depends on the backend decision.
4. Who can set each status? (Security: the patient may only set `cancelled`.)
5. Screen 13 shows only `doctor_name`. Should the accepted request also carry `doctor_id`, `specialty`, a photo URL and a `verified` flag (from Mark's doctor verification)? (Fadi, Mark)