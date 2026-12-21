# Security policy

Proof of Ship was retired on 21 December 2026: HEY Research Lab no longer signs ship counts, so no bounty can be
claimed. Both bounties `ShipEscrow` ever held were paid out and it holds no $WIF. The contract was not retired on chain
and stays callable, so reports about it are still welcome; do not lock funds in it.

## Reporting a vulnerability

Please report privately through GitHub's "Report a vulnerability" (Security → Advisories) on this repository, or
email hi@heyresearch.xyz with "security" in the subject. Do not open a public issue. We aim to acknowledge within
3 working days. There is no bug bounty for this repository.

## What the escrow trusts

- **No owner, no admin.** `ShipEscrow` has no owner and no function that moves tokens except `claim` (to the bounty's
  own builder, minus its burn share) and `refund` (each funder's own contribution, after the claim window).
- **The attester.** One address, fixed at deployment, signed the ship counts and the payout address. HEY signed only for
  a payout address the project itself tied to HEY, so a bounty opened for a project with someone else's address could
  never be claimed (its backers take their tokens back after the window). HEY has signed nothing since 21 December
  2026, so any bounty opened now can only end in a refund. A compromised attester can release a bounty
  early to the builder its creator named; it cannot redirect funds or touch refunds of claimed bounties.
- **Signatures** are EIP-712, bound to this chain and this contract, carry the bounty's exact start, its payout address,
  a window that ends by the deadline, and expire after one day. One attestation can release several bounties for the
  same project and payout address that opened in the same second; that is intended (they asked for the same thing).
- **Token.** One ERC-20, fixed at deployment ($WIF on Robinhood Chain). Tokens sent to the escrow outside `create` or
  `fund` cannot be recovered.
