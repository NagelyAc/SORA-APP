import bpy
import math
from mathutils import Vector


OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_hueco.glb"


def clear():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for group in (bpy.data.materials, bpy.data.meshes, bpy.data.curves):
        for item in group:
            group.remove(item)


def make_material(name, color, roughness):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = (*color, 1)
    bsdf.inputs['Roughness'].default_value = roughness
    return mat


def apply_modifier(obj, modifier):
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    obj.select_set(False)


def ring(width, depth, z, count=32):
    # Angle starts at the garment's visible front (-Y).
    return [
        (width * math.sin(2 * math.pi * i / count), -depth * math.cos(2 * math.pi * i / count), z)
        for i in range(count)
    ]


def connect_rings(name, rings, material, thickness=0.055):
    count = len(rings[0])
    vertices = [point for current_ring in rings for point in current_ring]
    faces = []
    for layer in range(len(rings) - 1):
        offset = layer * count
        next_offset = (layer + 1) * count
        for i in range(count):
            n = (i + 1) % count
            faces.append((offset + i, offset + n, next_offset + n, next_offset + i))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(material)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    solidify = obj.modifiers.new('Fabric thickness', 'SOLIDIFY')
    solidify.thickness = thickness
    solidify.offset = -1
    solidify.use_even_offset = True
    apply_modifier(obj, solidify)
    bevel = obj.modifiers.new('Soft fabric edges', 'BEVEL')
    bevel.width = 0.018
    bevel.segments = 2
    apply_modifier(obj, bevel)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    return obj


def sleeve(name, start, end, radius_start, radius_end, material):
    direction = Vector(end) - Vector(start)
    axis = direction.normalized()
    side = axis.cross(Vector((0, 1, 0))).normalized()
    depth = axis.cross(side).normalized()
    segments = 24
    rings = []
    for center, radius in ((Vector(start), radius_start), (Vector(end), radius_end)):
        rings.append([
            tuple(center + side * math.cos(2 * math.pi * i / segments) * radius + depth * math.sin(2 * math.pi * i / segments) * radius * .82)
            for i in range(segments)
        ])
    return connect_rings(name, rings, material, 0.05)


def box(name, location, dimensions, material, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(location=location, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(material)
    bevel = obj.modifiers.new('Soft edge', 'BEVEL')
    bevel.width = .035
    bevel.segments = 3
    apply_modifier(obj, bevel)
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    return obj


def seam(name, points, material):
    curve = bpy.data.curves.new(name, 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = .012
    curve.bevel_resolution = 2
    spline = curve.splines.new('POLY')
    spline.points.add(len(points) - 1)
    for point, co in zip(spline.points, points):
        point.co = (*co, 1)
    curve.materials.append(material)
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)


clear()
body = make_material('body', (0.18, 0.44, 0.64), .72)
sleeves = make_material('sleeves', (0.18, 0.44, 0.64), .72)
collar = make_material('collar', (.94, .96, .95), .60)
thread = make_material('stitch_thread', (.78, .83, .84), .65)
button_material = make_material('buttons', (.93, .95, .94), .28)

# The central shell has no caps: the bottom and neck are true openings.
# Its last ring contracts into a neck opening, forming shoulders with a hole.
body_shell = connect_rings(
    'Hollow polo body',
    [ring(1.16, .42, -2.10), ring(1.30, .46, -.80), ring(1.33, .48, .72),
     ring(1.62, .50, 1.34), ring(1.46, .47, 1.64), ring(.48, .30, 1.72)],
    body,
)

# Each sleeve is a tube.  The end is intentionally uncapped, so it has a real cuff opening.
sleeve('Left open sleeve', (-1.36, 0, 1.35), (-2.04, 0, .67), .43, .39, sleeves)
sleeve('Right open sleeve', (1.36, 0, 1.35), (2.04, 0, .67), .43, .39, sleeves)

# A raised collar ring surrounds the open neckline without filling it.
bpy.ops.mesh.primitive_torus_add(major_radius=.52, minor_radius=.11, major_segments=36, minor_segments=12, location=(0, 0, 1.73))
neck = bpy.context.object
neck.name = 'Open collar band'
neck.scale = (1.08, .76, 1)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
neck.data.materials.append(collar)
for polygon in neck.data.polygons:
    polygon.use_smooth = True

# Two collar leaves frame the opening, leaving its centre visibly open.
box('Left collar leaf', (-.39, -.26, 1.72), (.58, .07, .20), collar, (0, .26, -.35))
box('Right collar leaf', (.39, -.26, 1.72), (.58, .07, .20), collar, (0, -.26, .35))
box('Button placket', (0, -.43, 1.18), (.20, .065, .72), body)

for index, z in enumerate((1.39, 1.13, .88)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=.078, location=(0, -.49, z))
    button = bpy.context.object
    button.name = f'Button {index + 1}'
    button.scale = (1, .35, 1)
    button.data.materials.append(button_material)
    for polygon in button.data.polygons:
        polygon.use_smooth = True

# Stitching follows hems but does not cover any of the real openings.
seam('Bottom hem stitch', [(-1.10, -.43, -2.02), (0, -.45, -2.11), (1.10, -.43, -2.02)], thread)
seam('Left cuff stitch', [(-1.84, -.30, .48), (-2.10, -.02, .64), (-1.84, .30, .48)], thread)
seam('Right cuff stitch', [(1.84, -.30, .48), (2.10, -.02, .64), (1.84, .30, .48)], thread)

bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
