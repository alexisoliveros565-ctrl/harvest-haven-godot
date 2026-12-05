# Village shop and economy

All shop transactions go through EconomySystem; UI code does not directly alter currency or inventory.

## Shop stock

| Item | Direction | Unit price |
|---|---|---:|
| Turnip seed | Buy | 5 coins |
| Turnip | Sell | 15 coins |
| Wood | Sell | 4 coins |
| Stone | Sell | 3 coins |
| Blueberry | Sell | 8 coins |
| Wild herb | Sell | 6 coins |
| Lake fish | Sell | 20 coins |

## Interaction

Mabel stands by the Bluebell Village shop. The Shop HUD button opens the shop panel only when the player is within the interaction radius. The panel currently supports buying one turnip seed or selling one turnip, wood, or stone per press. The EconomySystem transaction API supports quantities up to 99.

## Safeguards

- Purchases reject insufficient funds or insufficient inventory capacity before charging.
- Sales reject missing items or a coin-cap overflow before removing items.
- Unknown stock and invalid quantities are rejected.
- Defensive rollback protects a balance or item count if a later operation fails.
- Failed transactions do not partially change the player's balance or inventory.

## Automated validation

tests/economy_smoke.gd: **29 passed, 0 failed**.
tests/shop_ui_smoke.gd: **9 passed, 0 failed**.
Latest Godot 4.7 workflow passed import, boot, all resource checks, gameplay integration, farming, economy, shop UI and core/save regression suites.
