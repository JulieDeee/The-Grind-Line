# F07.3: reduce the ten Threads 3D meshes to their triangle budgets and render side-by-side checks.
#
# Run headless (nothing is uploaded; the designs are not regenerated, only simplified):
#   blender --factory-startup --background --python tools/f073_reduce_meshes.py -- <export.obj> <hi-res texture dir> <out dir> <captures dir>
#
# <export.obj> is Studio's Export Selection of the ten meshes (one group each, with their textures beside it).
# For each piece it merges the seam-split vertices, marks the UV seams, decimates (quadric collapse) to just under
# the budget, measures how far the surface and the texture mapping moved, exports the reduced mesh (UVs and normals,
# centred like the original) and renders original | optimized: front three-quarter, back three-quarter, wireframe.

import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector, geometry
from mathutils.bvhtree import BVHTree

argv = sys.argv[sys.argv.index("--") + 1 :]
SRC, TEX, OUT, CAP = argv[0], argv[1], argv[2], argv[3]
ONLY = set(argv[4].split(",")) if len(argv) > 4 else None  # optional: just these group prefixes
NORMAL_MAPPING = os.environ.get("F073_NORMALS", "POLYINTERP_LNORPROJ")
os.makedirs(OUT, exist_ok=True)
os.makedirs(CAP, exist_ok=True)
CELLS = os.path.join(CAP, "cells")
os.makedirs(CELLS, exist_ok=True)

# group prefix (lower case) -> (Threads id, display name, triangle budget from the F07.3 brief)
PIECES = [
    ("sunglasses", "ThreadsSunglasses", "Sunglasses", 1500),
    ("wristwatch", "ThreadsWristwatch", "Wristwatch", 1000),
    ("baseballcap", "ThreadsBaseballCap", "Baseball Cap", 2500),
    ("professionalcap", "MaplewoodProfessionalCap", "Professional Cap", 2500),
    ("beanie", "ThreadsBeanie", "Knit Beanie", 2500),
    ("everydayrunners", "ThreadsEverydayRunners", "Everyday Runners (one shoe)", 2500),
    ("performancerunners", "ThreadsPerformanceRunners", "Performance Runners (one shoe)", 2500),
    ("eliterunners", "ThreadsEliteRunners", "Elite Runners (one shoe)", 2500),
    ("vest", "ThreadsHiVisVest", "Hi-Vis Vest", 3000),
    ("backpack", "ThreadsCanvasBackpack", "Canvas Backpack", 3000),
]
MARGIN = 0.99  # aim just under each budget
# Seam pinning (Decimate vertex-group factor) was tried at 0.0001-0.1 on 2026-12-18: it either could not reach the
# budget or held the texture worse than the plain collapse, so only the plain collapse runs.
FACTORS = (0.0,)
CELL_W, CELL_H = 800, 560

# ------------------------------------------------------------------------------------------- scene
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
for engine in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
    try:
        scene.render.engine = engine
        break
    except TypeError:
        continue
try:
    scene.eevee.taa_render_samples = 32
except AttributeError:
    pass
scene.render.resolution_x, scene.render.resolution_y = CELL_W, CELL_H
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGB"
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("World")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.78, 0.78, 0.78, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 1.0

sun_data = bpy.data.lights.new("Sun", "SUN")
sun_data.energy = 2.6
sun = bpy.data.objects.new("Sun", sun_data)
sun.rotation_euler = (math.radians(40), math.radians(10), math.radians(25))
scene.collection.objects.link(sun)

cam_data = bpy.data.cameras.new("Cam")
cam_data.type = "ORTHO"
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

label_curve = bpy.data.curves.new("Label", "FONT")
label = bpy.data.objects.new("Label", label_curve)
scene.collection.objects.link(label)
label.parent = cam
ink = bpy.data.materials.new("Ink")
ink.use_nodes = True
ink.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.02, 0.02, 0.02, 1)
ink.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1.0
label_curve.materials.append(ink)

