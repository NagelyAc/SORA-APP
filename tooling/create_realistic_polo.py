import bpy
import math
from mathutils import Vector


OUTPUT = r"C:\Users\LENOVO\Documents\Soraapp\assets\models\polo_realista.glb"


def clear_scene():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for data in (bpy.data.materials, bpy.data.meshes, bpy.data.curves):
        for item in data:
            data.remove(item)


def material(name, color, roughness, metallic=0.0):
    result = bpy.data.materials.new(name)
    result.use_nodes = True
    bsdf = result.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = (*color, 1)
    bsdf.inputs['Roughness'].default_value = roughness
    bsdf.inputs['Metallic'].default_value = metallic
    return result


def extruded_profile(name, profile, depth, mat, bevel=0.04):
    """Creates a softly rounded garment panel from an x/z silhouette."""
    half = depth / 2
    vertices = [(x, -half, z) for x, z in profile] + [(x, half, z) for x, z in profile]
    count = len(profile)
    faces = [list(range(count)), list(range(count, count * 2))[::-1]]
    for index in range(count):
        next_index = (index + 1) % count
        faces.append([index, next_index, next_index + count, index + count])
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bevel_modifier = obj.modifiers.new('Soft fabric edges', 'BEVEL')
    bevel_modifier.width = bevel
    bevel_modifier.segments = 3
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.shade_smooth()
    obj.select_set(False)
    return obj


def rounded_box(name, location, scale, mat, bevel=0.04, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(location=location, rotation=rotation)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    modifier = obj.modifiers.new('Rounded edges', 'BEVEL')
    modifier.width = bevel
    modifier.segments = 3
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.shade_smooth()
    return obj


def stitch(points, mat, name):
    curve = bpy.data.curves.new(name, 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = 0.012
    curve.bevel_resolution = 2
    spline = curve.splines.new('POLY')
    spline.points.add(len(points) - 1)
    for point, coordinate in zip(spline.points, points):
        point.co = (*coordinate, 1)
    curve.materials.append(mat)
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    return obj


clear_scene()

# Deliberately named materials: the SORA viewer changes these at runtime.
body = material('body', (0.17, 0.45, 0.67), 0.70)
sleeves = material('sleeves', (0.17, 0.45, 0.67), 0.70)
collar = material('collar', (0.96, 0.97, 0.94), 0.62)
thread = material('stitch_thread', (0.90, 0.93, 0.92), 0.62)
buttons = material('buttons', (0.95, 0.96, 0.94), 0.30)

# Main body: a tailored but relaxed polo silhouette.
torso = [
    (-1.32, -2.05), (1.32, -2.05), (1.38, -1.88), (1.30, 0.82),
    (1.62, 1.23), (1.48, 1.60), (0.82, 1.89), (0.42, 1.97),
    (0.00, 1.77), (-0.42, 1.97), (-0.82, 1.89), (-1.48, 1.60),
    (-1.62, 1.23), (-1.30, 0.82), (-1.38, -1.88),
]
extruded_profile('Polo body', torso, 0.42, body, 0.075)

# Short sleeves have their own material so the customizer can colour them independently.
left_sleeve = [(-1.40, 1.55), (-2.06, 1.25), (-2.02, 0.53), (-1.67, 0.35), (-1.26, 0.72)]
right_sleeve = [(-x, z) for x, z in left_sleeve]
extruded_profile('Left sleeve', left_sleeve, 0.40, sleeves, 0.07)
extruded_profile('Right sleeve', right_sleeve, 0.40, sleeves, 0.07)

# A raised neckline, separate collar flaps, placket, and physical buttons.
rounded_box('Neck band', (0, -0.01, 1.79), (0.59, 0.24, 0.105), collar, 0.07)
rounded_box('Left collar', (-0.38, -0.29, 1.66), (0.47, 0.055, 0.13), collar, 0.045, (0, 0.19, -0.34))
rounded_box('Right collar', (0.38, -0.29, 1.66), (0.47, 0.055, 0.13), collar, 0.045, (0, -0.19, 0.34))
rounded_box('Placket', (0, -0.255, 1.20), (0.16, 0.035, 0.49), body, 0.025)

for index, z in enumerate((1.42, 1.15, 0.88)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=0.085, location=(0, -0.315, z))
    button = bpy.context.object
    button.name = f'Button {index + 1}'
    button.scale = (1, 0.42, 1)
    button.data.materials.append(buttons)
    bpy.ops.object.shade_smooth()

# Fine contrast stitching gives the silhouette readable construction detail.
front = -0.238
stitch([(-1.27, front, -1.87), (0, front, -2.00), (1.27, front, -1.87)], thread, 'Hem stitching')
stitch([(-1.52, front, 1.22), (-1.72, front, 0.60), (-1.67, front, 0.42)], thread, 'Left sleeve stitching')
stitch([(1.52, front, 1.22), (1.72, front, 0.60), (1.67, front, 0.42)], thread, 'Right sleeve stitching')
stitch([(-0.58, front, 1.79), (-0.31, front, 1.51), (0, front, 1.42)], thread, 'Left collar stitching')
stitch([(0.58, front, 1.79), (0.31, front, 1.51), (0, front, 1.42)], thread, 'Right collar stitching')

# Keep the asset centered and portable; all lighting is provided by model-viewer.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.wm.save_as_mainfile(filepath=OUTPUT.replace('.glb', '.blend'))
bpy.ops.export_scene.gltf(
    filepath=OUTPUT,
    export_format='GLB',
    use_selection=True,
    export_apply=True,
    export_materials='EXPORT',
    export_yup=True,
)
