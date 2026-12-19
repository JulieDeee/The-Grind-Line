# Convert the optimized Threads OBJs to GLB for upload (F07.3).
# blender -b --python tools/f073_obj_to_glb.py -- <objdir> <outdir>
# Mesh only: no materials (the game sets each piece's existing TextureID).
# Blender's OBJ importer turns Y-up into Z-up with an object rotation; it is applied before export,
# so each GLB holds upright Y-up vertices in Roblox studs and its node has no transform.
import bpy, sys, os, json

args = sys.argv[sys.argv.index("--") + 1:]
objdir, outdir = args[0], args[1]
os.makedirs(outdir, exist_ok=True)
report = {}
for name in sorted(os.listdir(objdir)):
    if not name.endswith(".obj"):
        continue
    stem = name[:-4]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.obj_import(filepath=os.path.join(objdir, name), forward_axis="NEGATIVE_Z", up_axis="Y")
    objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    assert len(objs) == 1, (name, len(objs))
    ob = objs[0]
    ob.name = stem.replace("_optimized", "")
    ob.data.name = ob.name
    ob.data.materials.clear()
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    out = os.path.join(outdir, stem.replace("_optimized", "") + ".glb")
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True,
                              export_materials="NONE", export_yup=True, export_normals=True,
                              export_texcoords=True, export_apply=True)
    report[ob.name] = {"triangles": tris, "bytes": os.path.getsize(out)}
with open(os.path.join(outdir, "glb_report.json"), "w") as f:
    json.dump(report, f, indent=1)
print("F073GLB", json.dumps(report))
