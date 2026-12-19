# Threads 3D pieces: optimized meshes (F07.3)

Reduced versions of the ten Threads 3D meshes, made 2026-12-18. **Uploaded and in the game** since
2026-12-18 (version 80). Department 07 approved them in F07.4 and adopted their budgets as its standard
(docs/gameplay/CLOTHING_DESIGNS.md, "Production standards").

- **Source:** Studio's Export Selection of the live meshes. The designs were not regenerated, only simplified.
- **Method:** [tools/f073_reduce_meshes.py](../../tools/f073_reduce_meshes.py) in Blender 5.3.
  - Seam-split vertices are merged and UV seams are marked.
  - The quadric collapse runs to just under each budget.
  - The original's shading normals are projected onto the result.
  - Each mesh is centred on its bounding box and keeps the import axes (Y up, -Z forward).
- **Textures:** unchanged. The UVs are kept, so each piece keeps its current texture id:

  | Piece | Texture id |
  |---|---|
  | Vest | 130295645065718 |
  | Everyday Runners | 72612805723497 |
  | Beanie | 110914001934765 |
  | Sunglasses | 137438891975754 |
  | Elite Runners | 134735747091697 |
  | Backpack | 107234843704413 |
  | Professional Cap | 79994333488512 |
  | Wristwatch | 94567091403280 |
  | Performance Runners | 89088265059848 |
  | Baseball Cap | 127768033413020 |

- **Comparisons:**
  - one sheet per piece: [captures/f07_3/meshes](../../captures/f07_3/meshes) (original | optimized: two angles and a wireframe);
  - all ten together: `all_ten_compare.png`.

| Piece | Budget | Before | After | Cut | Shape drift (p99, % of size) | Texture within 4 texels |
|---|---:|---:|---:|---:|---:|---:|
| Sunglasses | 1,500 | 4,374 | 1,476 | 66% | 0.09 | 95.7% |
| Wristwatch | 1,000 | 7,308 | 984 | 87% | 0.36 | 85.5% |
| Baseball Cap | 2,500 | 6,210 | 2,452 | 61% | 0.09 | 99.0% |
| Professional Cap | 2,500 | 6,146 | 2,474 | 60% | 0.09 | 98.6% |
| Knit Beanie | 2,500 | 9,884 | 2,466 | 75% | 1.13 | 90.0% |
| Everyday Runners (per shoe) | 2,500 | 7,270 | 2,454 | 66% | 0.14 | 97.1% |
| Performance Runners (per shoe) | 2,500 | 7,176 | 2,450 | 66% | 0.12 | 97.8% |
| Elite Runners (per shoe) | 2,500 | 6,768 | 2,466 | 64% | 0.11 | 96.2% |
| Hi-Vis Vest | 3,000 | 6,102 | 2,970 | 51% | 0.08 | 98.6% |
| Canvas Backpack | 3,000 | 8,202 | 2,926 | 64% | 0.14 | 96.3% |
| **All ten** | | **69,440** | **23,118** | **67%** | | |

Full figures are in `triangle_counts.json`.

**Known softening**
- **Wristwatch:** a small texture smear on the strap keeper, and a faceted back disc (the side against the wrist).
- **Knit Beanie:** the knit ridges are slightly flatter.
- **Elite Runners:** faint shading at the heel.

All three are hard to see at in-game size.

**Upload files:** `glb/` holds the same ten meshes as GLB, the format Open Cloud accepts.
- Made by [tools/f073_obj_to_glb.py](../../tools/f073_obj_to_glb.py).
- Mesh only, upright (Y up, in studs), with no node transform.
- Turned half round the up axis: Roblox's glTF importer takes +Z as the front, so an unturned file
  arrives facing backwards. The first watch upload, asset 97898138624420, came in turned this way and
  is not used.
- Approved for upload by Department 07 on 2026-12-18.

**Uploaded 2026-12-18** as Model assets on Julie's account. All ten passed moderation.

| Piece | Model asset | Original mesh (rollback) |
|---|---|---|
| Threads Baseball Cap | 115359397230906 | 130623540901047 |
| Threads Beanie | 131461472019814 | 90020250452779 |
| Maplewood Professional Cap | 86770225416317 | 78476443213793 |
| Threads Sunglasses | 100486963046307 | 137671725400612 |
| Threads Hi-Vis Vest | 108755027974627 | 131023871304345 |
| Threads Canvas Backpack | 84646700213485 | 112014196165812 |
| Threads Everyday Runners | 71883732798320 | 130502869989647 |
| Threads Performance Runners | 100512320740554 | 73906157995896 |
| Threads Elite Runners | 104553357349080 | 74118755322239 |
| Threads Wristwatch | 102488644193986 (mesh 96418472017926) | 109439358110067 |

**To use them after approval**
1. Import each OBJ as a MeshPart.
2. Set its TextureID to the existing id in the table above.
3. Swap the new mesh id in where the Props config names the old one.

The Dresser sizes pieces from the mesh's own size, so the fit is unchanged.
