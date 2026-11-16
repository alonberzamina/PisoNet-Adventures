# B2.103 — Universal Nanai Decision Timer

- Every current Court Trap/Power `ACTIVATE / DECLINE` decision uses one reusable 10-second controller.
- The Nanai bubble displays the live countdown while the normal turn clock continues.
- Timeout always resolves as `DECLINE`, charges no activation ALN, and reports the expiry through Nanai.
- Manual input cancels the timer, and a resolution guard prevents timeout/tap double execution.
- Future decision-based Trap and Power Coins can inherit the same controller by supplying a decision key and decline resolver.