plain = bpy.data.materials.new("Plain")
plain.use_nodes = True
plain.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.92, 0.92, 0.92, 1)
plain.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
wire_mat = bpy.data.materials.new("Wire")
wire_mat.use_nodes = True
wire_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.03, 0.05, 0.12, 1)

# ------------------------------------------------------------------------------------------ import
bpy.ops.wm.obj_import(filepath=SRC, forward_axis="NEGATIVE_Z", up_axis="Y", use_split_objects=True, use_split_groups=True)
imported = [o for o in scene.objects if o.type == "MESH"]

# Studio exports a texture at the size it currently holds; three came out at 64 px, so use the close-up export's.
for mat in bpy.data.materials:
    if not mat.use_nodes:
        continue
    for node in mat.node_tree.nodes:
        if node.type == "TEX_IMAGE" and node.image:
            name = os.path.basename(node.image.filepath)
            better = os.path.join(TEX, name)
            if os.path.isfile(better):
                node.image = bpy.data.images.load(better, check_existing=True)
    principled = mat.node_tree.nodes.get("Principled BSDF")
    if principled:
        for link in list(principled.inputs["Alpha"].links):
            mat.node_tree.links.remove(link)
        principled.inputs["Alpha"].default_value = 1.0
        principled.inputs["Roughness"].default_value = 0.85


def tris_of(mesh):
    return sum(len(p.vertices) - 2 for p in mesh.polygons)


def find_piece(prefix):
    for o in imported:
        if o.name.lower().startswith(prefix):
            return o
    return None


def bbox(obj):
    pts = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def prepared_copy(src):
    """Seam-split vertices merged, UV seams marked on the edges (the collapse keeps them)."""
    obj = src.copy()
    obj.data = src.data.copy()
    obj.name = src.name + "_prep"
    scene.collection.objects.link(obj)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    uv = bm.loops.layers.uv.active
    seams = 0
    for e in bm.edges:
        e.seam = False
        if len(e.link_loops) == 2:
            a, b = e.link_loops
            ua = {a.vert: a[uv].uv.copy(), a.link_loop_next.vert: a.link_loop_next[uv].uv.copy()}
            ub = {b.vert: b[uv].uv.copy(), b.link_loop_next.vert: b.link_loop_next[uv].uv.copy()}
            if any((ua[v] - ub[v]).length > 1e-5 for v in ua):
                e.seam = True
                seams += 1
    # vertices on a UV seam or an open edge weigh 0 in "free" (the collapse keeps them longest), all others 1
    pinned = set()
    for e in bm.edges:
        if e.seam or len(e.link_faces) < 2:
            pinned.add(e.verts[0].index)
            pinned.add(e.verts[1].index)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    group = obj.vertex_groups.new(name="free")
    group.add([v.index for v in obj.data.vertices if v.index not in pinned], 1.0, "REPLACE")
    group.add(list(pinned), 0.0, "REPLACE")
    return obj, seams


