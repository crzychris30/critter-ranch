# Builds Snowpuff Owl from simple shapes, bakes colors into a palette texture,
# renders a preview and exports an FBX for Roblox.
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix

OUT = sys.argv[sys.argv.index("--") + 1]
os.makedirs(OUT, exist_ok=True)
KEY = "snowpuff_owl"
VERSION = "v002"  # v002: blue tail feathers from the turnaround sheet

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

# ---------- palette ----------
PALETTE = {
    "white": (0.95, 0.96, 1.0),
    "snow": (0.86, 0.89, 0.98),   # slightly blue-grey white for shading variety
    "blue": (0.55, 0.76, 0.98),
    "navy": (0.05, 0.10, 0.25),
    "iris": (0.15, 0.55, 0.95),
    "orange": (1.0, 0.65, 0.15),
    "pink": (1.0, 0.72, 0.75),
    "glow": (0.35, 0.95, 1.0),
    "mouth": (0.85, 0.35, 0.30),
}
NAMES = list(PALETTE)
CELL = 8
W = CELL * len(NAMES)
img = bpy.data.images.new(f"{KEY}_texture_{VERSION}", W, CELL, alpha=False)
px = []
for _y in range(CELL):
    for name in NAMES:
        r, g, b = PALETTE[name]
        px += [r, g, b, 1.0] * CELL
img.pixels = px
tex_path = os.path.join(OUT, f"{KEY}_texture_{VERSION}.png")
img.filepath_raw = tex_path
img.file_format = "PNG"
img.save()

def uv_for(color):
    i = NAMES.index(color)
    return ((i + 0.5) / len(NAMES), 0.5)

parts = []

def add(obj, color, smooth=True):
    obj["color"] = color
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    parts.append(obj)
    return obj

