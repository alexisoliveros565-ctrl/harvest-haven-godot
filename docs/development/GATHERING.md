# Wood gathering

## Tree nodes

The first farm-region resource nodes are the 17 visible oak trees already placed around the field and path.

- Each tree yields 2 wood.
- Each harvest costs 4 energy.
- A tree becomes visually hidden and its trunk collision is disabled after harvesting.
- Trees regrow after three day transitions.
- A depleted tree cannot be harvested twice.
- Inventory capacity is checked before energy is spent.

## Persistence

Save schema version 3 adds gathering-node depletion days to the shared save. Reloading a save restores each tree's availability state and prevents resource duplication.

## Automated validation

tests/gathering_smoke.gd covers valid and invalid targets, harvest yield, energy cost, repeat prevention, three-day regrowth, full-stack refusal, and full-slot refusal. The core save suite checks that resource depletion is preserved across backup recovery.
