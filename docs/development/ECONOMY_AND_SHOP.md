# Village shop and economy

## Transaction rules

All purchases and sales go through `EconomySystem`. UI code must not edit balances or inventory directly.

### Shop stock

| Item | Direction | Unit price |
|---|---|---:|
| Turnip seed | Buy | 5 coins |
| Turnip | Sell | 15 coins |
| Wood | Sell | 4 coins |
| Stone | Sell | 3 coins |
| Blueberry | Sell | 8 coins |
| Wild herb | Sell | 6 coins |
| Lake fish | Sell | 20 coins |

### Safeguards

- Transactions accept quantities from 1 to 99.
- A purchase is rejected before coin deduction if the player cannot afford it or the inventory cannot accept it.
- A sale is rejected before item removal if the player does not own enough items or the coin cap would be exceeded.
- Defensive rollback restores currency or inventory if a later operation unexpectedly fails.
- Unknown items cannot be bought or sold.
- Failed transactions do not partially change the player's balance or inventory.

## Automated validation

`tests/economy_smoke.gd` covers successful buying and selling, insufficient funds, unknown stock, invalid quantities, inventory stack and slot limits, selling unavailable items, and currency overflow.
