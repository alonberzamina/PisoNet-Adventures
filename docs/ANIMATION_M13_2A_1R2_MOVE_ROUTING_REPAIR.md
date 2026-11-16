# ANIMATION-M13.2A.1R2 Move Routing Repair

Repairs the failed M13.2A.1R patch and keeps locomotion artwork active for the full Court travel window.

- Sirena normal move uses her move pose while moveActive is true.
- Sirena Water Travel remains independent.
- Manananggal upper body stays in move_1/move_2/move_3 while moveActive is true.
- Clearing the move serial to 0 does not retrigger movement.
- No gameplay rules, damage, range, ALN, or balance are changed.
