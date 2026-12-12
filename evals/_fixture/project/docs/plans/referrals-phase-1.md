# Referrals, phase 1: referral links

## Global Constraints

- Node 22, no new dependencies.
- Every task ends with `npm test` passing.

### Task 1: Referral codes

Add `src/referrals.js` with `createCode(customerId)`, returning a stable 8-character code. Test it in `test/referrals.test.js`.

### Task 2: Record visits

Add `recordVisit(code)`, which stores the visit time against the code's owner. Test it.
