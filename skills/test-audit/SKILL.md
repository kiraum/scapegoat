---
name: test-audit
description: Audits tests that already exist, in a diff, a file or a whole suite, and gives each one a verdict, keep, merge, rewrite or delete, with the reason, so a suite loses its noise without losing what it protects. Reports only: nothing is edited or deleted until the owner picks. Use when asked whether tests are needed, redundant, noisy, over-mocked or useful, or for "audit the tests", "review the tests", "too many tests", "which tests can go". Do NOT use to write the tests of a change: the scapegoat skill covers that.
---

# Test audit

A report on tests that already exist: which earn their place and which are noise. It reports only. No test is edited, moved or deleted until the owner says which lines to act on.

## Scope

Audit the tests the request names: a diff, a file, a directory. With none named, take the tests the uncommitted change touches, or the whole suite when the tree is clean, and say which in the first line. A suite too large to read whole is taken one directory at a time, and the report says what was not read.

## Judging a test

Read the test and the code it calls, not only its name. Run the suite first when it can be run, so the report starts from tests that pass. Then put each test through these questions in order, and stop at the first that applies:

1. **Can it fail?** Picture the behaviour broken: the wrong value returned, the branch gone. A test that would still pass is `delete`. That is a test with no assertion, one that asserts what a mock or a stub was told to answer, and one that checks the language, a library, a constant or the value of a setting.
2. **Does another test already fail for the same break?** Then it is `merge`: name the test that keeps the behaviour, and the case that moves there when this one holds an input the other lacks. Inputs that differ only in their data are cases of one test.
3. **Would it fail on a refactor that changes no behaviour?** That is a test of a private helper, one that patches or mocks the project's own code, one that asserts which calls were made where a result could be checked, and one that restates the implementation line by line. It is `rewrite`: say what it should call and what it should assert on. A stand-in is right only for what a test cannot reach (the network, the clock, randomness, a paid or destructive call), and a small fake that records what happened comes before a mock.
4. **Can its result be trusted?** Not with a loop, a condition or a computed expected value in the test, a dependence on test order, on the real clock, on the network or on a sleep, or a name that does not say the behaviour. It is `rewrite`, with the one thing to change.
5. Otherwise it is `keep`.

A verdict is a claim about what the suite still protects, so it needs its evidence: say `delete` or `merge` only after reading what else covers the behaviour, and name it. A test that is the only one to reach a behaviour is never `delete`, however badly it is written: it is `rewrite`.

## The report

One line per test that is not kept, the surest first, each starting with `path:line`, then the name of the test, the verdict, the reason and what to do. The last line counts every test read:

```
tests/test_invoice.py:58: test_vat_rate: delete. It asserts the value of a constant. Nothing else is lost.
tests/test_invoice.py:71: test_total_with_three_lines: merge into test_total_sums_the_lines. Same behaviour, other numbers, no case to move.
tests/test_invoice.py:90: test_send_calls_render: rewrite. It patches the project's own render and asserts a call. Call send() for real and assert on the message it produces.
24 tests read: 21 keep, 1 delete, 1 merge, 1 rewrite
```

A behaviour with no test at all, noticed on the way, gets one line after the count, starting with `untested:`. The audit does not go looking for them.

Then stop. The owner replies with what to act on: "the deletes", "all of it", a list of lines. What is acted on passes the usual gates: the suite runs before and after, a rewritten or merged test is seen failing against the broken behaviour before it replaces the old one, and the handover names the tests removed.