def decimated(prep, ratio, factor=0.0):
    trial = prep.copy()
    trial.data = prep.data.copy()
    scene.collection.objects.link(trial)
    mod = trial.modifiers.new("Decimate", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = ratio
    mod.use_collapse_triangulate = True
    if factor > 0:
        mod.vertex_group = "free"
        mod.vertex_group_factor = factor
    dg = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(trial.evaluated_get(dg))
    data = trial.data
    bpy.data.objects.remove(trial)
    bpy.data.meshes.remove(data)
    return mesh


def reduce_to(prep, goal, factor=0.0):
    lo, hi, best = 0.02, 1.0, None
    for _ in range(14):
        mid = (lo + hi) / 2
        mesh = decimated(prep, mid, factor)
        n = tris_of(mesh)
        if n <= goal:
            if best:
                bpy.data.meshes.remove(best[0])
            best = (mesh, n, mid)
            lo = mid
        else:
            bpy.data.meshes.remove(mesh)
            hi = mid
        if best and best[1] >= goal * 0.985:
            break
    return best


def transfer_normals(red, orig):
    """The original's shading normals, interpolated onto the reduced surface (no creases from long triangles)."""
    mod = red.modifiers.new("Normals", "DATA_TRANSFER")
    mod.object = orig
    mod.use_loop_data = True
    mod.data_types_loops = {"CUSTOM_NORMAL"}
    mod.loop_mapping = NORMAL_MAPPING
    dg = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(red.evaluated_get(dg))
    old = red.data
    red.modifiers.clear()
    red.data = mesh
    bpy.data.meshes.remove(old)


def measure(orig, red):
    """Surface drift both ways (% of the bounding diagonal) and texture drift (texels of a 1024 map)."""
    dg = bpy.context.evaluated_depsgraph_get()
    t_orig = BVHTree.FromObject(orig, dg)
    t_red = BVHTree.FromObject(red, dg)
    lo, hi = bbox(orig)
    diag = (hi - lo).length
    d1 = [t_red.find_nearest(v.co)[3] for v in orig.data.vertices]
    d2 = [t_orig.find_nearest(v.co)[3] for v in red.data.vertices]
    dist = np.array(d1 + d2) / diag * 100
    # folded faces: an optimized face with no original face nearby that faces the same way
    folded = 0
    for p in red.data.polygons:
        if p.area <= 0:
            continue
        near = t_orig.find_nearest(p.center)
        if near[0] is None:
            continue
        reach = near[3] + diag * 0.003
        if not any(n.dot(p.normal) > 0 for _, n, _, _ in t_orig.find_nearest_range(p.center, reach)):
            folded += 1
    # texture: each original face centre and its UV, against the UV the optimized surface gives at that spot.
    # Only optimized faces facing the same way count (thin straps and frames have a face just behind), and at a
    # seam either side may answer (both sit at the same place), so the best nearby match is taken.
    ruv = red.data.uv_layers.active.data
    ouv = orig.data.uv_layers.active.data
    rverts = red.data.vertices
    rpolys = red.data.polygons
    tol = diag * 0.004
    errs = []
    for p in orig.data.polygons:
        if len(p.loop_indices) != 3:
            continue
        c = Vector((0, 0, 0))
        cu = Vector((0, 0, 0))
        for li in p.loop_indices:
            c += orig.data.vertices[orig.data.loops[li].vertex_index].co
            u = ouv[li].uv
            cu += Vector((u.x, u.y, 0))
        c /= 3
        cu /= 3
        best = None
        near = t_red.find_nearest(c)
        reach = max(tol, (near[3] or 0) * 1.5 + diag * 0.001) if near[0] is not None else tol
        for loc, _, fi, d in t_red.find_nearest_range(c, reach):
            rp = rpolys[fi]
            if rp.normal.dot(p.normal) < 0.3:
                continue
            li = list(rp.loop_indices)
            pos = [rverts[red.data.loops[i].vertex_index].co for i in li]
            uvs = [Vector((ruv[i].uv.x, ruv[i].uv.y, 0)) for i in li]
            at = geometry.barycentric_transform(loc, pos[0], pos[1], pos[2], uvs[0], uvs[1], uvs[2])
            err = (at - cu).length * 1024
            if best is None or err < best:
                best = err
        errs.append(best if best is not None else 1024.0)
    errs = np.array(errs)
    degenerate = int(np.isnan(errs).sum())  # zero-area optimized faces give no UV
    errs = errs[~np.isnan(errs)]
    return {
        "folded_faces": folded,
        "degenerate_samples": degenerate,
        "surface_mean_pct": round(float(dist.mean()), 3),
        "surface_p99_pct": round(float(np.percentile(dist, 99)), 3),
        "surface_max_pct": round(float(dist.max()), 3),
        "texels_median": round(float(np.median(errs)), 2),
        "texels_p95": round(float(np.percentile(errs, 95)), 2),
        "share_within_4_texels_pct": round(float((errs <= 4).mean() * 100), 1),
    }


# ----------------------------------------------------------------------------------------- render
VIEWS = {"front": Vector((0.62, -1.0, 0.42)), "back": Vector((-0.62, 1.0, 0.38))}


def aim(center, size, direction):
    d = direction.normalized()
    dist = size * 8
    cam.location = center + d * dist
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam_data.ortho_scale = size * 1.55
    cam_data.clip_start = size * 0.01
    cam_data.clip_end = size * 40
    w = cam_data.ortho_scale
    h = w * CELL_H / CELL_W
    label.location = (-w / 2 + w * 0.035, -h / 2 + w * 0.035, -dist * 0.05)
    label_curve.size = w * 0.03


def render_cell(path, shown, text, center, size, view):
    for o in scene.objects:
        if o.type == "MESH":
            o.hide_render = o not in shown
    aim(center, size, VIEWS[view])
    label_curve.body = text
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def pixels(path):
    img = bpy.data.images.load(path)
    arr = np.empty(img.size[0] * img.size[1] * 4, dtype=np.float32)
    img.pixels.foreach_get(arr)
    arr = arr.reshape(img.size[1], img.size[0], 4)
    bpy.data.images.remove(img)
    return arr


def save(arr, path):
    h, w = arr.shape[:2]
    img = bpy.data.images.new(os.path.basename(path), w, h, alpha=False)
    img.pixels.foreach_set(arr.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def wire_copy(obj, size):
    solid = obj.copy()
    solid.name = obj.name + "_solid"
    scene.collection.objects.link(solid)
    for slot in solid.material_slots:
        slot.link = "OBJECT"
        slot.material = plain
    wire = obj.copy()
    wire.name = obj.name + "_wire"
    scene.collection.objects.link(wire)
    mod = wire.modifiers.new("Wire", "WIREFRAME")
    mod.thickness = size * 0.0016
    mod.use_replace = True
    mod.use_even_offset = True
    for slot in wire.material_slots:
        slot.link = "OBJECT"
        slot.material = wire_mat
    return [solid, wire]


# ------------------------------------------------------------------------------------------- work
results = []
overview_rows = []
for prefix, item_id, title, budget in PIECES:
    if ONLY and prefix not in ONLY:
        continue
    orig = find_piece(prefix)
    if not orig:
        results.append({"id": item_id, "error": "group not found"})
        continue
    orig_tris = tris_of(orig.data)
    prep, seams = prepared_copy(orig)
    goal = int(budget * MARGIN)
    # try plain collapse and increasingly strong seam pinning; keep the one that holds the texture best
    variants = []
    for factor in FACTORS:
        found = reduce_to(prep, goal, factor)
        if not found:  # pinned too hard to reach the budget
            print(f"F073_VARIANT {item_id} factor={factor} cannot reach {goal}")
            continue
        mesh, n, ratio = found
        trial = bpy.data.objects.new(f"{item_id}_f{factor}", mesh)
        scene.collection.objects.link(trial)
        trial.matrix_world = orig.matrix_world.copy()
        for poly in mesh.polygons:
            poly.use_smooth = True
        transfer_normals(trial, orig)
        mesh = trial.data
        m = measure(orig, trial)
        variants.append({"factor": factor, "obj": trial, "n": n, "ratio": ratio, "m": m})
        print(f"F073_VARIANT {item_id} factor={factor} tris={n} {json.dumps(m)}")
    bpy.data.objects.remove(prep)
    best_p99 = min(v["m"]["surface_p99_pct"] for v in variants)
    fair = [v for v in variants if v["m"]["surface_p99_pct"] <= best_p99 * 1.5 + 0.02]
    pick = max(fair, key=lambda v: (v["m"]["share_within_4_texels_pct"], -v["m"]["texels_p95"]))
    for v in variants:
        if v is not pick:
            data = v["obj"].data
            bpy.data.objects.remove(v["obj"])
            bpy.data.meshes.remove(data)
    red, n, ratio, m = pick["obj"], pick["n"], pick["ratio"], pick["m"]
    red.name = item_id + "_optimized"

    lo, hi = bbox(orig)
    rlo, rhi = bbox(red)
    center = (lo + hi) / 2
    size = (hi - lo).length
    entry = {
        "id": item_id,
        "title": title,
        "budget": budget,
        "original_triangles": orig_tris,
        "optimized_triangles": n,
        "reduction_pct": round((1 - n / orig_tris) * 100, 1),
        "uv_seam_edges": seams,
        "decimate_ratio": round(ratio, 4),
        "seam_pin_factor": pick["factor"],
        "size_original": [round(v, 4) for v in (hi - lo)],
        "size_optimized": [round(v, 4) for v in (rhi - rlo)],
    }
    entry.update(m)
    results.append(entry)

    # export: centred on its bounding box like the original asset, same axes as the import
    exp = red.copy()
    exp.data = red.data.copy()
    scene.collection.objects.link(exp)
    exp.location = exp.location - center
    for o in scene.objects:
        o.select_set(o == exp)
    bpy.context.view_layer.objects.active = exp
    bpy.ops.wm.obj_export(
        filepath=os.path.join(OUT, item_id + "_optimized.obj"),
        export_selected_objects=True,
        forward_axis="NEGATIVE_Z",
        up_axis="Y",
        export_uv=True,
        export_normals=True,
        export_materials=False,
        export_triangulated_mesh=True,
        apply_modifiers=True,
    )
    bpy.data.objects.remove(exp)

    # side-by-side cells
    cells = {}
    for view in ("front", "back"):
        a = os.path.join(CELLS, f"{item_id}_{view}_original.png")
        b = os.path.join(CELLS, f"{item_id}_{view}_optimized.png")
        render_cell(a, [orig], f"{title}  |  original  |  {orig_tris:,} triangles", center, size, view)
        render_cell(b, [red], f"{title}  |  optimized  |  {n:,} triangles  (-{entry['reduction_pct']}%)", center, size, view)
        cells[view] = (pixels(a), pixels(b))
    wo = wire_copy(orig, size)
    wr = wire_copy(red, size)
    a = os.path.join(CELLS, f"{item_id}_wire_original.png")
    b = os.path.join(CELLS, f"{item_id}_wire_optimized.png")
    render_cell(a, wo, f"wireframe  |  {orig_tris:,}", center, size, "front")
    render_cell(b, wr, f"wireframe  |  {n:,}", center, size, "front")
    cells["wire"] = (pixels(a), pixels(b))
    for o in wo + wr:
        bpy.data.objects.remove(o)
    orig.hide_render = True
    red.hide_render = True

    rows = [np.concatenate(cells[v], axis=1) for v in ("front", "back", "wire")]
    gap = np.ones((6, CELL_W * 2, 4), dtype=np.float32)
    sheet = np.concatenate([rows[2], gap, rows[1], gap, rows[0]], axis=0)  # Blender rows run bottom-up
    save(sheet, os.path.join(CAP, f"{item_id}_compare.png"))
    small = np.concatenate(cells["front"], axis=1)[::2, ::2]
    overview_rows.append(small)

# overview: two pieces per row (each original | optimized, front view)
pairs = []
for i in range(0, len(overview_rows), 2):
    left = overview_rows[i]
    right = overview_rows[i + 1] if i + 1 < len(overview_rows) else np.ones_like(left)
    sep = np.ones((left.shape[0], 10, 4), dtype=np.float32) * 0.4
    pairs.append(np.concatenate([left, sep, right], axis=1))
sep_row = np.ones((6, pairs[0].shape[1], 4), dtype=np.float32)
stack = []
for p in reversed(pairs):
    stack += [p, sep_row]
save(np.concatenate(stack[:-1], axis=0), os.path.join(CAP, "all_ten_compare.png"))

with open(os.path.join(OUT, "triangle_counts.json"), "w") as f:
    json.dump(results, f, indent=2)
print("F073_RESULTS " + json.dumps(results))
