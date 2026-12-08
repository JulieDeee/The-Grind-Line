# Renders the tree meshes in Blender with sun, sky and shadows, as a realism check.
#
#   & "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python tools/render-trees.py
#
# Reads assets/trees/*.obj (from `lune run tools/build-trees`), writes build/trees-render.png.
# Colors match TREE_LOOK in tools/build-map.luau.

import math
import os

import bpy

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPECIES = ["Maple", "Oak", "Birch", "Pine"]
SPACING = 40.0

LOOK = {
    "Maple": {"Bark": (78, 62, 50), "LeavesSun": (96, 128, 58), "LeavesShade": (60, 92, 42)},
    "Oak": {"Bark": (86, 74, 62), "LeavesSun": (86, 116, 54), "LeavesShade": (52, 82, 40)},
    "Birch": {
        "Bark": (226, 222, 212),
        "BarkMarks": (44, 42, 40),
        "LeavesSun": (122, 150, 68),
        "LeavesShade": (82, 112, 50),
    },
    "Pine": {"Bark": (80, 60, 46), "LeavesSun": (52, 86, 56), "LeavesShade": (32, 58, 40)},
}


def linear(c):
    return tuple(((v / 255.0) ** 2.2) for v in c) + (1.0,)


def material(name, rgb, roughness=0.8, translucent=False):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = linear(rgb)
    bsdf.inputs["Roughness"].default_value = roughness
    if translucent:
        # A little light through the leaves, like real foliage
        for key in ("Subsurface Weight", "Transmission Weight"):
            if key in bsdf.inputs:
                bsdf.inputs[key].default_value = 0.15 if key.startswith("Transmission") else 0.0
    return mat


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# Trees in a row along X
for i, name in enumerate(SPECIES):
    path = os.path.join(ROOT, "assets", "trees", name + ".obj")
    before = set(bpy.data.objects)
    bpy.ops.wm.obj_import(filepath=path, forward_axis="NEGATIVE_Z", up_axis="Y")
    for obj in set(bpy.data.objects) - before:
        group = obj.name.split(".")[0]
        rgb = LOOK[name].get(group, (128, 128, 128))
        obj.data.materials.clear()
        obj.data.materials.append(material(f"{name}_{group}", rgb, translucent=group.startswith("Leaves")))
        obj.location.x += (i - 1.5) * SPACING

# Lawn
bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0))
bpy.context.object.data.materials.append(material("Lawn", (96, 138, 66), roughness=0.95))

# Sun and sky
sun_data = bpy.data.lights.new("Sun", "SUN")
sun_data.energy = 4.0
sun_data.angle = math.radians(2)
sun = bpy.data.objects.new("Sun", sun_data)
sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(-35))
scene.collection.objects.link(sun)

world = bpy.data.worlds.new("Sky")
world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
bg.inputs["Color"].default_value = (0.55, 0.68, 0.85, 1)
bg.inputs["Strength"].default_value = 0.9
scene.world = world

# Camera: eye height a little above a person, looking at the row
cam_data = bpy.data.cameras.new("Camera")
cam_data.lens = 35
cam = bpy.data.objects.new("Camera", cam_data)
cam.location = (0, -165, 18)
cam.rotation_euler = (math.radians(86), 0, 0)
scene.collection.objects.link(cam)
scene.camera = cam

scene.render.engine = "CYCLES"
scene.cycles.samples = 48
scene.cycles.use_denoising = True
scene.render.resolution_x = 1600
scene.render.resolution_y = 640
scene.view_settings.view_transform = "AgX" if "AgX" in [
    t.identifier for t in scene.view_settings.bl_rna.properties["view_transform"].enum_items
] else "Filmic"
os.makedirs(os.path.join(ROOT, "build"), exist_ok=True)
scene.render.filepath = os.path.join(ROOT, "build", "trees-render.png")
bpy.ops.render.render(write_still=True)
print("wrote build/trees-render.png")