def sphere(name, loc, scale, color, subdiv=3, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdiv, radius=1, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = scale
    return add(o, color)

def cone(name, loc, r1, depth, color, rot):
    bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=r1, radius2=0.02, depth=depth, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    return add(o, color)

def box(name, loc, size, color, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = size
    return add(o, color, smooth=False)

# Front of the critter faces -Y (Blender), which exports as Roblox's front.
# ---------- body ----------
sphere("Body", (0, 0, 1.0), (0.95, 0.85, 1.0), "white")
# scalloped collar of fluff where head meets body
for i in range(10):
    a = math.radians(-90 + (i - 4.5) * 20)
    x, y = math.cos(a) * 0.72, math.sin(a) * 0.62
    sphere(f"Collar{i}", (x, y, 1.62), (0.2, 0.2, 0.16), "white", subdiv=2)
# belly fluff bumps
for i, (x, z) in enumerate([(-0.42, 0.45), (0.42, 0.45), (-0.62, 0.85), (0.62, 0.85)]):
    sphere(f"Fluff{i}", (x, -0.62, z), (0.28, 0.18, 0.24), "snow", subdiv=2)

# ---------- head ----------
sphere("Head", (0, 0, 2.15), (1.1, 0.95, 0.92), "white")
# face disk (heart-ish: two overlapping flattened spheres)
sphere("FaceL", (-0.36, -0.62, 2.12), (0.48, 0.32, 0.52), "snow", subdiv=3)
sphere("FaceR", (0.36, -0.62, 2.12), (0.48, 0.32, 0.52), "snow", subdiv=3)
# snow-puff tuft on top
for i, (x, y, z, s) in enumerate([(0, 0.05, 3.0, 0.38), (-0.32, 0.0, 2.92, 0.28), (0.3, 0.05, 2.94, 0.3), (0.05, -0.3, 2.9, 0.26)]):
    sphere(f"Puff{i}", (x, y, z), (s, s, s * 0.85), "white", subdiv=2)
# ear tufts (blue, tilted out)
for side, sx in (("L", -1), ("R", 1)):
    sphere(f"Ear{side}", (sx * 0.78, 0.05, 2.78), (0.26, 0.16, 0.48), "blue", rot=(0, math.radians(sx * 38), 0))
    sphere(f"EarTip{side}", (sx * 0.98, 0.05, 3.08), (0.14, 0.1, 0.24), "blue", subdiv=2, rot=(0, math.radians(sx * 45), 0))

# eyes: navy ball, blue iris glint, white highlight
for side, sx in (("L", -1), ("R", 1)):
    sphere(f"Eye{side}", (sx * 0.38, -0.86, 2.18), (0.24, 0.12, 0.28), "navy", subdiv=3)
    sphere(f"Iris{side}", (sx * 0.42, -0.95, 2.06), (0.1, 0.05, 0.08), "iris", subdiv=2)
    sphere(f"Shine{side}", (sx * 0.32, -0.97, 2.3), (0.07, 0.04, 0.07), "white", subdiv=2)
    sphere(f"Cheek{side}", (sx * 0.72, -0.78, 1.95), (0.14, 0.05, 0.09), "pink", subdiv=2)

# beak and open mouth
cone("Beak", (0, -1.0, 2.02), 0.13, 0.22, "orange", (math.radians(100), 0, 0))
sphere("Mouth", (0, -0.96, 1.92), (0.08, 0.04, 0.06), "mouth", subdiv=2)

# ---------- wings ----------
for side, sx in (("L", -1), ("R", 1)):
    w = sphere(f"Wing{side}", (sx * 0.98, -0.05, 1.05), (0.28, 0.48, 0.62), "white", rot=(0, math.radians(sx * 18), 0))
    sphere(f"WingTip{side}", (sx * 1.08, -0.05, 0.72), (0.24, 0.42, 0.34), "blue", rot=(0, math.radians(sx * 25), 0))

# ---------- feet (3 toes each) ----------
for side, sx in (("L", -1), ("R", 1)):
    for t, dx in enumerate((-0.14, 0.0, 0.14)):
        sphere(f"Toe{side}{t}", (sx * 0.38 + dx, -0.35 - (0.06 if dx == 0 else 0), 0.1), (0.1, 0.16, 0.09), "orange", subdiv=2)

# ---------- tail feathers (from the turnaround's back view) ----------
for i, (x, tilt, s_) in enumerate([(-0.4, -38, 0.85), (-0.2, -18, 0.95), (0.0, 0, 1.05), (0.2, 18, 0.95), (0.4, 38, 0.85)]):
    sphere(f"Tail{i}", (x, 0.8, 0.42), (0.17 * s_, 0.09, 0.45 * s_), "blue", rot=(math.radians(-40), math.radians(tilt), 0))
# soft white feather layers on the back (scallops)
for i, (x, z) in enumerate([(-0.4, 1.38), (0.0, 1.42), (0.4, 1.38), (-0.22, 1.06), (0.22, 1.06)]):
    sphere(f"BackFeather{i}", (x, 0.74, z), (0.3, 0.09, 0.22), "snow", subdiv=3)

# ---------- glowing snowflake on the chest ----------
# Flat bars sitting just in front of the belly, kept flat-shaded.
chest = Vector((0, -0.9, 1.05))
for i in range(3):
    ang = math.radians(i * 60)
    sphere(f"Flake{i}", chest, (0.055, 0.035, 0.33), "glow", subdiv=2, rot=(0, ang, 0))
    for end in (-1, 1):
        tip = chest + Vector((math.sin(ang) * 0.2 * end, 0, math.cos(ang) * 0.2 * end))
        for d in (-1, 1):
            sphere(f"Twig{i}{end}{d}", tip + Vector((0, -0.005, 0)), (0.04, 0.03, 0.1), "glow", subdiv=2, rot=(0, ang + d * math.radians(40), 0))
# ---------- bake colors into UVs, join ----------
for o in parts:
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    me = o.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    u, v = uv_for(o["color"])
    for loop in me.uv_layers.active.data:
        loop.uv = (u, v)
    o.select_set(False)

mat = bpy.data.materials.new(f"{KEY}_mat")
mat.use_nodes = True
nt = mat.node_tree
bsdf = nt.nodes.get("Principled BSDF")
t = nt.nodes.new("ShaderNodeTexImage")
t.image = img
t.interpolation = "Closest"
nt.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.55

for o in parts:
    o.data.materials.clear()
    o.data.materials.append(mat)
    o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
owl = bpy.context.active_object
owl.name = KEY
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
# origin at the feet center so it sits on the pen floor
bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
mn = min((owl.matrix_world @ v.co).z for v in owl.data.vertices)
owl.location.z -= mn
bpy.context.scene.cursor.location = (owl.location.x, owl.location.y, 0)
bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
owl.location = (0, 0, 0)

tris = sum(len(p.vertices) - 2 for p in owl.data.polygons)
dims = tuple(round(d, 2) for d in owl.dimensions)

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, f"{KEY}_model_{VERSION}.blend"))
bpy.ops.export_scene.fbx(
    filepath=os.path.join(OUT, f"{KEY}_model_{VERSION}.fbx"),
    use_selection=True,
    apply_scale_options="FBX_SCALE_ALL",
    axis_forward="-Z",
    axis_up="Y",
    path_mode="COPY",
    embed_textures=True,
    mesh_smooth_type="FACE",
)

# ---------- preview render ----------
world = bpy.data.worlds.new("World")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.8, 0.8, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
bpy.ops.mesh.primitive_plane_add(size=20, location=(0, 0, 0))
floor = bpy.context.active_object
fm = bpy.data.materials.new("floor")
fm.use_nodes = True
fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.8, 0.8, 0.8, 1)
floor.data.materials.append(fm)
bpy.ops.object.light_add(type="AREA", location=(-3, -4, 6))
key = bpy.context.active_object
key.data.energy = 900
key.data.size = 5
key.rotation_euler = (math.radians(40), 0, math.radians(-35))
bpy.ops.object.camera_add(location=(3.6, -7.2, 3.2))
cam = bpy.context.active_object
scene.camera = cam
direction = Vector((0, 0, 1.55)) - cam.location
cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
cam.data.lens = 55
scene.render.engine = "CYCLES"
scene.cycles.samples = 48
scene.cycles.device = "CPU"
scene.render.resolution_x = 900
scene.render.resolution_y = 900
scene.render.filepath = os.path.join(OUT, f"{KEY}_preview_{VERSION}.png")
bpy.ops.render.render(write_still=True)
# back view to check the tail
cam.location = (-3.6, 7.2, 3.2)
direction = Vector((0, 0, 1.4)) - cam.location
cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
scene.render.filepath = os.path.join(OUT, f"{KEY}_preview_back_{VERSION}.png")
bpy.ops.render.render(write_still=True)
print("RESULT", tris, dims)
